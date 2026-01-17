// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/theme/app_theme.dart';
import 'data/services/local_storage_service.dart';

import 'logic/game_provider.dart';
import 'logic/task_provider.dart';
import 'logic/project_provider.dart';

import 'features/dashboard/screen/dashboard_screen.dart';
import 'features/character/screen/character_creation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageService().init();
  await initializeDateFormatting('es_ES', null);
  runApp(const GrimorioApp());
}

class GrimorioApp extends StatelessWidget {
  const GrimorioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. GameProvider se crea primero, ya que no depende de nada.
        ChangeNotifierProvider(
          create: (_) => GameProvider()..loadCharacter(),
        ),
        
        // 2. ProjectProvider tampoco tiene dependencias complejas.
        ChangeNotifierProvider(
          create: (_) => ProjectProvider()..loadProjects(),
        ),

        // 3. ¡AQUÍ ESTÁ LA CONEXIÓN!
        // Usamos ChangeNotifierProxyProvider para crear TaskProvider.
        // Éste "escucha" a GameProvider y se lo pasa a TaskProvider.
        ChangeNotifierProxyProvider<GameProvider, TaskProvider>(
          // 'create' crea la instancia inicial. Le pasamos el GameProvider
          // existente usando `read` para que no se reconstruya innecesariamente.
          create: (context) => TaskProvider(context.read<GameProvider>())..loadTasks(),
          
          // 'update' se asegura de que si GameProvider alguna vez cambiara
          // (lo cual es raro), TaskProvider recibiría la nueva instancia.
          update: (context, gameProvider, previousTaskProvider) {
            // Reutilizamos la instancia anterior si es posible, o creamos una nueva
            // si es la primera vez (previousTaskProvider es null).
            return previousTaskProvider ?? TaskProvider(gameProvider)..loadTasks();
          },
        ),
      ],
      child: MaterialApp(
        title: 'Grimorio del Guardián',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const RootSwitch(),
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