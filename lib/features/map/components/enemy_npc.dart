import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';
import '../../../data/services/map_event_service.dart';
import '../../../data/models/combat_models.dart';

class EnemyNpc extends GameDecoration with Sensor {
  bool _hasTriggered = false;
  final String spritePath; // Guardamos la ruta por si la necesitamos

  // Constructor que acepta la ruta de la imagen
  EnemyNpc(Vector2 position, {required this.spritePath})
      : super.withSprite(
          // IMPORTANTE: Sprite.load busca dentro de assets/images/
          // Así que pasaremos 'maps/biome_forest/enemies/nombre.png'
          sprite: Sprite.load(spritePath),
          position: position,
          size: Vector2.all(32),
        );

  @override
  Future<void> onLoad() {
    // Hitbox para detectar colisión
    add(RectangleHitbox(
      size: Vector2(24, 24),
      position: Vector2(4, 4), // Un poco centrado
    ));
    return super.onLoad();
  }

  @override
  void onContact(GameComponent component) {
    if (_hasTriggered) return;

    if (component is Player) {
      _hasTriggered = true;
      
      // Configuramos el enemigo según la imagen (básico)
      String name = "Sombra";
      if (spritePath.contains('boss')) name = "Jefe Guardián";
      if (spritePath.contains('slime')) name = "Babba de Tinta";
      if (spritePath.contains('imp')) name = "Diablillo Temporal";

      final enemy = EnemyEntity(
        name: name,
        assetPath: spritePath,
        hp: name.contains("Jefe") ? 100 : 30, // El boss tiene más vida
        attackPower: 5,
        xpReward: 50
      );

      MapEventService.instance.emit(StartCombatEvent(enemy));
    }
  }
  
  void reset() => _hasTriggered = false;
}