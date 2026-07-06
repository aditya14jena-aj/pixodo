import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class NotificationService {
  static const String _channelId = 'todo_channel';
  static const String _channelName = 'Todo Reminders';
  static const String _channelDescription = 'Notifications for due tasks';

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _exactAlarmGranted = false;

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    await _requestPermissions();
    await _initPlugin();
    await _createChannel();
    _initialized = true;
    debugPrint("✅ NotificationService Initialized. ExactAlarm: $_exactAlarmGranted");
  }

  Future<void> _requestPermissions() async {
    if (await Permission.notification.isDenied) await Permission.notification.request();
    
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (androidInfo.version.sdkInt >= 31) {
      if (await Permission.scheduleExactAlarm.isDenied) await Permission.scheduleExactAlarm.request();
    }
    _exactAlarmGranted = await Permission.scheduleExactAlarm.isGranted;
    debugPrint("🔔 Perms - Notif: ${await Permission.notification.status}, ExactAlarm: $_exactAlarmGranted");
  }

  Future<void> _initPlugin() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(requestAlertPermission: true, requestBadgePermission: true, requestSoundPermission: true);
    await _notifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (d) => debugPrint("🔔 Tapped: ${d.payload}"),
    );
  }

  Future<void> _createChannel() async {
    final androidImpl = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      await androidImpl.createNotificationChannel(const AndroidNotificationChannel(
        _channelId, _channelName,
        description: 'Notifications for due tasks',
        importance: Importance.max, priority: Priority.high,
        playSound: true, enableVibration: true, enableLights: true,
      ));
      debugPrint("✅ Channel Created");
    }
  }

  Future<bool> scheduleNotification({
    required int id, required String title, required String body,
    required DateTime scheduledDate, String? payload,
  }) async {
    if (!_initialized) await initialize();
    if (scheduledDate.isBefore(DateTime.now())) return false;

    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (androidInfo.version.sdkInt >= 31 && !_exactAlarmGranted) {
      debugPrint("⚠️ Exact Alarm Permission MISSING. Notification may fail.");
    }

    try {
      await _notifications.zonedSchedule(
        id, title, body, tz.TZDateTime.from(scheduledDate, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(_channelId, 'Todo Reminders',
            channelDescription: 'Notifications for due tasks',
            importance: Importance.max, priority: Priority.high,
            icon: '@mipmap/ic_launcher', color: Color(0xFF009688),
            enableVibration: true, category: AndroidNotificationCategory.reminder,
            fullScreenIntent: true, visibility: NotificationVisibility.public,
          ),
          iOS: const DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true, interruptionLevel: InterruptionLevel.timeSensitive),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
      debugPrint("✅ SCHEDULED: ID=$id at $scheduledDate");
      return true;
    } catch (e, s) { debugPrint("❌ SCHEDULE ERR: $e\n$s"); return false; }
  }

  Future<void> cancelNotification(int id) async {
    if (!_initialized) await initialize();
    await _notifications.cancel(id);
    debugPrint("🔕 Cancelled: $id");
  }

  Future<void> openExactAlarmSettings() async => await openAppSettings();
  Future<bool> canScheduleExact() async => (await DeviceInfoPlugin().androidInfo).version.sdkInt < 31 || await Permission.scheduleExactAlarm.isGranted;
}
