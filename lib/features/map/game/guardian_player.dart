import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';

// CORRECCIÓN: Usamos BlockMovementCollision en lugar de ObjectCollision
class GuardianPlayer extends SimplePlayer with BlockMovementCollision {
  static const double _speed = 80;

  GuardianPlayer(Vector2 position, String spritePath)
      : super(
          position: position,
          size: Vector2(32, 32),
          animation: SimpleDirectionAnimation(
            idleRight: _loadSprite(spritePath),
            runRight: _loadSprite(spritePath),
          ),
          speed: _speed,
        );

  // CORRECCIÓN: Las colisiones se configuran en el método onLoad
  @override
  Future<void> onLoad() {
    // Añadimos la caja de colisión (Hitbox)
    add(
      RectangleHitbox(
        size: Vector2(20, 20),
        position: Vector2(6, 12),
      ),
    );
    return super.onLoad();
  }

  static Future<SpriteAnimation> _loadSprite(String path) {
    return SpriteAnimation.load(
      path,
      SpriteAnimationData.sequenced(
        amount: 4,
        stepTime: 0.1,
        textureSize: Vector2(32, 32),
      ),
    );
  }
}