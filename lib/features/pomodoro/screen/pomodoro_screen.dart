import 'dart:async';
import 'settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';
import '../widgets/magic_timer_ring.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({Key? key}) : super(key: key);

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> with AutomaticKeepAliveClientMixin {
  // Configuración de Tiempos (en segundos) - Ahora personalizables
  int _focusTime = 25 * 60;
  int _shortBreakTime = 5 * 60;
  int _longBreakTime = 15 * 60;

  //Ciclos
  int _cyclesCompleted = 0;
  int _focusSessionsBeforeLongBreak = 4;
  int _currentFocusSession = 0;

  Timer? _timer;
  int _remainingSeconds = 25 * 60; // comienza con el tiempo de enfoque
  bool _isFocusMode = true; // true = Trabajando, false = Descansando
  bool _isRunning = false;

  //Notifications Plugin
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  @override
  bool get wantKeepAlive => true; // Mantiene el estado vivo

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _configureLocalNotifications();
  }

  Future<void> _configureLocalNotifications() async {
    tzdata.initializeTimeZones();
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('app_icon');
    final InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
    );
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> _showNotification(String title, String body) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
    AndroidNotificationDetails(
        'pomodoro_channel', 'Pomodoro Notifications',
        channelDescription: 'Notifications for Pomodoro Timer',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker');
    const NotificationDetails platformChannelSpecifics =
    NotificationDetails(android: androidPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(
        0, title, body, platformChannelSpecifics,
        payload: 'notification_payload');
  }

  // --- Persistencia ---
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _focusTime = (prefs.getInt('focusTime') ?? 25 * 60);
      _shortBreakTime = (prefs.getInt('shortBreakTime') ?? 5 * 60);
      _longBreakTime = (prefs.getInt('longBreakTime') ?? 15 * 60);
      _remainingSeconds = _focusTime; // Asegura que el tiempo restante se actualice
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('focusTime', _focusTime);
    await prefs.setInt('shortBreakTime', _shortBreakTime);
    await prefs.setInt('longBreakTime', _longBreakTime);
  }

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
      _remainingSeconds = _focusTime;
      _currentFocusSession = 0; // Reinicia la sesión de enfoque actual
    });
  }

  void _onTimerFinished() {
    _pauseTimer();

    // RECOMPENSA SI ERA MODO FOCO
    if (_isFocusMode) {
      // Ganar XP
      context.read<GameProvider>().gainXp(20.0); // 20 XP por un Pomodoro
      _showCompletionDialog("¡Concentración completada!", "Has ganado +20 XP");

      _showNotification("¡Concentración completada!", "Has ganado +20 XP");

      // Cambiar a modo descanso
      setState(() {
        _currentFocusSession++;
        if (_currentFocusSession >= _focusSessionsBeforeLongBreak) {
          _isFocusMode = false;
          _remainingSeconds = _longBreakTime;
          _currentFocusSession = 0;
          _cyclesCompleted++;
          _showNotification("¡Descanso Largo!", "Es hora de un descanso largo.");
          _showCompletionDialog("¡Descanso Largo!", "Es hora de un descanso largo.");
        } else {
          _isFocusMode = false;
          _remainingSeconds = _shortBreakTime;
          _showNotification("¡Descanso!", "Es hora de un breve descanso.");
          _showCompletionDialog("¡Descanso!", "Es hora de un breve descanso.");
        }
      });
    } else {
      // Fin del descanso
      _showCompletionDialog("Descanso finalizado", "Es hora de volver a la batalla.");
      _showNotification("Descanso finalizado", "Es hora de volver a la batalla.");
      setState(() {
        _isFocusMode = true;
        _remainingSeconds = _focusTime;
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
    final total = _isFocusMode ? (_currentFocusSession >= _focusSessionsBeforeLongBreak ? _longBreakTime :_focusTime) : _shortBreakTime;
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
      appBar: AppBar(
        backgroundColor: AppColors.brownLeather,
        title: const Text('Ritual de Pomodoro', style: TextStyle(color: AppColors.goldAccent)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.goldAccent),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsScreen(
                  onSettingsChanged: (focusTime, shortBreakTime, longBreakTime) {
                    setState(() {
                      _focusTime = focusTime;
                      _shortBreakTime = shortBreakTime;
                      _longBreakTime = longBreakTime;
                      _remainingSeconds = _isFocusMode ? focusTime : shortBreakTime; // o longBreakTime si es el caso
                    });
                    _saveSettings();
                  },
                  focusTime: _focusTime,
                  shortBreakTime: _shortBreakTime,
                  longBreakTime: _longBreakTime,
                )),
              );
            },
          ),
        ],
      ),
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
              Text(
                "Recompensa: +20 XP al completar",
                style: TextStyle(color: AppColors.goldAccent, fontWeight: FontWeight.bold),
              ),
          ],
        ),
      ),
    );
  }
}