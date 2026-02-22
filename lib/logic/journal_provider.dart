import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../data/models/journal_entry_model.dart';
import 'game_provider.dart';

class JournalProvider extends ChangeNotifier {
  final GameProvider _gameProvider;
  final Uuid _uuid = const Uuid();
  
  List<JournalEntryModel> _entries = [];
  List<JournalEntryModel> get entries => _entries;

  JournalProvider(this._gameProvider) {
    loadEntries();
  }

  Future<void> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final String? entriesJson = prefs.getString('guardian_chronicles');
    
    if (entriesJson != null) {
      final List<dynamic> decodedList = json.decode(entriesJson);
      _entries = decodedList.map((item) => JournalEntryModel.fromMap(item)).toList();
      _entries.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    }
  }

  Future<void> addEntry(String content) async {
    if (content.trim().isEmpty) return;

    final newEntry = JournalEntryModel(
      id: _uuid.v4(),
      content: content.trim(),
      date: DateTime.now(),
    );

    _entries.insert(0, newEntry); 
    _gameProvider.gainXp(5); // +5 XP por escribir en el diario

    notifyListeners();
    await _saveToPrefs();
  }

  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((entry) => entry.id == id);
    notifyListeners();
    await _saveToPrefs();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = json.encode(_entries.map((e) => e.toMap()).toList());
    await prefs.setString('guardian_chronicles', encodedData);
  }
}