import 'dart:async' as async; // [CORRECCIÓN] Usamos un prefijo para evitar conflictos con Bonfire
import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/character_model.dart';
import '../../logic/game_provider.dart';

class GameMapScreen extends StatefulWidget {
  final VoidCallback onBossEncounter;
  final VoidCallback onResetMap;
  final List<List<String>> mapGrid;

  const GameMapScreen({
    super.key,
    required this.onBossEncounter,
    required this.onResetMap,
    required this.mapGrid,
  });

  @override
  State<GameMapScreen> createState() => _GameMapScreenState();
}

class _GameMapScreenState extends State<GameMapScreen> {
  late HeroPlayer _myPlayer;
  bool _initialized = false;
  
  // [CORRECCIÓN] Usamos 'async.Timer' explícitamente
  async.Timer? _saveTimer; 

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    if (!_initialized) {
      final character = context.read<GameProvider>().character;
      const double tileSize = 32.0;

      _myPlayer = HeroPlayer(
        position: Vector2(
          character.savedCol * tileSize,
          character.savedRow * tileSize,
        ),
        characterStats: character,
        onPositionChanged: (row, col) {
           // 1. Actualizamos solo en memoria (rápido)
           // Ahora esto funcionará porque actualizamos GameProvider
           context.read<GameProvider>().updatePosition(row, col, saveToDisk: false);
           
           // 2. Reiniciamos el temporizador
           if (_saveTimer?.isActive ?? false) _saveTimer!.cancel();
           
           // 3. Guardamos en disco solo si se detiene por 1 segundo
           // [CORRECCIÓN] Usamos async.Timer
           _saveTimer = async.Timer(const Duration(seconds: 1), () {
             context.read<GameProvider>().saveGame();
           });
        },
      );
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _saveTimer?.cancel(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double tileSize = 32.0;
    List<GameComponent> components = _buildGameComponents(tileSize);
    components.add(GlobalMapLayer(tileSize: tileSize, mapGrid: widget.mapGrid));

    final character = context.watch<GameProvider>().character;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          BonfireWidget(
            map: WorldMap([]),
            components: components,
            player: _myPlayer,
            cameraConfig: CameraConfig(zoom: 2.0, moveOnlyMapArea: false),
            backgroundColor: const Color(0xFF151515),
            showCollisionArea: false,
          ),
          _buildInteractiveGameBoyOverlay(context, _myPlayer, character),
        ],
      ),
    );
  }

  List<GameComponent> _buildGameComponents(double tileSize) {
    List<GameComponent> components = [];
    for (int i = 0; i < widget.mapGrid.length; i++) {
      for (int j = 0; j < widget.mapGrid[i].length; j++) {
        String type = widget.mapGrid[i][j];
        Vector2 pos = Vector2(j * tileSize, i * tileSize);
        Vector2 size = Vector2.all(tileSize);

        if (type == 'wall') {
          components.add(SolidImageTile(imagePath: 'wall.png', position: pos, size: size));
        } else if (type == 'boss') {
          components.add(BossSensor(position: pos, size: size, onPlayerTouch: widget.onBossEncounter));
        } else if (type == 'enemy') {
          components.add(ObjectImageTile(imagePath: 'enemy1.png', position: pos, size: size));
        } else if (type == 'tavern') {
          components.add(ObjectImageTile(imagePath: 'tavern.png', position: pos, size: size));
        } else if (type == 'dungeon') {
          components.add(ObjectImageTile(imagePath: 'dungeon.png', position: pos, size: size));
        }
      }
    }
    return components;
  }

  Widget _buildInteractiveGameBoyOverlay(BuildContext context, HeroPlayer player, Character character) {
    return Column(
      children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatusChip(Icons.favorite, Colors.red, "${character.hp}"),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onResetMap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.red[900],
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: Colors.white),
                      ),
                      child: const Text("RESET", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        Container(
          height: 280,
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFF2C2C2C),
            border: Border(top: BorderSide(color: Color(0xFF5D4037), width: 4)),
          ),
          child: Stack(
            alignment: Alignment.bottomLeft,
            children: [
               Positioned(
                bottom: 60, left: 40,
                child: SizedBox(
                  width: 180, height: 180,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(width: 150, height: 50, color: Colors.black),
                      Container(width: 50, height: 150, color: Colors.black),
                      Positioned(top: 0, child: _buildDpadButton(icon: Icons.arrow_drop_up, onDown: () => player.setDirection(0, -1), onUp: () => player.stopManualMove())),
                      Positioned(bottom: 0, child: _buildDpadButton(icon: Icons.arrow_drop_down, onDown: () => player.setDirection(0, 1), onUp: () => player.stopManualMove())),
                      Positioned(left: 0, child: _buildDpadButton(icon: Icons.arrow_left, onDown: () => player.setDirection(-1, 0), onUp: () => player.stopManualMove())),
                      Positioned(right: 0, child: _buildDpadButton(icon: Icons.arrow_right, onDown: () => player.setDirection(1, 0), onUp: () => player.stopManualMove())),
                      Container(width: 30, height: 30, decoration: BoxDecoration(color: const Color(0xFF111111), borderRadius: BorderRadius.circular(15))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDpadButton({required IconData icon, required VoidCallback onDown, required VoidCallback onUp}) {
    return GestureDetector(
      onTapDown: (_) => onDown(),
      onTapUp: (_) => onUp(),
      onTapCancel: () => onUp(),
      child: Container(width: 60, height: 60, color: Colors.transparent, child: Icon(icon, color: Colors.white24, size: 30)),
    );
  }

  Widget _buildStatusChip(IconData icon, Color color, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white24)),
      child: Row(children: [Icon(icon, color: color, size: 16), const SizedBox(width: 4), Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
    );
  }
}

// ============================================================
// COMPONENTES
// ============================================================

class GlobalMapLayer extends GameComponent {
  final double tileSize;
  final List<List<String>> mapGrid;
  Sprite? _floorSprite;
  Sprite? _startSprite;
  Sprite? _bossSprite;

  GlobalMapLayer({required this.tileSize, required this.mapGrid}) { priority = -100; }
  @override Future<void> onLoad() async {
    _floorSprite = await Sprite.load('floor.png');
    _startSprite = await Sprite.load('start.png');
    _bossSprite = await Sprite.load('boss.png');
    return super.onLoad();
  }
  @override void render(Canvas canvas) {
     if (_floorSprite == null) return;
     for (int i = 0; i < mapGrid.length; i++) {
      for (int j = 0; j < mapGrid[i].length; j++) {
        String type = mapGrid[i][j];
        double x = j * tileSize; double y = i * tileSize;
        _floorSprite!.renderRect(canvas, Rect.fromLTWH(x, y, tileSize, tileSize));
        if (type == 'start') _startSprite!.renderRect(canvas, Rect.fromLTWH(x, y, tileSize, tileSize));
        else if (type == 'boss') _bossSprite!.renderRect(canvas, Rect.fromLTWH(x, y, tileSize, tileSize));
      }
    }
  }
}

class BossSensor extends GameDecoration with Sensor {
  final VoidCallback onPlayerTouch;
  BossSensor({required Vector2 position, required Vector2 size, required this.onPlayerTouch}) : super(position: position, size: size);
  @override Future<void> onLoad() async { add(RectangleHitbox(size: size)); return super.onLoad(); }
  @override void onContact(GameComponent component) { if (component is HeroPlayer) { onPlayerTouch(); removeFromParent(); } }
}

class ObjectImageTile extends GameDecoration {
  final String imagePath;
  ObjectImageTile({required this.imagePath, required Vector2 position, required Vector2 size}) : super(position: position, size: size);
  @override Future<void> onLoad() async { sprite = await Sprite.load(imagePath); return super.onLoad(); }
}

class SolidImageTile extends GameDecoration {
  final String imagePath;
  SolidImageTile({required this.imagePath, required Vector2 position, required Vector2 size}) : super(position: position, size: size);
  @override Future<void> onLoad() async { sprite = await Sprite.load(imagePath); add(RectangleHitbox(size: size, isSolid: true)); return super.onLoad(); }
}

class HeroPlayer extends SimplePlayer with BlockMovementCollision {
  final Character characterStats;
  final Function(int, int) onPositionChanged;
  Vector2 _currentInput = Vector2.zero();

  HeroPlayer({
    required Vector2 position,
    required this.characterStats,
    required this.onPositionChanged,
  }) : super(position: position, size: Vector2.all(32), speed: 150);

  void setDirection(double x, double y) { _currentInput = Vector2(x, y); }
  void stopManualMove() { _currentInput = Vector2.zero(); }

  @override
  Future<void> onLoad() async {
    Sprite heroSprite = await Sprite.load('hero.png');
    animation = SimpleDirectionAnimation(
      idleRight: SpriteAnimation.spriteList([heroSprite], stepTime: 1),
      runRight: SpriteAnimation.spriteList([heroSprite], stepTime: 1),
    );
    add(RectangleHitbox(size: Vector2(20, 20), position: Vector2(6, 6)));
    return super.onLoad();
  }

  @override
  void update(double dt) {
    if (_currentInput != Vector2.zero()) {
      velocity = _currentInput * speed;
    } else {
      velocity = Vector2.zero();
    }
    super.update(dt);

    int col = (position.x / 32).round();
    int row = (position.y / 32).round();
    
    if (col != characterStats.savedCol || row != characterStats.savedRow) {
      characterStats.savedCol = col;
      characterStats.savedRow = row;
      onPositionChanged(row, col);
    }
  }
}