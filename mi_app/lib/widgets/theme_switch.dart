import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class ThemeSwitch extends StatelessWidget {
  final double? iconSize;
  final Color? lightIconColor;
  final Color? darkIconColor;

  const ThemeSwitch({
    super.key,
    this.iconSize,
    this.lightIconColor,
    this.darkIconColor,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return IconButton(
      icon: Icon(
        isDarkMode ? Icons.light_mode : Icons.dark_mode,
        size: iconSize ?? 24,
        color: isDarkMode 
            ? lightIconColor ?? Colors.amber.shade400
            : darkIconColor ?? Colors.blueGrey.shade600,
      ),
      onPressed: () {
        themeProvider.toggleTheme();
      },
      tooltip: isDarkMode ? 'Cambiar a tema claro' : 'Cambiar a tema oscuro',
    );
  }
}