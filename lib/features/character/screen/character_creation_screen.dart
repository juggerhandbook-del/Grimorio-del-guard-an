// lib/features/character/screen/character_creation_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';
import '../widgets/class_selector_card.dart';
import '../widgets/accept_button.dart';
import '../../dashboard/screen/dashboard_screen.dart';

class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});

  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final TextEditingController _nameController = TextEditingController();
  // Establecemos un valor por defecto seguro
  String _selectedClass = 'Lobo'; 
  bool _isLoading = false;

  // --- AÑADIMOS EL ERIZO A LA LISTA DE CLASES ---
  final List<Map<String, dynamic>> _classes = [
    {'name': 'Lobo', 'desc': 'Versátil y equilibrado. Bueno en todo, maestro en nada.', 'icon': Icons.pets},
    {'name': 'Búho', 'desc': 'Astuto y observador. Su alta Inteligencia acelera el aprendizaje.', 'icon': Icons.visibility},
    {'name': 'Oso', 'desc': 'Fuerte y resistente. Su gran Fuerza y Constitución lo hacen un pilar.', 'icon': Icons.shield},
    {'name': 'Escarabajo', 'desc': 'Tenaz y robusto. Una coraza natural que le otorga gran defensa.', 'icon': Icons.bug_report},
    {'name': 'Erizo', 'desc': 'Cauto y constante. Su Constitución superior le otorga más vida.', 'icon': Icons.scatter_plot_sharp}, // Usamos un icono temporal
  ];

  void _createCharacter() async {
    final name = _nameController.text.trim();
    
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("¡Debes nombrar a tu Guardián!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    await context.read<GameProvider>().createCharacter(name, _selectedClass);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    }
  }
  
  @override
  void initState() {
    super.initState();
    // Aseguramos que el valor inicial esté en la lista
    _selectedClass = _classes.first['name'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),
                      const Center(
                        child: Text(
                          "Juramento del Guardián",
                          style: TextStyle(
                            fontSize: 28, 
                            fontWeight: FontWeight.bold, 
                            color: AppColors.brownLeather
                          ),
                          textAlign: TextAlign.center,
                        ),
      ),
                      const SizedBox(height: 40),
                      
                      TextField(
                        controller: _nameController,
                        maxLength: 15,
                        decoration: const InputDecoration(
                          labelText: "Nombre de tu Avatar",
                        ),
                      ),
                      
                      const SizedBox(height: 30),
                      const Text(
                        "Elige tu Tótem Espiritual:",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      
                      ..._classes.map((c) => ClassSelectorCard(
                        className: c['name'],
                        description: c['desc'],
                        icon: c['icon'],
                        isSelected: _selectedClass == c['name'],
                        onTap: () => setState(() => _selectedClass = c['name']),
                      )),
                    ],
                  ),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: AcceptButton(
                  text: "COMENZAR AVENTURA",
                  onPressed: _createCharacter,
                  isLoading: _isLoading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}