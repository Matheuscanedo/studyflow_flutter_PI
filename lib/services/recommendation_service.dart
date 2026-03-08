// services/recommendation_service.dart
import '../services/db_service.dart';
import '../models/task.dart';

class RecommendationService {
  final DBService dbService;

  RecommendationService(this.dbService);

  List<Recommendation> generateRecommendations() {
    final recommendations = <Recommendation>[];
    
    final urgentTasks = _getUrgentTasks();
    if (urgentTasks.isNotEmpty) {
      recommendations.add(
        Recommendation(
          type: RecommendationType.urgent,
          title: "Prazos Próximos",
          message: "Você tem ${urgentTasks.length} tarefa(s) com prazo próximo",
          tasks: urgentTasks,
          priority: 1,
        ),
      );
    }

    final neglectedSubjects = _getNeglectedSubjects();
    if (neglectedSubjects.isNotEmpty) {
      recommendations.add(
        Recommendation(
          type: RecommendationType.normal,
          title: "Disciplinas Negligenciadas",
          message: "Dê atenção para: ${neglectedSubjects.join(', ')}",
          priority: 2,
        ),
      );
    }

    final productivityRecommendation = _getProductivityRecommendation();
    if (productivityRecommendation != null) {
      recommendations.add(productivityRecommendation);
    }

    if (_shouldRecommendBreak()) {
      recommendations.add(
        Recommendation(
          type: RecommendationType.positive,
          title: "Hora do Descanso",
          message: "Você completou muitas tarefas recentemente. Que tal uma pausa?",
          priority: 3,
        ),
      );
    }

    recommendations.sort((a, b) => a.priority.compareTo(b.priority));
    
    return recommendations;
  }

  List<Task> _getUrgentTasks() {
    final now = DateTime.now();
    return dbService.tasks.where((task) {
      if (task.status == "concluída") return false;
      
      final daysUntilDue = task.date.difference(now).inDays;
      return daysUntilDue <= 2 && daysUntilDue >= 0;
    }).toList();
  }

  List<String> _getNeglectedSubjects() {
    final subjects = dbService.disciplines;
    final neglected = <String>[];
    
    for (final subject in subjects) {
      final subjectTasks = dbService.tasks.where((t) => t.discipline == subject).toList();
      final completedTasks = subjectTasks.where((t) => t.status == "concluída").length;
      
      if (subjectTasks.isNotEmpty && completedTasks / subjectTasks.length < 0.3) {
        neglected.add(subject);
      }
    }
    
    return neglected;
  }

  Recommendation? _getProductivityRecommendation() {
    final totalTasks = dbService.tasks.length;
    final completedTasks = dbService.tasks.where((t) => t.status == "concluída").length;
    
    if (totalTasks > 5) {
      final completionRate = completedTasks / totalTasks;
      
      if (completionRate < 0.4) {
        return Recommendation(
          type: RecommendationType.warning,
          title: "Dica de Produtividade",
          message: "Tente focar em menos tarefas por vez para melhorar seu rendimento",
          priority: 2,
        );
      }
    }
    
    return null;
  }

  bool _shouldRecommendBreak() {
    final recentCompleted = dbService.tasks.where((task) {
      return task.status == "concluída" &&
             DateTime.now().difference(task.date).inDays <= 1;
    }).length;
    
    return recentCompleted >= 3;
  }
}

class Recommendation {
  final RecommendationType type;
  final String title;
  final String message;
  final List<Task>? tasks;
  final int priority;

  Recommendation({
    required this.type,
    required this.title,
    required this.message,
    this.tasks,
    required this.priority,
  });
}

enum RecommendationType {
  urgent,    // Vermelho - tarefas urgentes
  warning,   // Laranja - alertas
  normal,    // Azul - recomendações normais
  positive,  // Verde - feedback positivo
}