import 'package:happybee/models/brushing_session.dart';

/// Datos básicos de seguimiento para el panel del apoderado (RF-26).
class BrushingStats {
  const BrushingStats({
    required this.total,
    required this.completadas,
    required this.promedioSegundos,
    required this.rachaDias,
    this.ultima,
  });

  final int total;
  final int completadas;
  final int promedioSegundos;

  /// Días consecutivos (hasta hoy o ayer) con al menos una sesión completada.
  final int rachaDias;
  final DateTime? ultima;

  static const BrushingStats empty = BrushingStats(
    total: 0,
    completadas: 0,
    promedioSegundos: 0,
    rachaDias: 0,
  );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime _prevDay(DateTime d) => DateTime(d.year, d.month, d.day - 1);

BrushingStats computeStats(List<BrushingSession> sessions, {DateTime? now}) {
  if (sessions.isEmpty) return BrushingStats.empty;

  final today = _day(now ?? DateTime.now());
  final completed =
      sessions.where((s) => s.estado == SessionStatus.completada).toList();
  final totalSeconds = sessions.fold<int>(0, (sum, s) => sum + s.duracion);

  final days = completed.map((s) => _day(s.fecha)).toSet();
  var streak = 0;
  var cursor = days.contains(today) ? today : _prevDay(today);
  while (days.contains(cursor)) {
    streak++;
    cursor = _prevDay(cursor);
  }

  DateTime? latest;
  for (final s in sessions) {
    if (latest == null || s.fecha.isAfter(latest)) latest = s.fecha;
  }

  return BrushingStats(
    total: sessions.length,
    completadas: completed.length,
    promedioSegundos: (totalSeconds / sessions.length).round(),
    rachaDias: streak,
    ultima: latest,
  );
}
