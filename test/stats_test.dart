import 'package:flutter_test/flutter_test.dart';
import 'package:happybee/core/stats.dart';
import 'package:happybee/models/brushing_session.dart';

BrushingSession s(DateTime f, {String estado = SessionStatus.completada, int dur = 120}) =>
    BrushingSession(
      id: f.toIso8601String(),
      childId: 'c1',
      apoderadoUid: 'u1',
      fecha: f,
      duracion: dur,
      duracionObjetivo: 120,
      estado: estado,
      estadoEvidencia: EvidenceStatus.sinCaptura,
    );

void main() {
  final now = DateTime(2026, 11, 29, 20, 0);

  test('sin sesiones devuelve estadísticas vacías', () {
    final r = computeStats(const [], now: now);
    expect(r.total, 0);
    expect(r.rachaDias, 0);
  });

  test('cuenta totales, completadas y promedio', () {
    final r = computeStats([
      s(DateTime(2026, 11, 29, 8), dur: 120),
      s(DateTime(2026, 11, 28, 8), estado: SessionStatus.interrumpida, dur: 60),
    ], now: now);
    expect(r.total, 2);
    expect(r.completadas, 1);
    expect(r.promedioSegundos, 90);
  });

  test('racha de días consecutivos incluyendo hoy', () {
    final r = computeStats([
      s(DateTime(2026, 11, 29, 8)),
      s(DateTime(2026, 11, 28, 20)),
      s(DateTime(2026, 11, 27, 9)),
      s(DateTime(2026, 11, 25, 9)), // hueco: no cuenta
    ], now: now);
    expect(r.rachaDias, 3);
  });

  test('la racha sigue viva si la última sesión fue ayer', () {
    final r = computeStats([
      s(DateTime(2026, 11, 28, 20)),
      s(DateTime(2026, 11, 27, 9)),
    ], now: now);
    expect(r.rachaDias, 2);
  });

  test('sesiones no completadas no suman a la racha', () {
    final r = computeStats([
      s(DateTime(2026, 11, 29, 8), estado: SessionStatus.cancelada, dur: 3),
    ], now: now);
    expect(r.rachaDias, 0);
  });
}
