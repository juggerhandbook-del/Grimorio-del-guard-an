import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
// Asegúrate de que esta ruta es correcta
import '../../../data/models/task_model.dart'; 

class PastTasksDialog extends StatefulWidget {
  // CAMBIO: Usamos TaskModel en lugar de Task
  final List<TaskModel> pendingTasks; 
  final Function(TaskModel task) onCompletedInPast;
  final Function(TaskModel task) onReschedule;
  final Function(TaskModel task) onFail;

  const PastTasksDialog({
    super.key,
    required this.pendingTasks,
    required this.onCompletedInPast,
    required this.onReschedule,
    required this.onFail,
  });

  @override
  State<PastTasksDialog> createState() => _PastTasksDialogState();
}

class _PastTasksDialogState extends State<PastTasksDialog> {
  late List<TaskModel> _tasksToReview;

  // Colores definidos localmente
  final Color _bgBrown = const Color(0xFF5D4037);
  final Color _paperColor = const Color(0xFFFDF5E6);
  final Color _goldColor = const Color(0xFFD4AF37);
  final Color _inkColor = const Color(0xFF2D2D2D);

  @override
  void initState() {
    super.initState();
    _tasksToReview = List.from(widget.pendingTasks);
  }

  void _handleAction(TaskModel task, String action) {
    setState(() {
      if (action == 'past') widget.onCompletedInPast(task);
      if (action == 'today') widget.onReschedule(task);
      if (action == 'fail') widget.onFail(task);

      _tasksToReview.remove(task);

      if (_tasksToReview.isEmpty) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _paperColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(color: _goldColor, width: 2.0),
      ),
      title: Text(
        "Ecos del Pasado",
        style: GoogleFonts.cinzel(
          color: _bgBrown,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
        textAlign: TextAlign.center,
      ),
      content: Container(
        width: double.maxFinite,
        constraints: const BoxConstraints(maxHeight: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Guardián, estos deberes quedaron en el olvido. ¿Cuál fue su destino?",
              style: GoogleFonts.lato(color: _inkColor, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _tasksToReview.length,
                itemBuilder: (context, index) {
                  final task = _tasksToReview[index];
                  String dateStr = DateFormat('dd/MM').format(task.date);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      // CAMBIO: withValues(alpha: ...) para Flutter nuevo
                      color: _bgBrown.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _bgBrown.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.history, color: _bgBrown, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "${task.title} ($dateStr)",
                                style: GoogleFonts.lato(
                                  color: _bgBrown,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _actionButton(
                              icon: Icons.check_circle,
                              color: Colors.green,
                              tooltip: "Hecha ese día",
                              onTap: () => _handleAction(task, 'past'),
                            ),
                            _actionButton(
                              icon: Icons.redo,
                              color: Colors.orange,
                              tooltip: "Hacer hoy",
                              onTap: () => _handleAction(task, 'today'),
                            ),
                            _actionButton(
                              icon: Icons.close,
                              color: Colors.red,
                              tooltip: "Fallida",
                              onTap: () => _handleAction(task, 'fail'),
                            ),
                          ],
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({required IconData icon, required Color color, required VoidCallback onTap, required String tooltip}) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.5)),
            color: color.withValues(alpha: 0.1),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
      ),
    );
  }
}