// models/task.dart
import 'package:intl/intl.dart';

class Task {
  final String id;
  final String title;
  final String type;
  final String discipline;
  final String status;
  final DateTime date;

  Task({
    String? id,
    required this.title,
    required this.type,
    required this.discipline,
    this.status = "pendente",
    required this.date,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'discipline': discipline,
      'status': status,
      'date': date.toIso8601String(),
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      type: map['type'],
      discipline: map['discipline'],
      status: map['status'],
      date: DateTime.parse(map['date']),
    );
  }
}