import 'package:intl/intl.dart';

class DateHelpers {
  // Formato: "10/01/2024"
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  // Formato: "Lunes, 10 de Enero"
  static String formatFullDate(DateTime date) {
    return DateFormat('EEEE, d ' 'de' ' MMMM', 'es_ES').format(date);
  }

  // --- FUNCIÓN MEJORADA Y A PRUEBA DE BALAS ---
  // Comprueba si dos fechas son el mismo día, ignorando la hora.
  // La forma más segura es comparar año, mes y día por separado.
  static bool isSameDay(DateTime? dateA, DateTime? dateB) {
    if (dateA == null || dateB == null) {
      return false;
    }
    return dateA.year == dateB.year &&
           dateA.month == dateB.month &&
           dateA.day == dateB.day;
  }
}