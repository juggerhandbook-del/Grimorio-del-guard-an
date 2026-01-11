class AppAssets {
  // Rutas base
  static const String _charPath = 'assets/images/characters';
  static const String _mapPath = 'assets/images/map';

  // --- PERSONAJES DINÁMICOS (VERSIÓN FINAL Y ROBUSTA) ---
  static String getPlayerSprite(String totemClass) {
    // Convertimos a minúsculas y sin acentos para la comparación
    final cleanClassName = totemClass.toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u');

    String folderName;
    switch (cleanClassName) {
      case 'escarabajo':
        folderName = 'bettle';
        break;
      case 'lobo':
        folderName = 'wolf';
        break;
      case 'oso':
        folderName = 'bear';
        break;
      case 'buho': // Sin acento
        folderName = 'owl';
        break;
      case 'zorro':
        folderName = 'fox';
        break;
      default:
        folderName = 'wolf'; // Personaje por defecto
    }
    return '$_charPath/$folderName/hero.png';
  }

  // --- MAPA TEMATIZADO ---
  static Map<String, String> getBiomeAssets(String biomeName) {
    final path = '$_mapPath/biome_$biomeName';
    
    return {
      'floor': '$path/floor.png',
      'wall': '$path/wall.png',
      'start': '$path/start.png',
      'boss': '$path/boss.png',
      'enemy': '$path/enemy1.png',
      'tavern': '$path/tavern.png',
      'dungeon': '$path/dungeon.png',
    };
  }
}