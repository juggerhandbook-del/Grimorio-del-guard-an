import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';
// Si tienes un provider para guardar la clase, impórtalo aquí:
// import 'package:provider/provider.dart';
// import '../../logic/game_provider.dart';

import '../game/map_generator.dart';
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
  List<GameComponent> _decorations = []; 

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _reloadMap() {
    setState(() {
      _loading = true;
      _decorations.clear();
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      _initGame();
    });
  }

  Future<void> _initGame() async {
    print("🔄 [RELOAD] Generando nuevo mapa...");
    
    MapData mapData = MapGenerator.generateMapData(null); 
    
    var bonfireAssets = await MapGenerator.buildBonfireComponents(mapData);
    _map = bonfireAssets['map'];
    Vector2 spawnPos = bonfireAssets['playerSpawn'];
    
    // === CAMBIO IMPORTANTE AQUÍ ===
    // Antes estaba 'wolf'. Lo cambiamos a 'bettle' para que coincida con tu carpeta.
    // Si usas GameProvider, descomenta la siguiente línea:
    // final charClass = context.read<GameProvider>().character.classType; 
    final charClass = 'bettle'; 
    
    print("🐞 [DEBUG] Cargando personaje clase: $charClass en $spawnPos");

    _player = GrimorioPlayer(position: spawnPos, characterClass: charClass);

    for (int y = 0; y < MapGenerator.gridSize; y++) {
      for (int x = 0; x < MapGenerator.gridSize; x++) {
        String type = mapData.grid[y][x];
        Vector2 pos = Vector2(x * 32.0, y * 32.0);
        
        if (type == 'enemy') {
          _decorations.add(GrimorioEnemy(position: pos));
        } else if (['tavern', 'dungeon', 'boss'].contains(type)) {
          _decorations.add(InteractiveStructure(
            position: pos,
            spritePath: 'maps/biome_forest/$type.png',
            type: type,
            onInteract: _handleInteraction,
          ));
        }
      }
    }

    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  void _handleInteraction(String type) {
    debugPrint("Interactuando con: $type");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Has encontrado: $type")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // === FONDO DE DIAGNÓSTICO ===
      // Si ves este AZUL, es que el mapa (Suelo) no se está dibujando.
      backgroundColor: Colors.blueAccent, 
      
      floatingActionButton: FloatingActionButton(
        onPressed: _loading ? null : _reloadMap,
        backgroundColor: const Color(0xFF5D4037), 
        child: _loading 
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.refresh, color: Color(0xFFD4AF37)), 
      ),
      
      body: _loading 
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Color(0xFFD4AF37)),
                SizedBox(height: 20),
                Text("Generando Mundo...", style: TextStyle(color: Colors.white)),
              ],
            ),
          )
        : Stack(
            children: [
              BonfireWidget(
                map: _map,
                player: _player,
                components: _decorations,
                
                // === DEBUG VISUAL ===
                // True = Ver cajas verdes/rojas (para comprobar que el objeto existe aunque la imagen falle)
                showCollisionArea: true, 
                
                cameraConfig: CameraConfig(
                  zoom: 1.5,
                  moveOnlyMapArea: false, 
                  speed: 2.0, 
                ),
                
                // === FONDO TRANSPARENTE ===
                // Esto permite ver el AZUL del Scaffold si el mapa falla.
                backgroundColor: Colors.transparent,
                
                onReady: (game) {
                   game.camera.moveToPlayerAnimated(zoom: 1.5);
                },
              ),

              // HUD SUPERIOR
              Positioned(
                top: 40, left: 20, right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatBadge(Icons.favorite, Colors.red, "100 HP"),
                    _buildStatBadge(Icons.star, Colors.amber, "Lvl 5"),
                  ],
                ),
              ),

              // CONTROLES
              Positioned(
                bottom: 40, left: 40,
                child: RetroDpad(
                  onDirectionChanged: (dir) => _player.moveFromUi(dir),
                  onReleased: () => _player.stopMoveFromUi(),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildStatBadge(IconData icon, Color color, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4AF37)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: Colors.white, fontFamily: 'Cinzel', fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}