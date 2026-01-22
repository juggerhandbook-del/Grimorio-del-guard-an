import 'dart:async';
import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// --- IMPORTS DEL PROYECTO ---
import '../../../data/services/map_event_service.dart';
import '../../combat/combat_overlay.dart';
import '../components/enemy_npc.dart'; 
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
  StreamSubscription? _mapEventSubscription;

  bool _isLoading = true;
  List<List<String>> _matrix = [];
  Set<String> _unlockedTiles = {};
  late Vector2 _heroSpawn;
  String _playerClass = 'wolf';
  
  final String _biomePath = 'maps/biome_forest';
  bool _isExplorationMode = false; 

  @override
  void initState() {
    super.initState();
    _loadData();
    _initMapEventListener();
  }

  @override
  void dispose() {
    _mapEventSubscription?.cancel();
    super.dispose();
  }

  // --- ESCUCHA DE EVENTOS (COMBATE) ---
  void _initMapEventListener() {
    _mapEventSubscription = MapEventService.instance.eventStream.listen((event) {
      if (event is StartCombatEvent) {
        _handleCombatStart(event);
      }
    });
  }

  // --- LÓGICA DE FIN DE COMBATE Y RESET DEL BOSS ---
  void _handleCombatStart(StartCombatEvent event) {
    _gameController?.pauseEngine();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CombatOverlay(enemy: event.enemy),
    ).then((victory) async { // Hacemos el callback async para usar await
      if (!mounted) return;
      
      _gameController?.resumeEngine();

      if (victory == true) {
        // 1. Mensaje de Victoria General
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("¡Victoria! Has ganado ${event.enemy.xpReward} XP."),
            backgroundColor: const Color(0xFF2E7D32),
          ),
        );

        // 2. Lógica ESPECÍFICA DEL BOSS
        if (event.enemy.isBoss) {
          // Pausa dramática
          await Future.delayed(const Duration(seconds: 2));
          
          if (!mounted) return;
          
          // Feedback visual antes del reset
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("👹 EL JEFE HA CAÍDO. EL MUNDO SE REESCRIBE..."),
              backgroundColor: Colors.black,
              duration: Duration(seconds: 3),
            ),
          );

          // Esperamos a que el usuario lea y REGENERAMOS EL MAPA
          await Future.delayed(const Duration(seconds: 3));
          _regenerateMap(); 
        }

      } else {
        // Derrota / Huida
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Has huido..."),
            backgroundColor: Color(0xFF5D4037),
          ),
        );
      }
    });
  }

  // --- CARGA DE DATOS ---
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      if (mounted) {
        final provider = context.read<GameProvider>();
        String rawName = provider.character?.totemClass ?? 'Lobo';
        _playerClass = _mapClassNameToFolder(rawName);
      }
      
      _matrix = await _mapRepository.generateMapMatrix();
      _unlockedTiles = await _mapRepository.loadUnlockedTiles();
      _findHeroSpawn();
      
    } catch (e) {
      debugPrint("ERROR CARGANDO DATOS DEL MAPA: $e");
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _regenerateMap() async {
    setState(() => _isLoading = true);
    await _mapRepository.resetMapData(); 
    // Cambiar la Key fuerza a Flutter a destruir y recrear el BonfireWidget
    setState(() => _gameKey = UniqueKey());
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
    if (!foundSpawn) _heroSpawn = Vector2(10 * 32.0, 10 * 32.0);
  }

  // --- TRUCO: AÑADIR ORBES ---
  void _cheatAddOrbs() {
    final provider = context.read<GameProvider>();
    if (provider.character != null) {
      provider.character!.orbs += 200;
      provider.notifyListeners(); 
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🧪 TRUCO: +200 Orbes añadidos"), backgroundColor: Colors.purple),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          backgroundColor: Color(0xFF5D4037),
          body: Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37))));
    }

    final orbs = context.select<GameProvider, int>((p) => p.character?.orbs ?? 0);

    // Construcción segura de componentes
    List<GameComponent> allComponents = [];
    try {
      allComponents = [
        ..._buildFloor(),
        ..._buildObjectsAndEnemies(),
        ..._buildMapBorders()
      ];
    } catch (e) {
      debugPrint("ERROR CONSTRUYENDO COMPONENTES: $e");
    }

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
            cameraConfig: CameraConfig(zoom: 1.0, moveOnlyMapArea: false, speed: 2.0),
            backgroundColor: const Color(0xFF5D4037),
            onReady: (game) => _gameController = game,
          ),
          
          // UI: ORBES
          Positioned(
            top: 40, left: 20,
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

          // UI: REGENERAR MANUAL (Opcional, lo mantengo por si acaso)
          Positioned(
            top: 40, right: 20,
            child: _buildCircleBtn(Icons.refresh, Colors.yellow, _regenerateMap),
          ),

          // UI: BOTÓN DE TRUCOS
          Positioned(
            top: 40, 
            left: 0, 
            right: 0, 
            child: Center(
              child: ElevatedButton.icon(
                onPressed: _cheatAddOrbs,
                icon: const Icon(Icons.science, size: 16),
                label: const Text("+200 ORBES"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
                ),
              ),
            ),
          ),

          // UI: MODO EXPLORACIÓN
          if (_isExplorationMode)
            Positioned(
              top: 100, left: 0, right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blueAccent.withOpacity(0.5))
                  ),
                  child: const Text("MODO EXPLORACIÓN ACTIVO", style: TextStyle(color: Colors.white, fontSize: 14)),
                ),
              ),
            ),

          // UI: CONTROLES
          Positioned(
            bottom: 40, left: 20,
            child: RetroDpad(
              onDirectionChanged: _onDpadMove,
              onReleased: _onDpadRelease,
              isExplorationActive: _isExplorationMode,
              onExplorationToggle: () => setState(() => _isExplorationMode = !_isExplorationMode),
              onActionAPressed: () => debugPrint("A"),
              onActionBPressed: () => debugPrint("B"),
            ),
          ),
        ],
      ),
    );
  }

  bool _tryUnlockFog(int x, int y) {
    if (!_isExplorationMode) return false; 
    final provider = context.read<GameProvider>();
    if (provider.spendOrbs(1)) {
      _mapRepository.unlockTile(x, y); 
      _unlockedTiles.add('$x,$y'); 
      return true; 
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("¡Necesitas más Orbes!"), backgroundColor: Colors.red)
      );
      return false; 
    }
  }

  // --- CONSTRUCCIÓN DEL MAPA ---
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

        // 1. NIEBLA
        if (!_unlockedTiles.contains('$x,$y') && type != MapRepository.tHeroStart) {
          components.add(DenseFogTile(
              position: pos,
              gridX: x,
              gridY: y,
              spritePath: '$_biomePath/fog_dense.png'));
        }

        // 2. DECORACIÓN
        if (type == MapRepository.tDecoration) {
          String decoImg = (x % 2 == 0) ? 'deco_tree.png' : 'deco_rock.png';
          components.add(ObstacleDecoration(
            position: pos, 
            spritePath: '$_biomePath/$decoImg'
          ));
        } 
        
        // 3. ENEMIGOS
        else if (type == MapRepository.tEnemyStart) {
          String enemyFile = 'ink_slime.png';
          if (enemyCounter % 3 == 1) enemyFile = 'time_imp.png';
          if (enemyCounter % 3 == 2) enemyFile = 'living_fog_idle.png';
          
          components.add(EnemyNpc(
            pos, 
            spritePath: '$_biomePath/enemies/$enemyFile'
          ));
          enemyCounter++;
        } 
        
        // 4. BOSS
        else if (type == MapRepository.tBossStart) {
           components.add(EnemyNpc(
             pos,
             spritePath: '$_biomePath/enemies/boss_idle.png'
           ));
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