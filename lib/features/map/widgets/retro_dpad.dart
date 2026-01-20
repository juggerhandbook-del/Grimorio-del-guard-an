import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color kColorBrownLeather = Color(0xFF5D4037);
const Color kColorGold = Color(0xFFD4AF37);
const Color kColorActive = Color(0xFF2E7D32); // Verde para indicar activo

class RetroDpad extends StatelessWidget {
  final Function(JoystickMoveDirectional) onDirectionChanged;
  final VoidCallback onReleased;
  
  // Botones de Acción
  final VoidCallback? onActionAPressed;
  final VoidCallback? onActionBPressed;

  // Nuevo sistema de Exploración
  final VoidCallback? onExplorationToggle;
  final bool isExplorationActive;

  const RetroDpad({
    super.key,
    required this.onDirectionChanged,
    required this.onReleased,
    this.onActionAPressed,
    this.onActionBPressed,
    this.onExplorationToggle,
    this.isExplorationActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width - 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildDpad(),
          // Columna derecha con acciones y la Lupa
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildExplorationButton(), // La Lupa arriba
              const SizedBox(height: 20),
              _buildActionButtons(),     // A y B abajo
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDpad() {
    const double btnSize = 45.0;
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(top: 0, child: _buildDirectionalCircle(Icons.keyboard_arrow_up, JoystickMoveDirectional.MOVE_UP, btnSize)),
          Positioned(bottom: 0, child: _buildDirectionalCircle(Icons.keyboard_arrow_down, JoystickMoveDirectional.MOVE_DOWN, btnSize)),
          Positioned(left: 0, child: _buildDirectionalCircle(Icons.keyboard_arrow_left, JoystickMoveDirectional.MOVE_LEFT, btnSize)),
          Positioned(right: 0, child: _buildDirectionalCircle(Icons.keyboard_arrow_right, JoystickMoveDirectional.MOVE_RIGHT, btnSize)),
        ],
      ),
    );
  }

  Widget _buildDirectionalCircle(IconData icon, JoystickMoveDirectional dir, double size) {
    return Listener(
      onPointerDown: (_) => onDirectionChanged(dir),
      onPointerUp: (_) => onReleased(),
      onPointerCancel: (_) => onReleased(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: kColorBrownLeather,
          shape: BoxShape.circle,
          border: Border.all(color: kColorGold.withOpacity(0.5), width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), spreadRadius: 1, blurRadius: 3, offset: const Offset(2, 2))],
        ),
        child: Icon(icon, color: kColorGold, size: size * 0.7),
      ),
    );
  }

  // --- NUEVO BOTÓN LUPA ---
  Widget _buildExplorationButton() {
    return GestureDetector(
      onTap: onExplorationToggle,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          // Si está activo, fondo dorado, si no, cuero oscuro
          color: isExplorationActive ? kColorGold : kColorBrownLeather,
          shape: BoxShape.circle,
          border: Border.all(
            color: isExplorationActive ? Colors.white : kColorGold, 
            width: 2
          ),
          boxShadow: [
            BoxShadow(
              color: isExplorationActive ? kColorGold.withOpacity(0.6) : Colors.black.withOpacity(0.5),
              spreadRadius: isExplorationActive ? 2 : 1,
              blurRadius: 6,
            ),
          ],
        ),
        child: Icon(
          Icons.search, // Icono de Lupa
          color: isExplorationActive ? kColorBrownLeather : kColorGold,
          size: 28,
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, right: 10),
      child: Row( // A y B en fila o columna, como prefieras. Aquí en fila pequeña.
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildActionButton(label: 'B', onTap: onActionBPressed),
          const SizedBox(width: 15),
          _buildActionButton(label: 'A', onTap: onActionAPressed),
        ],
      ),
    );
  }

  Widget _buildActionButton({required String label, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: kColorBrownLeather,
          shape: BoxShape.circle,
          border: Border.all(color: kColorGold, width: 2),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.5), spreadRadius: 1, blurRadius: 4, offset: const Offset(2, 2)),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.cinzel(
              color: kColorGold,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              shadows: [const Shadow(color: Colors.black, blurRadius: 2, offset: Offset(1, 1))],
            ),
          ),
        ),
      ),
    );
  }
}