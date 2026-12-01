# SPEC-003 — Experiencia de cepillado

| Campo | Valor |
|---|---|
| ID | SPEC-003 |
| Nombre | Sesión guiada, técnica y registro de cepillado |
| Versión / Estado | 1.0 / Aprobada |
| Requerimientos | RF-05, RF-06, RF-07 |
| Tareas | T-030 … T-036 |

## Objetivo
Guiar al niño/a durante ≈ 2 minutos con temporizador, zonas de cepillado y animación de barrido, y registrar la sesión en Firestore.

## Actor
Apoderado (inicia) y niño/a (cepilla).

## Precondiciones y dependencias
SPEC-001 y SPEC-002 (perfil existente). SPEC-004 para la evidencia (opcional en runtime).

## Flujo principal
1. En el Panel el apoderado pulsa **¡Iniciar cepillado!**.
2. La pantalla inicial muestra las 6 zonas y el aviso de cámara (SPEC-004).
3. Al empezar corre un temporizador de `AppConfig.sessionSeconds` (120 s). Se divide en 6 zonas iguales (≈ 20 s): arriba fuera, arriba dentro, abajo fuera, abajo dentro, muelas, lengua.
4. La guía muestra la zona activa resaltada, el cepillo con movimiento de barrido, la instrucción y el tiempo restante.
5. Al completar el tiempo, la sesión se guarda con `estado = completada`.
6. Se muestra el resumen y el botón **Volver al panel**.

## Flujos alternativos / de error
| Caso | Comportamiento |
|---|---|
| A1. Terminar antes (< 10 s) | Confirmación; se guarda `cancelada`. |
| A2. Terminar antes (≥ 10 s) | Confirmación; se guarda `interrumpida`. |
| A3. Botón *Atrás* durante la sesión | Pausa y pide confirmación; "Seguir" reanuda el temporizador. |
| A4. Falla de red al guardar | Se muestra error con **Reintentar** (mismo `sessionId`, no duplica). Si hay timeout, el registro queda en cola local. |

## Reglas de negocio y restricciones
- `sessionId` se genera una vez al abrir la pantalla; guardar dos veces sobrescribe el mismo documento (RNF-07).
- Se guardan: `fecha` (inicio), `duracion` (s efectivos), `duracionObjetivo`, `estado`, `childId`, `apoderadoUid`.
- La pantalla permanece encendida durante la sesión (`wakelock`).
- La duración se ajusta con `--dart-define=SESSION_SECONDS=<n>` (pruebas) o editando `AppConfig.sessionSeconds`.

## Criterios de aceptación
| ID | Criterio | Prueba |
|---|---|---|
| AC-003-01 | El temporizador y la guía visual inician correctamente. | P-06 |
| AC-003-02 | La zona activa cambia cada duración/6 segundos y se resalta en la guía. | P-06, UT-02 |
| AC-003-03 | Se muestra el movimiento de barrido y la instrucción de cada zona. | P-06 |
| AC-003-04 | Al finalizar se guardan fecha, duración, estado y perfil asociado. | P-09 |
| AC-003-05 | Una única finalización crea un solo documento (sin duplicados). | P-16 |
| AC-003-06 | Salir antes registra `cancelada`/`interrumpida` según el tiempo. | P-17 |

## Casos de prueba relacionados
P-06, P-09, P-16, P-17, UT-02.
