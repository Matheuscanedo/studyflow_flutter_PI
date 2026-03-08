import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/db_service.dart';
import '../widgets/task_card.dart';
import '../models/task.dart';
import 'package:intl/intl.dart';
import '../theme.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = context.watch<DBService>();
    final tasks = dbService.tasks;

    final Map<String, List<Task>> tasksByDate = {};
    for (var task in tasks) {
      final dateKey = DateFormat('dd-MM-yyyy').format(task.date);
      if (!tasksByDate.containsKey(dateKey)) {
        tasksByDate[dateKey] = [];
      }
      tasksByDate[dateKey]!.add(task);
    }

    final sortedDates = tasksByDate.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Planner 📅"),
        centerTitle: true,
      ),
      body: tasks.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.task, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    "Nenhuma atividade encontrada",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: sortedDates.isEmpty ? 1 : sortedDates.length,
              itemBuilder: (context, index) {
                // Exibir mensagem quando não há tarefas
                if (sortedDates.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.event_note, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            "Nenhuma tarefa agendada",
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Clique no botão + para adicionar uma nova tarefa",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final dateKey = sortedDates[index];
                final dayTasks = tasksByDate[dateKey]!;

                return Card(
                  margin:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header da data
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('EEEE, dd MMMM yyyy')
                                  .format(dayTasks.first.date),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Chip(
                              label: Text(
                                '${dayTasks.length} ${dayTasks.length == 1 ? 'tarefa' : 'tarefas'}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              backgroundColor: primaryColor.withOpacity(0.1),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Lista de tarefas do dia
                        ...dayTasks.map(
                          (task) => Column(
                            children: [
                              TaskCard(
                                task: task,
                                onComplete: () {
                                  // Marcar tarefa como concluída
                                  context
                                      .read<DBService>()
                                      .completeTask(task.id);
                                },
                                onDelete: () => _confirmDeleteTask(
                                    context, dbService, task.id),
                              ),
                              // Divisor entre tarefas (exceto a última)
                              if (task != dayTasks.last)
                                const Divider(height: 1, thickness: 0.5),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddTaskDialog(context, dbService),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDeleteTask(
      BuildContext context, DBService dbService, String taskId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmar exclusão"),
        content: const Text("Tem certeza que deseja excluir esta tarefa?"),
        actions: [
          TextButton(
            child: const Text("Cancelar"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Excluir", style: TextStyle(color: Colors.red)),
            onPressed: () {
              dbService.removeTask(taskId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Tarefa excluída!")),
              );
            },
          ),
        ],
      ),
    );
  }

  void _openAddTaskDialog(BuildContext context, DBService dbService) {
    final titleController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    String? selectedDiscipline;
    String selectedType = "task";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Nova Atividade"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Título",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedDiscipline,
                decoration: const InputDecoration(
                  labelText: "Disciplina",
                  border: OutlineInputBorder(),
                ),
                items: dbService.disciplines
                    .map((d) => DropdownMenuItem(
                          value: d,
                          child: Text(d),
                        ))
                    .toList(),
                onChanged: (value) {
                  selectedDiscipline = value;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                    'Data: ${DateFormat('dd-MM-yyyy').format(selectedDate)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    selectedDate = picked;
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(
                  labelText: "Tipo",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: "task", child: Text("Tarefa")),
                  DropdownMenuItem(value: "exam", child: Text("Prova")),
                  DropdownMenuItem(
                      value: "assignment", child: Text("Trabalho")),
                ],
                onChanged: (value) {
                  if (value != null) selectedType = value;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Cancelar"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text("Adicionar"),
            onPressed: () {
              final title = titleController.text.trim();
              final discipline = selectedDiscipline;

              if (title.isNotEmpty && discipline != null) {
                final task = Task(
                  title: title,
                  type: selectedType,
                  discipline: discipline,
                  date: selectedDate,
                );
                context.read<DBService>().addTask(task);
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
