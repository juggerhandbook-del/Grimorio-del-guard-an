import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../logic/combat_provider.dart';
import '../../data/models/combat_models.dart';
// IMPORTANTE: Importa el nuevo widget que acabamos de crear
import 'widgets/rolling_die_widget.dart'; 

class CombatOverlay extends StatelessWidget {
  final EnemyEntity enemy;

  const CombatOverlay({Key? key, required this.enemy}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CombatProvider()
        ..startCombat(enemy, 20, 20) // TODO: Conectar HP real
        ..onCombatEnd = (victory) {
          Navigator.of(context).pop(victory);
        },
      child: Scaffold(
        backgroundColor: Colors.black.withOpacity(0.85),
        body: Consumer<CombatProvider>(
          builder: (context, combat, _) => Center(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFDF5E6), // Pergamino
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF5D4037), width: 4),
                boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 10)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // --- HEADER ---
                  Text("VS ${combat.enemy.name}", 
                    style: GoogleFonts.cinzel(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF5D4037))
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: combat.enemy.hp / combat.enemy.maxHp, 
                    color: Colors.red[800],
                    backgroundColor: Colors.red[100],
                    minHeight: 10,
                  ),
                  const SizedBox(height: 20),
                  
                  // --- LOG DE COMBATE ---
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.white54,
                    child: Text(combat.combatLog, 
                      textAlign: TextAlign.center, 
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF5D4037))
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // --- SLOTS (DESTINOS) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: combat.slots.map((slot) => _buildSlot(context, slot)).toList(),
                  ),
                  const SizedBox(height: 30),
                  
                  // --- DADOS (ORIGEN) ---
                  // Aquí decidimos si mostrar animación o dados interactivos
                  Wrap(
                    spacing: 15,
                    children: combat.dicePool.where((d) => !d.isUsed).toList().asMap().entries.map((entry) {
                      int index = entry.key;
                      CombatDie die = entry.value;

                      // 1. SI ESTÁ RODANDO: Mostrar animación (No interactivo)
                      if (combat.isRolling) {
                        return RollingDieWidget(
                          key: ValueKey("rolling-${die.id}"),
                          die: die,
                          delayMs: index * 200, // Efecto escalonado (0ms, 200ms, 400ms)
                        );
                      }

                      // 2. SI YA PARÓ: Mostrar Draggable (Interactivo)
                      return _buildDraggableDie(die);
                    }).toList(),
                  ),

                  const SizedBox(height: 20),
                  
                  // --- BOTÓN DE ACCIÓN ---
                  // Deshabilitado mientras ruedan los dados
                  ElevatedButton(
                    onPressed: (combat.state == CombatState.playerTurn && !combat.isRolling) 
                        ? combat.executePlayerTurn 
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12)
                    ),
                    child: Text("TERMINAR TURNO", style: GoogleFonts.cinzel(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 10),
                  Text("Tu Vitalidad: ${combat.playerHp}", style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Widget del Dado Arrastrable (Estático e Interactivo)
  Widget _buildDraggableDie(CombatDie die) {
    return Draggable<CombatDie>(
      data: die,
      feedback: Material(color: Colors.transparent, child: _dieVisual(die, 1.2)),
      childWhenDragging: Opacity(opacity: 0.5, child: _dieVisual(die)),
      child: _dieVisual(die),
    );
  }

  // Widget del Slot (Objetivo)
  Widget _buildSlot(BuildContext context, CombatSlot slot) {
    final combat = Provider.of<CombatProvider>(context, listen: false);
    return DragTarget<CombatDie>(
      onWillAccept: (die) {
        // No aceptar si estamos rodando
        if (combat.isRolling) return false;
        return combat.canPlaceDie(slot, die!);
      },
      onAccept: (die) => combat.assignDieToSlot(slot, die),
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF5D4037), width: 2),
            borderRadius: BorderRadius.circular(12),
            color: candidateData.isNotEmpty ? Colors.orange[100] : Colors.brown[100],
          ),
          child: slot.assignedDie != null
              ? GestureDetector(
                  onTap: () {
                    if (!combat.isRolling) combat.removeDieFromSlot(slot);
                  }, 
                  child: _dieVisual(slot.assignedDie!)
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center, 
                  children: [
                    Icon(_getIcon(slot.type), color: const Color(0xFF5D4037)),
                    Text(slot.label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                    if(slot.minVal != null) 
                      Text("Min ${slot.minVal}", style: const TextStyle(fontSize: 9, color: Colors.red)),
                  ]
                ),
        );
      },
    );
  }

  IconData _getIcon(SlotType type) {
    switch(type) {
      case SlotType.attack: return Icons.gavel;
      case SlotType.defense: return Icons.shield;
      case SlotType.heal: return Icons.favorite;
    }
  }

  Widget _dieVisual(CombatDie die, [double scale = 1.0]) {
    return Transform.scale(scale: scale, child: Container(
      width: 50, height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF5D4037), width: 2),
        boxShadow: const [BoxShadow(color: Colors.black26, offset: Offset(2,2))],
      ),
      child: Text("${die.value}", 
        style: GoogleFonts.cinzel(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF5D4037))
      ),
    ));
  }
}