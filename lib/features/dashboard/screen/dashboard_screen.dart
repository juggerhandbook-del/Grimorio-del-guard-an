import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';
import '../widgets/guardian_nav_bar.dart';

// 1. IMPORTAMOS TODAS LAS PANTALLAS QUE USAREMOS
import 'home_screen.dart'; // La nueva pantalla de Inicio
import '../../grimorio/screen/grimorio_screen.dart';
import '../../map/screen/grimorio_map_screen.dart';
import '../../character/screen/character_profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // El índice inicial es 0, que corresponde a HomeScreen
  int _selectedIndex = 0;

  // 2. CORRECCIÓN CLAVE: LA LISTA DE PANTALLAS DEBE TENER 4 ELEMENTOS,
  // EN EL MISMO ORDEN QUE LOS ICONOS DE LA BARRA DE NAVEGACIÓN.
  final List<Widget> _pages = [
    const HomeScreen(),             // Índice 0: Inicio
    const GrimorioScreen(),         // Índice 1: Grimorio
    const GrimorioMapScreen(),         // Índice 2: Mundo
    const CharacterProfileScreen(), // Índice 3: Guardián
  ];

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
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.goldAccent.withOpacity(0.5)),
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
        children: _pages, // Ahora esta lista tiene 4 elementos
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

// Ya no necesitas el _PlaceholderScreen, puedes borrarlo.