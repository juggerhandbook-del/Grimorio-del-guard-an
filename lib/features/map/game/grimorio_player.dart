import 'package:bonfire/bonfire.dart';

class GrimorioPlayer extends SimplePlayer with BlockMovementCollision {
  final String characterClass;

  GrimorioPlayer({
    required super.position,
    required this.characterClass,
  }) : super(
          size: Vector2.all(32),
          speed: 100, // Esta velocidad se usa automáticamente
          initDirection: Direction.down,
        );

  @override
  Future<void> onLoad() async {
    final String basePath = 'Characters/$characterClass';
    
    animation = SimpleDirectionAnimation(
      idleDown: await _loadSpriteAnim('$basePath/idle_down.png'),
      idleUp: await _loadSpriteAnim('$basePath/idle_up.png'),
      idleLeft: await _loadSpriteAnim('$basePath/idle_left.png'),
      idleRight: await _loadSpriteAnim('$basePath/idle_right.png'),
      runDown: await _loadSpriteAnim('$basePath/run_down.png'),
      runUp: await _loadSpriteAnim('$basePath/run_up.png'),
      runLeft: await _loadSpriteAnim('$basePath/run_left.png'),
      runRight: await _loadSpriteAnim('$basePath/run_right.png'),
    );
    
    add(RectangleHitbox(
      size: Vector2(20, 16), 
      position: Vector2(6, 16),
    ));
    
    return super.onLoad();
  }

  Future<SpriteAnimation> _loadSpriteAnim(String path) {
    return SpriteAnimation.load(
      path, 
      SpriteAnimationData.sequenced(
        amount: 4, 
        stepTime: 0.15, 
        textureSize: Vector2(32, 32),
      ),
    );
  }
  
  // === CORRECCIÓN AQUÍ: Sin argumentos en los métodos move ===
  void moveFromUi(JoystickMoveDirectional direction) {
    switch (direction) {
      case JoystickMoveDirectional.MOVE_UP:
        moveUp(); 
        break;
      case JoystickMoveDirectional.MOVE_DOWN:
        moveDown();
        break;
      case JoystickMoveDirectional.MOVE_LEFT:
        moveLeft();
        break;
      case JoystickMoveDirectional.MOVE_RIGHT:
        moveRight();
        break;
      default:
        idle();
        break;
    }
  }
  
  void stopMoveFromUi() {
    idle();
  }
  
  @override
  int get priority => 100;
}