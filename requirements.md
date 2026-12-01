# HappyBee — Requerimientos (MVP)

**Versión:** 1.0 · **Estado:** Aprobado para implementación · **Autor:** jbuguenom
**Módulo:** CP-430-0 Desarrollo de Aplicaciones Móviles · **Actividad N° 3**

## 1. Visión
HappyBee apoya a niños de 7 a 12 años en la formación de hábitos de higiene bucal, con herramientas de seguimiento para sus apoderados. Este MVP permite administrar un perfil infantil y registrar sesiones de cepillado mediante una experiencia guiada e interactiva.

## 2. Usuarios
| Actor | Descripción |
|---|---|
| Apoderado | Adulto que se registra, administra el perfil del niño/a, inicia sesiones y revisa el seguimiento. Único rol del MVP. |
| Niño/a (7–12) | Usa la app acompañado por el apoderado durante la sesión guiada; no tiene cuenta propia. |

## 3. Requerimientos funcionales seleccionados
| ID | Funcionalidad | Resultado mínimo verificable | Especificación |
|---|---|---|---|
| RF-01 / RF-02 | Usuarios y autenticación | Registro, inicio y cierre de sesión con Firebase Authentication. Rol limitado al apoderado. | [SPEC-001](specs/001-authentication.md) |
| RF-03 | Perfil infantil | Crear, consultar y actualizar ≥ 1 perfil asociado al apoderado autenticado. | [SPEC-002](specs/002-child-profile.md) |
| RF-05 | Registro de cepillado | Guardar fecha, hora, duración, estado y perfil asociado. | [SPEC-003](specs/003-brushing-experience.md), [SPEC-005](specs/005-brushing-history.md) |
| RF-06 | Guía interactiva | Experiencia visual guiada de ≈ 2 minutos. | [SPEC-003](specs/003-brushing-experience.md) |
| RF-07 | Técnica de cepillado | Instrucciones visuales del barrido y orientación por zonas. | [SPEC-003](specs/003-brushing-experience.md) |
| RF-08 | Evidencia mediante cámara | Foto real, aleatoria, solo en sesión activa y con autorización. | [SPEC-004](specs/004-camera-evidence.md) |
| RF-26 | Panel del apoderado | Ver perfil, sesiones y datos básicos de seguimiento. | [SPEC-005](specs/005-brushing-history.md) |

**Justificación del alcance:** son los requerimientos que forman el flujo mínimo de extremo a extremo (cuenta → perfil → sesión guiada → evidencia → seguimiento) y que obligan a integrar los tres servicios Firebase y el hardware real (cámara).

## 4. Requerimientos no funcionales
| ID | Requerimiento |
|---|---|
| RNF-01 | Plataforma: Android (Flutter/Dart). minSdk 24. |
| RNF-02 | Servicios reales: Firebase Auth, Cloud Firestore, Firebase Storage. Sin datos simulados como solución final. |
| RNF-03 | Seguridad: aislamiento por apoderado aplicado con **Firebase Security Rules** (Firestore y Storage), no solo en la UI. |
| RNF-04 | Privacidad: datos ficticios en demostraciones; sin fotos ni datos personales reales de menores; foto privada. |
| RNF-05 | Persistencia: los datos y la sesión de usuario sobreviven al cierre y reapertura de la app. |
| RNF-06 | Robustez: permiso de cámara denegado o falla de cámara/red no impiden guardar la sesión. |
| RNF-07 | Idempotencia: una acción de finalización genera un único registro. |
| RNF-08 | Identidad visual coherente con el manual de marca (paleta y tipografías del cliente). |
| RNF-09 | Credenciales y claves de firma fuera del repositorio público. |
| RNF-10 | Distribución: APK release instalable y AAB firmado. |

## 5. Fuera de alcance
Escaneo de alimentos, evaluación nutricional, catálogo de colaciones, citas odontológicas, servicios profesionales, pagos, suscripciones, integración con CERN, notificaciones push, sincronización offline avanzada, dashboard estadístico avanzado, versión web e iOS.

## 6. Supuestos y decisiones
- Un apoderado puede tener varios perfiles infantiles (el mínimo exigido es uno).
- Estados de sesión: `completada`, `interrumpida`, `cancelada`.
- Una foto por sesión, en un instante aleatorio entre el 20 % y el 85 % de la duración.
- Los perfiles y registros no se eliminan en el MVP (evita pérdida de historial).
- La evidencia se referencia por **ruta de Storage** (`evidenciaPath`), no por URL pública (ver `docs/database-model.md`).
