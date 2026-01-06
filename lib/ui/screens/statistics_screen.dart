import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/task_model.dart';
import '../../logic/task_provider.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Escuchamos todos los eventos del Provider
    final allEvents = context.watch<TaskProvider>().events;
    final projects = context.watch<TaskProvider>().projects; // Por si quieres usarlo luego

    // Aplanamos el mapa de eventos a una lista única de tareas completadas
    List<Task> completedTasks = [];
    allEvents.forEach((date, tasks) {
      for (var t in tasks) {
        if (t.isCompleted && t.completedDate != null) {
          completedTasks.add(t);
        }
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFDF5E6),
      appBar: AppBar(
        title: const Text("El Archivo"),
        backgroundColor: const Color(0xFF5D4037),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Productividad Semanal",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF5D4037))),
            const SizedBox(height: 10),
            _buildWeeklyChart(completedTasks),
            const SizedBox(height: 30),
            const Text("Resumen Mensual",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF5D4037))),
            const SizedBox(height: 10),
            _buildMonthlyStats(completedTasks),
            const SizedBox(height: 30),
            _buildPriorityStats(completedTasks),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart(List<Task> tasks) {
    final now = DateTime.now();
    int daysFromMonday = now.weekday - 1;
    DateTime monday = now.subtract(Duration(days: daysFromMonday));
    // Normalizamos a medianoche
    monday = DateTime(monday.year, monday.month, monday.day);

    const List<String> diasEs = ["L", "M", "X", "J", "V", "S", "D"];

    int maxVal = 0;
    for (int i = 0; i < 7; i++) {
      DateTime tempD = monday.add(Duration(days: i));
      int c = tasks.where((t) {
        if (t.completedDate == null) return false;
        return t.completedDate!.year == tempD.year &&
            t.completedDate!.month == tempD.month &&
            t.completedDate!.day == tempD.day;
      }).length;
      if (c > maxVal) maxVal = c;
    }
    if (maxVal == 0) maxVal = 1;

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.brown.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (index) {
          DateTime d = monday.add(Duration(days: index));

          int count = tasks.where((t) {
            if (t.completedDate == null) return false;
            return t.completedDate!.year == d.year &&
                t.completedDate!.month == d.month &&
                t.completedDate!.day == d.day;
          }).length;

          double heightFactor = count / maxVal;

          bool isToday = d.year == now.year && d.month == now.month && d.day == now.day;
          bool isFuture = d.isAfter(now);

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (count > 0)
                Text("$count",
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.brown)),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 20,
                height: (120 * heightFactor) + 4,
                decoration: BoxDecoration(
                  color: isToday
                      ? const Color(0xFFD4AF37)
                      : (isFuture ? Colors.grey[300] : const Color(0xFF8D6E63)),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Text(diasEs[index],
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                      color: isToday ? Colors.black : Colors.grey)),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildMonthlyStats(List<Task> tasks) {
    final now = DateTime.now();
    int currentMonthCount = tasks.where((t) =>
            t.completedDate!.month == now.month &&
            t.completedDate!.year == now.year).length;

    int lastMonth = now.month - 1;
    int lastMonthYear = now.year;
    if (lastMonth == 0) {
      lastMonth = 12;
      lastMonthYear = now.year - 1;
    }

    int lastMonthCount = tasks.where((t) =>
            t.completedDate!.month == lastMonth &&
            t.completedDate!.year == lastMonthYear).length;

    return Row(
      children: [
        Expanded(
            child: _buildStatCard("Este Mes", "$currentMonthCount",
                Icons.calendar_today, Colors.blue)),
        const SizedBox(width: 10),
        Expanded(
            child: _buildStatCard(
                "Mes Pasado", "$lastMonthCount", Icons.history, Colors.grey)),
      ],
    );
  }

  Widget _buildPriorityStats(List<Task> tasks) {
    int high = tasks.where((t) => t.priority == TaskPriority.high).length;
    int med = tasks.where((t) => t.priority == TaskPriority.medium).length;
    int low = tasks.where((t) => t.priority == TaskPriority.low).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Desglose por Importancia",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.brown)),
        const SizedBox(height: 10),
        _buildStatRow("Épicas (Alta)", high, Colors.red),
        _buildStatRow("Estándar (Media)", med, Colors.orange),
        _buildStatRow("Menores (Baja)", low, Colors.green),
      ],
    );
  }

  Widget _buildStatRow(String label, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: color),
          const SizedBox(width: 8),
          Text(label),
          const Spacer(),
          Text("$count", style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.brown.shade100),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}