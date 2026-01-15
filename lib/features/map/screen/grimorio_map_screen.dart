import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/repositories/map_repository.dart';
import '../../../logic/game_provider.dart';
import '../components/game_components.dart';
import '../widgets/retro_dpad.dart';

class GrimorioWorldMap extends WorldMap {
  GrimorioWorldMap() : super([]);

  @override
  Vector2 getMapSize() {
    return Vector2(MapRepository.mapSize * 32.0, MapRepository.mapSize * 32.0);
  }
}

class GrimorioMapScreen extends StatefulWidget {
  const GrimorioMapScreen({super.key});

  @override
  State<GrimorioMapScreen> createState() => _GrimorioMapScreenState();
}

class _GrimorioMapScreenState extends State<GrimorioMapScreen> {
  final MapRepository _mapRepository = MapRepository();
  BonfireGameInterface? _gameController;
  Key _gameKey = UniqueKey();

  bool _isLoading = true;
  List<List<String>> _matrix = [];
  Set<String> _unlockedTiles = {};
  late Vector2 _heroSpawn;
  String _playerClass = 'wolf';
  final String _biomePath = 'maps/biome_forest';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({int? seed}) async {
    setState(() => _isLoading = true);

    if (mounted) {
      try {
        final provider = context.read<GameProvider>();
        String rawName = 'Escarabajo';
        if (provider.character != null) {
          try {
            rawName = (provider.character as dynamic).characterClass;
          } catch (e) {
            try {
              rawName = (provider.character as dynamic).heroClass;
            } catch (e2) {
              debugPrint('Could not determine character class: $e2');
            }
          }
        }
        _playerClass = _mapClassNameToFolder(rawName);
      } catch (e) {
        debugPrint("Error loading provider character: $e");
      }
    }

    _matrix = await _mapRepository.generateMapMatrix(seed: seed);
    _unlockedTiles = await _mapRepository.loadUnlockedTiles();
    _findHeroSpawn();

    if (mounted) setState(() => _isLoading = false);
  }

