import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  final Function(int, int, int) onSettingsChanged;
  final int focusTime;
  final int shortBreakTime;
  final int longBreakTime;

  const SettingsScreen({
    Key? key,
    required this.onSettingsChanged,
    required this.focusTime,
    required this.shortBreakTime,
    required this.longBreakTime,
  }) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _focusTimeController;
  late TextEditingController _shortBreakTimeController;
  late TextEditingController _longBreakTimeController;

  @override
  void initState() {
    super.initState();
    _focusTimeController = TextEditingController(text: (widget.focusTime ~/ 60).toString());
    _shortBreakTimeController = TextEditingController(text: (widget.shortBreakTime ~/ 60).toString());
    _longBreakTimeController = TextEditingController(text: (widget.longBreakTime ~/ 60).toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamParchment,
      appBar: AppBar(
        backgroundColor: AppColors.brownLeather,
        title: const Text('Ajustes del Ritual', style: TextStyle(color: AppColors.goldAccent)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildTextField(
              labelText: 'Tiempo de Concentración (minutos)',
              controller: _focusTimeController,
            ),
            _buildTextField(
              labelText: 'Descanso Corto (minutos)',
              controller: _shortBreakTimeController,
            ),
            _buildTextField(
              labelText: 'Descanso Largo (minutos)',
              controller: _longBreakTimeController,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brownLeather,
                foregroundColor: AppColors.goldAccent,
              ),
              onPressed: () {
                // Validar que los campos no estén vacíos y sean números
                if (_focusTimeController.text.isEmpty || _shortBreakTimeController.text.isEmpty || _longBreakTimeController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, complete todos los campos.')));
                  return;
                }

                int? focusTime = int.tryParse(_focusTimeController.text);
                int? shortBreakTime = int.tryParse(_shortBreakTimeController.text);
                int? longBreakTime = int.tryParse(_longBreakTimeController.text);

                if (focusTime == null || shortBreakTime == null || longBreakTime == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, introduzca números válidos.')));
                  return;
                }

                // Convertir a segundos y llamar a la función de callback
                widget.onSettingsChanged(focusTime * 60, shortBreakTime * 60, longBreakTime * 60);
                Navigator.pop(context);
              },
              child: const Text('Guardar Ajustes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required String labelText, required TextEditingController controller}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Solo permite números
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(color: AppColors.brownLeather),
          border: const OutlineInputBorder(),
          focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppColors.goldAccent)),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _focusTimeController.dispose();
    _shortBreakTimeController.dispose();
    _longBreakTimeController.dispose();
    super.dispose();
  }
}