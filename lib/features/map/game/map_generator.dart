import 'dart:math';
import 'package:bonfire/bonfire.dart';
import 'package:bonfire/map/base/layer.dart';
import 'package:flutter/material.dart';

class MapGenerator {
  static const int gridSize = 25;
  static const double tileSize = 32.0;

  // Generamos los Tiles (Suelo y Paredes) y devolvemos la info de spawns
  static Future<Map<String, dynamic>> buildMap() async {
    List<Tile> tiles = [];
    List<GameComponent> decorations = [];
    Vector2 playerSpawn = Vector2(5 * tileSize, 5 * tileSize); // Posición segura inicial

    // RUTAS (Asegúrate que coinciden con tus carpetas reales)
    const String pathFloor = 'maps/biome_forest/floor.png';
    const String pathWall  = 'maps/biome_forest/wall.png';
    const String pathStart = 'maps/biome_forest/start.png';
    
    // Matriz auxiliar para saber qué posiciones están libres para enemigos
    List<Vector2> freeSpots = [];

    // --- 1. GENERAR TERRENO (25x25) ---
    for (int y = 0; y < gridSize; y++) {
      for (int x = 0; x < gridSize; x++) {
        double posX = x * tileSize;
        double posY = y * tileSize;
        Vector2 position = Vector2(posX, posY);

        bool isBorder = x == 0 || x == gridSize - 1 || y == 0 || y == gridSize - 1;

        if (isBorder) {
          // --- PARED (Bordes) ---
          tiles.add(Tile(
            x: posX, y: posY, width: tileSize, height: tileSize,
            sprite: TileSprite(path: pathWall),
            collisions: [
              RectangleHitbox(
                size: Vector2(tileSize, tileSize),
                isSolid: true,
              )
            ],
          ));
        } else {
          // --- SUELO (Interior) ---
          tiles.add(Tile(
            x: posX, y: posY, width: tileSize, height: tileSize,
            sprite: TileSprite(path: pathFloor),
          ));
          
          // Guardamos esta posición como "libre" para poner cosas luego
          // (Evitamos la 5,5 que es donde spawnea el jugador)
          if (x != 5 || y != 5) {
            freeSpots.add(position);
          }
        }
      }
    }

    // --- 2. POSICIONAR OBJETOS ESPECIALES ---
    // Sacamos posiciones aleatorias de la lista de libres
    freeSpots.shuffle(); 

    // Start (Visual debajo del jugador)
    tiles.add(Tile(
       x: 5 * tileSize, y: 5 * tileSize, width: tileSize, height: tileSize,
       sprite: TileSprite(path: pathStart),
    ));

    // Devolvemos los datos para que la pantalla los procese
    return {
      'map': WorldMap([Layer(id: 0, tiles: tiles)]),
      'playerSpawn': playerSpawn,
      'freeSpots': freeSpots, // Pasamos los huecos libres para poner enemigos/taberna
    };
  }
}