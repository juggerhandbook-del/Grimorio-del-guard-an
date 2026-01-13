import 'dart:math';
import 'package:bonfire/bonfire.dart';
import 'package:flutter/material.dart' hide Layer; // Ocultamos Layer de Material

// IMPORTACIÓN EXPLÍCITA DE LA CLASE LAYER DE BONFIRE
import 'package:bonfire/map/base/layer.dart'; 

class MapData {
  final int seed;
  final List<List<String>> grid;

  MapData({required this.seed, required this.grid});

  Map<String, dynamic> toJson() => {'seed': seed, 'grid': grid};
  
  factory MapData.fromJson(Map<String, dynamic> json) {
    var gridList = (json['grid'] as List).map((row) => List<String>.from(row)).toList();
    return MapData(seed: json['seed'], grid: gridList);
  }
}

class MapGenerator {
  static const int gridSize = 25;
  static const double tileSize = 32.0;

  static MapData generateMapData(int? seed) {
    print("🎲 [DEBUG] Generando matriz lógica del mapa...");
    int finalSeed = seed ?? DateTime.now().millisecondsSinceEpoch;
    Random r = Random(finalSeed);
    
    List<List<String>> grid = List.generate(
      gridSize, 
      (_) => List.generate(gridSize, (_) => 'floor')
    );

    // Muros perimetrales
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (i == 0 || i == gridSize - 1 || j == 0 || j == gridSize - 1) {
          grid[i][j] = 'wall';
        }
      }
    }

    Vector2 getEmptyPos() {
      int x, y;
      do {
        x = r.nextInt(gridSize - 2) + 1;
        y = r.nextInt(gridSize - 2) + 1;
      } while (grid[y][x] != 'floor');
      return Vector2(x.toDouble(), y.toDouble());
    }

    // Generación lógica de posiciones
    Vector2 startPos = getEmptyPos();
    grid[startPos.y.toInt()][startPos.x.toInt()] = 'start';

    Vector2 bossPos = getEmptyPos();
    grid[bossPos.y.toInt()][bossPos.x.toInt()] = 'boss';

    Vector2 tavernPos = getEmptyPos();
    grid[tavernPos.y.toInt()][tavernPos.x.toInt()] = 'tavern';

    Vector2 dungeonPos = getEmptyPos();
    grid[dungeonPos.y.toInt()][dungeonPos.x.toInt()] = 'dungeon';

    int enemyCount = 4 + r.nextInt(2);
    for (int i = 0; i < enemyCount; i++) {
      Vector2 enemyPos = getEmptyPos();
      grid[enemyPos.y.toInt()][enemyPos.x.toInt()] = 'enemy';
    }

    print("✅ [DEBUG] Matriz generada. Seed: $finalSeed");
    return MapData(seed: finalSeed, grid: grid);
  }

  static Future<Map<String, dynamic>> buildBonfireComponents(MapData data) async {
    print("🏗️ [DEBUG] Iniciando construcción visual (Tiles)...");
    
    List<Tile> tiles = [];
    Vector2 playerSpawn = Vector2(32, 32); 

    // RUTA QUE DEBE COINCIDIR CON PUBSPEC.YAML
    const String pathMap = 'maps/biome_forest'; 
    print("📂 [DEBUG] Usando ruta de assets: assets/images/$pathMap");

    int countSuelos = 0;
    int countMuros = 0;
    bool spawnEncontrado = false;

    for (int y = 0; y < gridSize; y++) {
      for (int x = 0; x < gridSize; x++) {
        String type = data.grid[y][x];
        double posX = x * tileSize;
        double posY = y * tileSize;
        
        // --- SUELO (Capa base) ---
        if (type != 'wall') {
          tiles.add(Tile(
            x: posX,
            y: posY,
            width: tileSize,
            height: tileSize,
            sprite: TileSprite(path: '$pathMap/floor.png'),
          ));
          countSuelos++;
        }

        // --- MUROS ---
        if (type == 'wall') {
          tiles.add(Tile(
            x: posX,
            y: posY,
            width: tileSize,
            height: tileSize,
            sprite: TileSprite(path: '$pathMap/wall.png'),
            collisions: [
              RectangleHitbox(
                size: Vector2(tileSize, tileSize), 
              )
            ],
          ));
          countMuros++;
        }

        // --- SPAWN POINT ---
        if (type == 'start') {
          tiles.add(Tile(
            x: posX,
            y: posY,
            width: tileSize,
            height: tileSize,
            sprite: TileSprite(path: '$pathMap/start.png'),
          ));
          playerSpawn = Vector2(posX, posY);
          spawnEncontrado = true;
          print("📍 [DEBUG] Spawn point encontrado en: $playerSpawn");
        }
      }
    }

    // --- LOGS DE DIAGNÓSTICO ---
    print("📊 [DEBUG] Resumen de generación:");
    print("   - Suelos generados: $countSuelos");
    print("   - Muros generados: $countMuros");
    print("   - Total tiles: ${tiles.length}");
    
    if (tiles.isEmpty) {
      print("🚨 [ERROR CRÍTICO] ¡La lista de tiles está vacía! El mapa será invisible.");
    } else {
      print("✅ [DEBUG] Lista de tiles creada correctamente.");
    }

    if (!spawnEncontrado) {
      print("⚠️ [WARNING] No se encontró la casilla 'start'. El personaje aparecerá en (32,32).");
    }

    return {
      'map': WorldMap([
        Layer(
          id: 0, 
          tiles: tiles,
        )
      ]),
      'playerSpawn': playerSpawn,
    };
  }
}