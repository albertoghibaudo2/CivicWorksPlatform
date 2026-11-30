import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  Map<String, String> _localizedStrings = {};

  static const Map<String, String> _defaultTranslationsEs = {
    'loginTitle': 'Civic Works',
    'emailLabel': 'Email',
    'passwordLabel': 'Contraseña',
    'loginButton': 'INGRESAR',
    'createAccount': 'Crear Cuenta (Ciudadano o Empresa)',
    'forgotPassword': '¿Olvidaste tu contraseña?',
    'verifyEmail': 'Verificar Email',
    'appTitle': 'Civic Works Argentina',
    'dashboardHome': 'Panel Principal',
    'notifications': 'Notificaciones',
    'projects': 'Proyectos',
    'profile': 'Perfil',
    'logout': 'Cerrar sesión',
    'createProject': 'Crear Proyecto Nuevo',
    'mapView': 'Ver en Mapa',
    'feedUpdates': 'Actualizaciones',
    'forgotPasswordTitle': 'Recuperar Contraseña',
    'enterEmailToRecover': 'Ingresá tu email para recuperar',
    'cancel': 'Cancelar',
    'search': 'Buscar',
    'userNotFound': 'Usuario no encontrado',
    'securityQuestion': 'Pregunta de Seguridad',
    'yourAnswer': 'Tu respuesta',
    'newPassword': 'Nueva Contraseña',
    'reset': 'Restablecer',
  };

  static const Map<String, String> _defaultTranslationsEn = {
    'loginTitle': 'Civic Works',
    'emailLabel': 'Email',
    'passwordLabel': 'Password',
    'loginButton': 'LOG IN',
    'createAccount': 'Create Account (Citizen or Company)',
    'forgotPassword': 'Forgot password?',
    'verifyEmail': 'Verify Email',
    'appTitle': 'Civic Works Argentina',
    'dashboardHome': 'Dashboard',
    'notifications': 'Notifications',
    'projects': 'Projects',
    'profile': 'Profile',
    'logout': 'Log out',
    'createProject': 'Create New Project',
    'mapView': 'Map View',
    'feedUpdates': 'Updates',
    'forgotPasswordTitle': 'Recover Password',
    'enterEmailToRecover': 'Enter your email to recover',
    'cancel': 'Cancel',
    'search': 'Search',
    'userNotFound': 'User not found',
    'securityQuestion': 'Security Question',
    'yourAnswer': 'Your answer',
    'newPassword': 'New Password',
    'reset': 'Reset',
  };

  AppLocalizations(this.locale) {
    _localizedStrings = Map.from(
      locale.languageCode == 'en' ? _defaultTranslationsEn : _defaultTranslationsEs,
    );
  }

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('es', ''));
  }

  String translate(String key) {
    return _localizedStrings[key] ??
        _defaultTranslationsEs[key] ??
        key;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'es'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
