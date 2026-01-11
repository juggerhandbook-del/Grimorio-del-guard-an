import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  // Patrón Singleton: Solo una instancia en toda la app
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  SharedPreferences? _prefs;

  // Inicializar al arrancar la app (en main.dart)
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Guardar texto (JSON)
  Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  // Leer texto
  String? getString(String key) {
    return _prefs?.getString(key);
  }

  // Guardar lista de textos (para las tareas)
  Future<void> setStringList(String key, List<String> value) async {
    await _prefs?.setStringList(key, value);
  }

  // Leer lista de textos
  List<String>? getStringList(String key) {
    return _prefs?.getStringList(key);
  }

  // Borrar datos (útil para reiniciar partida)
  Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }
}