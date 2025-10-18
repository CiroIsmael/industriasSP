import 'package:flutter/material.dart';

class AppStyles {
  // Nueva paleta de colores azul-blanco
  static const Color deepBlue = Color(0xFF1565C0);      // #1565C0 - Azul profundo
  static const Color primaryBlue = Color(0xFF1976D2);   // #1976D2 - Azul principal
  static const Color mediumBlue = Color(0xFF42A5F5);    // #42A5F5 - Azul medio
  static const Color lightBlue = Color(0xFF90CAF9);     // #90CAF9 - Azul claro
  static const Color paleBlue = Color(0xFFE3F2FD);      // #E3F2FD - Azul muy claro
  static const Color pureWhite = Color(0xFFFFFFFF);     // #FFFFFF - Blanco puro
  
  // Colores principales para fácil acceso
  static const Color primaryColor = primaryBlue;        // Color principal
  static const Color accentColor = mediumBlue;          // Color de acento
  static const Color lightColor = paleBlue;             // Color claro
  static const Color surfaceColor = pureWhite;          // Color de superficie
  static const Color errorColor = Color(0xFFD32F2F);    // Color de error

  // Tema claro y oscuro
  static ThemeData getLightTheme() {
    return ThemeData.light(useMaterial3: true).copyWith(
      colorScheme: lightColorScheme,
      elevatedButtonTheme: ElevatedButtonThemeData(style: _elevatedButtonStyle),
      textButtonTheme: TextButtonThemeData(style: _textButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: _outlinedButtonStyle),
      inputDecorationTheme: _inputDecorationTheme,
      scaffoldBackgroundColor: lightColorScheme.surface,
      appBarTheme: _appBarTheme,
      cardTheme: CardThemeData(
        elevation: _cardTheme.elevation,
        shape: _cardTheme.shape,
        margin: _cardTheme.margin,
      ),
    );
  }

  static ThemeData getDarkTheme() {
    return ThemeData.dark(useMaterial3: true).copyWith(
      colorScheme: darkColorScheme,
      elevatedButtonTheme: ElevatedButtonThemeData(style: _elevatedButtonStyle),
      textButtonTheme: TextButtonThemeData(style: _textButtonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(style: _outlinedButtonStyle),
      inputDecorationTheme: _inputDecorationTheme,
      scaffoldBackgroundColor: darkColorScheme.surface,
      appBarTheme: _appBarTheme.copyWith(
        backgroundColor: darkColorScheme.surface,
        foregroundColor: darkColorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: _cardTheme.elevation,
        shape: _cardTheme.shape,
        margin: _cardTheme.margin,
        color: darkColorScheme.surface,
      ),
    );
  }

  // Esquemas de color actualizados con paleta azul-blanco
  static const ColorScheme lightColorScheme = ColorScheme.light(
    primary: primaryBlue,
    secondary: mediumBlue,
    tertiary: deepBlue,
    surface: pureWhite,
    surfaceContainerHighest: paleBlue,
    onPrimary: pureWhite,
    onSecondary: pureWhite,
    onSurface: deepBlue,
    background: paleBlue,
    onBackground: deepBlue,
    error: Color(0xFFD32F2F),
  );

  static const ColorScheme darkColorScheme = ColorScheme.dark(
    primary: lightBlue,
    secondary: mediumBlue,
    tertiary: paleBlue,
    surface: Color(0xFF0D1B2A),        // Azul muy oscuro
    surfaceContainerHighest: Color(0xFF1B2951),  // Azul oscuro medio
    onPrimary: Color(0xFF0D1B2A),
    onSecondary: pureWhite,
    onSurface: lightBlue,
    background: Color(0xFF0A1628),     // Azul casi negro
    onBackground: lightBlue,
    error: Color(0xFFFF6B6B),
  );

  // Estilos de botones
  static final ButtonStyle _elevatedButtonStyle = ElevatedButton.styleFrom(
    padding: buttonPadding,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
    textStyle: buttonTextStyle,
  );

  static final ButtonStyle _textButtonStyle = TextButton.styleFrom(
    padding: buttonPadding,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
    textStyle: buttonTextStyle,
  );

  static final ButtonStyle _outlinedButtonStyle = OutlinedButton.styleFrom(
    padding: buttonPadding,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
    textStyle: buttonTextStyle,
  );

  // Tema de AppBar
  static final AppBarTheme _appBarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    titleTextStyle: headingStyle.copyWith(fontSize: 20),
  );

  // Tema de Card
  static final CardTheme _cardTheme = CardTheme(
    elevation: 4,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: defaultCardMargin,
  );

  // Tema de Input
  static final InputDecorationTheme _inputDecorationTheme = InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(borderRadius)),
    contentPadding: formFieldPadding,
    filled: true,
  );

  // Estilos de texto
  static const TextStyle headingStyle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );

  static const TextStyle subheadingStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
  );

  static const TextStyle buttonTextStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  // Padding y márgenes
  static const EdgeInsets screenPadding = EdgeInsets.all(16.0);
  static const EdgeInsets cardPadding = EdgeInsets.all(16.0);
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);
  static const EdgeInsets formFieldPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  static const double borderRadius = 10.0;
  static const EdgeInsets defaultCardMargin = EdgeInsets.symmetric(vertical: 8, horizontal: 16);

  // Métodos utilitarios
  static TextStyle formLabelStyle(BuildContext context) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
  );

  static TextStyle formInputStyle(BuildContext context) => TextStyle(
    color: Theme.of(context).colorScheme.onSurface,
  );

  static BoxDecoration cardDecoration(BuildContext context) => BoxDecoration(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.1),
        blurRadius: 8,
        offset: Offset(0, 2),
      ),
    ],
  );
  
  // Gradientes con nueva paleta azul-blanco
  static LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      primaryBlue,
      mediumBlue,
    ],
  );
  
  static LinearGradient softGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      paleBlue,
      pureWhite,
    ],
  );
  
  static LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      deepBlue,
      primaryBlue,
    ],
  );
  
  static LinearGradient lightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      lightBlue,
      paleBlue,
    ],
  );
  
  // Decoración para contenedores redondeados
  static BoxDecoration roundedContainerDecoration(BuildContext context) => BoxDecoration(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(borderRadius),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.05),
        blurRadius: 5,
        offset: Offset(0, 2),
      ),
    ],
  );
  
  // Color de texto claro para usar sobre fondos oscuros
  static const Color textLightColor = Colors.white;
}