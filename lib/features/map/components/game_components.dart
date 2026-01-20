import 'dart:ui' as ui;
import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart';

// --- JUGADOR (TÓTEM) ---
class TotemPlayer extends SimplePlayer with BlockMovementCollision {
  final String characterClass;
  final bool Function(int x, int y) onTryUnlockFog;

  TotemPlayer({
    required super.position,
    required this.characterClass,
    required this.onTryUnlockFog,
  }) : super(size: Vector2.all(32), speed: 120);

  @override
  int get priority => 1000;

  @override
  Future<void> onLoad() async {
    final String folder = 'characters/$characterClass';
    final String prefix = characterClass;

    try {
      final imgUp = await Sprite.load('$folder/${prefix}_up.png');
      final imgDown = await Sprite.load('$folder/${prefix}_down.png');
      final imgLeft = await Sprite.load('$folder/${prefix}_left.png');
      final imgRight = await Sprite.load('$folder/${prefix}_right.png');

      animation = SimpleDirectionAnimation(
        idleUp: SpriteAnimation.spriteList([imgUp], stepTime: 0.2),
        idleDown: SpriteAnimation.spriteList([imgDown], stepTime: 0.2),
        idleLeft: SpriteAnimation.spriteList([imgLeft], stepTime: 0.2),
        idleRight: SpriteAnimation.spriteList([imgRight], stepTime: 0.2),
        runUp: SpriteAnimation.spriteList([imgUp], stepTime: 0.2),
        runDown: SpriteAnimation.spriteList([imgDown], stepTime: 0.2),
        runLeft: SpriteAnimation.spriteList([imgLeft], stepTime: 0.2),
        runRight: SpriteAnimation.spriteList([imgRight], stepTime: 0.2),
      );
    } catch (e) {
      debugPrint(
          "⚠️ No se encontraron sprites para $characterClass, usando debug.");
      _useDebugSprite(Colors.yellow);
    }

    add(RectangleHitbox(size: Vector2(20, 20), position: Vector2(6, 10)));
    return super.onLoad();
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    // 1. SEGURIDAD MÁXIMA: Si es un Borde del Mapa, SIEMPRE chocamos.
    // Esto evita que te salgas del mapa incluso con la Lupa activada.
    if (other is MapBorder) {
      super.onCollision(intersectionPoints, other);
      return;
    }

    // 2. Lógica de la Niebla (Solo si NO es un borde)
    if (other is DenseFogTile) {
      // Intentamos desbloquear (consume orbe si la lupa está activa)
      bool unlocked = onTryUnlockFog(other.gridX, other.gridY);

      if (unlocked) {
        // Si se desbloqueó con éxito, eliminamos la niebla.
        other.removeFromParent();
        // Y hacemos 'return' para NO llamar a super.onCollision,
        // permitiendo que el jugador atraviese donde estaba la niebla.
        return;
      }
    }

    // 3. Para todo lo demás (Enemigos, Rocas, Niebla no desbloqueada), chocamos normal.
    super.onCollision(intersectionPoints, other);
  }

  void _useDebugSprite(Color color) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 32, 32), Paint()..color = color);
    final img = await recorder.endRecording().toImage(32, 32);
    animation = SimpleDirectionAnimation(
      idleRight: SpriteAnimation.spriteList([Sprite(img)], stepTime: 1),
      runRight: SpriteAnimation.spriteList([Sprite(img)], stepTime: 1),
    );
  }
}

// --- ENEMIGO ---
class GrimorioEnemy extends SimpleEnemy with BlockMovementCollision {
  final String spritePath;
  final bool isBoss;

  GrimorioEnemy(
      {required super.position, required this.spritePath, this.isBoss = false})
      : super(size: isBoss ? Vector2.all(48) : Vector2.all(32));

  @override
  int get priority => 100;

  @override
  Future<void> onLoad() async {
    try {
      var sprite = await Sprite.load(spritePath);
      animation = SimpleDirectionAnimation(
        idleRight: SpriteAnimation.spriteList([sprite], stepTime: 0.2),
        runRight: SpriteAnimation.spriteList([sprite], stepTime: 0.2),
      );
    } catch (e) {
      _useDebugSprite(isBoss ? Colors.purple : Colors.red);
    }
    add(RectangleHitbox(size: size * 0.8, position: size * 0.1));
    return super.onLoad();
  }

  void _useDebugSprite(Color color) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y), Paint()..color = color);
    final img =
        await recorder.endRecording().toImage(size.x.toInt(), size.y.toInt());
    animation = SimpleDirectionAnimation(
      idleRight: SpriteAnimation.spriteList([Sprite(img)], stepTime: 1),
      runRight: SpriteAnimation.spriteList([Sprite(img)], stepTime: 1),
    );
  }
}

// --- SUELO ---
class FloorTile extends GameDecoration {
  final String spritePath;
  FloorTile({required super.position, required this.spritePath})
      : super(size: Vector2.all(32));
  @override
  int get priority => -1000;
  @override
  Future<void> onLoad() async {
    try {
      sprite = await Sprite.load(spritePath);
    } catch (e) {
      _drawDebugTile(Colors.green);
    }
    return super.onLoad();
  }

  void _drawDebugTile(Color color) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(const Rect.fromLTWH(0, 0, 32, 32), paint);
    final img = await recorder.endRecording().toImage(32, 32);
    sprite = Sprite(img);
  }
}

// --- NIEBLA ---
class DenseFogTile extends GameDecoration {
  final int gridX, gridY;
  final String spritePath;

  DenseFogTile({
    required super.position,
    required this.gridX,
    required this.gridY,
    required this.spritePath,
  }) : super(size: Vector2.all(32));

  @override
  int get priority => 2000;

  @override
  Future<void> onLoad() async {
    try {
      sprite = await Sprite.load(spritePath);
    } catch (e) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(const Rect.fromLTWH(0, 0, 32, 32),
          Paint()..color = Colors.grey.withValues(alpha: 0.8));
      final img = await recorder.endRecording().toImage(32, 32);
      sprite = Sprite(img);
    }
    add(RectangleHitbox(size: size, isSolid: true));
    return super.onLoad();
  }
}

// --- OBSTÁCULO ---
class ObstacleDecoration extends GameDecoration {
  final String spritePath;
  ObstacleDecoration({required super.position, required this.spritePath})
      : super(size: Vector2.all(32));
  @override
  Future<void> onLoad() async {
    priority = 500;
    try {
      sprite = await Sprite.load(spritePath);
    } catch (e) {
      debugPrint("⚠️ Obstáculo sin sprite: $spritePath");
    }
    add(RectangleHitbox(
        size: Vector2(24, 24), position: Vector2(4, 4), isSolid: true));
    return super.onLoad();
  }
}

// --- MURO INVISIBLE (MAP BORDER) ---
class MapBorder extends GameDecoration {
  MapBorder({required super.position, required super.size});

  @override
  Future<void> onLoad() async {
    // isSolid: true es CRUCIAL para que BlockMovementCollision lo respete
    add(RectangleHitbox(size: size, isSolid: true));
  }
}
