import '../../l10n/app_localizations.dart';

class Validators {
  static String? validateRequired(String? value, String errorMessage) {
    if (value == null || value.isEmpty) {
      return errorMessage;
    }
    return null;
  }

  static String? validateEmail(String? value, AppLocalizations locales) {
    if (value == null || value.isEmpty) {
      return locales.ingresaCorreo;
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return locales.correoInvalido;
    }
    return null;
  }

  static String? validatePassword(String? value, AppLocalizations locales) {
    if (value == null || value.isEmpty) {
      return locales.ingresaContrasena;
    }
    if (value.length < 6) {
      return locales.contrasenaCorta;
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? value, 
    String password, 
    AppLocalizations locales
  ) {
    if (value == null || value.isEmpty) {
      return locales.confirmaContrasena;
    }
    if (value != password) {
      return locales.contrasenasNoCoinciden;
    }
    return null;
  }
}