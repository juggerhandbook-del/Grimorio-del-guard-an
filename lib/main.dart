import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // Para el calendario en español

// 1. IMPORTS DE CAPAS CORE Y DATA
import 'core/theme/app_theme.dart';
import 'data/services/local_storage_service.dart';

// 2. IMPORTS DE LA LÓGICA (PROVIDERS)
import 'logic/game_provider.dart';
import 'logic/task_provider.dart';
import 'logic/project_provider.dart';

// 3. IMPORTS DE LAS PANTALLAS PRINCIPALES
import 'features/dashboard/screen/dashboard_screen.dart';
import 'features/character/screen/character_creation_screen.dart';

void main() async {
  // --- EL RITUAL DE INVOCACIÓN INICIAL ---

  // 1. Aseguramos que el motor de Flutter esté listo.
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Despertamos la memoria del Grimorio (SharedPreferences).
  await LocalStorageService().init();
  
  // 3. Enseñamos al Grimorio a hablar en nuestro idioma (fechas en español).
  await initializeDateFormatting('es_ES', null);

  // 4. Una vez completado el ritual, abrimos el Grimorio.
  runApp(const GrimorioApp());
}

class GrimorioApp extends StatelessWidget {
  const GrimorioApp({super.key});

  @override
  Widget build(BuildContext context) {
    // --- EL CÍRCULO MÁGICO: MULTIPROVIDER ---
    // Aquí invocamos y hacemos disponibles todos nuestros espíritus de lógica (Providers)
    // para cualquier Widget descendiente que los necesite.
    return MultiProvider(
      providers: [
        // 1. El espíritu del Guardián: Carga el estado del personaje.
        ChangeNotifierProvider(
          create: (_) => GameProvider()..loadCharacter(),
        ),
        
        // 2. El espíritu de las Misiones: Carga las tareas diarias.
        ChangeNotifierProvider(
          create: (_) => TaskProvider()..loadTasks(),
        ),
        
        // 3. El espíritu de las Sagas: Carga los proyectos a largo plazo.
        //    ¡ESTA ES LA LÍNEA CLAVE! Está implementada perfectamente.
        //    Crea el ProjectProvider y DE INMEDIATO llama a `loadProjects`.
        ChangeNotifierProvider(
          create: (_) => ProjectProvider()..loadProjects(),
        ),
      ],
      child: MaterialApp(
        title: 'Grimorio del Guardián',
        debugShowCheckedModeBanner: false,
        
        theme: AppTheme.theme,
        
        // El guardián del umbral que decide la primera pantalla a mostrar.
        home: const RootSwitch(),
      ),
    );
  }
}

/// Este Widget es el portero. Decide si mostrar la creación de personaje
/// o el panel principal si el personaje ya existe.
class RootSwitch extends StatelessWidget {
  const RootSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    // Escucha al GameProvider para saber si ya existe un Guardián.
    final hasCharacter = context.select<GameProvider, bool>((p) => p.hasCharacter);

    if (hasCharacter) {
      // Si existe, vamos al Hub Principal.
      return const DashboardScreen();
    } else {
      // Si no, vamos a la Creación de Personaje.
      return const CharacterCreationScreen();
    }
  }
}