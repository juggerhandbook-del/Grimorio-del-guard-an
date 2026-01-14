import 'package:bonfire/bonfire.dart' as bonfire;
import 'package:bonfire/bonfire.dart';
import 'package:bonfire/map/base/layer.dart';
import 'package:flutter/material.dart';

// --- IMPORTA TU JUGADOR Y TUS OBJETOS ---
import '../game/grimorio_player.dart';
import '../game/objects.dart';
import '../widgets/retro_dpad.dart';

class GameMapScreen extends StatefulWidget {
  const GameMapScreen({super.key});

  @override
  State<GameMapScreen> createState() => _GameMapScreenState();
}

class _GameMapScreenState extends State<GameMapScreen> {
  bool _loading = true;
  late WorldMap _map;
  late GrimorioPlayer _player;
  final List<GameComponent> _decorations = [];

  // Usamos un tamaño más pequeño para probar rápido (15x15)
  final int gridSize = 15;
  final double tileSize = 32.0;

  @override
  void initState() {
    super.initState();
    _generateMapAndPlayer();
  }

  Future<void> _generateMapAndPlayer() async {
    print("🛠️ INICIANDO MODO DEPURACIÓN...");

    // 1. GENERAR LOSETAS (TILES)
    List<bonfire.Tile> tiles = [];
    
    // ⚠️ TRUCO: Usamos la imagen del PLAYER para el suelo.
    // Como confirmaste que el player se ve, si el suelo se ve, es que tu archivo floor.png está roto.
    // Ajusta esta ruta a la de tu personaje: 'characters/bettle/bettle_idle.png'
    String debugImage = 'characters/bettle/bettle_idle.png'; 
    
    // Ruta del muro (si tienes dudas, usa la del player también)
    String wallImage = 'maps/biome_forest/wall.png';

    for (int y = 0; y < gridSize; y++) {
      for (int x = 0; x < gridSize; x++) {
        double px = x * tileSize;
        double py = y * tileSize;

        // BORDES = PARED
        if (x == 0 || x == gridSize - 1 || y == 0 || y == gridSize - 1) {
          tiles.add(bonfire.Tile(
            x: px, y: py, width: tileSize, height: tileSize,
            sprite: bonfire.TileSprite(path: wallImage), 
            collisions: [
              RectangleHitbox(size: Vector2(tileSize, tileSize), isSolid: true)
            ],
          ));
        } 
        // INTERIOR = SUELO (Usando imagen del Player para probar)
        else {
          tiles.add(bonfire.Tile(
            x: px, y: py, width: tileSize, height: tileSize,
            sprite: bonfire.TileSprite(path: debugImage),
          ));
        }
      }
    }

    print("✅ Mapa generado: ${tiles.length} losetas.");

    // 2. CREAR MAPA
    _map = WorldMap([
      Layer(id: 0, tiles: tiles),
    ]);

    // 3. JUGADOR (En el centro 5,5)
    Vector2 spawnPos = Vector2(5 * tileSize, 5 * tileSize);
    _player = GrimorioPlayer(
      position: spawnPos,
      characterClass: 'bettle',
    );

    // 4. ALGUNOS OBJETOS
    // Ponemos un Boss en la 3,3 para ver si se carga
    _decorations.add(InteractiveStructure(
      position: Vector2(3 * tileSize, 3 * tileSize),
      spritePath: 'maps/biome_forest/boss.png',
      type: 'boss',
      onInteract: (_) {},
    ));

    setState(() {
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[800], // Fondo gris para contrastar
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                BonfireWidget(
                  map: _map,
                  player: _player,
                  components: _decorations,
                  
                  // 🟢 DEBUG VISUAL ACTIVADO
                  // Verás cajas rojas en los muros y cajas del jugador
                  showCollisionArea: true, 
                  
                  backgroundColor: const Color(0xFFFDF5E6), // Color Crema
                  cameraConfig: CameraConfig(
                    zoom: 1.5,
                    moveOnlyMapArea: true, // <--- ESTO EVITA QUE TE VAYAS AL INFINITO
                  ),
                  onReady: (game) {
                    game.camera.moveToPlayerAnimated(zoom: 1.5);
                  },
                ),
                // Cruceta
                Positioned(
                  bottom: 40, left: 40,
                  child: RetroDpad(
                    onDirectionChanged: (dir) => _player.moveFromUi(dir),
                    onReleased: () => _player.stopMoveFromUi(),
                  ),
                ),
                // Botón Reload
                Positioned(
                  top: 40, right: 20,
                  child: FloatingActionButton.small(
                    onPressed: () {
                      setState(() => _loading = true);
                      _generateMapAndPlayer();
                    },
                    child: const Icon(Icons.refresh),
                  ),
                )
              ],
            ),
    );
  }
}