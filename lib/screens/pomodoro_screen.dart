// screens/pomodoro_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';

class PomodoroService extends ChangeNotifier {
  static const int pomodoroMinutes = 25;
  int totalSeconds = pomodoroMinutes * 60;
  int remainingSeconds = pomodoroMinutes * 60;
  bool isRunning = false;
  int completedCycles = 0;
  Timer? _timer;

  void start() {
    if (isRunning) return;
    isRunning = true;
    notifyListeners();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
        notifyListeners();
      } else {
        _completeCycle();
      }
    });
  }

  void _completeCycle() {
    _timer?.cancel();
    isRunning = false;
    completedCycles++;
    notifyListeners();
  }

  void toggle() {
    if (isRunning) {
      pause();
    } else {
      start();
    }
  }

  void pause() {
    _timer?.cancel();
    isRunning = false;
    notifyListeners();
  }

  void reset() {
    _timer?.cancel();
    isRunning = false;
    remainingSeconds = totalSeconds;
    notifyListeners();
  }

  String formatTime() {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class PomodoroMiniPlayer extends StatelessWidget {
  const PomodoroMiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final pomodoro = context.watch<PomodoroService>();

    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.timer, color: Colors.white, size: 16),
              Text(
                "Pomodoro",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PomodoroScreen()),
                ),
                child: const Icon(Icons.open_in_full, color: Colors.white, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            pomodoro.formatTime(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(
                  pomodoro.isRunning ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: pomodoro.toggle,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              IconButton(
                icon: const Icon(Icons.stop, color: Colors.white, size: 20),
                onPressed: pomodoro.reset,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pomodoro = context.watch<PomodoroService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pomodoro ⏰"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              // Aqui você pode implementar configurações do Pomodoro
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Configurações do Pomodoro"),
                  content: const Text("Defina a duração dos ciclos"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Fechar"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.timer, size: 64, color: primaryColor),
            const SizedBox(height: 20),
            Text(
              pomodoro.formatTime(),
              style: const TextStyle(
                fontSize: 72,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Ciclos concluídos: ${pomodoro.completedCycles}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  icon: Icon(pomodoro.isRunning
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline),
                  label: Text(pomodoro.isRunning ? "Pausar" : "Iniciar"),
                  onPressed: pomodoro.toggle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: textColorLight,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
                const SizedBox(width: 20),
                ElevatedButton.icon(
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text("Resetar"),
                  onPressed: pomodoro.reset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: textColorLight,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Botão para definir tempo personalizado
            OutlinedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => _buildTimePickerDialog(context, pomodoro),
                );
              },
              child: const Text("Definir tempo personalizado"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePickerDialog(BuildContext context, PomodoroService pomodoro) {
    int initialMinutes = pomodoro.totalSeconds ~/ 60;
    
    return StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          title: const Text("Definir tempo do Pomodoro"),
          content: SizedBox(
            height: 150,
            child: Column(
              children: [
                const Text("Selecione a duração em minutos:"),
                const SizedBox(height: 20),
                DropdownButton<int>(
                  value: initialMinutes,
                  items: [15, 20, 25, 30, 45, 60]
                      .map((min) => DropdownMenuItem<int>(
                            value: min,
                            child: Text("$min minutos"),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        initialMinutes = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                pomodoro.totalSeconds = initialMinutes * 60;
                pomodoro.reset();
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Tempo do Pomodoro definido para $initialMinutes minutos"),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: const Text("Salvar"),
            ),
          ],
        );
      },
    );
  }
}