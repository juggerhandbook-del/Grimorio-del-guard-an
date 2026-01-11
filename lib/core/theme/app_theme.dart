import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      
      // Esquema de Colores
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brownLeather,
        primary: AppColors.brownLeather,
        secondary: AppColors.goldAccent,
        surface: AppColors.creamParchment,
        background: AppColors.creamParchment,
        error: AppColors.bloodRed,
        onPrimary: AppColors.goldAccent, // Texto sobre botones primarios
        onSurface: AppColors.brownLeather, // Texto sobre el fondo
      ),
      
      scaffoldBackgroundColor: AppColors.creamParchment,

      // Tipografía (Cinzel para todo)
      textTheme: GoogleFonts.cinzelTextTheme().apply(
        bodyColor: AppColors.brownLeather,
        displayColor: AppColors.brownLeather,
      ),

      // Estilo del AppBar (Barra superior)
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.brownLeather,
        foregroundColor: AppColors.goldAccent,
        centerTitle: true,
        elevation: 4,
        titleTextStyle: GoogleFonts.cinzel(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.goldAccent,
        ),
      ),

      // Estilo de Botones Elevados
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brownLeather,
          foregroundColor: AppColors.goldAccent,
          textStyle: GoogleFonts.cinzel(fontSize: 16, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8), // Bordes ligeramente redondeados
            side: const BorderSide(color: AppColors.goldAccent, width: 1),
          ),
        ),
      ),

      // Estilo de Inputs (Cajas de texto)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.brownLeather),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.brownLeather),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.goldAccent, width: 2),
        ),
        labelStyle: const TextStyle(color: AppColors.brownLeather),
      ),
      
      // Estilo de la barra de navegación inferior
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.brownLeather,
        indicatorColor: AppColors.goldAccent,
        labelTextStyle: MaterialStateProperty.all(
          const TextStyle(color: AppColors.creamParchment, fontSize: 12),
        ),
        iconTheme: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return const IconThemeData(color: AppColors.brownLeather);
          }
          return const IconThemeData(color: AppColors.creamParchment);
        }),
      ),
    );
  }
}