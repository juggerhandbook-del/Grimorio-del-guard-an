import 'package:bonfire/bonfire.dart';

class GrimorioPlayer extends SimplePlayer with BlockMovementCollision {
  final String characterClass; // 'wolf', 'bear', etc.

  GrimorioPlayer({
    required super.position,
    required this.characterClass,
  }) : super(
          size: Vector2.all(32),
          speed: 100, 
          initDirection: Direction.down,
        );

  @override
  Future<void> onLoad() async {
    // 1. Definimos la ruta base
    // Ejemplo: assets/images/Characters/wolf
    final String folder = 'Characters/$characterClass';
    
    // 2. Definimos el prefijo del archivo
    // Ejemplo: 'wolf'
    final String prefix = characterClass; 

    // 3. Cargamos las animaciones direccionales
    animation = SimpleDirectionAnimation(
      // --- ESTADOS QUIETO (IDLE) ---
      // Si paras mirando abajo, usa tu archivo '_idle' específico.
      // Si paras mirando a otros lados, usa el mismo sprite de dirección para mantener la coherencia.
      idleDown: await _loadSpriteAnim('$folder/${prefix}_idle.png'), 
      idleUp: await _loadSpriteAnim('$folder/${prefix}_up.png'),   
      idleLeft: await _loadSpriteAnim('$folder/${prefix}_left.png'),
      idleRight: await _loadSpriteAnim('$folder/${prefix}_right.png'),

      // --- ESTADOS CORRIENDO (RUN) ---
      runDown: await _loadSpriteAnim('$folder/${prefix}_down.png'),
      runUp: await _loadSpriteAnim('$folder/${prefix}_up.png'),
      runLeft: await _loadSpriteAnim('$folder/${prefix}_left.png'),
      runRight: await _loadSpriteAnim('$folder/${prefix}_right.png'),
    );
    
    // Hitbox (Caja de colisión física en los pies)
    add(RectangleHitbox(
      size: Vector2(20, 16), 
      position: Vector2(6, 16),
    ));
    
    return super.onLoad();
  }

  // Helper seguro para cargar animaciones
  Future<SpriteAnimation> _loadSpriteAnim(String path) async {
    try {
      return await SpriteAnimation.load(
        path, 
        SpriteAnimationData.sequenced(
          amount: 1, // Mantenemos 1 frame ya que usas imágenes estáticas
          stepTime: 0.15, 
          textureSize: Vector2(32, 32),
        ),
      );
    } catch (e) {
      print("🚨 ERROR: No se encontró la imagen: $path");
      // Si falla, carga el boss como fallback para que no crashee y veas algo
      return SpriteAnimation.spriteList(
        [await Sprite.load('maps/biome_forest/boss.png')],
        stepTime: 1,
      );
    }
  }
  
  // Lógica de la cruceta (RetroDpad)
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
  
  // === CORRECCIÓN APLICADA AQUÍ ===
  void stopMoveFromUi() {
    idle();       // Pone la animación de quieto
    stopMove();   // [NUEVO] Fuerza la velocidad física a 0 inmediatamente
  }
  
  @override
  int get priority => 100; // Capa superior
}