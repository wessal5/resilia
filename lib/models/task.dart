import 'package:uuid/uuid.dart';

class HabitTask {
  String id;
  String title;
  String domainId; // id of ActivityDomain
  int priority; // 1..5
  String date; // yyyy-MM-dd (the day this task belongs to)
  bool completed;

  HabitTask({
    String? id,
    required this.title,
    required this.domainId,
    required this.priority,
    required this.date,
    this.completed = false,
  }) : id = id ?? Uuid().v4();

  factory HabitTask.fromJson(Map<String, dynamic> j) => HabitTask(
    id: j['id'],
    title: j['title'],
    domainId: j['domainId'],
    priority: j['priority'],
    date: j['date'],
    completed: j['completed'] ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'domainId': domainId,
    'priority': priority,
    'date': date,
    'completed': completed,
  };
}
