import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Imports de datos y lógica
import '../../data/models/character_model.dart';
import '../../logic/game_provider.dart';

// Import para navegar al finalizar
import 'main_screen.dart';

class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});

  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final _nameController = TextEditingController();
  
  // Valores por defecto
  String _selectedClass = "Escarabajo";
  String _selectedGender = "Macho";
  final DateTime _birthDate = DateTime(2000, 1, 1);

  final List<String> _classes = ["Escarabajo", "Lobo", "Búho", "Oso", "Zorro"];
  final List<String> _genders = ["Macho", "Hembra", "Otro"];

  void _createCharacter() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("¡El héroe necesita un nombre!")),
      );
      return;
    }

    // 1. Definir stats base según la clase elegida (Lógica simple)
    int attack = 10;
    int defense = 5;
    
    if (_selectedClass == "Lobo") { attack = 15; defense = 5; }
    if (_selectedClass == "Escarabajo") { attack = 8; defense = 12; }
    if (_selectedClass == "Oso") { attack = 12; defense = 10; }

    // 2. Crear el objeto Personaje
    Character newChar = Character(
      name: _nameController.text,
      charClass: _selectedClass,
      gender: _selectedGender,
      birthDate: _birthDate,
      startDate: DateTime.now(),
      hp: 100,
      maxHp: 100,
      mana: 50,
      baseAttack: attack,
      baseDefense: defense,
      movementOrbs: 5,
    );

    // 3. Guardar usando el Provider
    // Esto actualiza el estado global y lo guarda en SharedPreferences
    context.read<GameProvider>().createNewCharacter(newChar);

    // 4. Ir a la pantalla principal
    Navigator.pushReplacement(
      context, 
      MaterialPageRoute(builder: (_) => const MainScreen())
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5E6), // Color pergamino
      appBar: AppBar(
        title: const Text("Elige tu Tótem"),
        centerTitle: true,
        backgroundColor: const Color(0xFF5D4037),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.pets, size: 80, color: Color(0xFF5D4037)),
            const SizedBox(height: 30),
            
            // Campo de Nombre
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nombre del Héroe",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 20),
            
            // Selector de Clase
            DropdownButtonFormField<String>(
              value: _selectedClass,
              decoration: const InputDecoration(
                labelText: "Animal Espiritual",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.class_),
              ),
              items: _classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _selectedClass = val.toString()),
            ),
            const SizedBox(height: 20),
            
            // Selector de Género
            DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: const InputDecoration(
                labelText: "Género",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.transgender),
              ),
              items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (val) => setState(() => _selectedGender = val.toString()),
            ),
            const SizedBox(height: 40),
            
            // Botón de Crear
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _createCharacter,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5D4037),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "COMENZAR AVENTURA",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}