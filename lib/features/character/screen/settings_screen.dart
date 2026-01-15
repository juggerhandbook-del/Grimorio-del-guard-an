// lib/presentation/screens/settings/settings_screen.dart (Versión Completa y Modificada)

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_colors.dart';
import '../../../logic/game_provider.dart';
import '../../character/screen/character_creation_screen.dart';

// Definiciones de color locales
const Color kColorParchment = Color(0xFFFDF5E6);
const Color kColorGold = Color(0xFFD4AF37);
const Color kColorBlood = Color(0xFFB71C1C);
const Color kColorForest = Color(0xFF2E7D32);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  // --- Lógica de Backup (Exportar) ---
  Future<void> _exportData() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> backupMap = {};
    
    for (String key in prefs.getKeys()) {
      // ¡CAMBIO CLAVE 1: EL HECHIZO DE EXCLUSIÓN!
      // Ignoramos la clave del mapa para que no se incluya en el respaldo.
      // Si tu clave es diferente, cámbiala aquí.
      if (key == 'revealed_tiles') {
        continue; // Saltar esta clave y continuar con la siguiente
      }
      backupMap[key] = prefs.get(key);
    }

    final String jsonString = jsonEncode(backupMap);
    final String encodedBackup = base64Encode(utf8.encode(jsonString)); 

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kColorParchment,
        title: Text("Códice de Respaldo", style: GoogleFonts.cinzel(color: AppColors.brownLeather, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Copia este código y guárdalo. El progreso del mapa NO se incluirá.", textAlign: TextAlign.center, style: GoogleFonts.cinzel(color: AppColors.brownLeather)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.black12,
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
        backgroundColor: kColorParchment,
        title: Text("Restaurar Códice", style: GoogleFonts.cinzel(color: AppColors.brownLeather, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("ADVERTENCIA: Se sobrescribirán tus datos actuales y se reiniciará el mapa.", 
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

                // ¡CAMBIO CLAVE 2: EL RITUAL DEL RENACIMIENTO!
                // Después de restaurar los datos, forzamos el reinicio del mapa.
                await gameProvider.resetMapState();

                // Finalmente, cargamos el personaje con los datos restaurados y el mapa ya reseteado.
                await gameProvider.loadCharacter();

                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Grimorio restaurado! Un nuevo mundo te aguarda.")));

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

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.read<GameProvider>();

    return Scaffold(
      backgroundColor: kColorParchment,
      appBar: AppBar(
        title: Text('Ajustes del Grimorio', style: GoogleFonts.cinzel(color: kColorGold, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.brownLeather,
        iconTheme: const IconThemeData(color: kColorGold),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Gestión de Datos", style: GoogleFonts.cinzel(fontSize: 22, color: AppColors.brownLeather, fontWeight: FontWeight.bold)),
            const Divider(color: AppColors.brownLeather, thickness: 1),
            const SizedBox(height: 20),

            _buildActionButton(
              icon: Icons.upload_file, 
              label: "Exportar Datos (Backup)", 
              color: Colors.blueGrey, 
              onTap: _exportData
            ),
            const SizedBox(height: 16),
            _buildActionButton(
              icon: Icons.download, 
              label: "Importar Datos (Restaurar)", 
              color: kColorForest, 
              onTap: () => _importData(gameProvider)
            ),
            
            const SizedBox(height: 40),
            
            Text("Zona de Peligro", style: GoogleFonts.cinzel(fontSize: 22, color: kColorBlood, fontWeight: FontWeight.bold)),
            const Divider(color: kColorBlood, thickness: 1),
            const SizedBox(height: 20),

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

  Widget _buildActionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        minimumSize: const Size(double.infinity, 55),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 4,
      ),
      icon: Icon(icon, color: Colors.white),
      label: Text(label, style: GoogleFonts.cinzel(color: Colors.white, fontSize: 16)),
      onPressed: onTap,
    );
  }
}