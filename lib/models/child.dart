import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:happybee/core/config.dart';

/// Avatares disponibles (se guarda el id; se muestra el emoji).
class Avatars {
  Avatars._();
  static const Map<String, String> all = {
    'bear': '🐻',
    'fox': '🦊',
    'panda': '🐼',
    'lion': '🦁',
    'frog': '🐸',
    'octopus': '🐙',
    'unicorn': '🦄',
    'dino': '🦖',
  };
  static String emoji(String id) => all[id] ?? '🐝';
}

/// Perfil infantil (children/{childId}).
class Child {
  const Child({
    required this.id,
    required this.apoderadoUid,
    required this.nombre,
    required this.edad,
    required this.avatar,
  });

  final String id;
  final String apoderadoUid;
  final String nombre;
  final int edad;
  final String avatar;

  factory Child.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Child(
      id: doc.id,
      apoderadoUid: (d['apoderadoUid'] ?? '') as String,
      nombre: (d['nombre'] ?? '') as String,
      edad: (d['edad'] as num?)?.toInt() ?? AppConfig.minChildAge,
      avatar: (d['avatar'] ?? 'bear') as String,
    );
  }
}
