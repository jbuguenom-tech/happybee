/// Configuración global de HappyBee.
class AppConfig {
  AppConfig._();

  /// Duración total de la sesión en segundos (RF-06). Por defecto 120 = 2 min.
  /// Para pruebas rápidas: flutter run --dart-define=SESSION_SECONDS=20
  static const int sessionSeconds =
      int.fromEnvironment('SESSION_SECONDS', defaultValue: 120);

  /// Rango de edad del perfil infantil (RF-03).
  static const int minChildAge = 7;
  static const int maxChildAge = 12;

  /// La foto aleatoria se toma entre el 20 % y el 85 % de la sesión (RF-08).
  static const double captureWindowStart = 0.20;
  static const double captureWindowEnd = 0.85;

  /// Si el usuario termina antes de estos segundos, la sesión queda "cancelada".
  static const int cancelThresholdSeconds = 10;

  /// Tiempo máximo de espera de red antes de dejar la escritura en cola.
  static const Duration networkTimeout = Duration(seconds: 20);
  static const Duration uploadTimeout = Duration(seconds: 30);
}

/// Nombres de colecciones Firestore (ver docs/database-model.md).
class Collections {
  Collections._();
  static const String users = 'users';
  static const String children = 'children';
  static const String sessions = 'brushing_sessions';
}
