import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:happybee/core/config.dart';
import 'package:happybee/models/child.dart';

/// RF-03: crear, consultar y actualizar el perfil infantil.
class ChildRepository {
  ChildRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(Collections.children);

  /// Solo los perfiles del apoderado (la regla de Firestore también lo exige).
  Stream<List<Child>> watchChildren(String uid) {
    return _col.where('apoderadoUid', isEqualTo: uid).snapshots().map((snap) {
      final list = snap.docs.map(Child.fromDoc).toList();
      list.sort(
          (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
      return list;
    });
  }

  /// Devuelve el id del documento creado.
  Future<String> create({
    required String uid,
    required String nombre,
    required int edad,
    required String avatar,
  }) async {
    final ref = _col.doc();
    await _queued(ref.set({
      'apoderadoUid': uid,
      'nombre': nombre.trim(),
      'edad': edad,
      'avatar': avatar,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }));
    return ref.id;
  }

  Future<void> update({
    required String childId,
    required String nombre,
    required int edad,
    required String avatar,
  }) {
    return _queued(_col.doc(childId).update({
      'nombre': nombre.trim(),
      'edad': edad,
      'avatar': avatar,
      'updatedAt': FieldValue.serverTimestamp(),
    }));
  }

  /// Firestore confirma la escritura solo con red. Si no hay conexión, la
  /// escritura queda en cola local y se sincroniza al reconectar.
  Future<void> _queued(Future<void> write) async {
    try {
      await write.timeout(AppConfig.networkTimeout);
    } on TimeoutException {
      debugPrint('Escritura en cola (sin confirmación del servidor).');
    }
  }
}
