import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';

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
  final List<GameComponent> _decorations = []; // final añadido

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  Future<void> _initGame() async {
    MapData mapData = MapGenerator.generateMapData(null); 
    
    var bonfireAssets = await MapGenerator.buildBonfireComponents(mapData);
    _map = bonfireAssets['map'];
    Vector2 spawnPos = bonfireAssets['playerSpawn'];
    
    // Aquí podrías leer la clase desde tu provider
    final charClass = 'wolf'; 
    _player = GrimorioPlayer(position: spawnPos, characterClass: charClass);

    for (int y = 0; y < MapGenerator.gridSize; y++) {
      for (int x = 0; x < MapGenerator.gridSize; x++) {
        String type = mapData.grid[y][x];
        Vector2 pos = Vector2(x * 32.0, y * 32.0);
        
        if (type == 'enemy') {
          // Usamos la nueva clase renombrada
          _decorations.add(GrimorioEnemy(position: pos));
        } else if (['tavern', 'dungeon', 'boss'].contains(type)) {
          _decorations.add(InteractiveStructure(
            position: pos,
            spritePath: 'maps/default/$type.png',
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
    // Reemplaza con logger real en producción
    debugPrint("Interactuando con: $type");
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          BonfireWidget(
            map: _map,
            player: _player,
            components: _decorations,
            cameraConfig: CameraConfig(
              zoom: 2.0,
              moveOnlyMapArea: true,
              speed: 2.0, // Controla la suavidad del seguimiento
            ),
            backgroundColor: const Color(0xFF151515),
            // No pasamos 'joystick' porque usamos nuestra UI personalizada
            onReady: (game) {
               // Mapa cargado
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

          // CONTROLES (Cruceta)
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
        color: Colors.black.withOpacity(0.7), // Si te da error, usa .withValues(alpha: 0.7)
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