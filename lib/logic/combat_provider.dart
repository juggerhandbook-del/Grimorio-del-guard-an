import 'dart:math';
import 'package:flutter/material.dart';
import '../data/models/combat_models.dart';

enum CombatState { playerTurn, enemyTurn, won, lost }

class CombatProvider with ChangeNotifier {
  late EnemyEntity enemy;
  int playerHp = 0;
  int playerMaxHp = 0;
  int playerShield = 0;
  
  List<CombatDie> dicePool = [];
  List<CombatSlot> slots = [];
  String combatLog = "";
  CombatState state = CombatState.playerTurn;
  
  // NUEVO: Estado para controlar la animación
  bool isRolling = false;

  // Callback para avisar a la UI que terminó
  Function(bool victory)? onCombatEnd;

  void startCombat(EnemyEntity enemyEntity, int currentHp, int maxHp) {
    enemy = enemyEntity;
    playerHp = currentHp;
    playerMaxHp = maxHp;
    playerShield = 0;
    state = CombatState.playerTurn;
    combatLog = "¡Combate iniciado!";
    _initializeSlots();
    
    // Llamamos a la versión pública y asíncrona
    rollDice(); 
  }

  void _initializeSlots() {
    slots = [
      CombatSlot(type: SlotType.attack, label: "Ataque"),
      CombatSlot(type: SlotType.defense, label: "Defensa"),
      CombatSlot(type: SlotType.heal, label: "Curar", minVal: 4),
    ];
  }

  // MODIFICADO: Ahora es asíncrono y maneja el estado isRolling
  Future<void> rollDice() async {
    isRolling = true;
    notifyListeners(); // Bloquea la UI

    // 1. Generamos los valores lógicos inmediatamente
    dicePool = List.generate(3, (i) => 
      CombatDie(id: "$i-${DateTime.now()}", value: Random().nextInt(6) + 1)
    );
    
    // Limpiar slots y escudo
    for (var s in slots) s.assignedDie = null;
    playerShield = 0;

    // 2. Esperamos lo que dura la animación visual (aprox 1.5s total)
    // Esto asegura que el jugador no pueda tocar nada mientras "ruedan"
    await Future.delayed(const Duration(milliseconds: 1600));

    isRolling = false;
    notifyListeners(); // Desbloquea la UI
  }

  // --- Lógica de Juego ---
  bool canPlaceDie(CombatSlot slot, CombatDie die) {
    if (slot.minVal != null && die.value < slot.minVal!) return false;
    return true;
  }

  void assignDieToSlot(CombatSlot slot, CombatDie die) {
    if (slot.assignedDie != null) slot.assignedDie!.isUsed = false;
    die.isUsed = true;
    slot.assignedDie = die;
    notifyListeners();
  }

  void removeDieFromSlot(CombatSlot slot) {
    if (slot.assignedDie != null) {
      slot.assignedDie!.isUsed = false;
      slot.assignedDie = null;
      notifyListeners();
    }
  }

  void executePlayerTurn() async {
    int dmg = 0, block = 0, heal = 0;
    for (var s in slots) {
      if (s.assignedDie != null) {
        int v = s.getEffectValue();
        if (s.type == SlotType.attack) dmg += v;
        if (s.type == SlotType.defense) block += v;
        if (s.type == SlotType.heal) heal += v;
      }
    }

    playerHp = min(playerHp + heal, playerMaxHp);
    enemy.hp -= dmg;
    playerShield = block;
    combatLog = "Dmg: $dmg | Block: $block | Heal: $heal";
    
    if (enemy.hp <= 0) {
      _endCombat(true);
    } else {
      state = CombatState.enemyTurn;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 1500));
      _executeEnemyTurn();
    }
  }

  void _executeEnemyTurn() {
    int dmg = max(0, (enemy.attackPower + Random().nextInt(3) - 1) - playerShield);
    playerHp -= dmg;
    combatLog = "${enemy.name} ataca por $dmg daño.";
    
    if (playerHp <= 0) {
      _endCombat(false);
    } else {
      state = CombatState.playerTurn;
      // Volvemos a tirar los dados para el siguiente turno
      rollDice();
    }
  }

  void _endCombat(bool win) {
    state = win ? CombatState.won : CombatState.lost;
    notifyListeners();
    Future.delayed(const Duration(seconds: 2), () {
      if (onCombatEnd != null) onCombatEnd!(win);
    });
  }
}