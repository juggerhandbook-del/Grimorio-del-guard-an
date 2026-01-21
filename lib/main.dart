// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/theme/app_theme.dart';
import 'data/services/local_storage_service.dart';
// IMPORTAMOS EL NUEVO SERVICIO
import 'data/services/notification_service.dart';

import 'logic/game_provider.dart';
import 'logic/task_provider.dart';
import 'logic/project_provider.dart';

import 'features/dashboard/screen/dashboard_screen.dart';
import 'features/character/screen/character_creation_screen.dart';
import 'features/pantalla_carga/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageService().init();
  
  // INICIALIZAMOS EL SERVICIO DE NOTIFICACIONES
  await NotificationService().init();
  
  await initializeDateFormatting('es_ES', null);
  runApp(const GrimorioApp());
}

class GrimorioApp extends StatelessWidget {
  const GrimorioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => GameProvider()..loadCharacter(),
        ),
        ChangeNotifierProvider(
          create: (_) => ProjectProvider()..loadProjects(),
        ),
        ChangeNotifierProxyProvider<GameProvider, TaskProvider>(
          create: (context) => TaskProvider(context.read<GameProvider>())..loadTasks(),
          update: (context, gameProvider, previousTaskProvider) {
            return previousTaskProvider ?? TaskProvider(gameProvider)..loadTasks();
          },
        ),
      ],
      child: MaterialApp(
        title: 'Grimorio del Guardián',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const SplashScreen(),
      ),
    );
  }
}

class RootSwitch extends StatelessWidget {
  const RootSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final hasCharacter = context.select<GameProvider, bool>((p) => p.hasCharacter);
    if (hasCharacter) {
      return const DashboardScreen();
    } else {
      return const CharacterCreationScreen();
    }
  }
}