import 'dart:convert';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WidgetService {
  
  static const String _tasksKey = 'tasks'; 
  static const String _statsKey = 'character'; 
  static const String _androidWidgetProvider = 'GrimorioWidgetProvider';

  static Future<void> updateWidget(List<Map<String, dynamic>> allTasks) async {
    final now = DateTime.now();
    
    final pendingTasks = allTasks.where((t) {
      // 1. Si ya está completada, fuera.
      bool isCompleted = (t['isCompleted'] == true) || (t['completed'] == true);
      if (isCompleted) return false;

      // 2. Detectar si es Hábito
      // Buscamos si el tipo contiene la palabra 'habit' (ej: "TaskType.habit")
      String typeStr = t['type'].toString();
      bool isHabit = typeStr.toLowerCase().contains('habit');

      // 3. Detectar si es de Hoy
      DateTime taskDate;
      try {
        if (t['date'] is DateTime) {
          taskDate = t['date'];
        } else {
          taskDate = DateTime.parse(t['date'].toString());
        }
      } catch (e) {
        return false;
      }

      bool isToday = taskDate.year == now.year && 
                     taskDate.month == now.month && 
                     taskDate.day == now.day;
      
      // REGLA MAESTRA:
      // Mostramos si es de HOY -O- si es un HÁBITO (los hábitos se ven siempre que no estén hechos)
      return isToday || isHabit;

    }).toList();

    // Serializamos
    final jsonString = jsonEncode(pendingTasks.map((t) => {
      'id': t['id'],
      'title': t['title'],
    }).toList());

    await HomeWidget.saveWidgetData<String>('tasks_list', jsonString);
    await HomeWidget.updateWidget(
      name: _androidWidgetProvider,
      androidName: _androidWidgetProvider,
    );
  }

  // ... (El resto del archivo backgroundCallback y _completeTaskOffline sigue igual) ...
  // Copia el resto del archivo anterior si lo necesitas, esa parte no cambia.
  @pragma('vm:entry-point')
  static Future<void> backgroundCallback(Uri? uri) async {
    if (uri?.host == 'check') {
      String? taskId = uri?.queryParameters['id'];
      if (taskId != null) {
        await _completeTaskOffline(taskId);
      }
    }
  }

  static Future<void> _completeTaskOffline(String taskId) async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString(_tasksKey);
    if (data == null) return;

    List<dynamic> rawList = jsonDecode(data);
    List<Map<String, dynamic>> tasks = List<Map<String, dynamic>>.from(rawList);
    
    bool changed = false;
    for (var task in tasks) {
      if (task['id'] == taskId) {
        task['isCompleted'] = true; 
        changed = true;
        break;
      }
    }

    if (changed) {
      await prefs.setString(_tasksKey, jsonEncode(tasks));
      
      String? statsData = prefs.getString(_statsKey);
      if (statsData != null) {
        Map<String, dynamic> stats = jsonDecode(statsData);
        stats['xp'] = (stats['xp'] ?? 0) + 15; 
        stats['orbs'] = (stats['orbs'] ?? 0) + 2;
        await prefs.setString(_statsKey, jsonEncode(stats));
      }
      await updateWidget(tasks);
    }
  }
}