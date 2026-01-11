import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';
import '../widgets/stat_bar.dart';

// CORRECCIÓN 1: Importar la pantalla de creación para poder volver a ella al reiniciar
import 'character_creation_screen.dart';

class CharacterProfileScreen extends StatelessWidget {
  const CharacterProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final character = gameProvider.character;

    if (character == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // ... (Tarjeta de Avatar sigue igual) ...

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              // CORRECCIÓN 2: Usar withValues (nuevo estándar) o ignorar la advertencia.
              // Si tu Flutter es muy nuevo usa: Colors.white.withValues(alpha: 0.5)
              // Si no, dejamos withOpacity pero sabiendo que es advertencia.
              color: Colors.white.withOpacity(0.5), 
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.brownLeather.withOpacity(0.2)),
            ),
            child: Column(
              // ... (Resto de la UI de stats sigue igual) ...
            ),
          ),

          const SizedBox(height: 30),
          
          OutlinedButton.icon(
            onPressed: () {
              showDialog(
                context: context, 
                builder: (ctx) => AlertDialog(
                  title: const Text("¿Reiniciar Aventura?"),
                  content: const Text("Perderás todo tu progreso."),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
                    TextButton(
                      onPressed: () {
                        gameProvider.deleteCharacter();
                        // CORRECCIÓN 3: Ahora CharacterCreationScreen es reconocido
                        Navigator.pushAndRemoveUntil(
                          context, 
                          MaterialPageRoute(builder: (_) => const CharacterCreationScreen()),
                          (route) => false
                        );
                      }, 
                      child: const Text("BORRAR", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                )
              );
            },
            icon: const Icon(Icons.delete_forever, color: Colors.red),
            label: const Text("Reiniciar Personaje", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  
  // ... (Helpers _buildStatBox y _getClassIcon siguen igual) ...
}