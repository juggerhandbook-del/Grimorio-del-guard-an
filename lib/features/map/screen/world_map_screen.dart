import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';

// 1. LOSETA DE COLORES (DEBUG)
// Dibuja un cuadrado de un color sólido.
class DebugColorTile extends GameComponent {
  final Color color;
  final Paint _paint;

  DebugColorTile({
    required this.color,
    required Vector2 position,
    double width = 32,
    double height = 32,
    List<ShapeHitbox>? collisions,
  }) : _paint = Paint()..color = color {
    this.position = position;
    size = Vector2(width, height);
    if (collisions != null) {
      addAll(collisions);
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(size.toRect(), _paint);
  }
}

// 2. JUGADOR DE DEPURACIÓN (CÍRCULO ROJO)
// Se dibuja a sí mismo como un círculo rojo, no necesita cargar imágenes.
class DebugPlayer extends SimplePlayer with BlockMovementCollision {
  DebugPlayer(Vector2 position)
      : super(
          position: position,
          size: Vector2(32, 32),
          animation: null, // Sin animación
          speed: 80,
        );

  @override
  Future<void> onLoad() {
    add(RectangleHitbox(size: Vector2(32, 32)));
    return super.onLoad();
  }

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(
      const Offset(16, 16),
      15, 
      Paint()..color = Colors.red,
    );
    super.render(canvas);
  }
}

class WorldMapScreen extends StatefulWidget {
  const WorldMapScreen({super.key});

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen> {
  Vector2? _startPosition;

  // GENERADOR DE COMPONENTES DE COLOR
  List<GameComponent> _generateComponents() {
    List<GameComponent> comps = [];
    double tileSize = 32.0;
    int mapSize = 25;
    int startX = 5, startY = 5;
    
    _startPosition = Vector2(startX * tileSize, startY * tileSize);

    for (int x = 0; x < mapSize; x++) {
      for (int y = 0; y < mapSize; y++) {
        Vector2 pos = Vector2(x * tileSize, y * tileSize);
        
        if (x == startX && y == startY) {
          // INICIO (AZUL)
          comps.add(DebugColorTile(
            color: Colors.blue, position: pos, width: tileSize, height: tileSize,
          ));
        } else if (x == 0 || y == 0 || x == mapSize - 1 || y == mapSize - 1) {
          // MURO (MARRÓN) - CON COLISIÓN
          comps.add(DebugColorTile(
            color: Colors.brown, position: pos, width: tileSize, height: tileSize,
            collisions: [RectangleHitbox(size: Vector2(tileSize, tileSize))],
          ));
        } else {
          // SUELO (VERDE)
          comps.add(DebugColorTile(
            color: Colors.green, position: pos, width: tileSize, height: tileSize,
          ));
        }
      }
    }

    // AÑADIMOS EL JOYSTICK NATIVO COMO UN COMPONENTE MÁS
    comps.add(
      Joystick(
        directional: JoystickDirectional(
          color: Colors.white.withOpacity(0.5),
          isFixed: true,
          size: 120,
        ),
      )
    );
    
    return comps;
  }

  @override
  Widget build(BuildContext context) {
    final components = _generateComponents();
    final playerPos = _startPosition ?? Vector2(100, 100); 

    return Scaffold(
      body: BonfireWidget(
        // Sin key, sin overlay, máxima simplicidad
        
        map: WorldMap([]),
        components: components,
        player: DebugPlayer(playerPos),
        
        cameraConfig: CameraConfig(
          zoom: 1.5,
          moveOnlyMapArea: false,
        ),
        
        backgroundColor: Colors.black,
      ),
    );
  }
}