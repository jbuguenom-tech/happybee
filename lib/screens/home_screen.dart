import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:happybee/core/formatters.dart';
import 'package:happybee/core/stats.dart';
import 'package:happybee/core/theme/brand_colors.dart';
import 'package:happybee/models/brushing_session.dart';
import 'package:happybee/models/child.dart';
import 'package:happybee/providers.dart';
import 'package:happybee/screens/brushing_session_screen.dart';
import 'package:happybee/screens/child_form_screen.dart';
import 'package:happybee/screens/history_screen.dart';
import 'package:happybee/widgets/common.dart';
import 'package:happybee/widgets/session_tile.dart';

/// Panel del apoderado (RF-26, SPEC-005).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres salir de tu cuenta?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(childrenProvider);
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset('assets/brand/logo/isotipo.png'),
        ),
        title: const Text('Panel del apoderado'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
      body: children.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => ErrorView(
          message: 'No pudimos cargar los perfiles.\n$e',
          onRetry: () => ref.invalidate(childrenProvider),
        ),
        data: (list) =>
            list.isEmpty ? const _EmptyState() : _Dashboard(children: list),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/brand/logo/isotipo.png', width: 220),
            const SizedBox(height: 16),
            Text('¡Empecemos!',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
              'Crea el perfil de tu hijo/a para iniciar su primera sesión de cepillado.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            WideButton(
              label: 'Crear perfil infantil',
              icon: Icons.add,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ChildFormScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({required this.children});
  final List<Child> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedChildIdProvider);
    final child = children.firstWhere(
      (c) => c.id == selectedId,
      orElse: () => children.first,
    );

    final sessionsAsync = ref.watch(sessionsProvider);
    final all = sessionsAsync.when(
      data: (s) => s,
      loading: () => const <BrushingSession>[],
      error: (e, st) => const <BrushingSession>[],
    );
    final mine = all.where((s) => s.childId == child.id).toList();
    final stats = computeStats(mine);
    final theme = Theme.of(context);
    final nav = Navigator.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in children)
              ChoiceChip(
                avatar: Text(Avatars.emoji(c.avatar)),
                label: Text(c.nombre),
                selected: c.id == child.id,
                selectedColor: BrandColors.yellow,
                onSelected: (_) =>
                    ref.read(selectedChildIdProvider.notifier).select(c.id),
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: 18),
              label: const Text('Agregar'),
              onPressed: () => nav.push(
                MaterialPageRoute<void>(builder: (_) => const ChildFormScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: BrandColors.sky,
                  child: Text(Avatars.emoji(child.avatar),
                      style: const TextStyle(fontSize: 34)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(child.nombre, style: theme.textTheme.titleLarge),
                      Text('${child.edad} años'),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Editar perfil',
                  icon: const Icon(Icons.edit, color: BrandColors.blue),
                  onPressed: () => nav.push(
                    MaterialPageRoute<void>(
                      builder: (_) => ChildFormScreen(child: child),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        WideButton(
          label: '¡Iniciar cepillado!',
          icon: Icons.brush,
          onPressed: () => nav.push(
            MaterialPageRoute<void>(
              builder: (_) => BrushingSessionScreen(child: child),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Seguimiento', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        if (sessionsAsync.hasError)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('No pudimos cargar las sesiones. Revisa tu conexión.',
                style: TextStyle(color: BrandColors.error)),
          ),
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.event_note,
                label: 'Sesiones',
                value: '${stats.total}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                icon: Icons.verified,
                label: 'Completadas',
                value: '${stats.completadas}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.timer,
                label: 'Promedio',
                value: stats.total == 0
                    ? '—'
                    : formatDurationLong(stats.promedioSegundos),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                icon: Icons.local_fire_department,
                label: 'Racha (días)',
                value: '${stats.rachaDias}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text('Últimas sesiones', style: theme.textTheme.titleLarge),
            ),
            TextButton(
              onPressed: () => nav.push(
                MaterialPageRoute<void>(
                  builder: (_) => HistoryScreen(child: child),
                ),
              ),
              child: const Text('Ver historial'),
            ),
          ],
        ),
        if (mine.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Aún no hay sesiones. ¡Inicia la primera!'),
            ),
          )
        else
          for (final s in mine.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SessionTile(session: s),
            ),
      ],
    );
  }
}
