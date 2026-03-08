// screens/stats_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../services/db_service.dart';
import '../screens/pomodoro_screen.dart' show PomodoroService;
import '../theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = Provider.of<DBService>(context);
    final pomodoroService = Provider.of<PomodoroService>(context);

    final int completedTasks = dbService.tasks.where((task) => task.status == "concluída").length;
    final int totalTasks = dbService.tasks.length;
    final int studyTimeMinutes = (pomodoroService.completedCycles * 25) + (1200 - pomodoroService.remainingSeconds) ~/ 60;
    final int disciplinesCount = dbService.disciplines.length;
    final int tasksAchievement = (totalTasks > 0) ? (completedTasks * 100 ~/ totalTasks) : 0;
    final int timeAchievement = (studyTimeMinutes / 300 * 100).clamp(0, 100).toInt(); // 5 horas = 100%
    final int disciplinesAchievement = (disciplinesCount * 20).clamp(0, 100); // 5 disciplinas = 100%

    return Scaffold(
      appBar: AppBar(
        title: const Text("Estatísticas e Desempenho 📊"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryHeader(completedTasks, totalTasks, studyTimeMinutes, disciplinesCount),
            
            const SizedBox(height: 24),
            
            const Text(
              "Meu Progresso",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            _buildProgressIndicator("Tarefas Concluídas", tasksAchievement, completedTasks, totalTasks, Icons.check_circle),
            _buildProgressIndicator("Tempo de Estudo", timeAchievement, studyTimeMinutes, 300, Icons.timer),
            _buildProgressIndicator("Disciplinas", disciplinesAchievement, disciplinesCount, 5, Icons.menu_book),
            
            const SizedBox(height: 24),
            
            const Text(
              "Conquistas",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildAchievementCard("Primeiros Passos", "Complete sua primeira tarefa", completedTasks > 0, Icons.emoji_events),
            _buildAchievementCard("Foco Total", "Estude por 5 horas", studyTimeMinutes >= 300, Icons.psychology),
            _buildAchievementCard("Mestre das Disciplinas", "Cadastre 5 disciplinas", disciplinesCount >= 5, Icons.school),
            _buildAchievementCard("Produtividade", "Complete 10 tarefas", completedTasks >= 10, Icons.star),
            
            const SizedBox(height: 24),
            const Text(
              "Estatísticas Detalhadas",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            _buildStatCard("Tarefas Pendentes", "${totalTasks - completedTasks}", Icons.pending_actions, Colors.orange),
            _buildStatCard("Ciclos Pomodoro", "${pomodoroService.completedCycles}", Icons.autorenew, Colors.green),
            _buildStatCard("Média por Disciplina", "${totalTasks > 0 ? (totalTasks / disciplinesCount).toStringAsFixed(1) : "0"}", Icons.auto_graph, Colors.purple),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryHeader(int completedTasks, int totalTasks, int studyTime, int disciplines) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Resumo do Desempenho",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem("Tarefas", "$completedTasks/$totalTasks", Icons.task),
                _buildSummaryItem("Tempo", "${studyTime ~/ 60}h ${studyTime % 60}m", Icons.timer),
                _buildSummaryItem("Disciplinas", "$disciplines", Icons.menu_book),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 32, color: primaryColor),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 12)),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildProgressIndicator(String title, int percent, int current, int total, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: primaryColor),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            LinearPercentIndicator(
              animation: true,
              lineHeight: 20,
              animationDuration: 1000,
              percent: percent / 100,
              center: Text("$percent%"),
              progressColor: primaryColor,
              backgroundColor: Colors.grey[300],
              barRadius: const Radius.circular(10),
            ),
            const SizedBox(height: 8),
            Text("$current de $total", style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementCard(String title, String description, bool achieved, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: achieved ? Colors.green[50] : Colors.grey[100],
      child: ListTile(
        leading: Icon(
          icon,
          color: achieved ? Colors.yellow[700] : Colors.grey,
          size: 32,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: achieved ? Colors.green[800] : Colors.grey[600],
          ),
        ),
        subtitle: Text(description),
        trailing: Icon(
          achieved ? Icons.verified : Icons.lock,
          color: achieved ? Colors.green : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ),
    );
  }
}