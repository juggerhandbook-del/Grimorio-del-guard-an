// en lib/features/character/screen/character_profile_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// CORRECCIÓN 1: Rutas de importación absolutas (ajusta 'guardian_del_grimorio_digital' si tu paquete se llama diferente)
import 'package:guardian_del_grimorio_digital/core/theme/app_colors.dart';
import 'package:guardian_del_grimorio_digital/logic/game_provider.dart';
import 'package:guardian_del_grimorio_digital/features/character/screen/character_creation_screen.dart';

// Definiciones de color locales para evitar conflictos de nombres
const Color kColorParchment = Color(0xFFFDF5E6);
const Color kColorGold = Color(0xFFD4AF37);
const Color kColorBlood = Color(0xFFB71C1C);
const Color kColorForest = Color(0xFF2E7D32);

class CharacterProfileScreen extends StatefulWidget {
  const CharacterProfileScreen({super.key});

  @override
  State<CharacterProfileScreen> createState() => _CharacterProfileScreenState();
}

class _CharacterProfileScreenState extends State<CharacterProfileScreen> {
  
  // --- Lógica de Backup (Exportar) ---
  Future<void> _exportData() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> backupMap = {};
    
    for (String key in prefs.getKeys()) {
      backupMap[key] = prefs.get(key);
    }

