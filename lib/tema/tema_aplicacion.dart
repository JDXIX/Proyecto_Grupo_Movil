import 'package:flutter/material.dart';

class TemaAplicacion {
  // Colores definidos según la paleta especificada
  static const Color verdePrincipal = Color(0xFF006b3a);
  static const Color verdeOscuro = Color(0xFF004d29);
  static const Color rojo = Color(0xFFcc0000);
  static const Color dorado = Color(0xFFe5b300);
  static const Color fondoClaro = Color(0xFFf4f6f8);
  static const Color textoOscuro = Color(0xFF333333);
  static const Color blanco = Color(0xFFffffff);
  static const Color textoSecundario = Color(0xFF6b6375);
  static const Color tituloTextoFuerte = Color(0xFF08060d);
  static const Color borde = Color(0xFFe5e4e7);
  static const Color fondoCodigo = Color(0xFFf4f3ec);
  static const Color accentoMorado = Color(0xFFaa3bff);

  static ThemeData crearTema() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: verdePrincipal,
        brightness: Brightness.light,
        primary: verdePrincipal,
        secondary: accentoMorado,
        surface: blanco,
        background: fondoClaro,
        error: rojo,
      ),
      scaffoldBackgroundColor: fondoClaro,
      appBarTheme: AppBarTheme(
        backgroundColor: verdePrincipal,
        foregroundColor: blanco,
        elevation: 2,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: blanco,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: blanco,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: borde, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: verdePrincipal,
          foregroundColor: blanco,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: verdePrincipal,
          side: BorderSide(color: verdePrincipal, width: 2),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: blanco,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: borde, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: verdePrincipal, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: rojo, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(color: rojo, width: 2),
        ),
        labelStyle: TextStyle(color: textoSecundario),
        errorStyle: TextStyle(color: rojo, fontSize: 12),
        hintStyle: TextStyle(color: textoSecundario),
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          color: tituloTextoFuerte,
          fontSize: 32,
          fontWeight: FontWeight.w700,
        ),
        displayMedium: TextStyle(
          color: tituloTextoFuerte,
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
        displaySmall: TextStyle(
          color: tituloTextoFuerte,
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: TextStyle(
          color: tituloTextoFuerte,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        headlineSmall: TextStyle(
          color: tituloTextoFuerte,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: tituloTextoFuerte,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: textoOscuro,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        titleSmall: TextStyle(
          color: textoSecundario,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(color: textoOscuro, fontSize: 16),
        bodyMedium: TextStyle(color: textoOscuro, fontSize: 14),
        bodySmall: TextStyle(color: textoSecundario, fontSize: 12),
      ),
    );
  }
}
