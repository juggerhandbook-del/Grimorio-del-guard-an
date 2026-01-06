import 'dart:async';
import 'package:flutter/material.dart';

class PomodoroScreen extends StatefulWidget {
  final String taskTitle;
  final int durationMinutes;

  const PomodoroScreen(
      {super.key, required this.taskTitle, required this.durationMinutes});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  late int _secondsRemaining;
  late int _totalSeconds;
  Timer? _timer;
  bool _isActive = false;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.durationMinutes * 60;
    _secondsRemaining = _totalSeconds;
    _startTimer();
  }

  void _startTimer() {
    setState(() => _isActive = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _finishTimer();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isActive = false);
  }

  void _finishTimer() {
    _timer?.cancel();
    // Retorna TRUE indicando que se completó el foco
    Navigator.pop(context, true);
  }

  void _cancelTimer() {
    _timer?.cancel();
    // Retorna FALSE indicando cancelación
    Navigator.pop(context, false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timerString {
    int min = _secondsRemaining ~/ 60;
    int sec = _secondsRemaining % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    double progress = _totalSeconds > 0 ? _secondsRemaining / _totalSeconds : 0;

    return Scaffold(
      backgroundColor: const Color(0xFF2D1E1B),
      appBar: AppBar(
        title: const Text("Modo Enfoque"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                widget.taskTitle,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 50),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 250,
                  height: 250,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 15,
                    backgroundColor: Colors.white10,
                    color: const Color(0xFFD4AF37),
                  ),
                ),
                Text(
                  _timerString,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 50, fontFamily: 'Courier'),
                ),
              ],
            ),
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Botón Cancelar
                Column(
                  children: [
                    FloatingActionButton(
                      heroTag: "btn_cancel",
                      backgroundColor: Colors.red[900],
                      onPressed: _cancelTimer,
                      child: const Icon(Icons.close, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    const Text("Cancelar", style: TextStyle(color: Colors.white54, fontSize: 10))
                  ],
                ),
                const SizedBox(width: 20),
                // Botón Pausa/Play
                Column(
                  children: [
                    FloatingActionButton(
                      heroTag: "btn_play",
                      backgroundColor: const Color(0xFFD4AF37),
                      onPressed: _isActive ? _pauseTimer : _startTimer,
                      child: Icon(_isActive ? Icons.pause : Icons.play_arrow, color: Colors.black),
                    ),
                    const SizedBox(height: 8),
                    Text(_isActive ? "Pausar" : "Seguir", style: const TextStyle(color: Colors.white54, fontSize: 10))
                  ],
                ),
                const SizedBox(width: 20),
                // Botón Terminar
                Column(
                  children: [
                    FloatingActionButton(
                      heroTag: "btn_finish",
                      backgroundColor: Colors.green[700],
                      onPressed: _finishTimer,
                      child: const Icon(Icons.check, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    const Text("Hecho ya", style: TextStyle(color: Colors.white54, fontSize: 10))
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}