// lib/features/dashboard/screen/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:home_widget/home_widget.dart'; 

import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';
import '../widgets/guardian_nav_bar.dart';

// PANTALLAS DEL DASHBOARD
import 'home_screen.dart';
import '../../grimorio/screen/grimorio_screen.dart';
import '../../map/screen/grimorio_map_screen.dart';
import '../../character/screen/character_profile_screen.dart';

// PANTALLA DE AÑADIR MISIÓN
import '../../grimorio/screen/add_mission_screen.dart'; 

// 🔥 PANTALLA DE LA BITÁCORA 🔥
import '../../bitacora/screen/chronicles_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeScreen(),             // Índice 0
    const GrimorioScreen(),         // Índice 1
    const GrimorioMapScreen(),      // Índice 2
    const CharacterProfileScreen(), // Índice 3
  ];

  @override
  void initState() {
    super.initState();
    HomeWidget.initiallyLaunchedFromHomeWidget().then(_navegarDesdeWidget);
    HomeWidget.widgetClicked.listen(_navegarDesdeWidget);
  }

  void _navegarDesdeWidget(Uri? uri) {
    print("🔮 WIDGET EVENTO: $uri"); 
    
    if (uri?.toString().contains('add_task') == true) {
      print("🚀 Preparando salto a Añadir Misión...");
      
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddMissionScreen(),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final character = gameProvider.character;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              character?.name ?? "Guardián",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              "Nivel ${character?.level ?? 1} - ${character?.totemClass ?? 'Iniciado'}",
              style: const TextStyle(fontSize: 12, color: AppColors.goldAccent),
            ),
          ],
        ),
        actions: [
          // 🔥 BOTÓN DE LA BITÁCORA 🔥
          IconButton(
            icon: const Icon(Icons.menu_book_rounded, color: AppColors.goldAccent),
            tooltip: 'Bitácora de Viaje',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChroniclesScreen()),
              );
            },
          ),
          
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.circle, color: Colors.cyanAccent, size: 14),
                const SizedBox(width: 8),
                Text(
                  "${character?.orbs ?? 0}",
                  style: const TextStyle(
                    color: AppColors.creamParchment,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          )
        ],
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),

      bottomNavigationBar: GuardianNavBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}