import 'dart:convert';

class JournalEntryModel {
  final String id;
  final String content;
  final DateTime date;

  JournalEntryModel({
    required this.id,
    required this.content,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'date': date.toIso8601String(),
    };
  }

  factory JournalEntryModel.fromMap(Map<String, dynamic> map) {
    return JournalEntryModel(
      id: map['id'] ?? '',
      content: map['content'] ?? '',
      date: DateTime.parse(map['date']),
    );
  }

  String toJson() => json.encode(toMap());
  factory JournalEntryModel.fromJson(String source) => JournalEntryModel.fromMap(json.decode(source));
}