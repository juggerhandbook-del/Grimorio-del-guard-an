import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/character_model.dart';

class CharacterRepository {
  static const String _key = 'grimorio_character_v5';

  Future<void> saveCharacter(Character char) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(char.toJson()));
  }

  Future<Character?> loadCharacter() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_key);
    if (data != null) {
      return Character.fromJson(jsonDecode(data));
    }
    return null;
  }
}
