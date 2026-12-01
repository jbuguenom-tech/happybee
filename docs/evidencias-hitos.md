# Registro de evidencias por hito (pre-llenado)

Repositorio: https://github.com/jbuguenom-tech/Happy-Bee · Estudiante: jbuguenom

## Hito 1 (días 1–2)
| Campo | Registro |
|---|---|
| Requerimientos y justificación | RF-01/02, 03, 05, 06, 07, 08, 26 — forman el flujo mínimo cuenta→perfil→sesión→evidencia→seguimiento (ver `requirements.md` §3) |
| requirements.md y specs | `requirements.md`, `specs/001…005` |
| Arquitectura y modelo de datos | `docs/architecture.md`, `docs/database-model.md` |
| Plan de tareas y pruebas | `tasks/implementation-plan.md`, `tasks/test-plan.md` |
| Propuesta de marca | `assets/brand/brand-guidelines.md` (logo, tipografías, paleta HEX) |
| Riesgos y mitigación | Ver tabla de riesgos abajo |

### Riesgos
| Riesgo | Mitigación |
|---|---|
| Permiso de cámara denegado / falla de hardware | Flujo alterno SPEC-004; la sesión se guarda con `estadoEvidencia` |
| Pantalla se apaga durante 2 min | `wakelock_plus` |
| Fuga de credenciales/keystore | `.gitignore`, checklist en `docs/release-guide.md` |
| Acceso a datos ajenos | Security Rules + pruebas P-10/P-18 |
| Pérdida de conexión al guardar | Timeout + cola local + reintento idempotente |
| Cambios de versión de plugins | Versiones fijadas en `pubspec.yaml`; guía de problemas |
| Fotos de menores reales | Política: datos ficticios; aviso en la app |

## Hitos 2–6
Completar con: URL del commit, capturas/video, pruebas ejecutadas (ver `tasks/test-plan.md`), URL del Release, nombre y tamaño del APK, ruta del AAB y comando de verificación de firma, ubicación **privada** del keystore (no escribir la ruta pública ni adjuntarlo), enlace de la defensa.
