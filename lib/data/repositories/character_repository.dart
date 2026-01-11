import '../../core/constants/app_constants.dart';
import '../models/character_model.dart';
import '../services/local_storage_service.dart';

class CharacterRepository {
  final LocalStorageService _storage = LocalStorageService();

  CharacterModel? getCharacter() {
    final String? data = _storage.getString(AppConstants.keyCharacter);
    if (data != null && data.isNotEmpty) {
      try {
        return CharacterModel.fromJson(data);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Future<void> saveCharacter(CharacterModel character) async {
    await _storage.setString(AppConstants.keyCharacter, character.toJson());
  }

  Future<void> deleteCharacter() async {
    await _storage.remove(AppConstants.keyCharacter);
  }
}