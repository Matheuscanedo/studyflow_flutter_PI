// widgets/task_card.dart
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme.dart'; // ignore: unused_import

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;
  
  const TaskCard({
    super.key, 
    required this.task,
    this.onComplete,
    this.onDelete,
  });

  IconData getIcon(String type) {
    switch (type) {
      case "exam":
        return Icons.quiz_outlined;
      case "assignment":
        return Icons.assignment_outlined;
      default:
        return Icons.check_circle_outlined;
    }
  }

  Color getColor(String type) {
    switch (type) {
      case "exam":
        return Colors.red[100]!;
      case "assignment":
        return Colors.green[100]!;
      default:
        return Colors.blue[100]!;
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "concluída":
        return Colors.green;
      case "em andamento":
        return Colors.orange;
      case "pendente":
      default:
        return Colors.red;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case "concluída":
        return Icons.check_circle;
      case "em andamento":
        return Icons.access_time;
      case "pendente":
      default:
        return Icons.pending;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: getColor(task.type),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        // Ícone principal - mostra o tipo da tarefa ou ícone de conclusão
        leading: onComplete != null
            ? IconButton(
                icon: Icon(
                  task.status == "concluída" 
                    ? Icons.check_circle 
                    : Icons.radio_button_unchecked,
                  color: task.status == "concluída" ? Colors.green : Colors.grey,
                  size: 28, // Um pouco maior para melhor visibilidade
                ),
                onPressed: task.status == "concluída" ? null : onComplete,
                tooltip: task.status == "concluída" ? "Tarefa concluída" : "Marcar como concluída",
              )
            : Icon(getIcon(task.type), color: Colors.black54, size: 28),
        
        // Título da tarefa
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.status == "concluída" 
              ? TextDecoration.lineThrough 
              : TextDecoration.none,
            fontWeight: task.status == "concluída" 
              ? FontWeight.normal 
              : FontWeight.w500,
            color: task.status == "concluída" ? Colors.grey[600] : Colors.black87,
          ),
        ),
        
        // Subtítulo simplificado - apenas disciplina e tipo
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("[${task.discipline}] - ${_getTypeName(task.type)}"),
            if (task.status.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                "Status: ${task.status}",
                style: TextStyle(
                  fontSize: 12,
                  color: getStatusColor(task.status),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        
        // Área direita - apenas botão de deletar (status removido para evitar redundância)
        trailing: onDelete != null
            ? IconButton(
                icon: const Icon(Icons.delete_outline, size: 22),
                onPressed: onDelete,
                color: Colors.red[600],
                tooltip: "Excluir tarefa",
              )
            : null,
        
        // Clique em qualquer lugar do card marca como concluída
        onTap: onComplete != null && task.status != "concluída" 
            ? onComplete 
            : null,
      ),
    );
  }

  String _getTypeName(String type) {
    switch (type) {
      case "exam":
        return "Prova";
      case "assignment":
        return "Trabalho";
      default:
        return "Tarefa";
    }
  }
}