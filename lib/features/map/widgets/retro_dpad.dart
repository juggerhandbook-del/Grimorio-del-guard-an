import 'package:bonfire/bonfire.dart'; // Para JoystickMoveDirectional
import 'package:flutter/material.dart';

class RetroDpad extends StatelessWidget {
  final Function(JoystickMoveDirectional) onDirectionChanged;
  final VoidCallback onReleased;

  const RetroDpad({
    super.key, 
    required this.onDirectionChanged, 
    required this.onReleased
  });

  @override
  Widget build(BuildContext context) {
    final colorBg = const Color(0xFF2C2C2C);
    
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Base de la cruz (Visual)
          Container(width: 50, height: 150, color: colorBg),
          Container(width: 150, height: 50, color: colorBg),
          
          // --- BOTONES CON LISTENER (Solución al "Drift") ---
          // Usamos Listener en lugar de GestureDetector para detectar 
          // raw pointer events (toque puro), evitando problemas con el "Long Press".
          
          // ARRIBA
          Positioned(
            top: 0, 
            child: _buildBtn(Icons.arrow_drop_up, JoystickMoveDirectional.MOVE_UP)
          ),
          // ABAJO
          Positioned(
            bottom: 0, 
            child: _buildBtn(Icons.arrow_drop_down, JoystickMoveDirectional.MOVE_DOWN)
          ),
          // IZQUIERDA
          Positioned(
            left: 0, 
            child: _buildBtn(Icons.arrow_left, JoystickMoveDirectional.MOVE_LEFT)
          ),
          // DERECHA
          Positioned(
            right: 0, 
            child: _buildBtn(Icons.arrow_right, JoystickMoveDirectional.MOVE_RIGHT)
          ),
          
          // Centro decorativo
          Container(
             width: 40, height: 40,
             decoration: BoxDecoration(
               shape: BoxShape.circle,
               gradient: const RadialGradient(colors: [Color(0xFF5D4037), Colors.black]),
               border: Border.all(color: const Color(0xFFD4AF37), width: 1),
             ),
          ),
        ],
      ),
    );
  }

  Widget _buildBtn(IconData icon, JoystickMoveDirectional dir) {
    // Usamos Listener: detecta 'PointerDown' (tocar) y 'PointerUp' (soltar)
    // sin confundirse con clics largos.
    return Listener(
      onPointerDown: (_) => onDirectionChanged(dir),
      onPointerUp: (_) => onReleased(),
      onPointerCancel: (_) => onReleased(), // Si el dedo se sale de la pantalla
      child: Container(
        width: 50, height: 50,
        color: Colors.transparent, // Necesario para que detecte el toque
        child: Icon(icon, color: const Color(0xFFD4AF37), size: 35),
      ),
    );
  }
}