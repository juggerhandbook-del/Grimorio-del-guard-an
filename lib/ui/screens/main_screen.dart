import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Imports de la nueva estructura
import '../../data/models/task_model.dart';
import '../../data/models/character_model.dart';
import '../../data/models/project_model.dart';
import '../../data/models/habit_model.dart';
import '../../data/models/item_model.dart';
import '../../logic/game_provider.dart';
import '../../logic/task_provider.dart';

// Imports de tus otras pantallas
import 'game_map.dart';
import 'pomodoro_screen.dart';
import 'projects_screen.dart';
import 'statistics_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 1;

  // Variables de UI
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  bool _isCalendarExpanded = false;
  String _filterCategory = "Todas";
  String _filterStatus = "Todas";
  String _viewRange = "Día";

  // Variables del Mapa
  List<List<String>> _mapGrid = [];
  bool _isRegenerating = false;
  int _mapResetKey = 0;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GameProvider>().loadData();
      context.read<TaskProvider>().loadTasks();
      _loadMapData();
    });
  }

  // --- LÓGICA DEL MAPA ---
  Future<void> _loadMapData() async {
    final prefs = await SharedPreferences.getInstance();
    String? mapJson = prefs.getString('grimorio_map_grid_v1');

    if (mapJson != null) {
      List<dynamic> decoded = jsonDecode(mapJson);
      if (decoded.length != 25) {
        _generateAndSaveNewMap();
      } else {
        setState(() {
          _mapGrid = decoded.map((row) => List<String>.from(row)).toList();
        });
      }
    } else {
      _generateAndSaveNewMap();
    }
  }

  Future<void> _generateAndSaveNewMap() async {
    const int rows = 25;
    const int cols = 25;
    Random rng = Random();

    List<List<String>> newGrid = List.generate(rows, (i) => List.generate(cols, (j) => 'floor'));

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        if (i == 0 || i == rows - 1 || j == 0 || j == cols - 1) {
          newGrid[i][j] = 'wall';
        }
      }
    }

    int startRow = rng.nextInt(rows - 2) + 1;
    int startCol = rng.nextInt(cols - 2) + 1;
    
    for (int r = startRow - 1; r <= startRow + 1; r++) {
      for (int c = startCol - 1; c <= startCol + 1; c++) {
        if (r > 0 && r < rows - 1 && c > 0 && c < cols - 1) {
          newGrid[r][c] = 'floor';
        }
      }
    }
    newGrid[startRow][startCol] = 'start';

    if (mounted) {
      context.read<GameProvider>().updatePosition(startRow, startCol, saveToDisk: false);
    }

    void placeItem(String type, int count) {
      int placed = 0;
      int attempts = 0;
      while (placed < count && attempts < 2000) {
        attempts++;
        int r = rng.nextInt(rows - 2) + 1;
        int c = rng.nextInt(cols - 2) + 1;
        if (newGrid[r][c] == 'floor' && newGrid[r][c] != 'start') {
          if ((r - startRow).abs() > 3 || (c - startCol).abs() > 3) {
            newGrid[r][c] = type;
            placed++;
          }
        }
      }
    }

    placeItem('boss', 1);
    placeItem('tavern', 1);
    placeItem('dungeon', 1);
    placeItem('enemy', 3);

    setState(() {
      _mapGrid = newGrid;
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('grimorio_map_grid_v1', jsonEncode(newGrid));
    
    if(mounted) context.read<GameProvider>().saveGame();
  }

  void _onBossDefeated() {
    _triggerMapRegeneration(xpBonus: 100);
  }

  void _confirmManualMapReset() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFF8E1),
        title: const Text("¿Invocar Cataclismo?"),
        content: const Text("El mundo cambiará. Tu posición cambiará."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5D4037), foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              _triggerMapRegeneration();
            },
            child: const Text("Reformar"),
          ),
        ],
      ),
    );
  }

  void _triggerMapRegeneration({int xpBonus = 0}) async {
    setState(() => _isRegenerating = true);
    await Future.delayed(const Duration(seconds: 3));

    if (xpBonus > 0 && mounted) {
      context.read<GameProvider>().gainXp(xpBonus);
      context.read<GameProvider>().gainOrbs(10);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("⚔️ ¡JEFE DERROTADO! (+100 XP)"),
        backgroundColor: Colors.purple,
      ));
    }

    await _generateAndSaveNewMap();
    if (mounted) {
      setState(() {
        _isRegenerating = false;
        _mapResetKey++;
      });
    }
  }

  // --- LÓGICA DE TAREAS ---

  bool _isTaskInRange(DateTime taskDate) {
    if (_viewRange == "Día") return isSameDay(taskDate, _selectedDay);
    
    if (_viewRange == "Semana") {
      final weekStart = _selectedDay!.subtract(Duration(days: _selectedDay!.weekday - 1));
      final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
      final end = start.add(const Duration(days: 6, hours: 23, minutes: 59));
      
      return taskDate.isAfter(start.subtract(const Duration(seconds: 1))) && 
             taskDate.isBefore(end.add(const Duration(seconds: 1)));
    }
    
    if (_viewRange == "Mes") {
      return taskDate.year == _selectedDay!.year && taskDate.month == _selectedDay!.month;
    }
    return false;
  }

  void _completeTask(Task task, bool isDone) {
    final taskProvider = context.read<TaskProvider>();
    final gameProvider = context.read<GameProvider>();

    taskProvider.updateTaskStatus(task, isDone);

    if (isDone) {
      int baseXp = task.xpReward;
      int xpBonus = (task.durationMinutes != null && task.durationMinutes! > 0) ? 15 : 0;
      int finalXp = baseXp + xpBonus;
      int orbsBonus = (task.durationMinutes != null && task.durationMinutes! > 0) ? 4 : 2;

      gameProvider.gainXp(finalXp);
      gameProvider.gainOrbs(orbsBonus);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("¡Misión cumplida! +$orbsBonus Orbes 🔵 +$finalXp XP"),
        backgroundColor: Colors.blueAccent,
        duration: const Duration(milliseconds: 1000),
      ));
    } else {
      int penalty = task.hpPenalty;
      gameProvider.takeDamage(penalty);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Tarea desmarcada. Cuidado: -$penalty HP"),
        backgroundColor: Colors.redAccent,
        duration: const Duration(milliseconds: 800),
      ));
    }
  }

  // [MEJORA] Confirmar borrado con opción de recurrencia
  void _confirmDeleteTask(Task task, DateTime date) {
    if (task.recurringId == null) {
      // Borrado normal
      context.read<TaskProvider>().deleteTask(date, task);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Misión eliminada")));
    } else {
      // Borrado recurrente
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFFFFF8E1),
          title: const Text("Misión Recurrente"),
          content: const Text("¿Quieres eliminar solo esta misión o toda la serie futura?"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
            TextButton(
              child: const Text("Solo esta"),
              onPressed: () {
                context.read<TaskProvider>().deleteTask(date, task);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Misión eliminada (solo hoy)")));
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: const Text("Esta y futuras"),
              onPressed: () {
                // Llamamos al nuevo método del provider
                context.read<TaskProvider>().deleteTaskSeries(task.recurringId!, date);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Serie eliminada")));
              },
            ),
          ],
        ),
      );
    }
  }

  // --- UI PRINCIPAL ---

  @override
  Widget build(BuildContext context) {
    final character = context.watch<GameProvider>().character;
    final allEvents = context.watch<TaskProvider>().events;
    final habits = context.watch<TaskProvider>().habits;

    return Scaffold(
      backgroundColor: const Color(0xFF5D4037),
      appBar: _selectedIndex == 0
          ? AppBar(
              title: const Text("Grimorio"),
              backgroundColor: const Color(0xFF4E342E),
              foregroundColor: Colors.white)
          : null,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildCharacterSheet(character),
            Container(
                color: const Color(0xFFFDF5E6), 
                child: _buildGrimorioView(allEvents, habits)
            ),
            const ProjectsScreen(),
            _isRegenerating
                ? _buildLoadingView()
                : (_mapGrid.isEmpty
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
                    : GameMapScreen(
                        key: ValueKey(_mapResetKey),
                        mapGrid: _mapGrid,
                        onBossEncounter: _onBossDefeated,
                        onResetMap: _confirmManualMapReset,
                      )),
          ],
        ),
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              onPressed: () => _showAddEventDialog(),
              backgroundColor: const Color(0xFFD4AF37),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        backgroundColor: const Color(0xFF3E2723),
        selectedItemColor: const Color(0xFFD4AF37),
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Héroe"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Grimorio"),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: "Gestas"),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Exploración"),
        ],
      ),
    );
  }

  // --- WIDGETS AUXILIARES ---

  Widget _buildLoadingView() {
    return Container(
      color: const Color(0xFF5D4037),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_stories, size: 80, color: Colors.white),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: Color(0xFFD4AF37), strokeWidth: 4),
            const SizedBox(height: 20),
            const Text("Reformando el Mundo...", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildGrimorioView(Map<DateTime, List<Task>> events, List<Habit> habits) {
    Map<DateTime, List<Task>> filteredMap = {};
    events.forEach((date, tasks) {
      if (_isTaskInRange(date)) {
        List<Task> filteredTasks = tasks.where((t) {
          bool catMatch = _filterCategory == "Todas" || t.category == _filterCategory;
          bool statusMatch = _filterStatus == "Todas";
          if (_filterStatus == "Pendientes") statusMatch = !t.isCompleted && !t.isFailed;
          if (_filterStatus == "Completadas") statusMatch = t.isCompleted;
          if (_filterStatus == "Fallidas") statusMatch = t.isFailed;
          return catMatch && statusMatch;
        }).toList();

        if (filteredTasks.isNotEmpty) filteredMap[date] = filteredTasks;
      }
    });

    List<DateTime> sortedDates = filteredMap.keys.toList()..sort();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ActionChip(
                        avatar: Icon(_isCalendarExpanded ? Icons.expand_less : Icons.calendar_today, size: 16),
                        label: Text(_isCalendarExpanded ? "Cerrar" : "Calendario"),
                        onPressed: () => setState(() => _isCalendarExpanded = !_isCalendarExpanded),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterBadge("Ver: $_viewRange", () => _showPicker("Rango")),
                      const SizedBox(width: 8),
                      _buildFilterBadge("Cat: $_filterCategory", () => _showPicker("Categoría")),
                    ],
                  ),
                ),
              ),
              IconButton(icon: const Icon(Icons.edit_note, color: Colors.brown), onPressed: _manageCategories),
            ],
          ),
        ),
        
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: _isCalendarExpanded ? 340 : 0,
          child: SingleChildScrollView(
            child: TableCalendar(
              locale: 'es_ES',
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              startingDayOfWeek: StartingDayOfWeek.monday,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                  _isCalendarExpanded = false;
                });
              },
              calendarStyle: const CalendarStyle(
                selectedDecoration: BoxDecoration(color: Color(0xFFD4AF37), shape: BoxShape.circle),
                todayDecoration: BoxDecoration(color: Color(0xFF5D4037), shape: BoxShape.circle),
              ),
            ),
          ),
        ),

        _buildHabitsSection(habits),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          color: const Color(0xFF5D4037),
          child: Text(
            _viewRange == "Día" ? "Misiones del ${DateFormat('d MMMM', 'es_ES').format(_selectedDay!)}" : "Crónicas ($_viewRange)",
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),

        Expanded(
          child: sortedDates.isEmpty
              ? const Center(child: Text("No hay misiones en este periodo."))
              : ListView.builder(
                  itemCount: sortedDates.length,
                  itemBuilder: (context, dateIndex) {
                    DateTime date = sortedDates[dateIndex];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_viewRange != "Día")
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Text(DateFormat('EEEE d', 'es_ES').format(date).toUpperCase(),
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown, fontSize: 11)),
                          ),
                        ...filteredMap[date]!.map((task) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: task.isFailed ? const Color(0xFFFFEBEE) : (task.isCompleted ? const Color(0xFFE8F5E9) : const Color(0xFFFFF8E1)),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Color(task.colorValue).withOpacity(0.5)),
                              ),
                              child: ListTile(
                                leading: Checkbox(
                                  activeColor: Color(task.colorValue),
                                  value: task.isCompleted,
                                  onChanged: (val) {
                                    if (val == null) return;
                                    if (task.durationMinutes != null && task.durationMinutes! > 0 && val == true) {
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => PomodoroScreen(taskTitle: task.title, durationMinutes: task.durationMinutes!)))
                                          .then((completed) {
                                        if (completed == true) _completeTask(task, true);
                                      });
                                    } else {
                                      _completeTask(task, val);
                                    }
                                  },
                                ),
                                title: Text(task.title, style: TextStyle(decoration: task.isCompleted ? TextDecoration.lineThrough : null)),
                                subtitle: Text("${task.category} • ${task.priority.name.toUpperCase()}"),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(icon: const Icon(Icons.edit, color: Colors.blueGrey), onPressed: () => _showAddEventDialog(taskToEdit: task, dateForEdit: date)),
                                    IconButton(icon: const Icon(Icons.delete_outline, color: Colors.brown), onPressed: () => _confirmDeleteTask(task, date)),
                                  ],
                                ),
                              ),
                            )).toList(),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHabitsSection(List<Habit> habits) {
    if (habits.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text("RITUALES DIARIOS", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF5D4037), fontSize: 12)),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: habits.length,
            itemBuilder: (context, index) {
              final habit = habits[index];
              final isDone = habit.isCompletedToday;
              double progress = habit.targetCount > 0 ? (habit.currentCount / habit.targetCount) : 0;

              return GestureDetector(
                onTap: isDone ? null : () {
                  setState(() {
                    habit.currentCount++;
                    habit.lastInteractionDate = DateTime.now();
                    if (habit.currentCount >= habit.targetCount) {
                      habit.currentCount = habit.targetCount;
                      habit.lastCompletedDate = DateTime.now();
                      habit.streak++;
                      context.read<GameProvider>().gainOrbs(5);
                      context.read<GameProvider>().gainXp(20);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("¡Ritual completado! +5 Orbes 🔵")));
                    } else {
                      context.read<GameProvider>().gainXp(2);
                    }
                    context.read<TaskProvider>().updateHabit(habit);
                  });
                },
                onLongPress: () {
                  showDialog(context: context, builder: (ctx) => AlertDialog(
                    title: const Text("¿Borrar Ritual?"),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("No")),
                      TextButton(onPressed: () {
                        context.read<TaskProvider>().deleteHabit(habit);
                        Navigator.pop(ctx);
                      }, child: const Text("Sí")),
                    ],
                  ));
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 85,
                  margin: const EdgeInsets.only(right: 10, bottom: 5),
                  decoration: BoxDecoration(
                    color: isDone ? const Color(0xFF2E7D32) : const Color(0xFFFFF8E1),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: isDone ? const Color(0xFFD4AF37) : const Color(0xFF5D4037), width: isDone ? 2 : 1),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (!isDone && habit.currentCount > 0)
                        Positioned(
                          bottom: 0, left: 0, right: 0, height: 100 * progress,
                          child: Container(decoration: BoxDecoration(color: Colors.orange.withOpacity(0.2), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(15)))),
                        ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(isDone ? Icons.check_circle : Icons.timelapse, color: isDone ? Colors.white : Colors.brown, size: 24),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(habit.title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDone ? Colors.white : Colors.brown)),
                          ),
                          Text("${habit.currentCount}/${habit.targetCount}", style: TextStyle(fontSize: 10, color: isDone ? Colors.white70 : Colors.brown)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(color: Colors.brown, indent: 20, endIndent: 20),
      ],
    );
  }

  Widget _buildCharacterSheet(Character character) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF5D4037), width: 3),
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(children: [const Icon(Icons.person, size: 50, color: Color(0xFF5D4037)), Text("Lvl ${character.level}")]),
                        const SizedBox(width: 20),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(character.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          Text(character.charClass, style: const TextStyle(fontStyle: FontStyle.italic)),
                        ])
                      ],
                    ),
                    const Divider(color: Colors.brown),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                      _buildStatBadge("ATQ", "${character.totalAttack}", Icons.flash_on, Colors.red),
                      _buildStatBadge("DEF", "${character.totalDefense}", Icons.shield, Colors.blue),
                      _buildStatBadge("ORBES", "${character.movementOrbs}", Icons.blur_on, Colors.blueAccent),
                    ]),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(value: character.hp / character.maxHp, color: Colors.red, backgroundColor: Colors.red[100]),
                    Text("HP: ${character.hp}/${character.maxHp}", style: const TextStyle(fontSize: 10)),
                  ],
                ),
                Positioned(
                  top: 0, right: 0,
                  child: IconButton(
                    icon: const Icon(Icons.bar_chart, color: Color(0xFF5D4037), size: 30),
                    tooltip: "Ver El Archivo (Estadísticas)",
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatisticsScreen())),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Align(alignment: Alignment.centerLeft, child: Text("🎒 MOCHILA", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white))),
          const SizedBox(height: 10),
          character.inventory.isEmpty
              ? const Center(child: Text("La mochila está vacía. ¡Explora el mapa!", style: TextStyle(color: Colors.white70)))
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, childAspectRatio: 1.0, crossAxisSpacing: 10, mainAxisSpacing: 10),
                  itemCount: character.inventory.length,
                  itemBuilder: (context, index) {
                    Item item = character.inventory[index];
                    return Tooltip(
                      message: "${item.name}\n${item.description}",
                      child: Container(
                        decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.brown)),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(item.iconAsset, style: const TextStyle(fontSize: 24)),
                            Text("+${item.statBonus}", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(String label, String value, IconData icon, Color color) {
    return Column(children: [
      Icon(icon, color: color),
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      Text(label, style: const TextStyle(fontSize: 10)),
    ]);
  }

  // [MEJORA] Diálogo completo con soporte para series
  void _showAddEventDialog({Task? taskToEdit, DateTime? dateForEdit}) {
    bool isEditing = taskToEdit != null;
    TextEditingController titleCtrl = TextEditingController(text: isEditing ? taskToEdit.title : "");
    String selectedCategory = isEditing ? taskToEdit.category : "General";
    DateTime tempDate = isEditing ? dateForEdit! : _selectedDay!;
    
    TimeOfDay? selectedTime;
    if (isEditing && taskToEdit.time != null) {
      try {
        final parts = taskToEdit.time!.split(":");
        selectedTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      } catch (_) {}
    }

    int dialogTab = 0;
    int habitTarget = 1;
    double pomodoroDuration = isEditing ? (taskToEdit.durationMinutes?.toDouble() ?? 0) : 0;
    TaskPriority selectedPriority = isEditing ? taskToEdit.priority : TaskPriority.medium;
    
    List<int> selectedRepeatDays = [];
    if (isEditing && taskToEdit.repeatDays != null) {
      selectedRepeatDays = List.from(taskToEdit.repeatDays!);
    }

    showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(
            builder: (context, setDialogState) => AlertDialog(
                  backgroundColor: const Color(0xFFFFF8E1),
                  title: Text(isEditing ? "Editar Misión" : "Firmar en el Grimorio"),
                  content: SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      if (!isEditing)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ChoiceChip(label: const Text("Misión"), selected: dialogTab == 0, onSelected: (val) => setDialogState(() => dialogTab = 0), selectedColor: const Color(0xFFD4AF37)),
                            ChoiceChip(label: const Text("Ritual"), selected: dialogTab == 1, onSelected: (val) => setDialogState(() => dialogTab = 1), selectedColor: const Color(0xFF2E7D32)),
                          ],
                        ),
                      const SizedBox(height: 15),
                      TextField(controller: titleCtrl, decoration: InputDecoration(labelText: dialogTab == 0 ? "Nombre de la misión" : "Nombre del ritual")),
                      
                      if (dialogTab == 0) ...[
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                            value: selectedCategory,
                            decoration: const InputDecoration(labelText: "Categoría"),
                            items: context.read<TaskProvider>().categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                            onChanged: (val) => setDialogState(() => selectedCategory = val!)),
                        
                        Row(
                          children: [
                            Expanded(
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(DateFormat('dd/MM/yy').format(tempDate)),
                                trailing: const Icon(Icons.calendar_month),
                                onTap: () async {
                                  final p = await showDatePicker(context: context, initialDate: tempDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
                                  if (p != null) setDialogState(() => tempDate = p);
                                },
                              ),
                            ),
                            Expanded(
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(selectedTime != null ? selectedTime!.format(context) : "--:--"),
                                trailing: const Icon(Icons.access_time),
                                onTap: () async {
                                  final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                                  if (t != null) setDialogState(() => selectedTime = t);
                                },
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        
                        const Text("Dificultad:", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildPriorityChip("Baja", TaskPriority.low, Colors.green, selectedPriority, (p) => setDialogState(() => selectedPriority = p)),
                            _buildPriorityChip("Media", TaskPriority.medium, Colors.orange, selectedPriority, (p) => setDialogState(() => selectedPriority = p)),
                            _buildPriorityChip("Alta", TaskPriority.high, Colors.red, selectedPriority, (p) => setDialogState(() => selectedPriority = p)),
                          ],
                        ),
                        
                        const SizedBox(height: 10),
                        const Text("Repetir los días:", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 5,
                          children: [
                            for (int i = 1; i <= 7; i++)
                              GestureDetector(
                                onTap: () {
                                  setDialogState(() {
                                    if (selectedRepeatDays.contains(i)) {
                                      selectedRepeatDays.remove(i);
                                    } else {
                                      selectedRepeatDays.add(i);
                                    }
                                  });
                                },
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: selectedRepeatDays.contains(i) ? const Color(0xFFD4AF37) : Colors.grey[300],
                                  child: Text(["L", "M", "X", "J", "V", "S", "D"][i - 1],
                                      style: TextStyle(color: selectedRepeatDays.contains(i) ? Colors.white : Colors.black, fontSize: 12)),
                                ),
                              )
                          ],
                        ),
                        
                        const Divider(),
                        Text("Pomodoro: ${pomodoroDuration.toInt()} min"),
                        Slider(
                            value: pomodoroDuration,
                            min: 0,
                            max: 120,
                            divisions: 12,
                            label: "${pomodoroDuration.toInt()}",
                            onChanged: (v) => setDialogState(() => pomodoroDuration = v)),

                      ] else ...[
                        const SizedBox(height: 20),
                        const Text("Repeticiones diarias:"),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(icon: const Icon(Icons.remove), onPressed: habitTarget > 1 ? () => setDialogState(() => habitTarget--) : null),
                            Text("$habitTarget", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            IconButton(icon: const Icon(Icons.add), onPressed: habitTarget < 10 ? () => setDialogState(() => habitTarget++) : null),
                          ],
                        ),
                      ]
                    ]),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancelar")),
                    ElevatedButton(
                        onPressed: () {
                          if (titleCtrl.text.isNotEmpty) {
                            if (dialogTab == 0) {
                              final timeStr = selectedTime != null ? "${selectedTime!.hour.toString().padLeft(2, '0')}:${selectedTime!.minute.toString().padLeft(2, '0')}" : null;
                              
                              final newTaskData = Task(
                                title: titleCtrl.text,
                                category: selectedCategory,
                                priority: selectedPriority,
                                durationMinutes: pomodoroDuration.toInt(),
                                time: timeStr,
                                repeatDays: selectedRepeatDays.isNotEmpty ? selectedRepeatDays : null,
                                recurringId: isEditing ? taskToEdit.recurringId : (selectedRepeatDays.isNotEmpty ? DateTime.now().millisecondsSinceEpoch.toString() : null),
                              );

                              if (isEditing && taskToEdit.recurringId != null) {
                                showDialog(
                                  context: context,
                                  builder: (subCtx) => AlertDialog(
                                    backgroundColor: const Color(0xFFFFF8E1),
                                    title: const Text("Editar Serie"),
                                    content: const Text("¿Aplicar cambios solo a esta misión o a todas las futuras?"),
                                    actions: [
                                      TextButton(
                                        child: const Text("Solo esta"),
                                        onPressed: () {
                                          context.read<TaskProvider>().deleteTask(dateForEdit!, taskToEdit);
                                          newTaskData.recurringId = null;
                                          context.read<TaskProvider>().addTask(tempDate, newTaskData);
                                          Navigator.pop(subCtx);
                                          Navigator.pop(context);
                                        },
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5D4037), foregroundColor: Colors.white),
                                        child: const Text("Todas"),
                                        onPressed: () {
                                          context.read<TaskProvider>().updateTaskSeries(taskToEdit.recurringId!, newTaskData, dateForEdit!);
                                          Navigator.pop(subCtx);
                                          Navigator.pop(context);
                                        },
                                      )
                                    ],
                                  )
                                );
                              } else {
                                if (isEditing) {
                                  context.read<TaskProvider>().deleteTask(dateForEdit!, taskToEdit);
                                }
                                
                                if (!isEditing && selectedRepeatDays.isNotEmpty) {
                                  DateTime runner = tempDate;
                                  for(int i=0; i<30; i++) {
                                     if (selectedRepeatDays.contains(runner.weekday)) {
                                        final taskCopy = Task(
                                          title: newTaskData.title,
                                          category: newTaskData.category,
                                          priority: newTaskData.priority,
                                          durationMinutes: newTaskData.durationMinutes,
                                          time: newTaskData.time,
                                          repeatDays: newTaskData.repeatDays,
                                          recurringId: newTaskData.recurringId
                                        );
                                        context.read<TaskProvider>().addTask(runner, taskCopy);
                                     }
                                     runner = runner.add(const Duration(days: 1));
                                  }
                                } else {
                                  context.read<TaskProvider>().addTask(tempDate, newTaskData);
                                }
                                Navigator.pop(ctx);
                              }

                            } else {
                              context.read<TaskProvider>().addHabit(Habit(title: titleCtrl.text, targetCount: habitTarget));
                              Navigator.pop(ctx);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5D4037), foregroundColor: Colors.white),
                        child: const Text("Guardar"))
                  ],
                )));
  }

  Widget _buildPriorityChip(String label, TaskPriority p, Color color, TaskPriority current, Function(TaskPriority) onTap) {
    bool isSelected = p == current;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: color.withOpacity(0.3),
      labelStyle: TextStyle(color: isSelected ? color : Colors.grey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
      checkmarkColor: color,
      onSelected: (_) => onTap(p),
    );
  }

  void _manageCategories() {
    TextEditingController catCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final categories = context.watch<TaskProvider>().categories;
          return AlertDialog(
            backgroundColor: const Color(0xFFFFF8E1),
            title: const Text("Gestión de Categorías"),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(child: TextField(controller: catCtrl, decoration: const InputDecoration(hintText: "Nueva categoría..."))),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Color(0xFF5D4037)),
                        onPressed: () {
                          if (catCtrl.text.isNotEmpty) {
                            context.read<TaskProvider>().addCategory(catCtrl.text);
                            catCtrl.clear();
                          }
                        },
                      )
                    ],
                  ),
                  const Divider(),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(categories[index]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              context.read<TaskProvider>().removeCategory(categories[index]);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hecho"))],
          );
        },
      ),
    );
  }

  void _showPicker(String type) {
    List<String> options = [];
    if (type == "Rango") {
      options = ["Día", "Semana", "Mes"];
    } else if (type == "Categoría") {
      final cats = context.read<TaskProvider>().categories;
      options = ["Todas", ...cats];
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFFFF8E1),
      builder: (ctx) => ListView.builder(
        shrinkWrap: true,
        itemCount: options.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(options[index], style: const TextStyle(color: Color(0xFF5D4037))),
            onTap: () {
              setState(() {
                if (type == "Rango") _viewRange = options[index];
                if (type == "Categoría") _filterCategory = options[index];
              });
              Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }

  Widget _buildFilterBadge(String text, VoidCallback onTap) {
    return ActionChip(
      backgroundColor: const Color(0xFFD4AF37).withOpacity(0.1),
      side: const BorderSide(color: Color(0xFFD4AF37)),
      label: Text(text, style: const TextStyle(fontSize: 11, color: Color(0xFF5D4037))),
      onPressed: onTap,
    );
  }
}