import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:happybee/core/config.dart';

/// Error de autenticación con mensaje comprensible para el usuario (P-03).
class AuthFailure implements Exception {
  AuthFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// RF-01 / RF-02: registro, inicio y cierre de sesión con Firebase Authentication.
class AuthRepository {
  AuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> register({
    required String nombre,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user != null) {
        await user.updateDisplayName(nombre.trim());
        await _ensureUserDocumentSafely(user, nombre: nombre.trim());
      }
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user != null) await _ensureUserDocumentSafely(user);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_messageFor(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// Crea users/{uid} si no existe. Falla en silencio: el perfil de usuario
  /// no es crítico para el flujo principal.
  Future<void> _ensureUserDocumentSafely(User user, {String? nombre}) async {
    try {
      final ref = _db.collection(Collections.users).doc(user.uid);
      final snap = await ref.get();
      if (snap.exists) return;
      await ref.set({
        'nombre': (nombre ?? user.displayName ?? 'Apoderado'),
        'email': user.email ?? '',
        'rol': 'apoderado',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('No se pudo crear users/${user.uid}: $e');
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-email':
        return 'El correo no tiene un formato válido.';
      case 'user-disabled':
        return 'Esta cuenta fue deshabilitada.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Correo o contraseña incorrectos.';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo.';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres).';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet e inténtalo de nuevo.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento y reintenta.';
      case 'operation-not-allowed':
        return 'El acceso con correo no está habilitado en Firebase.';
      default:
        return 'No pudimos completar la operación ($code).';
    }
  }
}
