import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';

// --- ENEMIGO ---
// Usamos BlockMovementCollision para que sea sólido y tenga física
class GrimorioEnemy extends SimpleEnemy with BlockMovementCollision {
  
  GrimorioEnemy({required super.position})
      : super(
          size: Vector2.all(32),
          animation: SimpleDirectionAnimation(
            idleRight: _loadAnim('enemy.png'), 
            runRight: _loadAnim('enemy.png'),
            // Bonfire invierte automáticamente para la izquierda si no se define
          ),
          speed: 60,
          life: 100,
        );

  @override
  Future<void> onLoad() async {
    // SINTAXIS MODERNA: Añadimos la Hitbox (Caja de colisión) aquí
    add(RectangleHitbox(
      size: Vector2(24, 24),
      position: Vector2(4, 4), // Un poco centrado
    ));
    return super.onLoad();
  }

  // Helper para cargar animación segura desde la carpeta correcta
  static Future<SpriteAnimation> _loadAnim(String fileName) {
    return SpriteAnimation.load(
      'maps/biome_forest/$fileName', 
      SpriteAnimationData.sequenced(
        amount: 1, 
        stepTime: 0.1,
        textureSize: Vector2(32, 32),
      ),
    );
  }
}

// --- ESTRUCTURAS (Taberna, Boss, Dungeon) ---
// Usamos 'Sensor' para detectar cuando el jugador toca la estructura
class InteractiveStructure extends GameDecoration with Sensor {
  final String type;
  final Function(String) onInteract;

  InteractiveStructure({
    required Vector2 position,
    required String spritePath, 
    required this.type,
    required this.onInteract,
  }) : super.withSprite(
          sprite: Sprite.load(spritePath),
          position: position,
          size: Vector2.all(32),
        );

  @override
  Future<void> onLoad() async {
    // Definimos el área sensible (toda la loseta)
    // SINTAXIS MODERNA: Usamos RectangleHitbox
    add(RectangleHitbox(size: Vector2(32, 32)));
    return super.onLoad();
  }

  // SINTAXIS MODERNA: Detectamos el contacto
  @override
  void onContact(GameComponent component) {
    if (component is Player) {
      // Disparamos la interacción solo una vez cada cierto tiempo si quieres, 
      // o cada vez que entra.
      onInteract(type);
    }
  }
  
  // Si quieres que el sensor avise también al salir, usa onContactExit
}