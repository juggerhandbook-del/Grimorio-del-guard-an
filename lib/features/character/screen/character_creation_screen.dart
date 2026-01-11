import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';
import '../widgets/class_selector_card.dart';
import '../widgets/accept_button.dart'; // <--- IMPORTANTE: Asegúrate de haber creado este archivo
import '../../dashboard/screen/dashboard_screen.dart'; // Usando tu ruta original con 'screen' singular

class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});

  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final TextEditingController _nameController = TextEditingController();
  String _selectedClass = 'Escarabajo'; // Tu valor por defecto
  bool _isLoading = false; // Estado para controlar el spinner del botón

  final List<Map<String, dynamic>> _classes = [
    {'name': 'Lobo', 'desc': 'Equilibrado. +HP +Atk', 'icon': Icons.pets},
    {'name': 'Búho', 'desc': 'Sabio. +XP ganada', 'icon': Icons.visibility},
    {'name': 'Oso', 'desc': 'Tanque. ++HP -Velocidad', 'icon': Icons.shield},
    {'name': 'Escarabajo', 'desc': 'Resistente y tenaz. +Defensa', 'icon': Icons.bug_report},
  ];

  void _createCharacter() async {
    final name = _nameController.text.trim();
    
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("¡Debes nombrar a tu Guardián!")),
      );
      return;
    }

    setState(() => _isLoading = true); // Activa el spinner

    // Llamamos a la lógica para crear y guardar el personaje
    await context.read<GameProvider>().createCharacter(name, _selectedClass);

    // Navegamos al Dashboard (si el widget sigue montado)
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    }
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
              // Usamos Expanded para que el contenido ocupe el espacio disponible
              // y empuje el botón hacia abajo.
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
                      
                      // Generamos las tarjetas de selección de clase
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
              
              // Aquí integramos el nuevo widget del botón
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