import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class MagicTimerRing extends StatelessWidget {
  final double progress; // De 0.0 a 1.0
  final String timeString;
  final bool isActive;

  const MagicTimerRing({
    super.key,
    required this.progress,
    required this.timeString,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // 1. Fondo del anillo (Sombra)
        SizedBox(
          width: 250,
          height: 250,
          child: CircularProgressIndicator(
            value: 1.0,
            strokeWidth: 15,
            color: AppColors.brownLeather.withOpacity(0.1),
          ),
        ),
        
        // 2. El Anillo de Progreso
        SizedBox(
          width: 250,
          height: 250,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 15,
            strokeCap: StrokeCap.round,
            // Cambia de color: Dorado si está activo, Gris si está pausado
            color: isActive ? AppColors.goldAccent : AppColors.stoneGrey,
            backgroundColor: Colors.transparent,
          ),
        ),

        // 3. El Texto Central (Tiempo)
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? Icons.bolt : Icons.hourglass_empty,
              size: 40,
              color: isActive ? AppColors.goldAccent : AppColors.brownLeather,
            ),
            const SizedBox(height: 10),
            Text(
              timeString,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: AppColors.brownLeather,
                fontFamily: 'Cinzel', // Aseguramos la fuente
              ),
            ),
            Text(
              isActive ? "Canalizando..." : "En Pausa",
              style: TextStyle(
                fontSize: 14,
                color: AppColors.brownLeather.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ],
    );
  }
}