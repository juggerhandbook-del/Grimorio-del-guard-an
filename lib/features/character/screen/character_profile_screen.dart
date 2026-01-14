import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// Rutas de importación del núcleo
import 'package:guardian_del_grimorio_digital/core/theme/app_colors.dart';
import 'package:guardian_del_grimorio_digital/logic/game_provider.dart';

// Import de la pantalla de ajustes (misma carpeta 'screen')
import 'settings_screen.dart'; 

// IMPORT CORREGIDO: Buscamos en la carpeta 'widgets' (un nivel arriba y luego widgets)
import '../widgets/attribute_card.dart'; 

// Definiciones de color locales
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
    
    final String assetImage = _getImageAssetForClass(character.totemClass);

    return Scaffold(
      backgroundColor: kColorParchment,
      appBar: AppBar(
        title: Text('Perfil del Guardián', style: GoogleFonts.cinzel(color: kColorGold, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.brownLeather,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: kColorGold),
            tooltip: 'Ajustes del Grimorio',
            onPressed: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- TARJETA DEL HÉROE ---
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(character.totemClass, style: GoogleFonts.cinzel(fontSize: 24, color: kColorGold, fontWeight: FontWeight.bold)),
                        Text("Nivel ${character.level}", style: GoogleFonts.cinzel(fontSize: 18, color: Colors.white70)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.circle, color: Colors.cyanAccent, size: 12),
                            const SizedBox(width: 6),
                            Text("${character.orbs} Orbes", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            
            const SizedBox(height: 24),

            // --- BARRAS DE ESTADO ---
            _buildStatusBar("Salud (HP)", character.currentHp, character.maxHp, kColorBlood),
            const SizedBox(height: 12),
            _buildStatusBar("Experiencia (XP)", character.currentXp, character.maxXp, kColorForest),
            
            const SizedBox(height: 30),

            // --- GRID DE ESTADÍSTICAS ---
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Atributos", style: GoogleFonts.cinzel(fontSize: 20, color: AppColors.brownLeather, fontWeight: FontWeight.bold)),
                  Text("(Mantén pulsado para info)", style: GoogleFonts.roboto(fontSize: 10, color: Colors.grey, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
            const Divider(color: AppColors.brownLeather),
            const SizedBox(height: 10),
            
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.85,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: 6,
              itemBuilder: (ctx, i) {
                final orderedKeys = ['FUE', 'DES', 'CON', 'INT', 'SAB', 'CAR'];
                final key = orderedKeys[i];
                final value = character.stats[key] ?? 10;
                
                // Usamos el widget importado
                return AttributeCard(statKey: key, value: value);
              },
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar(String label, num current, num max, Color color) {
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
            backgroundColor: AppColors.brownLeather.withAlpha(51),
            color: color,
            minHeight: 12,
          ),
        ),
      ],
    );
  }
}