import 'dart:async';
import '../models/combat_models.dart';

// Evento: Iniciar Combate
class StartCombatEvent {
  final EnemyEntity enemy;
  StartCombatEvent(this.enemy);
}

class MapEventService {
  // Singleton
  static final MapEventService _instance = MapEventService._internal();
  static MapEventService get instance => _instance;

  MapEventService._internal();

  // Stream Controller (La tubería de mensajes)
  final _eventController = StreamController<dynamic>.broadcast();

  Stream<dynamic> get eventStream => _eventController.stream;

  void emit(dynamic event) {
    _eventController.add(event);
  }

  void dispose() {
    _eventController.close();
  }
}