  void _findHeroSpawn() {
    bool foundSpawn = false;
    for (int y = 0; y < _matrix.length; y++) {
      for (int x = 0; x < _matrix[y].length; x++) {
        if (_matrix[y][x] == MapRepository.tHeroStart) {
          _heroSpawn = Vector2(x * 32.0, y * 32.0);
          foundSpawn = true;
          break;
        }
      }
      if (foundSpawn) break;
    }
    if (!foundSpawn) _heroSpawn = Vector2(160, 160);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          backgroundColor: Color(0xFF5D4037),
          body: Center(child: CircularProgressIndicator()));
    }

    List<GameComponent> allComponents = [
      ..._buildFloor(),
      ..._buildObjectsAndEnemies(),
      ..._buildMapBorders()
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF5D4037),
      body: Stack(
        children: [
          BonfireWidget(
            key: _gameKey,
            map: GrimorioWorldMap(),
            components: allComponents,
            player:
                TotemPlayer(position: _heroSpawn, characterClass: _playerClass),
            cameraConfig:
                CameraConfig(zoom: 1.4, moveOnlyMapArea: true, speed: 2.0),
            backgroundColor: const Color(0xFF5D4037),
            onReady: (game) => _gameController = game,
          ),
          Positioned(
            bottom: 40,
            left: 20,
            child: RetroDpad(
              onDirectionChanged: _onDpadMove,
              onReleased: _onDpadRelease,
              // CORRECCIÓN 1: Se añade el parámetro requerido
              onActionBPressed: () {
                debugPrint("Acción B presionada");
                // Aquí puedes llamar a una acción de ataque si lo deseas
              },
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: Row(
              children: [
                _buildCircleBtn(Icons.refresh, Colors.yellow, _regenerateMap),
                const SizedBox(width: 10),
                _buildCircleBtn(
                    Icons.close, Colors.white, () => Navigator.pop(context)),
              ],
            ),
          )
        ],
      ),
    );
  }

  List<GameComponent> _buildFloor() {
    List<GameComponent> floors = [];
    for (int y = 0; y < _matrix.length; y++) {
      for (int x = 0; x < _matrix[y].length; x++) {
        final type = _matrix[y][x];
        String imgName = 'floor_grass.png';

        switch (type) {
          case MapRepository.tDungeon:
            imgName = 'floor_dungeon.png';
            break;
          case MapRepository.tTavern:
            imgName = 'floor_tavern.png';
            break;
          case MapRepository.tBossStart:
            imgName = 'floor_boss.png';
            break;
          case MapRepository.tHeroStart:
            imgName = 'floor_start.png';
            break;
          case MapRepository.tEnemyStart:
            imgName = 'floor_enemy.png';
            break;
        }

        floors.add(FloorTile(
          spritePath: '$_biomePath/$imgName',
          position: Vector2(x * 32.0, y * 32.0),
        ));
      }
    }
    return floors;
  }

  List<GameComponent> _buildObjectsAndEnemies() {
    List<GameComponent> components = [];
    int enemyCounter = 0;

    for (int y = 0; y < _matrix.length; y++) {
      for (int x = 0; x < _matrix[y].length; x++) {
        final type = _matrix[y][x];
        final pos = Vector2(x * 32.0, y * 32.0);

        // CORRECCIÓN: String interpolation arreglada para la niebla
        if (!_unlockedTiles.contains('$x,$y') &&
            type != MapRepository.tHeroStart) {
          components.add(DenseFogTile(
              position: pos,
              gridX: x,
              gridY: y,
              onUnlock: _handleUnlockFog,
              spritePath: '$_biomePath/fog_dense.png'));
        }

        if (type == MapRepository.tDecoration) {
          String decoImg = (x % 2 == 0) ? 'deco_tree.png' : 'deco_rock.png';
          components.add(ObstacleDecoration(
              position: pos, spritePath: '$_biomePath/$decoImg'));
        } else if (type == MapRepository.tEnemyStart) {
          String enemyFile = 'ink_slime.png';
          if (enemyCounter >= 2 && enemyCounter < 4) enemyFile = 'time_imp.png';
          if (enemyCounter >= 4) enemyFile = 'living_fog_idle.png';
          components.add(GrimorioEnemy(
              position: pos, spritePath: '$_biomePath/enemies/$enemyFile'));
          enemyCounter++;
        } else if (type == MapRepository.tBossStart) {
          components.add(GrimorioEnemy(
              position: pos,
              spritePath: '$_biomePath/enemies/boss_idle.png',
              isBoss: true));
        }
      }
    }
    return components;
  }

  List<GameComponent> _buildMapBorders() {
    const double mapSize = MapRepository.mapSize * 32.0;
    const double thickness = 32.0;
    return [
      MapBorder(
          position: Vector2(0, -thickness), size: Vector2(mapSize, thickness)),
      MapBorder(
          position: Vector2(0, mapSize), size: Vector2(mapSize, thickness)),
      MapBorder(
          position: Vector2(-thickness, 0), size: Vector2(thickness, mapSize)),
      MapBorder(
          position: Vector2(mapSize, 0), size: Vector2(thickness, mapSize)),
    ];
  }

  void _handleUnlockFog(int x, int y) {
    _mapRepository.unlockTile(x, y);

    // CORRECCIÓN: Strings arreglados para usar variables x e y correctamente
    setState(() {
      _unlockedTiles.add('$x,$y');
      _unlockedTiles.add('${x + 1},$y');
      _unlockedTiles.add('${x - 1},$y');
      _unlockedTiles.add('$x,${y + 1}');
      _unlockedTiles.add('$x,${y - 1}');
    });
  }

  void _regenerateMap() {
    setState(() => _gameKey = UniqueKey());
    _loadData();
  }

  // CORRECCIÓN 2: Uso de llaves {} en los if
  String _mapClassNameToFolder(String? uiName) {
    if (uiName == null) return 'wolf';
    String clean = uiName.toLowerCase().trim();
    
    if (clean.contains('escarabajo') || clean.contains('bettle')) {
      return 'bettle';
    }
    if (clean.contains('lobo') || clean.contains('wolf')) {
      return 'wolf';
    }
    if (clean.contains('oso') || clean.contains('bear')) {
      return 'bear';
    }
    if (clean.contains('buho') || clean.contains('owl')) {
      return 'owl';
    }
    return 'wolf';
  }

  void _onDpadMove(JoystickMoveDirectional direction) {
    (_gameController?.player as SimplePlayer?)?.onJoystickChangeDirectional(
        JoystickDirectionalEvent(
            directional: direction, intensity: 1.0, radAngle: 0.0));
  }

  void _onDpadRelease() {
    (_gameController?.player as SimplePlayer?)?.onJoystickChangeDirectional(
        JoystickDirectionalEvent(
            directional: JoystickMoveDirectional.IDLE, intensity: 0.0));
  }

  Widget _buildCircleBtn(IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration:
          const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
      child: IconButton(icon: Icon(icon, color: color), onPressed: onTap),
    );
  }
}