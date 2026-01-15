// lib/features/map/widgets/retro_dpad.dart

import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color kColorBrownLeather = Color(0xFF5D4037);
const Color kColorGold = Color(0xFFD4AF37);

class RetroDpad extends StatelessWidget {
  final Function(JoystickMoveDirectional) onDirectionChanged;
  final VoidCallback onReleased;
  final VoidCallback? onActionAPressed;
  final VoidCallback? onActionBPressed;

  const RetroDpad({
    super.key,
    required this.onDirectionChanged,
    required this.onReleased,
    this.onActionAPressed,
    this.onActionBPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Usamos un ancho que abarque la pantalla para separar los controles
    return SizedBox(
      width: MediaQuery.of(context).size.width - 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment:
            CrossAxisAlignment.end, // Alinea los botones de acción hacia abajo
        children: [
          _buildDpad(),
          _buildActionButtons(),
        ],
      ),
    );
  }

  /// Construye la cruceta con 4 círculos independientes con flechas
  Widget _buildDpad() {
    const double btnSize = 45.0; // Tamaño de cada circulito de dirección

    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Arriba
          Positioned(
            top: 0,
            child: _buildDirectionalCircle(Icons.keyboard_arrow_up,
                JoystickMoveDirectional.MOVE_UP, btnSize),
          ),
          // Abajo
          Positioned(
            bottom: 0,
            child: _buildDirectionalCircle(Icons.keyboard_arrow_down,
                JoystickMoveDirectional.MOVE_DOWN, btnSize),
          ),
          // Izquierda
          Positioned(
            left: 0,
            child: _buildDirectionalCircle(Icons.keyboard_arrow_left,
                JoystickMoveDirectional.MOVE_LEFT, btnSize),
          ),
          // Derecha
          Positioned(
            right: 0,
            child: _buildDirectionalCircle(Icons.keyboard_arrow_right,
                JoystickMoveDirectional.MOVE_RIGHT, btnSize),
          ),
        ],
      ),
    );
  }

  /// Crea los botones circulares de dirección
  Widget _buildDirectionalCircle(
      IconData icon, JoystickMoveDirectional dir, double size) {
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
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Icon(icon, color: kColorGold, size: size * 0.7),
      ),
    );
  }

  /// Construye los botones A y B uno encima del otro y más pequeños
  Widget _buildActionButtons() {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 10, right: 10), // Lo baja un poco más
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildActionButton(label: 'A', onPressed: onActionAPressed),
          const SizedBox(height: 15), // Espacio vertical entre botones
          _buildActionButton(label: 'B', onPressed: onActionBPressed),
        ],
      ),
    );
  }

  /// Widget base para los botones A y B (Estilo más compacto)
  Widget _buildActionButton({required String label, VoidCallback? onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 48, // Tamaño reducido
        height: 48,
        decoration: BoxDecoration(
          color: kColorBrownLeather,
          shape: BoxShape.circle,
          border: Border.all(color: kColorGold, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.cinzel(
              color: kColorGold,
              fontSize: 20, // Texto ajustado al tamaño pequeño
              fontWeight: FontWeight.bold,
              shadows: [
                const Shadow(
                    color: Colors.black, blurRadius: 2, offset: Offset(1, 1))
              ],
            ),
          ),
        ),
      ),
    );
  }
}
