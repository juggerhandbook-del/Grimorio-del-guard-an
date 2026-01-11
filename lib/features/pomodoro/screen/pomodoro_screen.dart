import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';
import '../widgets/magic_timer_ring.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

// Usamos AutomaticKeepAliveClientMixin para que el timer no muera al cambiar de tab
class _PomodoroScreenState extends State<PomodoroScreen> with AutomaticKeepAliveClientMixin {
  
  // Configuración de Tiempos (en segundos)
  static const int focusTime = 25 * 60; // 25 Minutos
  static const int breakTime = 5 * 60;  // 5 Minutos

  Timer? _timer;
  int _remainingSeconds = focusTime;
  bool _isFocusMode = true; // true = Trabajando, false = Descansando
  bool _isRunning = false;

  @override
  bool get wantKeepAlive => true; // Mantiene el estado vivo

  // --- LÓGICA DEL TIMER ---
  void _toggleTimer() {
    if (_isRunning) {
      _pauseTimer();
    } else {
      _startTimer();
    }
  }

  void _startTimer() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _onTimerFinished();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _pauseTimer();
    setState(() {
      _isFocusMode = true;
      _remainingSeconds = focusTime;
    });
  }

  void _onTimerFinished() {
    _pauseTimer();
    
    // RECOMPENSA SI ERA MODO FOCO
    if (_isFocusMode) {
      // Ganar XP
      context.read<GameProvider>().gainXp(20.0); // 20 XP por un Pomodoro
      _showCompletionDialog("¡Concentración completada!", "Has ganado +20 XP");
      
      // Cambiar a modo descanso
      setState(() {
        _isFocusMode = false;
        _remainingSeconds = breakTime;
      });
    } else {
      // Fin del descanso
      _showCompletionDialog("Descanso finalizado", "Es hora de volver a la batalla.");
      setState(() {
        _isFocusMode = true;
        _remainingSeconds = focusTime;
      });
    }
  }

  // --- UI HELPERS ---
  String _formatTime(int seconds) {
    final int minutes = seconds ~/ 60;
    final int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  double _calculateProgress() {
    final total = _isFocusMode ? focusTime : breakTime;
    return 1.0 - (_remainingSeconds / total);
  }

  void _showCompletionDialog(String title, String body) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.creamParchment,
        title: Text(title, style: const TextStyle(color: AppColors.brownLeather)),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Continuar"),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Necesario para KeepAlive

    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Título del Modo
            Text(
              _isFocusMode ? "MEDITACIÓN DE BATALLA" : "DESCANSO DEL GUERRERO",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: _isFocusMode ? AppColors.brownLeather : AppColors.forestGreen,
              ),
            ),
            const SizedBox(height: 40),

            // El Anillo Mágico
            MagicTimerRing(
              progress: _calculateProgress(),
              timeString: _formatTime(_remainingSeconds),
              isActive: _isRunning,
            ),

            const SizedBox(height: 60),

            // Botones de Control
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Botón Play/Pause
                FloatingActionButton.large(
                  heroTag: "btn_pomodoro_play",
                  backgroundColor: AppColors.brownLeather,
                  foregroundColor: AppColors.goldAccent,
                  onPressed: _toggleTimer,
                  child: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                ),
                const SizedBox(width: 20),
                
                // Botón Reset
                FloatingActionButton(
                  heroTag: "btn_pomodoro_reset",
                  backgroundColor: AppColors.stoneGrey,
                  foregroundColor: Colors.white,
                  onPressed: _resetTimer,
                  child: const Icon(Icons.refresh),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            if (_isFocusMode)
              const Text(
                "Recompensa: +20 XP al completar",
                style: TextStyle(color: AppColors.goldAccent, fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }
}