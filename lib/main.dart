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
  // Aseguramos que el motor de Flutter esté listo antes de ejecutar código asíncrono
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializamos la Base de Datos Local (SharedPreferences)
  await LocalStorageService().init();
  
  // Inicializamos el formato de fechas para español (Esencial para el Grimorio/Calendario)
  await initializeDateFormatting('es_ES', null);

  runApp(const GrimorioApp());
}

class GrimorioApp extends StatelessWidget {
  const GrimorioApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MULTIPROVIDER: Aquí inyectamos la lógica en toda la app
    return MultiProvider(
      providers: [
        // 1. GameProvider: Carga el personaje (Nivel, HP, Clase)
        ChangeNotifierProvider(
          create: (_) => GameProvider()..loadCharacter(),
        ),
        
        // 2. TaskProvider: Carga las tareas del Grimorio
        ChangeNotifierProvider(
          create: (_) => TaskProvider()..loadTasks(),
        ),
        
        // 3. ProjectProvider: Carga las Gestas/Proyectos
        ChangeNotifierProvider(
          create: (_) => ProjectProvider()..loadProjects(),
        ),
      ],
      child: MaterialApp(
        title: 'Grimorio del Guardián',
        debugShowCheckedModeBanner: false, // Quitamos la etiqueta "Debug"
        
        // Aplicamos nuestro tema "Grimorio Antiguo"
        theme: AppTheme.theme,
        
        // ROOT SWITCH: El portero que decide a dónde vas
        home: const RootSwitch(),
      ),
    );
  }
}

/// Este Widget decide qué pantalla mostrar al arrancar
class RootSwitch extends StatelessWidget {
  const RootSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    // Escuchamos al GameProvider para ver si hay un personaje cargado
    // Usamos 'select' para que este widget solo se reconstruya si cambia 'hasCharacter'
    final hasCharacter = context.select<GameProvider, bool>((p) => p.hasCharacter);

    if (hasCharacter) {
      // Si ya existe el Guardián, vamos al Hub Principal
      return const DashboardScreen();
    } else {
      // Si es la primera vez, vamos a la Creación de Personaje
      return const CharacterCreationScreen();
    }
  }
}