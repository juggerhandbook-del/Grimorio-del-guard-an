import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AddQuestModal extends StatefulWidget {
  final Function(String title, String desc) onAdd;

  const AddQuestModal({super.key, required this.onAdd});

  @override
  State<AddQuestModal> createState() => _AddQuestModalState();
}

class _AddQuestModalState extends State<AddQuestModal> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  void _submit() {
    if (_titleController.text.isNotEmpty) {
      widget.onAdd(_titleController.text, _descController.text);
      Navigator.pop(context); // Cerrar modal
    }
  }

  @override
  Widget build(BuildContext context) {
    // Padding para que el teclado no tape el input
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 24),
      decoration: const BoxDecoration(
        color: AppColors.creamParchment,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border:
            Border(top: BorderSide(color: AppColors.brownLeather, width: 4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Gestas",
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.brownLeather),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: "Título de la Misión",
              hintText: "Ej: Entrenar fuerza (Ir al gym)",
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            decoration: const InputDecoration(
              labelText: "Descripción (Opcional)",
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.add_task),
              label: const Text("AÑADIR AL GRIMORIO"),
            ),
          ),
        ],
      ),
    );
  }
}
