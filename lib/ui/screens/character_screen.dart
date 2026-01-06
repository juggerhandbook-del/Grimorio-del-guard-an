import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/character_model.dart';
import '../../logic/game_provider.dart';
import 'main_screen.dart';

class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});
  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final _nameController = TextEditingController();
  String _selectedClass = "Escarabajo";
  String _selectedGender = "Macho";
  final DateTime _birthDate = DateTime(2000, 1, 1);

  final List<String> _classes = ["Escarabajo", "Lobo", "Búho", "Oso", "Zorro"];
  final List<String> _genders = ["Macho", "Hembra", "Otro"];

  void _createCharacter() {
    if (_nameController.text.isEmpty) return;

    // 1. Creamos el objeto Character
    Character newChar = Character(
      name: _nameController.text,
      charClass: _selectedClass,
      gender: _selectedGender,
      birthDate: _birthDate,
      startDate: DateTime.now(),
      hp: 100,
      mana: 50,
      // Lógica simple de stats iniciales (podrías moverla al modelo o provider)
      baseAttack: _selectedClass == "Lobo" ? 15 : 10,
      baseDefense: _selectedClass == "Escarabajo" ? 10 : 5,
      movementOrbs: 5,
    );

    // 2. Usamos el Provider para guardarlo
    // Nota: Asegúrate de tener un método 'setCharacter' o similar en GameProvider,
    // o simplemente asigna y guarda.
    final gameProvider = context.read<GameProvider>();
    gameProvider.createNewCharacter(newChar); 

    // 3. Navegamos al Hub
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const MainScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5E6),
      appBar: AppBar(
          title: const Text("Elige tu Tótem"),
          centerTitle: true,
          backgroundColor: const Color(0xFF5D4037),
          foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.pets, size: 80, color: Color(0xFF5D4037)),
            const SizedBox(height: 20),
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                    labelText: "Nombre del Héroe",
                    border: OutlineInputBorder())),
            const SizedBox(height: 20),
            DropdownButtonFormField(
                value: _selectedClass,
                decoration: const InputDecoration(labelText: "Animal Espiritual"),
                items: _classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedClass = val.toString())),
            const SizedBox(height: 20),
            DropdownButtonFormField(
                value: _selectedGender,
                decoration: const InputDecoration(labelText: "Género"),
                items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (val) => setState(() => _selectedGender = val.toString())),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: _createCharacter,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5D4037),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                child: const Text("COMENZAR AVENTURA"))
          ],
        ),
      ),
    );
  }
}