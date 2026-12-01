import 'dart:io';
import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:happybee/core/brushing_zones.dart';
import 'package:happybee/core/config.dart';
import 'package:happybee/core/formatters.dart';
import 'package:happybee/core/theme/brand_colors.dart';
import 'package:happybee/data/session_repository.dart';
import 'package:happybee/models/brushing_session.dart';
import 'package:happybee/models/child.dart';
import 'package:happybee/providers.dart';
import 'package:happybee/widgets/common.dart';
import 'package:happybee/widgets/mouth_painter.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

enum _Phase { intro, preparing, running, saving, done }

/// Sesión de cepillado guiada (RF-05, RF-06, RF-07, RF-08 · SPEC-003 y SPEC-004).
class BrushingSessionScreen extends ConsumerStatefulWidget {
  const BrushingSessionScreen({super.key, required this.child});
  final Child child;

  @override
  ConsumerState<BrushingSessionScreen> createState() =>
      _BrushingSessionScreenState();
}

class _BrushingSessionScreenState extends ConsumerState<BrushingSessionScreen>
    with TickerProviderStateMixin {
  // Temporizador 0 → 1 durante AppConfig.sessionSeconds, y vaivén del cepillo.
  late final AnimationController _timer = AnimationController(
    vsync: this,
    duration: const Duration(seconds: AppConfig.sessionSeconds),
  );
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  _Phase _phase = _Phase.intro;

  // Cámara / evidencia
  CameraController? _camera;
  String _evidenceStatus = EvidenceStatus.omitidaPorUsuario;
  File? _photo;
  bool _photoAttempted = false;
  bool _capturing = false;
  late final int _captureAtSecond;

  // Registro
  late final String _sessionId;
  DateTime? _startedAt;
  bool _finishing = false; // evita que una sola acción guarde dos veces
  String _finalEstado = SessionStatus.cancelada;
  int _finalDuration = 0;
  FinalizeResult? _result;
  String? _saveError;

  int get _elapsed =>
      (_timer.value * AppConfig.sessionSeconds).floor().clamp(0, AppConfig.sessionSeconds).toInt();

  @override
  void initState() {
    super.initState();
    _sessionId = ref.read(sessionRepositoryProvider).newSessionId();

    // Instante aleatorio de la captura (RF-08).
    const total = AppConfig.sessionSeconds;
    final lo = (total * AppConfig.captureWindowStart).round();
    final hi = (total * AppConfig.captureWindowEnd).round();
    _captureAtSecond = lo + Random().nextInt(max(1, hi - lo));

    _timer.addListener(_onTick);
    _timer.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _finish(SessionStatus.completada);
      }
    });
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _timer.dispose();
    _sweep.dispose();
    _camera?.dispose();
    super.dispose();
  }

  void _onTick() {
    if (_phase == _Phase.running &&
        !_photoAttempted &&
        !_capturing &&
        _camera != null &&
        _elapsed >= _captureAtSecond) {
      _capture();
    }
  }

  // ---------------------------------------------------------------- inicio
  Future<void> _begin({required bool useCamera}) async {
    if (useCamera) {
      setState(() => _phase = _Phase.preparing);
      await _initCamera();
    } else {
      _evidenceStatus = EvidenceStatus.omitidaPorUsuario;
    }
    if (!mounted) return;
    _startedAt = DateTime.now();
    WakelockPlus.enable(); // la pantalla no se apaga durante el cepillado
    setState(() => _phase = _Phase.running);
    _sweep.repeat(reverse: true);
    _timer.forward();
  }

  /// Inicializar el controlador dispara el permiso del sistema operativo.
  /// Si se deniega o falla, la sesión continúa sin evidencia (SPEC-004 flujo alterno).
  Future<void> _initCamera() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        _evidenceStatus = EvidenceStatus.camaraNoDisponible;
        return;
      }
      final cam = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cams.first,
      );
      final controller = CameraController(
        cam,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      _camera = controller;
      _evidenceStatus = EvidenceStatus.sinCaptura;
    } on CameraException catch (e) {
      const denied = {
        'CameraAccessDenied',
        'CameraAccessDeniedWithoutPrompt',
        'CameraAccessRestricted',
      };
      _evidenceStatus = denied.contains(e.code)
          ? EvidenceStatus.permisoDenegado
          : EvidenceStatus.camaraNoDisponible;
    } catch (_) {
      _evidenceStatus = EvidenceStatus.camaraNoDisponible;
    }
  }

  // --------------------------------------------------------------- captura
  Future<void> _capture() async {
    final cam = _camera;
    if (cam == null || !cam.value.isInitialized || _capturing || _photoAttempted) {
      return;
    }
    _capturing = true;
    _photoAttempted = true; // un solo intento por sesión
    try {
      final shot = await cam.takePicture();
      _photo = File(shot.path);
      _evidenceStatus = EvidenceStatus.capturada;
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📸 ¡Foto tomada! Sigue cepillando'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
      _evidenceStatus = EvidenceStatus.camaraNoDisponible;
    } finally {
      _capturing = false;
    }
  }

  Future<void> _releaseCamera() async {
    final cam = _camera;
    _camera = null;
    try {
      await cam?.dispose();
    } catch (_) {}
  }

  // ------------------------------------------------------------- finalizar
  Future<void> _finish(String estado) async {
    if (_finishing) return;
    _finishing = true;

    final elapsed = estado == SessionStatus.completada ? AppConfig.sessionSeconds : _elapsed;
    _timer.stop();
    _sweep.stop();
    WakelockPlus.disable();

    if (mounted) {
      setState(() {
        _phase = _Phase.saving;
        _finalEstado = estado;
        _finalDuration = elapsed;
        _saveError = null;
      });
    }
    await _releaseCamera();
    await _persist();
  }

  Future<void> _persist() async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      if (mounted) setState(() => _saveError = 'Tu sesión expiró. Vuelve a iniciar sesión.');
      return;
    }
    try {
      final result = await ref.read(sessionRepositoryProvider).finalizeSession(
            sessionId: _sessionId,
            uid: user.uid,
            childId: widget.child.id,
            fecha: _startedAt ?? DateTime.now(),
            duracion: _finalDuration,
            objetivo: AppConfig.sessionSeconds,
            estado: _finalEstado,
            estadoEvidencia: _evidenceStatus,
            evidencia: _photo,
          );
      if (!mounted) return;
      setState(() {
        _result = result;
        _phase = _Phase.done;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _saveError = 'No se pudo guardar la sesión.\n$e');
      }
    }
  }

  /// Reintento seguro: mismo sessionId, por lo tanto no duplica el registro.
  void _retrySave() {
    setState(() => _saveError = null);
    _persist();
  }

  Future<void> _confirmExit() async {
    _timer.stop();
    _sweep.stop();
    final early = _elapsed < AppConfig.cancelThresholdSeconds;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Terminar el cepillado?'),
        content: Text(early
            ? 'La sesión se guardará como cancelada.'
            : 'La sesión se guardará como interrumpida.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Seguir cepillando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Terminar'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (ok == true) {
      _finish(early ? SessionStatus.cancelada : SessionStatus.interrumpida);
    } else {
      _sweep.repeat(reverse: true);
      _timer.forward(); // continúa desde el punto en que se pausó
    }
  }

  // -------------------------------------------------------------------- UI
  @override
  Widget build(BuildContext context) {
    final blocking = _phase == _Phase.running ||
        _phase == _Phase.preparing ||
        _phase == _Phase.saving;
    return PopScope(
      canPop: !blocking,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _phase == _Phase.running) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !blocking,
          title: const Text('Hora de cepillarse'),
        ),
        body: SafeArea(child: _body(context)),
      ),
    );
  }

  Widget _body(BuildContext context) {
    switch (_phase) {
      case _Phase.intro:
        return _intro(context);
      case _Phase.preparing:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Preparando la cámara…\nSi Android pide permiso, acéptalo o recházalo: tú decides.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      case _Phase.running:
        return _running(context);
      case _Phase.saving:
        return _saving(context);
      case _Phase.done:
        return _done(context);
    }
  }

  Widget _intro(BuildContext context) {
    final theme = Theme.of(context);
    final minutes = AppConfig.sessionSeconds / 60;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(child: Text(Avatars.emoji(widget.child.avatar), style: const TextStyle(fontSize: 56))),
        Text(
          '¡Vamos, ${widget.child.nombre}!',
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Cepillaremos ${brushingZones.length} zonas durante '
          '${minutes == minutes.roundToDouble() ? minutes.round() : minutes.toStringAsFixed(1)} min. '
          'Sigue el cepillo con movimientos de barrido.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < brushingZones.length; i++)
          ListTile(
            dense: true,
            leading: CircleAvatar(
              radius: 14,
              backgroundColor: BrandColors.yellow,
              child: Text('${i + 1}', style: const TextStyle(color: BrandColors.black)),
            ),
            title: Text(brushingZones[i].title),
          ),
        const SizedBox(height: 12),
        const Card(
          color: BrandColors.skyMist,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.photo_camera, color: BrandColors.blue),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Foto sorpresa: durante la sesión tomaremos UNA foto con la cámara '
                    'frontal en un momento al azar. Android te pedirá permiso. '
                    'La foto se guarda de forma privada y solo tú puedes verla. '
                    'Si no aceptas, la sesión se guarda igual, sin foto.',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        WideButton(
          label: 'Permitir cámara y empezar',
          icon: Icons.photo_camera,
          onPressed: () => _begin(useCamera: true),
        ),
        const SizedBox(height: 8),
        WideButton(
          label: 'Empezar sin cámara',
          outlined: true,
          onPressed: () => _begin(useCamera: false),
        ),
      ],
    );
  }

  Widget _running(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([_timer, _sweep]),
      builder: (context, _) {
        const total = AppConfig.sessionSeconds;
        final elapsed = _elapsed;
        final remaining = max(0, total - elapsed);
        final zoneIdx = zoneIndexFor(elapsed, total, zones: brushingZones.length);
        final zone = brushingZones[zoneIdx];
        final sweepT = Curves.easeInOut.transform(_sweep.value);
        final cam = _camera;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Zona ${zoneIdx + 1} de ${brushingZones.length}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < brushingZones.length; i++)
                    Container(
                      width: 28,
                      height: 28,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < zoneIdx
                            ? BrandColors.blue
                            : (i == zoneIdx ? BrandColors.yellow : BrandColors.sky),
                        border: Border.all(color: BrandColors.black, width: i == zoneIdx ? 2 : 0),
                      ),
                      child: i < zoneIdx
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : Text('${i + 1}', style: const TextStyle(fontSize: 12)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Stack(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: AspectRatio(
                        aspectRatio: 1.5,
                        child: CustomPaint(
                          painter: MouthPainter(zone: zoneIdx, sweep: sweepT),
                          size: Size.infinite,
                        ),
                      ),
                    ),
                  ),
                  if (cam != null && cam.value.isInitialized)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _CameraBubble(controller: cam, captured: _photoAttempted),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(zone.title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(zone.instruction, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(zone.cheer,
                  style: theme.textTheme.bodyMedium?.copyWith(color: BrandColors.blue),
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              SizedBox(
                width: 120,
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: CircularProgressIndicator(
                        value: _timer.value,
                        strokeWidth: 10,
                        backgroundColor: BrandColors.skyMist,
                        color: BrandColors.blue,
                      ),
                    ),
                    Text(formatClock(remaining), style: theme.textTheme.headlineSmall),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: _confirmExit, child: const Text('Terminar ahora')),
            ],
          ),
        );
      },
    );
  }

  Widget _saving(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: _saveError == null
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Guardando la sesión…'),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: BrandColors.error),
                  const SizedBox(height: 12),
                  Text(_saveError!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  WideButton(label: 'Reintentar', onPressed: _retrySave),
                ],
              ),
      ),
    );
  }

  Widget _done(BuildContext context) {
    final theme = Theme.of(context);
    final s = _result!.session;
    final done = s.estado == SessionStatus.completada;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(done ? '🎉' : '👍', style: const TextStyle(fontSize: 72)),
            Text(
              done ? '¡Muy bien, ${widget.child.nombre}!' : 'Sesión guardada',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Duración: ${formatDurationLong(s.duracion)}'),
                    Text('Estado: ${SessionStatus.label(s.estado)}'),
                    Text('Evidencia: ${EvidenceStatus.label(s.estadoEvidencia)}'),
                    Text('Fecha: ${formatDateTime(s.fecha)}'),
                  ],
                ),
              ),
            ),
            if (_result!.pendingSync) ...[
              const SizedBox(height: 12),
              const Text(
                'Sin conexión: la sesión se sincronizará automáticamente al reconectar.',
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            WideButton(
              label: 'Volver al panel',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vista previa circular: el niño ve que la cámara está activa (transparencia).
class _CameraBubble extends StatelessWidget {
  const _CameraBubble({required this.controller, required this.captured});
  final CameraController controller;
  final bool captured;

  @override
  Widget build(BuildContext context) {
    const size = 76.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          ClipOval(
            child: SizedBox(
              width: size,
              height: size,
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: 100,
                  height: 100 * controller.value.aspectRatio,
                  child: CameraPreview(controller),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: captured ? BrandColors.success : BrandColors.yellow,
                  width: 3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
