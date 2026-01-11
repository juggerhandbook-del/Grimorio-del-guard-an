import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AcceptButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading; // Para mostrar un spinner si la acción tarda

  const AcceptButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brownLeather,
          foregroundColor: AppColors.goldAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.goldAccent, width: 2),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cinzel',
            letterSpacing: 1.2,
          ),
        ),
        onPressed: isLoading ? null : onPressed, // Deshabilitar si está cargando
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: AppColors.goldAccent,
                  strokeWidth: 3,
                ),
              )
            : Text(text),
      ),
    );
  }
}