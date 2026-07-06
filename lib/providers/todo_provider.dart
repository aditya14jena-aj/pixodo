import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../data/todo_model.dart';

class TodoProvider extends ChangeNotifier {
  static const String _boxName = 'todos';
  static const String _channelId = 'todo_channel';
  static const String _channelName = 'Todo Reminders';
  static const String _channelDescription = 'Notifications for due tasks';

  late Box<Todo> _box;
  // FIX: Initialize HERE, not globally in main.dart
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin(); 
  bool _notificationsReady = false;
  bool _exactAlarmPermissionGranted = false;

  List<Todo> _allTodos = [];
  String _filter = 'All';

  // ... rest of your class (static constants, getters, init, etc.) ...


  static const List<String> categoryNames = ['None', 'Work', 'Personal', 'Urgent'];
  static const List<Color> categoryColors = [
    Colors.transparent, Color(0xFF2979FF), Color(0xFF00E676), Color(0xFFFF1744)
  ];

  List<Todo> get todos => _filteredAndSorted();
  String get filter => _filter;
  int get activeCount => _allTodos.where((t) => !t.isCompleted).length;

  Future<void> init() async {
    tz_data.initializeTimeZones(); // Local init too
    _box = await Hive.openBox<Todo>(_boxName);
    await _migrateOldDataIfNeeded();
    _allTodos = _box.values.toList();
    _fixSortOrder();
    
    await _initNotificationsFull(); // Robust init
    notifyListeners();
  }

  Future<void> _initNotificationsFull() async {
    if (_notificationsReady) return;

    // 1. ANDROID 13+ RUNTIME PERMISSION
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    // 2. EXACT ALARM PERMISSION (API 31+)
    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
    _exactAlarmPermissionGranted = await Permission.scheduleExactAlarm.isGranted;

    // 3. INIT PLUGIN
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    await _notifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap if needed
      },
    );

    // 4. CREATE NOTIFICATION CHANNEL (MANDATORY FOR ANDROID 8+)
    final androidImpl = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.createNotificationChannel(const AndroidNotificationChannel(
        _channelId, _channelName,
        description: _channelDescription,
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
        enableLights: true,
      ));
    }

    _notificationsReady = true;
    debugPrint("✅ Notifications Initialized. Exact Alarm: $_exactAlarmPermissionGranted");
  }

  // --- FILTER / SORT ---
  void setFilter(String f) { _filter = f; notifyListeners(); }
  List<Todo> _filteredAndSorted() {
    List<Todo> list = List.from(_allTodos);
    if (_filter == 'Active') list.removeWhere((t) => t.isCompleted);
    if (_filter == 'Completed') list.removeWhere((t) => !t.isCompleted);
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return list;
  }

  // --- CRUD ---
  Future<void> add(String title, {int? dueDate, int category = 0, bool isCompleted = false}) async {
    final maxOrder = _allTodos.isEmpty ? 0 : _allTodos.map((t) => t.sortOrder).reduce((a, b) => a > b ? a : b);
    final todo = Todo(id: Uuid().v4(), title: title.trim(), createdAt: DateTime.now().millisecondsSinceEpoch, dueDate: dueDate, categoryIndex: category, sortOrder: maxOrder + 1, isCompleted: isCompleted);
    await _box.add(todo);
    _allTodos.add(todo);
    if (dueDate != null && !isCompleted) await _scheduleNotification(todo);
    notifyListeners();
  }

  Future<void> update(Todo todo) async {
    await todo.save();
    await _cancelNotification(todo.id);
    if (todo.dueDate != null && !todo.isCompleted) await _scheduleNotification(todo);
    notifyListeners();
  }

  Future<void> delete(Todo todo) async {
    await _cancelNotification(todo.id);
    await todo.delete();
    _allTodos.remove(todo);
    notifyListeners();
  }

  Future<void> toggleComplete(Todo todo) async {
    todo.isCompleted = !todo.isCompleted;
    await update(todo);
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (_filter == 'Completed') return;
    final visibleList = todos;
    if (oldIndex >= visibleList.length || newIndex >= visibleList.length) return;
    if (newIndex > oldIndex) newIndex--;
    final item = visibleList.removeAt(oldIndex);
    visibleList.insert(newIndex, item);
    int currentOrder = 0;
    for (var t in visibleList) {
      if (!t.isCompleted) { if (t.sortOrder != currentOrder) { t.sortOrder = currentOrder; await t.save(); } currentOrder++; }
    }
    notifyListeners();
  }

  // --- NOTIFICATION CORE ---
  Future<void> _scheduleNotification(Todo todo) async {
    if (!_notificationsReady || todo.dueDate == null) return;
    
    // Check Exact Alarm Permission for Android 12+
    if (!_exactAlarmPermissionGranted && todo.dueDate! > DateTime.now().millisecondsSinceEpoch + 60000) {
       debugPrint("⚠️ Exact Alarm Permission missing. Notification might be delayed/inexact.");
    }

    final scheduled = DateTime.fromMillisecondsSinceEpoch(todo.dueDate!);
    if (scheduled.isBefore(DateTime.now())) return;

    try {
      await _notifications.zonedSchedule(
        todo.id.hashCode,
        '⏰ Task Due: ${todo.title}',
        'Category: ${TodoProvider.categoryNames[todo.categoryIndex]}',
        tz.TZDateTime.from(scheduled, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId, _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: const Color(0xFF009688),
            sound: const RawResourceAndroidNotificationSound('notification_sound'), // Optional: add sound file to res/raw
            enableVibration: true,
            category: AndroidNotificationCategory.reminder,
            fullScreenIntent: true, // Shows heads-up notification
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true, presentBadge: true, presentSound: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: null,
      );
      debugPrint("🔔 Scheduled: ${todo.title} at $scheduled");
    } catch (e) {
      debugPrint("❌ Schedule Failed: $e");
    }
  }

  Future<void> _cancelNotification(String id) async {
    if (_notificationsReady) {
      await _notifications.cancel(id.hashCode);
      debugPrint("🔕 Cancelled: $id");
    }
  }

  // Migration & Helpers (Same as before)
  Future<void> _migrateOldDataIfNeeded() async { /* ... your existing migration code ... */ }
  void _fixSortOrder() { /* ... your existing fixSortOrder code ... */ }
}
