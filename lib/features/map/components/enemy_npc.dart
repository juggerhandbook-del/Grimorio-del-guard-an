import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';
import '../../../data/services/map_event_service.dart';
import '../../../data/models/combat_models.dart';

class EnemyNpc extends GameDecoration with Sensor {
  bool _hasTriggered = false;
  final String spritePath; 

  EnemyNpc(Vector2 position, {required this.spritePath})
      : super.withSprite(
          sprite: Sprite.load(spritePath),
          position: position,
          size: Vector2.all(32),
        );

  @override
  Future<void> onLoad() {
    add(RectangleHitbox(
      size: Vector2(24, 24),
      position: Vector2(4, 4), 
    ));
    return super.onLoad();
  }

  @override
  void onContact(GameComponent component) {
    if (_hasTriggered) return;

    if (component is Player) {
      _hasTriggered = true;
      
      // --- LÓGICA DE DETECCIÓN DE JEFE ---
      String name = "Sombra";
      bool isBoss = false; // Bandera local

      if (spritePath.contains('boss')) {
        name = "Jefe Guardián";
        isBoss = true; // ¡Es un jefe!
      }
      if (spritePath.contains('slime')) name = "Babba de Tinta";
      if (spritePath.contains('imp')) name = "Diablillo Temporal";
      if (spritePath.contains('living_fog')) name = "Niebla Viviente";

      final enemy = EnemyEntity(
        name: name,
        assetPath: spritePath,
        // Si es Boss tiene más vida (100), si no, normal (30)
        hp: isBoss ? 100 : 30, 
        attackPower: 5,
        // Recompensa mayor para el Boss
        xpReward: isBoss ? 500 : 50,
        isBoss: isBoss, // <--- Pasamos la bandera al sistema de combate
      );

      MapEventService.instance.emit(StartCombatEvent(enemy));
    }
  }
  
  void reset() => _hasTriggered = false;
}