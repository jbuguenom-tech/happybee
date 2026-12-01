import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:happybee/core/formatters.dart';
import 'package:happybee/core/theme/brand_colors.dart';
import 'package:happybee/models/brushing_session.dart';
import 'package:happybee/providers.dart';

/// Fila del historial (RF-05 / RF-26).
class SessionTile extends StatelessWidget {
  const SessionTile({super.key, required this.session});
  final BrushingSession session;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (session.estado) {
      SessionStatus.completada => (Icons.check_circle, BrandColors.success),
      SessionStatus.interrumpida => (Icons.timelapse, BrandColors.warning),
      _ => (Icons.cancel, BrandColors.error),
    };
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(formatDateTime(session.fecha)),
        subtitle: Text(
          '${formatDurationLong(session.duracion)} de '
          '${formatDurationLong(session.duracionObjetivo)} · '
          '${SessionStatus.label(session.estado)}\n'
          '${EvidenceStatus.label(session.estadoEvidencia)}',
        ),
        isThreeLine: true,
        trailing: session.tieneEvidencia
            ? const Icon(Icons.photo_camera, color: BrandColors.blue)
            : const Icon(Icons.no_photography, color: BrandColors.skyDark),
        onTap: session.tieneEvidencia
            ? () => showEvidenceDialog(context, session)
            : null,
      ),
    );
  }
}

void showEvidenceDialog(BuildContext context, BrushingSession session) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Evidencia · ${formatDateTime(session.fecha)}'),
      content: SizedBox(
        width: 300,
        child: EvidenceImage(path: session.evidenciaPath!),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    ),
  );
}

/// Descarga la foto desde Storage con credenciales del usuario autenticado.
class EvidenceImage extends ConsumerStatefulWidget {
  const EvidenceImage({super.key, required this.path});
  final String path;

  @override
  ConsumerState<EvidenceImage> createState() => _EvidenceImageState();
}

class _EvidenceImageState extends ConsumerState<EvidenceImage> {
  late final Future<Uint8List?> _future;

  @override
  void initState() {
    super.initState();
    _future = ref.read(sessionRepositoryProvider).evidenceBytes(widget.path);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final bytes = snap.data;
        if (snap.hasError || bytes == null) {
          return const SizedBox(
            height: 120,
            child: Center(child: Text('No se pudo cargar la foto.')),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.memory(bytes, fit: BoxFit.cover),
        );
      },
    );
  }
}
