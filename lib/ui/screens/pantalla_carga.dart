import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Imports de la lógica
import '../../logic/game_provider.dart';

// Imports de las pantallas (están en la misma carpeta)
import 'main_screen.dart';
import 'character_creation_screen.dart';

class PantallaCarga extends StatefulWidget {
  const PantallaCarga({super.key});

  @override
  State<PantallaCarga> createState() => _PantallaCargaState();
}

class _PantallaCargaState extends State<PantallaCarga> {
  @override
  void initState() {
    super.initState();
    _iniciarCarga();
  }

  Future<void> _iniciarCarga() async {
    // Esperamos un poco para el efecto visual
    await Future.delayed(const Duration(seconds: 3));
    
    if (!mounted) return;

    // Usamos el Provider para intentar cargar datos
    final gameProvider = context.read<GameProvider>();
    await gameProvider.loadData();

    if (!mounted) return;

    // Lógica: Si el personaje tiene nombre y nivel > 0, asumimos que existe.
    // (Ajusta esta lógica según cómo inicialices tu Character vacío)
    if (gameProvider.character.name != "Héroe" || gameProvider.character.level > 1 || gameProvider.character.currentXp > 0) {
       // Ya existe personaje -> Vamos al MainScreen
       Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainScreen()));
    } else {
       // No hay personaje (o es el default) -> Vamos a Crear Personaje
       Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CharacterCreationScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos el ancho de la pantalla
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF5D4037),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Imagen o Icono
            Image.asset(
              'assets/pantalla_carga.png',
              width: width * 0.6,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.auto_stories, size: 100, color: Colors.white);
              },
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              color: Color(0xFFD4AF37),
              strokeWidth: 5,
            ),
            const SizedBox(height: 20),
            const Text(
              "Abriendo el Grimorio...",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}