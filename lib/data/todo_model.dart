import 'package:hive/hive.dart';

part 'todo_model.g.dart';

@HiveType(typeId: 0)
class Todo extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String title;
  @HiveField(2) bool isCompleted;
  @HiveField(3) int createdAt;
  @HiveField(4) int? dueDate;
  @HiveField(5) int categoryIndex;
  @HiveField(6) int sortOrder; // MUST BE PRESENT

  Todo({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    this.categoryIndex = 0,
    required this.sortOrder,
  });

  bool get isOverdue => dueDate != null && !isCompleted && dueDate! < DateTime.now().millisecondsSinceEpoch;
  bool get isDueSoon => dueDate != null && !isCompleted && dueDate! < DateTime.now().add(const Duration(hours: 24)).millisecondsSinceEpoch;
}
