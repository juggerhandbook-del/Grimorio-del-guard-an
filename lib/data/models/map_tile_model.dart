// lib/data/models/map_tile_model.dart

// Define los posibles tipos de terreno. Puedes expandir esto en el futuro.
enum TileType {
  plains,
  forest,
  mountains,
  ruins,
  startFloor,
  dungeon, // Tipos que ya tenías en tu matriz
  tavern,
  boss,
  enemy,
  decoration,
}

class MapTileModel {
  final int x;
  final int y;
  final TileType type;
  bool isVisible;
  bool isPlayerHere; // Usaremos esto si decidimos mostrar un icono de jugador en un mapa 2D

  MapTileModel({
    required this.x,
    required this.y,
    required this.type,
    this.isVisible = false,
    this.isPlayerHere = false,
  });

  // Métodos de serialización para guardar/cargar el estado del mapa
  Map<String, dynamic> toMap() {
    return {
      'x': x,
      'y': y,
      'type': type.name,
      'isVisible': isVisible,
      'isPlayerHere': isPlayerHere,
    };
  }

  factory MapTileModel.fromMap(Map<String, dynamic> map) {
    return MapTileModel(
      x: map['x'],
      y: map['y'],
      type: TileType.values.firstWhere((e) => e.name == map['type']),
      isVisible: map['isVisible'] ?? false,
      isPlayerHere: map['isPlayerHere'] ?? false,
    );
  }
}