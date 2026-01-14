import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';

class GrimorioPlayer extends SimplePlayer with BlockMovementCollision {
  final String characterClass;

  GrimorioPlayer({
    required super.position,
    required this.characterClass,
  }) : super(
          size: Vector2.all(32),
          speed: 100, 
        );

  @override
  Future<void> onLoad() async {
    // CAMBIAMOS A MINÚSCULAS: characters/...
    // Asegúrate de que tu carpeta se llame 'characters' ahora.
    String imagePath = 'characters/$characterClass/${characterClass}_idle.png';
    
    try {
      final spriteImage = await Sprite.load(imagePath);
      final singleFrameAnim = SpriteAnimation.spriteList([spriteImage], stepTime: 1);
      
      animation = SimpleDirectionAnimation(
        idleRight: singleFrameAnim,
        runRight: singleFrameAnim,
      );
    } catch (e) {
      print("🚨 ERROR PLAYER: $e");
    }

    // HITBOX DEL JUGADOR
    add(RectangleHitbox(
      size: Vector2(24, 20),
      position: Vector2(4, 12),
    ));

    return super.onLoad();
  }
  
  // ... (Tus métodos de moveFromUi que ya tenías) ...
  void moveFromUi(JoystickMoveDirectional direction) {
     if (isDead) return;
     switch (direction) {
       case JoystickMoveDirectional.MOVE_UP: moveUp(); break;
       case JoystickMoveDirectional.MOVE_DOWN: moveDown(); break;
       case JoystickMoveDirectional.MOVE_LEFT: moveLeft(); break;
       case JoystickMoveDirectional.MOVE_RIGHT: moveRight(); break;
       default: idle(); break;
     }
   }
   void stopMoveFromUi() { idle(); stopMove(); }
}