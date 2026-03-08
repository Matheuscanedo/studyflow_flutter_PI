// services/db_service.dart
import 'package:flutter/material.dart';
import '../models/task.dart';
import 'database_service.dart';

class DBService extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  List<Task> _tasks = [];
  List<String> _disciplines = [];
  bool _isLoading = true;

  DBService() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await _loadData();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadData() async {
    _tasks = await _databaseService.getTasks();
    _disciplines = await _databaseService.getDisciplines();
  }

  List<Task> get tasks => List.unmodifiable(_tasks);
  List<String> get disciplines => List.unmodifiable(_disciplines);
  bool get isLoading => _isLoading;

  Future<void> addTask(Task task) async {
    await _databaseService.insertTask(task);
    _tasks.add(task);
    notifyListeners();
  }

  Future<void> completeTask(String taskId) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex != -1) {
      final oldTask = _tasks[taskIndex];
      final updatedTask = Task(
        id: oldTask.id,
        title: oldTask.title,
        type: oldTask.type,
        discipline: oldTask.discipline,
        date: oldTask.date,
        status: "concluída",
      );
      await _databaseService.updateTask(updatedTask);
      _tasks[taskIndex] = updatedTask;
      notifyListeners();
    }
  }

  Future<void> removeTask(String taskId) async {
    await _databaseService.deleteTask(taskId);
    _tasks.removeWhere((task) => task.id == taskId);
    notifyListeners();
  }

  Future<void> addDiscipline(String name) async {
    await _databaseService.insertDiscipline(name);
    _disciplines.add(name);
    notifyListeners();
  }

  Future<void> removeDiscipline(String name) async {
    await _databaseService.deleteDiscipline(name);
    _disciplines.remove(name);
    notifyListeners();
  }
}