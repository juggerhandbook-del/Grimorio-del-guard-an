import 'package:bonfire/bonfire.dart'; // Para el enum JoystickMoveDirectional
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
    final colorBtn = const Color(0xFF111111);
    
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Base de la cruz
          Container(width: 50, height: 150, color: colorBg),
          Container(width: 150, height: 50, color: colorBg),
          
          // Botones
          Positioned(top: 0, child: _buildBtn(Icons.arrow_drop_up, JoystickMoveDirectional.MOVE_UP)),
          Positioned(bottom: 0, child: _buildBtn(Icons.arrow_drop_down, JoystickMoveDirectional.MOVE_DOWN)),
          Positioned(left: 0, child: _buildBtn(Icons.arrow_left, JoystickMoveDirectional.MOVE_LEFT)),
          Positioned(right: 0, child: _buildBtn(Icons.arrow_right, JoystickMoveDirectional.MOVE_RIGHT)),
          
          // Centro decorativo
          Container(
             width: 40, height: 40,
             decoration: BoxDecoration(
               shape: BoxShape.circle,
               gradient: RadialGradient(colors: [Color(0xFF5D4037), Colors.black]),
               border: Border.all(color: Color(0xFFD4AF37), width: 1),
             ),
          ),
        ],
      ),
    );
  }

  Widget _buildBtn(IconData icon, JoystickMoveDirectional dir) {
    return GestureDetector(
      onTapDown: (_) => onDirectionChanged(dir),
      onTapUp: (_) => onReleased(),
      onTapCancel: () => onReleased(),
      child: Container(
        width: 50, height: 50,
        color: Colors.transparent, // Hitbox invisible
        child: Icon(icon, color: Color(0xFFD4AF37), size: 35),
      ),
    );
  }
}