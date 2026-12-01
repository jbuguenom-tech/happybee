/// Estados de una sesión de cepillado (valores guardados en Firestore).
class SessionStatus {
  SessionStatus._();
  static const String completada = 'completada';
  static const String interrumpida = 'interrumpida';
  static const String cancelada = 'cancelada';

  static String label(String s) {
    switch (s) {
      case completada:
        return 'Completada';
      case interrumpida:
        return 'Interrumpida';
      case cancelada:
        return 'Cancelada';
      default:
        return s;
    }
  }
}

/// Estados de la evidencia fotográfica (RF-08).
class EvidenceStatus {
  EvidenceStatus._();
  static const String capturada = 'capturada';
  static const String permisoDenegado = 'permiso_denegado';
  static const String camaraNoDisponible = 'camara_no_disponible';
  static const String errorSubida = 'error_subida';
  static const String omitidaPorUsuario = 'omitida_por_usuario';
  static const String sinCaptura = 'sin_captura';

  static String label(String s) {
    switch (s) {
      case capturada:
        return 'Foto capturada';
      case permisoDenegado:
        return 'Sin foto: permiso de cámara denegado';
      case camaraNoDisponible:
        return 'Sin foto: cámara no disponible';
      case errorSubida:
        return 'Foto tomada, pero no se pudo subir';
      case omitidaPorUsuario:
        return 'Sin foto: elegiste no usar la cámara';
      case sinCaptura:
        return 'Sin foto: la sesión terminó antes de la captura';
      default:
        return s;
    }
  }
}
