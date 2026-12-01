import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:happybee/models/child.dart';
import 'package:happybee/providers.dart';
import 'package:happybee/widgets/common.dart';
import 'package:happybee/widgets/session_tile.dart';

/// Historial completo de sesiones de un perfil (RF-05 / RF-26).
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key, required this.child});
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Historial de ${child.nombre}')),
      body: sessions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => ErrorView(
          message: 'No pudimos cargar el historial.\n$e',
          onRetry: () => ref.invalidate(sessionsProvider),
        ),
        data: (all) {
          final mine = all.where((s) => s.childId == child.id).toList();
          if (mine.isEmpty) {
            return const Center(child: Text('Aún no hay sesiones registradas.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: mine.length,
            separatorBuilder: (context, i) => const SizedBox(height: 8),
            itemBuilder: (context, i) => SessionTile(session: mine[i]),
          );
        },
      ),
    );
  }
}
