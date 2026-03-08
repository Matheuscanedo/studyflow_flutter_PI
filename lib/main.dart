// main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/db_service.dart';
import 'services/recommendation_service.dart';
import 'screens/pomodoro_screen.dart';
import 'theme.dart';
import 'screens/pomodoro_screen.dart' show PomodoroService;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final dbService = DBService();
  final pomodoroService = PomodoroService();
  final recommendationService = RecommendationService(dbService);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => dbService),
        ChangeNotifierProvider(create: (_) => pomodoroService),
        Provider(create: (_) => recommendationService),
      ],
      child: const StudyFlowApp(),
    ),
  );
}

class StudyFlowApp extends StatelessWidget {
  const StudyFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyFlow',
      theme: appTheme,
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}