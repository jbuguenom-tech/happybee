import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:happybee/data/auth_repository.dart';
import 'package:happybee/data/child_repository.dart';
import 'package:happybee/data/session_repository.dart';
import 'package:happybee/models/brushing_session.dart';
import 'package:happybee/models/child.dart';

// ---------- Repositorios ----------
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(FirebaseAuth.instance, FirebaseFirestore.instance),
);

final childRepositoryProvider = Provider<ChildRepository>(
  (ref) => ChildRepository(FirebaseFirestore.instance),
);

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(
    FirebaseFirestore.instance,
    FirebaseStorage.instance,
  ),
);

// ---------- Estado de autenticación ----------
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// uid del apoderado autenticado (null si no hay sesión).
final currentUidProvider = Provider<String?>((ref) {
  final auth = ref.watch(authStateProvider);
  return auth.when(
    data: (user) => user?.uid,
    loading: () => null,
    error: (e, s) => null,
  );
});

// ---------- Datos en tiempo real ----------
final childrenProvider = StreamProvider<List<Child>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <Child>[]);
  return ref.watch(childRepositoryProvider).watchChildren(uid);
});

final sessionsProvider = StreamProvider<List<BrushingSession>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <BrushingSession>[]);
  return ref.watch(sessionRepositoryProvider).watchSessions(uid);
});

// ---------- Perfil seleccionado en el panel ----------
class SelectedChildNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedChildIdProvider =
    NotifierProvider<SelectedChildNotifier, String?>(SelectedChildNotifier.new);
