# SPEC-004 — Evidencia mediante cámara

| Campo | Valor |
|---|---|
| ID | SPEC-004 |
| Nombre | Captura de evidencia con cámara real |
| Versión / Estado | 1.0 / Aprobada |
| Requerimientos | RF-08 (y almacenamiento de RF-05) |
| Tareas | T-040 … T-046 |

## Objetivo
Capturar **una fotografía real** con la cámara del dispositivo, en un instante aleatorio de una sesión activa, previa información y permiso, almacenarla en Firebase Storage (acceso restringido) y guardar la referencia en Firestore.

## Actor
Apoderado (autoriza) y niño/a (cepilla).

## Precondiciones y dependencias
SPEC-003. Dispositivo Android con cámara. Reglas de Storage desplegadas.

## Flujo principal
1. Antes de empezar, la app **informa** del propósito de la foto y ofrece *Permitir cámara y empezar* o *Empezar sin cámara*.
2. Al permitir, se inicializa la cámara frontal y **Android solicita el permiso**.
3. Si se concede, aparece una vista previa circular (transparencia) durante la sesión.
4. En el segundo aleatorio `t ∈ [20 %, 85 %]` de la duración se toma **una** foto con `takePicture()`.
5. Al finalizar la sesión se sube a `evidence/{uid}/{childId}/{sessionId}.jpg` y se guarda `evidenciaPath` y `estadoEvidencia = capturada` en `brushing_sessions/{sessionId}`.

## Flujos alternativos / de error
| Caso | `estadoEvidencia` | Comportamiento |
|---|---|---|
| A1. Permiso denegado | `permiso_denegado` | La sesión continúa y se guarda sin foto. |
| A2. Cámara no disponible / falla | `camara_no_disponible` | Idem. |
| A3. Usuario elige no usar cámara | `omitida_por_usuario` | Idem; la cámara nunca se inicializa. |
| A4. Sesión termina antes del instante de captura | `sin_captura` | Se guarda sin foto. |
| A5. Falla la subida (red) | `error_subida` | La sesión se guarda igualmente sin `evidenciaPath`. |

## Reglas de negocio y restricciones
- Solo cámara real (`camera` plugin). Prohibido usar imágenes precargadas, capturas de pantalla o animaciones.
- La cámara solo se activa durante una sesión activa; se libera al finalizar.
- Una foto por sesión; un único intento de captura.
- Storage: solo el uid dueño lee/escribe, `image/jpeg`, < 5 MB, sin borrado.
- La foto no se expone con URL pública: se descarga autenticada con `getData()`.
- Solo fotos ficticias (adulto o imagen de prueba), nunca menores reales.

## Criterios de aceptación
| ID | Criterio | Prueba |
|---|---|---|
| AC-004-01 | La app informa antes de usar la cámara y el SO solicita permiso. | P-07 |
| AC-004-02 | Se captura una foto real durante la sesión activa en tiempo aleatorio. | P-07 |
| AC-004-03 | El archivo existe en Storage y Firestore guarda `evidenciaPath`. | P-07 |
| AC-004-04 | Con permiso denegado la sesión se guarda con `estadoEvidencia = permiso_denegado`. | P-08 |
| AC-004-05 | Otro usuario no puede leer la foto (regla de Storage). | P-18 |
| AC-004-06 | La foto es visible para el apoderado en el historial. | P-11 |

## Casos de prueba relacionados
P-07, P-08, P-11, P-18.
