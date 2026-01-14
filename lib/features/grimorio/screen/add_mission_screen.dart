import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../data/models/task_model.dart';
import '../../../logic/task_provider.dart';

class AddMissionScreen extends StatefulWidget {
  final TaskModel? taskToEdit;

  const AddMissionScreen({super.key, this.taskToEdit});

  @override
  State<AddMissionScreen> createState() => _AddMissionScreenState();
}

class _AddMissionScreenState extends State<AddMissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _habitCountController = TextEditingController(text: '1');
  
  late DateTime _selectedDate;
  bool _timeSet = false;
  
  TaskType _selectedType = TaskType.single;
  TaskDifficulty _selectedDifficulty = TaskDifficulty.medium;
  List<int> _selectedDays = [];
  String? _selectedCategoryId;
  String? _selectedStat;

  bool get _isEditing => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final task = widget.taskToEdit!;
      _titleController.text = task.title;
      _descController.text = task.description;
      _selectedType = task.type;
      _selectedDifficulty = task.difficulty;
      _selectedDate = task.date;
      _timeSet = task.date.hour != 0 || task.date.minute != 0;
      _selectedDays = task.recurringDays ?? [];
      _selectedCategoryId = task.categoryId;
      _habitCountController.text = task.habitTargetCount.toString();
      _selectedStat = task.associatedStat;
    } else {
      _selectedDate = DateTime.now();
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final taskProvider = context.read<TaskProvider>();

    if (_isEditing) {
      final updatedTask = widget.taskToEdit!;
      updatedTask.title = _titleController.text;
      updatedTask.description = _descController.text;
      updatedTask.difficulty = _selectedDifficulty;
      updatedTask.categoryId = _selectedCategoryId;
      updatedTask.date = _selectedDate;
      updatedTask.recurringDays = _selectedType == TaskType.recurring ? _selectedDays : null;
      updatedTask.habitTargetCount = _selectedType == TaskType.habit ? int.tryParse(_habitCountController.text) ?? 1 : 1;
      updatedTask.associatedStat = _selectedStat;
      
      ActionScope scope = ActionScope.single;
      if (updatedTask.type == TaskType.recurring) {
        final selectedScope = await _showScopeDialog("Editar");
        if (selectedScope == null) return;
        scope = selectedScope;
      }
      
      taskProvider.updateTask(updatedTask, scope);
    } else {
      taskProvider.addTask(
        title: _titleController.text, description: _descController.text,
        date: _selectedDate, type: _selectedType,
        difficulty: _selectedDifficulty, categoryId: _selectedCategoryId,
        recurringDays: _selectedType == TaskType.recurring ? _selectedDays : null,
        habitTargetCount: _selectedType == TaskType.habit ? int.tryParse(_habitCountController.text) ?? 1 : 1,
        associatedStat: _selectedStat, 
      );
    }
    
    if (mounted) Navigator.pop(context);
  }

  Future<ActionScope?> _showScopeDialog(String action) {
    return showDialog<ActionScope>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("$action Misión Recurrente"),
        content: const Text("Aplicar cambios a esta misión o a todas las futuras?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(ActionScope.single), child: const Text("Solo esta")),
          TextButton(onPressed: () => Navigator.of(ctx).pop(ActionScope.allFuture), child: const Text("Esta y futuras")),
        ],
      ),
    );
  }
  
  Future<void> _selectDate() async {
    final picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2101));
    if (picked != null) {
      setState(() => _selectedDate = DateTime(picked.year, picked.month, picked.day, _timeSet ? _selectedDate.hour : 0, _timeSet ? _selectedDate.minute : 0));
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_selectedDate));
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, picked.hour, picked.minute);
        _timeSet = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.read<TaskProvider>().categories;
    const Map<String, String> statOptions = {
      'FUE': 'FUERZA',
      'DES': 'DESTREZA',
      'CON': 'CONSTITUCIÓN',
      'INT': 'INTELIGENCIA',
      'SAB': 'SABIDURÍA',
      'CAR': 'CARISMA',
    };

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? "Editar Misión" : "Nueva Misión")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(controller: _titleController, decoration: const InputDecoration(labelText: "Título"), validator: (val) => val!.isEmpty ? "El título es obligatorio" : null),
              const SizedBox(height: 16),
              TextFormField(controller: _descController, decoration: const InputDecoration(labelText: "Descripción (Opcional)")),
              const SizedBox(height: 24),

              Row(children: [
                Expanded(child: InkWell(onTap: _selectDate, child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(8)), child: Text(DateFormat.yMd('es_ES').format(_selectedDate))))),
                const SizedBox(width: 12),
                Expanded(child: InkWell(onTap: _selectTime, child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(8)), child: Text(_timeSet ? DateFormat.Hm('es_ES').format(_selectedDate) : "Añadir Hora")))),
              ]),
              const SizedBox(height: 24),
              
              Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategoryId,
                    hint: const Text("Categoría"),
                    items: categories.map((cat) => DropdownMenuItem(
                      value: cat.id,
                      child: Text(cat.name, overflow: TextOverflow.ellipsis),
                    )).toList(),
                    onChanged: (val) => setState(() => _selectedCategoryId = val),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedStat,
                    hint: const Text("Estadistica Asociada"),
                    items: statOptions.entries.map((entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    )).toList(),
                    onChanged: (val) => setState(() => _selectedStat = val),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              if (!_isEditing) ...[
                SegmentedButton<TaskType>(segments: const [ButtonSegment(value: TaskType.single, label: Text("Única")), ButtonSegment(value: TaskType.recurring, label: Text("Recurrente")), ButtonSegment(value: TaskType.habit, label: Text("Hábito"))], selected: {_selectedType}, onSelectionChanged: (val) => setState(() => _selectedType = val.first)),
                const SizedBox(height: 24),
              ],
              
              if (_selectedType == TaskType.recurring) _buildRecurringOptions(),
              if (_selectedType == TaskType.habit) _buildHabitOptions(),
              
              const Text("Dificultad", style: TextStyle(fontWeight: FontWeight.bold)),
              SegmentedButton<TaskDifficulty>(segments: const [ButtonSegment(value: TaskDifficulty.easy, label: Text("Facil")), ButtonSegment(value: TaskDifficulty.medium, label: Text("Media")), ButtonSegment(value: TaskDifficulty.hard, label: Text("Difícil"))], selected: {_selectedDifficulty}, onSelectionChanged: (val) => setState(() => _selectedDifficulty = val.first)),
              const SizedBox(height: 40),
              SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _submit, child: Text(_isEditing ? "GUARDAR CAMBIOS" : "CREAR MISIÓN"))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecurringOptions() {
    final Map<int, String> dayMap = {1: 'L', 2: 'M', 3: 'X', 4: 'J', 5: 'V', 6: 'S', 7: 'D'};
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text("Repetir los días:", style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: dayMap.entries.map((entry) => FilterChip(label: Text(entry.value), selected: _selectedDays.contains(entry.key), onSelected: (selected) {
        setState(() { if (selected) {_selectedDays.add(entry.key);} else {_selectedDays.remove(entry.key);} });
      })).toList()),
      const SizedBox(height: 24),
    ]);
  }

  Widget _buildHabitOptions() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: TextFormField(controller: _habitCountController, decoration: const InputDecoration(labelText: "Repeticiones por día"), keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly]),
    );
  }
}