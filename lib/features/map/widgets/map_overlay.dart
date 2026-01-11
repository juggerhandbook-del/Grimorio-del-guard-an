import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';

class MapOverlay extends StatelessWidget {
  final VoidCallback onReload;
  // Ya no necesita 'game' ni 'joystickController'

  const MapOverlay({
    super.key, 
    required this.onReload,
  });

  @override
  Widget build(BuildContext context) {
    // Usamos 'select' para escuchar solo los cambios en los orbes
    final orbs = context.select<GameProvider, int>((p) => p.character?.orbs ?? 0);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Grupo de botones de la izquierda
            Row(
              children: [
                // Botón Salir
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    tooltip: "Volver al Dashboard",
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 8),
                // Botón Recargar (para depuración)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    tooltip: "Recargar Mapa",
                    onPressed: onReload,
                  ),
                ),
              ],
            ),
            // Contador de Orbes a la derecha
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.goldAccent.withOpacity(0.7)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.circle, color: Colors.cyanAccent, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    "$orbs Orbes", 
                    style: const TextStyle(
                      color: Colors.white, 
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(blurRadius: 2, color: Colors.black)]
                    )
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}