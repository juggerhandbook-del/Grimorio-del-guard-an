// lib/features/bitacora/screen/chronicles_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../logic/journal_provider.dart';

const Color _colorCuero = Color(0xFF5D4037);
const Color _colorPergamino = Color(0xFFFDF5E6);

class ChroniclesScreen extends StatelessWidget {
  const ChroniclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final journalProvider = context.watch<JournalProvider>();
    final entries = journalProvider.entries;

    return Scaffold(
      // 🔥 CORRECCIÓN: Usamos un color oscuro directamente en lugar de AppColors.background
      backgroundColor: const Color(0xFF1E1E1E), 
      appBar: AppBar(
        title: const Text(
          "Bitácora de Viaje",
          style: TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.bold),
        ),
        backgroundColor: _colorCuero,
        centerTitle: true,
      ),
      body: entries.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return _buildParchmentCard(context, entry, journalProvider);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.goldAccent,
        icon: const Icon(Icons.edit, color: _colorCuero),
        label: const Text(
          "Escribir",
          style: TextStyle(color: _colorCuero, fontWeight: FontWeight.bold, fontFamily: 'Cinzel'),
        ),
        onPressed: () => _showWriteDialog(context, journalProvider),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, size: 80, color: AppColors.stoneGrey.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text(
            "Tus páginas están en blanco.",
            style: TextStyle(color: AppColors.stoneGrey, fontSize: 18, fontFamily: 'Cinzel'),
          ),
          const SizedBox(height: 8),
          Text(
            "Escribe tus pensamientos para ganar Sabiduría (XP).",
            style: TextStyle(color: AppColors.stoneGrey.withOpacity(0.7), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildParchmentCard(BuildContext context, entry, JournalProvider provider) {
    final dateStr = DateFormat("d 'de' MMMM, yyyy - HH:mm", "es_ES").format(entry.date);

    return Dismissible(
      key: Key(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(color: Colors.red[800], borderRadius: BorderRadius.circular(12)),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_forever, color: Colors.white, size: 30),
      ),
      onDismissed: (_) => provider.deleteEntry(entry.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: _colorPergamino,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 6, offset: const Offset(2, 4)),
          ],
          border: Border.all(color: _colorCuero.withOpacity(0.2), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  dateStr,
                  style: TextStyle(
                    color: _colorCuero.withOpacity(0.7),
                    fontFamily: 'Cinzel',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Icon(Icons.auto_awesome, color: AppColors.goldAccent, size: 16),
              ],
            ),
            const Divider(color: Colors.black26),
            const SizedBox(height: 8),
            Text(
              entry.content,
              style: const TextStyle(color: Colors.black87, fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  void _showWriteDialog(BuildContext context, JournalProvider provider) {
    final TextEditingController controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: const BoxDecoration(
              color: _colorPergamino,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Nueva Entrada",
                  style: TextStyle(fontSize: 22, fontFamily: 'Cinzel', color: _colorCuero, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: TextField(
                    controller: controller,
                    maxLines: null,
                    autofocus: true,
                    style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
                    decoration: InputDecoration(
                      hintText: "Escribe aquí tus pensamientos, Guardián...",
                      hintStyle: TextStyle(color: _colorCuero.withOpacity(0.5)),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Sellar", style: TextStyle(color: _colorCuero)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _colorCuero,
                        foregroundColor: AppColors.goldAccent,
                      ),
                      onPressed: () {
                        if (controller.text.isNotEmpty) {
                          provider.addEntry(controller.text);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Pensamiento plasmado (+5 XP)"),
                              backgroundColor: AppColors.forestGreen,
                            ),
                          );
                        }
                      },
                      child: const Text("Inscribir en la Bitácora", style: TextStyle(fontFamily: 'Cinzel')),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}