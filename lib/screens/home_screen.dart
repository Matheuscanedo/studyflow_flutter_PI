// screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'planner_screen.dart' show PlannerScreen;
import 'pomodoro_screen.dart' show PomodoroScreen, PomodoroService;
import 'disciplina.dart' show DisciplineScreen;
import 'stats_screen.dart' show StatsScreen;
import '../services/recommendation_service.dart';
import '../services/db_service.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const SizedBox(),
    const PlannerScreen(),
    const PomodoroScreen(),
    const DisciplineScreen(),
    const StatsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final recommendationService = Provider.of<RecommendationService>(context, listen: false);
    final dbService = Provider.of<DBService>(context);
    final recommendations = recommendationService.generateRecommendations();

    _pages[0] = _buildHomePage(recommendations, dbService);

    return Scaffold(
      appBar: AppBar(
        title: const Text("StudyFlow"),
        backgroundColor: primaryColor,
        foregroundColor: textColorLight,
        actions: [
          Consumer<PomodoroService>(
            builder: (context, pomodoro, child) {
              if (pomodoro.isRunning || pomodoro.remainingSeconds < pomodoro.totalSeconds) {
                return _buildPomodoroAppBarWidget(context, pomodoro);
              }
              return const SizedBox.shrink();
            },
          )
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: primaryColor,
        selectedItemColor: textColorLight,
        unselectedItemColor: textColorLight.withOpacity(0.7),
        selectedIconTheme: const IconThemeData(size: 28),
        unselectedIconTheme: const IconThemeData(size: 24),
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Início",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: "Planner",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.timer_outlined),
            activeIcon: Icon(Icons.timer),
            label: "Pomodoro",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: "Disciplinas",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: "Estatísticas",
          ),
        ],
      ),
    );
  }

  Widget _buildHomePage(List<Recommendation> recommendations, DBService dbService) {
    final totalTasks = dbService.tasks.length;
    final completedTasks = dbService.tasks.where((t) => t.status == "concluída").length;
    final pendingTasks = totalTasks - completedTasks;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeHeader(),
          
          const SizedBox(height: 24),
          _buildQuickStatsCard(totalTasks, completedTasks, pendingTasks),
          
          const SizedBox(height: 24),
          if (recommendations.isNotEmpty) ...[
            const Text(
              "📋 Recomendações para Hoje",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            ...recommendations.map((rec) => _buildRecommendationCard(rec)),
            const SizedBox(height: 24),
          ] else ...[
            _buildNoRecommendationsCard(),
            const SizedBox(height: 24),
          ],
          _buildQuickAccessSection(),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Bem-vindo ao StudyFlow! 🎓",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        Text(
          "Sua plataforma inteligente para organização de estudos",
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatsCard(int totalTasks, int completedTasks, int pendingTasks) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "📊 Seu Progresso",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem("Total", "$totalTasks", Icons.assignment, primaryColor),
                _buildStatItem("Concluídas", "$completedTasks", Icons.check_circle, Colors.green),
                _buildStatItem("Pendentes", "$pendingTasks", Icons.pending, Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationCard(Recommendation recommendation) {
    Color getCardColor() {
      switch (recommendation.type) {
        case RecommendationType.urgent:
          return Colors.red[50]!;
        case RecommendationType.warning:
          return Colors.orange[50]!;
        case RecommendationType.normal:
          return Colors.blue[50]!;
        case RecommendationType.positive:
          return Colors.green[50]!;
      }
    }

    Color getBorderColor() {
      switch (recommendation.type) {
        case RecommendationType.urgent:
          return Colors.red;
        case RecommendationType.warning:
          return Colors.orange;
        case RecommendationType.normal:
          return primaryColor;
        case RecommendationType.positive:
          return Colors.green;
      }
    }

    IconData getIcon() {
      switch (recommendation.type) {
        case RecommendationType.urgent:
          return Icons.warning_amber;
        case RecommendationType.warning:
          return Icons.info;
        case RecommendationType.normal:
          return Icons.lightbulb;
        case RecommendationType.positive:
          return Icons.emoji_events;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: getCardColor(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: getBorderColor(), width: 1.5),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(getIcon(), color: getBorderColor(), size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recommendation.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: getBorderColor(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    recommendation.message,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  if (recommendation.tasks != null && recommendation.tasks!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ...recommendation.tasks!.map((task) => Text(
                      "• ${task.title}",
                      style: TextStyle(
                        fontSize: 12,
                        color: getBorderColor(),
                        fontWeight: FontWeight.w500,
                      ),
                    )),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoRecommendationsCard() {
    return Card(
      color: Colors.grey[50],
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.auto_awesome, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "Tudo em ordem! 🎉",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Continue mantendo sua rotina de estudos organizada",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "🚀 Acesso Rápido",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildQuickAccessItem("📅 Planner", Icons.calendar_month, 1),
            _buildQuickAccessItem("⏰ Foco", Icons.timer, 2),
            _buildQuickAccessItem("📚 Disciplinas", Icons.menu_book, 3),
            _buildQuickAccessItem("📊 Estatísticas", Icons.bar_chart, 4),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickAccessItem(String title, IconData icon, int index) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => setState(() => _selectedIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: primaryColor),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Widget do Pomodoro para a AppBar
  Widget _buildPomodoroAppBarWidget(BuildContext context, PomodoroService pomodoro) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          // Timer
          GestureDetector(
            onTap: () {
              if (_selectedIndex != 2) {
                setState(() {
                  _selectedIndex = 2;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer, size: 16, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    pomodoro.formatTime(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Botão de play/pause
          IconButton(
            icon: Icon(
              pomodoro.isRunning ? Icons.pause : Icons.play_arrow,
              size: 20,
              color: Colors.white,
            ),
            onPressed: pomodoro.toggle,
            tooltip: pomodoro.isRunning ? "Pausar" : "Continuar",
          ),
          
          // Botão de stop
          IconButton(
            icon: const Icon(Icons.stop, size: 20, color: Colors.white),
            onPressed: pomodoro.reset,
            tooltip: "Parar",
          ),
        ],
      ),
    );
  }
}