import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para HapticFeedback
import 'package:google_fonts/google_fonts.dart';
import 'package:guardian_del_grimorio_digital/core/theme/app_colors.dart';

// Definiciones de color locales para este widget
const Color kColorParchment = Color(0xFFFDF5E6);
const Color kColorBlood = Color(0xFFB71C1C);
const Color kColorMana = Color(0xFF1565C0);

class AttributeCard extends StatelessWidget {
  final String statKey; // "FUE", "DES", etc.
  final int value;      // 15, 10, etc.

  const AttributeCard({
    super.key,
    required this.statKey,
    required this.value,
  });

  // --- CÓDICE DE ATRIBUTOS (Lore) ---
  static const Map<String, Map<String, String>> _statLore = {
    'FUE': {
      'name': 'Fuerza',
      'desc': 'Representa tu potencia física y atletismo.\n\nEn el Grimorio: Reduce la pérdida de salud al fallar tareas difíciles y potencia actividades de ejercicio físico.',
    },
    'DES': {
      'name': 'Destreza',
      'desc': 'Mide tu agilidad, reflejos y equilibrio.\n\nEn el Grimorio: Aumenta la probabilidad de obtener recompensas críticas (doble loot) al completar tareas manuales o de precisión.',
    },
    'CON': {
      'name': 'Constitución',
      'desc': 'Determina tu salud, aguante y fuerza vital.\n\nEn el Grimorio: Define tus Puntos de Golpe (HP) máximos. Una constitución alta te permite resistir más días malos sin caer.',
    },
    'INT': {
      'name': 'Inteligencia',
      'desc': 'Mide la agudeza mental, la memoria y la capacidad analítica.\n\nEn el Grimorio: Otorga bonificadores de experiencia (XP) en tareas de estudio y aprendizaje.',
    },
    'SAB': {
      'name': 'Sabiduría',
      'desc': 'Refleja tu sintonía con el entorno, percepción e intuición.\n\nEn el Grimorio: Ayuda a mantener rachas de hábitos y mejora la exploración del mapa.',
    },
    'CAR': {
      'name': 'Carisma',
      'desc': 'Mide tu fuerza de personalidad y elocuencia.\n\nEn el Grimorio: Desbloquea mejores interacciones con NPCs y recompensas sociales.',
    },
  };

  // --- NOMBRES COMPLETOS PARA LA TARJETA ---
  static const Map<String, String> _fullNames = {
    'FUE': 'FUERZA', 'DES': 'DESTREZA', 'CON': 'CONST.',
    'INT': 'INTEL.', 'SAB': 'SABID.', 'CAR': 'CARISMA'
  };

  void _showStatInfo(BuildContext context, String modifier) {
    final info = _statLore[statKey] ?? {'name': statKey, 'desc': 'Atributo misterioso...'};
    final isPhysical = ['FUE', 'DES', 'CON'].contains(statKey);
    final color = isPhysical ? kColorBlood : kColorMana;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kColorParchment,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.brownLeather, width: 2),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withAlpha(30),
                shape: BoxShape.circle,
                border: Border.all(color: color),
              ),
              child: Text(
                statKey,
                style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, color: color, fontSize: 14),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                info['name']!, 
                style: GoogleFonts.cinzel(color: AppColors.brownLeather, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Valor Actual: $value (Mod: $modifier)", 
              style: GoogleFonts.cinzel(fontWeight: FontWeight.bold, color: Colors.black87)
            ),
            const Divider(color: AppColors.brownLeather),
            const SizedBox(height: 8),
            Text(
              info['desc']!,
              style: GoogleFonts.roboto(fontSize: 14, color: AppColors.brownLeather, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Entendido", style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final modifier = (value - 10) ~/ 2;
    final modifierString = modifier >= 0 ? "+$modifier" : "$modifier";
    final isPhysical = ['FUE', 'DES', 'CON'].contains(statKey);
    final statColor = isPhysical ? kColorBlood : kColorMana;

    return GestureDetector(
      onLongPress: () {
        HapticFeedback.selectionClick();
        _showStatInfo(context, modifierString);
      },
      child: Container(
        decoration: BoxDecoration(
          color: kColorParchment,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.brownLeather.withAlpha(100), width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.brownLeather.withAlpha(30),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _fullNames[statKey] ?? statKey,
              style: GoogleFonts.cinzel(
                fontSize: 12, 
                fontWeight: FontWeight.bold, 
                color: AppColors.brownLeather
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: statColor, width: 2),
              ),
              child: Text(
                value.toString(),
                style: GoogleFonts.cinzel(
                  fontSize: 22, 
                  fontWeight: FontWeight.bold, 
                  color: AppColors.brownLeather
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: statColor.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                modifierString,
                style: GoogleFonts.roboto(
                  fontSize: 12, 
                  fontWeight: FontWeight.bold, 
                  color: statColor
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}