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

  // Estado del Toggle de Exploración
  bool _isExplorationMode = false; 

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    if (mounted) {
      try {
        final provider = context.read<GameProvider>();
        String rawName = 'Lobo';
        if (provider.character != null) {
          rawName = provider.character!.totemClass;
        }
        _playerClass = _mapClassNameToFolder(rawName);
      } catch (e) {
        debugPrint("Error loading provider character: $e");
      }
    }

    _matrix = await _mapRepository.generateMapMatrix();
    _unlockedTiles = await _mapRepository.loadUnlockedTiles();
    _findHeroSpawn();

    if (mounted) setState(() => _isLoading = false);
  }

  // --- LÓGICA DE REGENERACIÓN ---
  Future<void> _regenerateMap() async {
    setState(() => _isLoading = true);
    // 1. Borramos la semilla y la niebla guardada
    await _mapRepository.resetMapData(); 
    // 2. Forzamos un rebuild del BonfireWidget
    setState(() => _gameKey = UniqueKey());
    // 3. Cargamos datos nuevos (generará nueva semilla)
    await _loadData();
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
          body: Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37))));
    }

    final orbs = context.select<GameProvider, int>((p) => p.character?.orbs ?? 0);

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
            player: TotemPlayer(
              position: _heroSpawn, 
              characterClass: _playerClass,
              onTryUnlockFog: _tryUnlockFog,
            ),
            cameraConfig: CameraConfig(zoom: 1.4, moveOnlyMapArea: true, speed: 2.0),
            backgroundColor: const Color(0xFF5D4037),
            onReady: (game) => _gameController = game,
          ),
          
          // --- UI SUPERIOR IZQUIERDA (ORBES) ---
          Positioned(
            top: 40,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD4AF37))
              ),
              child: Row(
                children: [
                   const Icon(Icons.circle, color: Colors.blueAccent, size: 16),
                   const SizedBox(width: 8),
                   Text("Orbes: $orbs", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),

          // --- UI SUPERIOR DERECHA (REGENERAR MAPA) ---
          Positioned(
            top: 40,
            right: 20,
            child: _buildCircleBtn(
              Icons.refresh, // Icono de recargar
              Colors.yellow, 
              _regenerateMap // Llama a la función de regenerar
            ),
          ),

          // --- INDICADOR VISUAL DE MODO EXPLORACIÓN ---
          if (_isExplorationMode)
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blueAccent.withOpacity(0.5))
                  ),
                  child: const Text(
                    "MODO EXPLORACIÓN ACTIVO",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),

          // --- CONTROLES ---
          Positioned(
            bottom: 40,
            left: 20,
            child: RetroDpad(
              onDirectionChanged: _onDpadMove,
              onReleased: _onDpadRelease,
              // Pasamos el estado y el callback del Toggle
              isExplorationActive: _isExplorationMode,
              onExplorationToggle: () {
                setState(() {
                  _isExplorationMode = !_isExplorationMode;
                });
              },
              // Botones A y B libres para el futuro
              onActionAPressed: () => debugPrint("Botón A presionado (Libre)"),
              onActionBPressed: () => debugPrint("Botón B presionado (Libre)"),
            ),
          ),
        ],
      ),
    );
  }

  bool _tryUnlockFog(int x, int y) {
    // Solo desbloquea si el modo Toggle está activo
    if (!_isExplorationMode) return false; 

    final provider = context.read<GameProvider>();
    const int cost = 1; 

    if (provider.spendOrbs(cost)) {
      _mapRepository.unlockTile(x, y); 
      _unlockedTiles.add('$x,$y'); 
      return true; 
    } else {
      // Feedback opcional: Sin orbes
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("¡Necesitas más Orbes para disipar la niebla!"),
          duration: Duration(milliseconds: 500),
          backgroundColor: Colors.red,
        )
      );
      return false; 
    }
  }

  List<GameComponent> _buildFloor() {
    List<GameComponent> floors = [];
    for (int y = 0; y < _matrix.length; y++) {
      for (int x = 0; x < _matrix[y].length; x++) {
        final type = _matrix[y][x];
        String imgName = 'floor_grass.png';
        switch (type) {
          case MapRepository.tDungeon: imgName = 'floor_dungeon.png'; break;
          case MapRepository.tTavern: imgName = 'floor_tavern.png'; break;
          case MapRepository.tBossStart: imgName = 'floor_boss.png'; break;
          case MapRepository.tHeroStart: imgName = 'floor_start.png'; break;
          case MapRepository.tEnemyStart: imgName = 'floor_enemy.png'; break;
        }
        floors.add(FloorTile(spritePath: '$_biomePath/$imgName', position: Vector2(x * 32.0, y * 32.0)));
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

        if (!_unlockedTiles.contains('$x,$y') && type != MapRepository.tHeroStart) {
          components.add(DenseFogTile(
              position: pos,
              gridX: x,
              gridY: y,
              spritePath: '$_biomePath/fog_dense.png'));
        }

        if (type == MapRepository.tDecoration) {
          String decoImg = (x % 2 == 0) ? 'deco_tree.png' : 'deco_rock.png';
          components.add(ObstacleDecoration(position: pos, spritePath: '$_biomePath/$decoImg'));
        } else if (type == MapRepository.tEnemyStart) {
          String enemyFile = 'ink_slime.png';
          if (enemyCounter >= 2 && enemyCounter < 4) enemyFile = 'time_imp.png';
          if (enemyCounter >= 4) enemyFile = 'living_fog_idle.png';
          components.add(GrimorioEnemy(position: pos, spritePath: '$_biomePath/enemies/$enemyFile'));
          enemyCounter++;
        } else if (type == MapRepository.tBossStart) {
          components.add(GrimorioEnemy(position: pos, spritePath: '$_biomePath/enemies/boss_idle.png', isBoss: true));
        }
      }
    }
    return components;
  }

  List<GameComponent> _buildMapBorders() {
    const double mapSize = MapRepository.mapSize * 32.0;
    const double thickness = 32.0;
    return [
      MapBorder(position: Vector2(0, -thickness), size: Vector2(mapSize, thickness)),
      MapBorder(position: Vector2(0, mapSize), size: Vector2(mapSize, thickness)),
      MapBorder(position: Vector2(-thickness, 0), size: Vector2(thickness, mapSize)),
      MapBorder(position: Vector2(mapSize, 0), size: Vector2(thickness, mapSize)),
    ];
  }

  String _mapClassNameToFolder(String? uiName) {
    if (uiName == null) return 'wolf';
    String clean = uiName.toLowerCase().trim();
    if (clean.contains('escarabajo')) return 'bettle';
    if (clean.contains('lobo')) return 'wolf';
    if (clean.contains('oso')) return 'bear';
    if (clean.contains('buho') || clean.contains('búho')) return 'owl';
    return 'wolf';
  }

  void _onDpadMove(JoystickMoveDirectional direction) {
    (_gameController?.player as SimplePlayer?)?.onJoystickChangeDirectional(
        JoystickDirectionalEvent(directional: direction, intensity: 1.0, radAngle: 0.0));
  }

  void _onDpadRelease() {
    (_gameController?.player as SimplePlayer?)?.onJoystickChangeDirectional(
        JoystickDirectionalEvent(directional: JoystickMoveDirectional.IDLE, intensity: 0.0));
  }

  Widget _buildCircleBtn(IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
      child: IconButton(icon: Icon(icon, color: color), onPressed: onTap),
    );
  }
}