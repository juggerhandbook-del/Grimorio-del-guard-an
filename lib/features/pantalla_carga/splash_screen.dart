import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// CORRECCIÓN 1: Usamos ruta relativa para llegar al main.dart sin importar el nombre del paquete.
// Subimos dos niveles (../../) desde 'features/pantalla_carga' para llegar a 'lib/'
import '../../main.dart'; 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  
  final List<String> _loadingMessages = [
    "Invocando al Guardián...",
    "Decifrando runas antiguas...",
    "Disipando la niebla de guerra...",
    "Afilando las garras...",
    "Consultando el Grimorio...",
    "Reuniendo orbes de poder...",
    "Preparando el mapa..."
  ];

  String _currentMessage = "Cargando...";

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _opacityAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(_controller);

    setState(() {
      _currentMessage = _loadingMessages[Random().nextInt(_loadingMessages.length)];
    });

    _startTimer();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startTimer() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Al usar la ruta relativa arriba, ahora 'RootSwitch' es reconocido correctamente.
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const RootSwitch(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color leatherColor = Color(0xFF5D4037);
    const Color goldColor = Color(0xFFD4AF37);
    const Color parchmentColor = Color(0xFFFDF5E6);

    return Scaffold(
      backgroundColor: leatherColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                colors: [Color(0xFF8D6E63), leatherColor],
                radius: 1.0,
                center: Alignment.center,
              ),
            ),
          ),
          
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: _opacityAnimation,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: goldColor, width: 4),
                    boxShadow: [
                      BoxShadow(
                        // CORRECCIÓN 2: Actualizado para evitar warning de 'withOpacity'
                        color: Colors.black.withValues(alpha: 0.6),
                        blurRadius: 30,
                        spreadRadius: 5,
                      )
                    ],
                    // CORRECCIÓN 2: Actualizado para evitar warning de 'withOpacity'
                    color: leatherColor.withValues(alpha: 0.5),
                  ),
                  child: const Icon(
                    Icons.auto_stories,
                    size: 80,
                    color: parchmentColor,
                  ),
                ),
              ),
              
              const SizedBox(height: 50),

              Text(
                "Grimorio del\nGuardián",
                textAlign: TextAlign.center,
                style: GoogleFonts.cinzel(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: goldColor,
                  height: 1.2,
                  shadows: [
                    const Shadow(
                      blurRadius: 15.0,
                      color: Colors.black,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              const SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  color: goldColor,
                  strokeWidth: 2.5,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                _currentMessage,
                style: GoogleFonts.lato(
                  fontSize: 16,
                  // CORRECCIÓN 2: Actualizado para evitar warning
                  color: parchmentColor.withValues(alpha: 0.7),
                  fontStyle: FontStyle.italic,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                "v0.1.0 Alpha",
                style: GoogleFonts.cinzel(
                  fontSize: 12,
                  color: Colors.white24,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}