    final String jsonString = jsonEncode(backupMap);
    final String encodedBackup = base64Encode(utf8.encode(jsonString)); 

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kColorParchment, // Usando color local
        title: Text("Códice de Respaldo", style: GoogleFonts.cinzel(color: AppColors.brownLeather, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Copia este código y guárdalo en un lugar seguro.", style: GoogleFonts.cinzel(color: AppColors.brownLeather)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.black12,
              // CORRECCIÓN 2: Removido 'const' de un valor que no es constante
              child: SelectableText(encodedBackup, maxLines: 5, style: const TextStyle(fontFamily: 'Courier', fontSize: 12)),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.copy, color: kColorForest),
            label: Text("Copiar al Portapapeles", style: GoogleFonts.cinzel(color: kColorForest)),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: encodedBackup));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Códice copiado.")));
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // --- Lógica de Restore (Importar) ---
  Future<void> _importData(GameProvider gameProvider) async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kColorParchment, // Usando color local
        title: Text("Restaurar Códice", style: GoogleFonts.cinzel(color: AppColors.brownLeather, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("ADVERTENCIA: Esto sobrescribirá tus datos actuales.", 
              style: GoogleFonts.cinzel(fontSize: 12, color: kColorBlood, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Pega el Códice aquí...",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: Text("Cancelar", style: GoogleFonts.cinzel(color: AppColors.brownLeather)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kColorForest),
            child: Text("Invocar", style: GoogleFonts.cinzel(color: kColorParchment)),
            onPressed: () async {
              try {
                final input = controller.text.trim();
                final decodedJson = utf8.decode(base64Decode(input));
                final data = jsonDecode(decodedJson);
                
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();

                for (var entry in data.entries) {
                  if (entry.value is int) await prefs.setInt(entry.key, entry.value);
                  else if (entry.value is double) await prefs.setDouble(entry.key, entry.value);
                  else if (entry.value is bool) await prefs.setBool(entry.key, entry.value);
                  else if (entry.value is String) await prefs.setString(entry.key, entry.value);
                  else if (entry.value is List) await prefs.setStringList(entry.key, List<String>.from(entry.value));
                }

                await gameProvider.loadCharacter();

                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Grimorio restaurado!")));

              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("El Códice es inválido.")));
              }
            },
          ),
        ],
      ),
    );
  }

  // --- Lógica de Reinicio ---
  void _showResetConfirmation(GameProvider gameProvider) {
    showDialog(
      context: context, 
      builder: (ctx) => AlertDialog(
        backgroundColor: kColorParchment,
        title: Text("¿Reiniciar Aventura?", style: GoogleFonts.cinzel(color: kColorBlood, fontWeight: FontWeight.bold)),
        content: const Text("Perderás todo tu progreso."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          TextButton(
            onPressed: () async {
              await gameProvider.deleteCharacter();
              if (!mounted) return;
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
  }

  String _getImageAssetForClass(String className) {
    switch (className.toLowerCase()) {
      case 'wolf': return 'assets/images/characters/wolf.png';
      case 'bear': return 'assets/images/characters/bear.png';
      case 'owl': return 'assets/images/characters/owl.png';
      case 'bettle': return 'assets/images/characters/bettle.png';
      case 'fox': return 'assets/images/characters/fox.png';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final character = gameProvider.character;

    if (character == null) {
      return const Center(child: CircularProgressIndicator(color: kColorGold));
    }
    
    // CORRECCIÓN 3: Usar 'totemClass' en lugar de 'className'
    final String assetImage = _getImageAssetForClass(character.totemClass);

    return Scaffold(
      backgroundColor: kColorParchment,
      appBar: AppBar(
        title: Text('Perfil del Guardián', style: GoogleFonts.cinzel(color: kColorGold, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.brownLeather,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.brownLeather,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kColorGold, width: 2),
                boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(2, 4))],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: kColorParchment,
                    backgroundImage: assetImage.isNotEmpty ? AssetImage(assetImage) : null,
                    child: assetImage.isEmpty 
                      ? const Icon(Icons.person_outline, size: 40, color: AppColors.brownLeather) 
                      : null,
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(character.totemClass, style: GoogleFonts.cinzel(fontSize: 24, color: kColorGold, fontWeight: FontWeight.bold)),
                      Text("Nivel ${character.level}", style: GoogleFonts.cinzel(fontSize: 18, color: Colors.white70)),
                    ],
                  )
                ],
              ),
            ),
            
            const SizedBox(height: 24),

            // CORRECCIÓN 4: Pasar los valores 'int' del modelo directamente
            _buildStatusBar("Salud (HP)", character.currentHp, character.maxHp, kColorBlood),
            const SizedBox(height: 12),
            _buildStatusBar("Experiencia (XP)", character.currentXp, character.maxXp, kColorForest),
            
            const SizedBox(height: 24),

            // CORRECCIÓN 5: Sección de stats eliminada temporalmente.
            // Para volver a activarla, primero debes añadir 'Map<String, int> stats'
            // a tu 'CharacterModel' y a la lógica de creación en 'GameProvider'.
            // Text("Atributos del Tótem", ...),
            // GridView.builder(...)
            
            const SizedBox(height: 30),

            Text("Gestión del Grimorio", style: GoogleFonts.cinzel(fontSize: 22, color: AppColors.brownLeather, fontWeight: FontWeight.bold)),
            const Divider(color: AppColors.brownLeather, thickness: 1, endIndent: 20, indent: 20),
            const SizedBox(height: 10),

            _buildActionButton(
              icon: Icons.upload_file, 
              label: "Exportar Datos (Backup)", 
              color: Colors.blueGrey, 
              onTap: _exportData
            ),
            const SizedBox(height: 10),
            _buildActionButton(
              icon: Icons.download, 
              label: "Importar Datos (Restaurar)", 
              color: kColorForest, 
              onTap: () => _importData(gameProvider)
            ),
            const SizedBox(height: 10),
            _buildActionButton(
              icon: Icons.delete_forever, 
              label: "Reiniciar Personaje", 
              color: kColorBlood, 
              onTap: () => _showResetConfirmation(gameProvider)
            ),
          ],
        ),
      ),
    );
  }

  // CORRECCIÓN 4: La función ahora acepta 'num' para ser compatible con 'int' y 'double'.
  Widget _buildStatusBar(String label, num current, num max, Color color) {
    // Se convierten a double aquí para la división.
    double percentage = (max > 0) ? (current.toDouble() / max.toDouble()).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.cinzel(color: AppColors.brownLeather, fontWeight: FontWeight.bold)),
            Text("${current.toInt()} / ${max.toInt()}", style: GoogleFonts.cinzel(color: AppColors.brownLeather)),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: AppColors.brownLeather.withOpacity(0.2),
            color: color,
            minHeight: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, int value) {
    return Card(
      // CORRECCIÓN 6: Usar .withAlpha() para evitar la advertencia de 'deprecated'
      color: kColorParchment.withAlpha(178), // 178 es aprox 70% de 255
      elevation: 2,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.brownLeather, width: 1), 
        borderRadius: BorderRadius.circular(8)
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value.toString(), style: GoogleFonts.cinzel(fontSize: 20, color: AppColors.brownLeather, fontWeight: FontWeight.bold)),
          Text(label, style: GoogleFonts.cinzel(fontSize: 12, color: AppColors.brownLeather)),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon, color: Colors.white),
      label: Text(label, style: GoogleFonts.cinzel(color: Colors.white, fontSize: 16)),
      onPressed: onTap,
    );
  }
}