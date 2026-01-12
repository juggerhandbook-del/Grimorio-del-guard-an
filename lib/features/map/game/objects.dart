import 'package:bonfire/bonfire.dart';

// Estructuras estáticas (Taberna, Dungeon)
class InteractiveStructure extends GameDecoration with Sensor {
  final String type; 
  final Function(String) onInteract;

  InteractiveStructure({
    required super.position,
    required String spritePath,
    required this.type,
    required this.onInteract,
  }) : super.withSprite(
          sprite: Sprite.load(spritePath),
          size: Vector2.all(32),
        );

  @override
  void onContact(GameComponent component) {
    if (component is Player) {
      onInteract(type);
    }
  }
  
  @override
  int get priority => 10;
}

// === CAMBIO DE NOMBRE: GrimorioEnemy ===
// Evita colisión con la clase 'SimpleEnemy' de Bonfire
class GrimorioEnemy extends SimpleEnemy with BlockMovementCollision {
  GrimorioEnemy({required super.position})
      : super(
          size: Vector2.all(32),
          speed: 80,
          initDirection: Direction.down,
          animation: SimpleDirectionAnimation(
            idleRight: SpriteAnimation.load('maps/default/enemy_idle.png', SpriteAnimationData.sequenced(amount: 4, stepTime: 0.2, textureSize: Vector2(32,32))),
            runRight: SpriteAnimation.load('maps/default/enemy_run.png', SpriteAnimationData.sequenced(amount: 4, stepTime: 0.2, textureSize: Vector2(32,32))),
            // Se deben definir todas las direcciones para evitar errores en runtime, o usar un sprite simple
          ),
        );
        
  @override
  void update(double dt) {
    super.update(dt);
    // Lógica de persecución
    seeAndMoveToPlayer(
      closePlayer: (player) {
        // Lógica de ataque
      },
      radiusVision: 128,
    );
  }
}