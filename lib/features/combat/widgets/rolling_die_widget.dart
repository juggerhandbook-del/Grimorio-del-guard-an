import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/models/combat_models.dart';

class RollingDieWidget extends StatefulWidget {
  final CombatDie die;
  final int delayMs; // Retraso para el efecto escalonado

  const RollingDieWidget({
    Key? key, 
    required this.die, 
    this.delayMs = 0
  }) : super(key: key);

  @override
  State<RollingDieWidget> createState() => _RollingDieWidgetState();
}

class _RollingDieWidgetState extends State<RollingDieWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _shuffleTimer;
  int _displayValue = 1;
  double _rotation = 0;
  bool _isLanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _startRolling();
  }

  void _startRolling() {
    // 1. Esperar el delay inicial (clac... clac...)
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (!mounted) return;

      // 2. Agitación: Cambiar valor y rotación rápidamente
      _shuffleTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
        if (!mounted) return;
        setState(() {
          _displayValue = Random().nextInt(6) + 1;
          _rotation = (Random().nextDouble() - 0.5) * 0.5; // Rotación leve
        });
      });

      // 3. Aterrizaje: Mostrar valor real tras 1 segundo
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!mounted) return;
        _shuffleTimer?.cancel();
        setState(() {
          _displayValue = widget.die.value; // Valor final real
          _rotation = 0;
          _isLanded = true;
        });
        _controller.forward(from: 0.0).then((_) => _controller.reverse()); // Efecto Pop
      });
    });
  }

  @override
  void dispose() {
    _shuffleTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 1.2).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOut)
      ),
      child: Transform.rotate(
        angle: _rotation,
        child: Container(
          width: 50, height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF5D4037), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                offset: _isLanded ? const Offset(2, 2) : const Offset(5, 5),
                blurRadius: _isLanded ? 2 : 5,
              )
            ],
          ),
          child: Text(
            "$_displayValue",
            style: GoogleFonts.cinzel(
              fontSize: 24, 
              fontWeight: FontWeight.bold, 
              color: const Color(0xFF5D4037)
            ),
          ),
        ),
      ),
    );
  }
}