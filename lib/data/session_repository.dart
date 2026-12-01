import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:happybee/core/config.dart';
import 'package:happybee/models/brushing_session.dart';

class FinalizeResult {
  const FinalizeResult({required this.session, required this.pendingSync});
  final BrushingSession session;

  /// true si el servidor no confirmó a tiempo (queda en cola y se sincroniza).
  final bool pendingSync;
}

/// RF-05 / RF-08 / RF-26: registro de cepillado y evidencia.
class SessionRepository {
  SessionRepository(this._db, this._storage);

  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(Collections.sessions);

  /// Un único id por sesión: guardar dos veces sobrescribe el mismo documento
  /// (nunca se duplica).
  String newSessionId() => _col.doc().id;

  Stream<List<BrushingSession>> watchSessions(String uid) {
    return _col.where('apoderadoUid', isEqualTo: uid).snapshots().map((snap) {
      final list = snap.docs.map(BrushingSession.fromDoc).toList();
      list.sort((a, b) => b.fecha.compareTo(a.fecha));
      return list;
    });
  }

  /// 1) Sube la foto (si existe) a Storage. 2) Guarda el registro en Firestore
  /// con la referencia. Si falla la subida, la sesión se guarda igual sin foto.
  Future<FinalizeResult> finalizeSession({
    required String sessionId,
    required String uid,
    required String childId,
    required DateTime fecha,
    required int duracion,
    required int objetivo,
    required String estado,
    required String estadoEvidencia,
    File? evidencia,
  }) async {
    var evidenceStatus = estadoEvidencia;
    String? path;

    if (evidencia != null) {
      final candidate = 'evidence/$uid/$childId/$sessionId.jpg';
      try {
        await _storage
            .ref(candidate)
            .putFile(
              evidencia,
              SettableMetadata(
                contentType: 'image/jpeg',
                customMetadata: {'sessionId': sessionId},
              ),
            )
            .timeout(AppConfig.uploadTimeout);
        path = candidate;
        evidenceStatus = EvidenceStatus.capturada;
      } catch (e) {
        debugPrint('Fallo al subir evidencia: $e');
        evidenceStatus = EvidenceStatus.errorSubida;
      }
    }

    final session = BrushingSession(
      id: sessionId,
      childId: childId,
      apoderadoUid: uid,
      fecha: fecha,
      duracion: duracion,
      duracionObjetivo: objetivo,
      estado: estado,
      estadoEvidencia: evidenceStatus,
      evidenciaPath: path,
    );

    var pending = false;
    try {
      await _col
          .doc(sessionId)
          .set(session.toMap())
          .timeout(AppConfig.networkTimeout);
    } on TimeoutException {
      pending = true;
    }
    return FinalizeResult(session: session, pendingSync: pending);
  }

  /// Descarga autenticada (la regla de Storage restringe la lectura al dueño).
  Future<Uint8List?> evidenceBytes(String path) {
    return _storage.ref(path).getData(3 * 1024 * 1024);
  }
}
