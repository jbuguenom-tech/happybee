# Plan de implementación y trazabilidad

Trazabilidad: **Requerimiento → Especificación → Tarea → Criterio de aceptación → Prueba → Commit**.
La columna *Commit* se completa con el hash real al hacer los commits (ver `docs/commit-plan.md`).

## Hito 1 · Análisis y diseño (días 1–2)
| Tarea | Descripción | Spec | Archivos | Commit |
|---|---|---|---|---|
| T-001 | Repositorio, `.gitignore` de seguridad, README inicial | — | `.gitignore`, `README.md` | |
| T-002 | requirements.md y specs 001–005 | todas | `requirements.md`, `specs/` | |
| T-003 | Arquitectura y modelo de datos | todas | `docs/architecture.md`, `docs/database-model.md` | |
| T-004 | Plan de tareas y plan de pruebas | todas | `tasks/` | |
| T-005 | Manual de marca (paleta, tipografías, logos) | — | `assets/brand/` | |

## Hito 2 · Base y autenticación (días 3–5) — SPEC-001
| Tarea | Descripción | Archivos | AC |
|---|---|---|---|
| T-010 | Crear proyecto Flutter y dependencias | `pubspec.yaml`, `android/` | — |
| T-011 | Configurar Firebase (`flutterfire configure`) | `lib/firebase_options.dart` | — |
| T-012 | Tema, colores y tipografías de marca | `lib/core/theme/` | — |
| T-013 | `AuthRepository` (registro, login, logout, errores) | `lib/data/auth_repository.dart` | AC-001-01/02/03/06 |
| T-014 | Pantallas Bienvenida y Auth con validaciones | `lib/screens/welcome_screen.dart`, `auth_screen.dart` | AC-001-03 |
| T-015 | `AuthGate` (protección de rutas) y logout | `lib/app.dart` | AC-001-04/05 |

## Hito 3 · Perfil y datos (días 6–8) — SPEC-002
| Tarea | Descripción | Archivos | AC |
|---|---|---|---|
| T-020 | Modelo `Child` y avatares | `lib/models/child.dart` | — |
| T-021 | `ChildRepository` (crear, leer en tiempo real, actualizar) | `lib/data/child_repository.dart` | AC-002-01/02 |
| T-022 | Formulario de perfil | `lib/screens/child_form_screen.dart` | AC-002-01/02 |
| T-023 | Selección de perfil en el panel | `lib/providers.dart`, `home_screen.dart` | — |
| T-024 | Security Rules de `users` y `children` | `firebase/firestore.rules` | AC-002-04/05, AC-001-06 |
| T-025 | Pruebas CRUD y de acceso no autorizado | `tasks/test-plan.md` | AC-002-03 |

## Hito 4 · Experiencia y cámara (días 9–11) — SPEC-003 y SPEC-004
| Tarea | Descripción | Archivos | AC |
|---|---|---|---|
| T-030 | Zonas de cepillado y configuración de duración | `lib/core/brushing_zones.dart`, `config.dart` | AC-003-02 |
| T-031 | Temporizador y fases de la sesión | `lib/screens/brushing_session_screen.dart` | AC-003-01 |
| T-032 | Guía visual y barrido (CustomPainter) | `lib/widgets/mouth_painter.dart` | AC-003-02/03 |
| T-033 | `SessionRepository` y guardado idempotente | `lib/data/session_repository.dart` | AC-003-04/05 |
| T-034 | Salida anticipada y estados | `brushing_session_screen.dart` | AC-003-06 |
| T-040 | Permisos Android (CAMERA) | `tools/configure_android.py` | AC-004-01 |
| T-041 | Inicialización de cámara real y aviso previo | `brushing_session_screen.dart` | AC-004-01 |
| T-042 | Captura aleatoria única | `brushing_session_screen.dart` | AC-004-02 |
| T-043 | Subida a Storage y referencia en Firestore | `session_repository.dart` | AC-004-03 |
| T-044 | Security Rules de Storage y `brushing_sessions` | `firebase/*.rules` | AC-004-05 |
| T-045 | Manejo de permiso denegado y fallos | `brushing_session_screen.dart` | AC-004-04 |

## Hito 5 · Integración y pruebas (días 12–13) — SPEC-005
| Tarea | Descripción | Archivos | AC |
|---|---|---|---|
| T-050 | Cálculo de indicadores (puro, testeable) | `lib/core/stats.dart` | AC-005-03 |
| T-051 | Panel del apoderado | `lib/screens/home_screen.dart` | AC-005-01 |
| T-052 | Historial y visor de evidencia | `history_screen.dart`, `widgets/session_tile.dart` | AC-005-02, AC-004-06 |
| T-053 | Pruebas unitarias | `test/` | AC-005-03, AC-003-02 |
| T-054 | Ejecución de la matriz de pruebas y correcciones | `tasks/test-plan.md` | todos |

## Hito 6 · Distribución y defensa (días 14–15)
| Tarea | Descripción | Archivos |
|---|---|---|
| T-060 | Ícono de la app (flutter_launcher_icons) | `assets/brand/icon/` |
| T-061 | APK release + GitHub Release `v1.0.0` | `docs/release-guide.md` |
| T-062 | Keystore propio y AAB firmado | `docs/release-guide.md` |
| T-063 | Material de Google Play y ficha comercial | `assets/play-store/` |
| T-064 | Capturas reales, README y manual de usuario finales | `screenshots/`, `docs/` |
