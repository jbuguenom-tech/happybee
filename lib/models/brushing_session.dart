import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:happybee/models/enums.dart';

export 'package:happybee/models/enums.dart';

/// Registro de cepillado (brushing_sessions/{sessionId}).
class BrushingSession {
  const BrushingSession({
    required this.id,
    required this.childId,
    required this.apoderadoUid,
    required this.fecha,
    required this.duracion,
    required this.duracionObjetivo,
    required this.estado,
    required this.estadoEvidencia,
    this.evidenciaPath,
  });

  final String id;
  final String childId;
  final String apoderadoUid;
  final DateTime fecha;

  /// Segundos efectivamente cepillados.
  final int duracion;

  /// Segundos planificados (120 por defecto).
  final int duracionObjetivo;
  final String estado;
  final String estadoEvidencia;

  /// Ruta en Firebase Storage (no una URL pública): evidence/{uid}/{childId}/{id}.jpg
  final String? evidenciaPath;

  bool get tieneEvidencia => evidenciaPath != null && evidenciaPath!.isNotEmpty;

  factory BrushingSession.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return BrushingSession(
      id: doc.id,
      childId: (d['childId'] ?? '') as String,
      apoderadoUid: (d['apoderadoUid'] ?? '') as String,
      fecha: (d['fecha'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      duracion: (d['duracion'] as num?)?.toInt() ?? 0,
      duracionObjetivo: (d['duracionObjetivo'] as num?)?.toInt() ?? 120,
      estado: (d['estado'] ?? SessionStatus.cancelada) as String,
      estadoEvidencia:
          (d['estadoEvidencia'] ?? EvidenceStatus.sinCaptura) as String,
      evidenciaPath: d['evidenciaPath'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'childId': childId,
        'apoderadoUid': apoderadoUid,
        'fecha': Timestamp.fromDate(fecha),
        'duracion': duracion,
        'duracionObjetivo': duracionObjetivo,
        'estado': estado,
        'evidenciaPath': evidenciaPath,
        'estadoEvidencia': estadoEvidencia,
      };
}
