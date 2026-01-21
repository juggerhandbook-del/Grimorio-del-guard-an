// lib/data/services/notification_service.dart

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'dart:io';
// CORRECCIÓN: Añadimos la importación para Int64List
import 'dart:typed_data'; 

class NotificationService {
  // Patrón Singleton para tener una única instancia del servicio
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Inicializar la base de datos de zonas horarias
    tz.initializeTimeZones();

    // 2. Configuración para Android
    // Usa @mipmap/launcher_icon basado en tu AndroidManifest.xml
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    // 3. Configuración para iOS (con permisos)
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    // 4. Inicializar el plugin y definir el callback para cuando se toca la notificación
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // En el futuro, aquí puedes navegar a la tarea específica usando response.payload
        print("El Guardián ha respondido a la llamada: ${response.payload}");
      },
    );
    
    // 5. Pedir permiso explícito en Android 13+
    if (Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  /// Programa una notificación para una tarea específica.
  /// Se puede especificar un tiempo de antelación (ej. avisar 15 mins antes).
  Future<void> scheduleTaskNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    Duration advanceNotice = const Duration(minutes: 0), // Por defecto, avisa a la hora exacta
  }) async {
    final notificationTime = scheduledDate.subtract(advanceNotice);
    
    // Si la fecha de notificación ya pasó, no hacemos nada
    if (notificationTime.isBefore(DateTime.now())) return;

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id, // ID único de la notificación (usaremos el hashCode del ID de la tarea)
      title,
      body,
      tz.TZDateTime.from(notificationTime, tz.local), // Fecha/hora ajustada a la zona local
      NotificationDetails(
        android: AndroidNotificationDetails(
          'grimorio_channel_id', // ID del canal de notificaciones
          'Avisos del Grimorio', // Nombre del canal (visible para el usuario en ajustes)
          channelDescription: 'Recordatorios de misiones y tareas pendientes.',
          importance: Importance.max,
          priority: Priority.high,
          color: const Color(0xFF5D4037), // Color Marrón Cuero
          vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]), // Patrón de vibración
        ),
        iOS: const DarwinNotificationDetails(
          sound: 'default',
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancela una notificación programada usando su ID.
  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }
}