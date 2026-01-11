import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class GuardianNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;

  const GuardianNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      backgroundColor: AppColors.brownLeather,
      indicatorColor: AppColors.goldAccent,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        // --- 1. NUEVA PESTAÑA DE INICIO ---
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined, color: AppColors.creamParchment),
          selectedIcon: Icon(Icons.dashboard, color: AppColors.brownLeather),
          label: 'Inicio',
        ),
        
        NavigationDestination(
          icon: Icon(Icons.auto_stories_outlined, color: AppColors.creamParchment),
          selectedIcon: Icon(Icons.auto_stories, color: AppColors.brownLeather),
          label: 'Grimorio',
        ),
        NavigationDestination(
          icon: Icon(Icons.map_outlined, color: AppColors.creamParchment),
          selectedIcon: Icon(Icons.map, color: AppColors.brownLeather),
          label: 'Mundo',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline, color: AppColors.creamParchment),
          selectedIcon: Icon(Icons.person, color: AppColors.brownLeather),
          label: 'Guardián',
        ),
      ],
    );
  }
}