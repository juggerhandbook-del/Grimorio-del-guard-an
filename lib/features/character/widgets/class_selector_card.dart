import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ClassSelectorCard extends StatelessWidget {
  final String className;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const ClassSelectorCard({
    super.key,
    required this.className,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brownLeather : AppColors.creamParchment,
          border: Border.all(
            color: isSelected ? AppColors.goldAccent : AppColors.brownLeather,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [const BoxShadow(color: AppColors.goldAccent, blurRadius: 10, spreadRadius: 1)]
              : [],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.goldAccent : AppColors.brownLeather.withOpacity(0.1),
              ),
              child: Icon(
                icon,
                size: 32,
                color: isSelected ? AppColors.brownLeather : AppColors.brownLeather,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    className,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? AppColors.goldAccent : AppColors.brownLeather,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? AppColors.creamParchment : AppColors.stoneGrey,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.goldAccent),
          ],
        ),
      ),
    );
  }
}