import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

// Imports de Lógica
import 'logic/game_provider.dart';
import 'logic/task_provider.dart';

// Import de Pantallas (AQUÍ ESTABA EL ERROR, FALTABA ESTA LÍNEA)
import 'ui/screens/pantalla_carga.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  
  initializeDateFormatting().then((_) {
    runApp(const GrimorioApp());
  });
}

class GrimorioApp extends StatelessWidget {
  const GrimorioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: MaterialApp(
        title: 'Grimorio Digital',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFFFDF5E6),
          primaryColor: const Color(0xFF5D4037),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5D4037)),
          useMaterial3: true,
          textTheme: GoogleFonts.cinzelTextTheme(),
        ),
        // Ahora sí reconocerá la clase porque la importamos arriba
        home: const PantallaCarga(),
      ),
    );
  }
}