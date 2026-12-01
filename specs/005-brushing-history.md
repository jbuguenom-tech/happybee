# SPEC-005 — Panel del apoderado e historial

| Campo | Valor |
|---|---|
| ID | SPEC-005 |
| Nombre | Panel y historial de cepillado |
| Versión / Estado | 1.0 / Aprobada |
| Requerimientos | RF-26, RF-05 (consulta) |
| Tareas | T-050 … T-054 |

## Objetivo
Mostrar al apoderado el perfil, las sesiones registradas y datos básicos de seguimiento.

## Actor
Apoderado autenticado.

## Precondiciones y dependencias
SPEC-001, SPEC-002, SPEC-003.

## Flujo principal
1. El Panel muestra el perfil seleccionado (avatar, nombre, edad).
2. Muestra 4 indicadores: **Sesiones**, **Completadas**, **Promedio** de duración y **Racha** de días consecutivos.
3. Lista las 3 últimas sesiones; **Ver historial** abre la lista completa del perfil.
4. Cada sesión muestra fecha/hora, duración, estado y estado de evidencia; si hay foto, se puede abrir.

## Flujos alternativos / de error
| Caso | Comportamiento |
|---|---|
| A1. Sin sesiones | Mensaje "Aún no hay sesiones". |
| A2. Error de red/permiso | Mensaje con opción **Reintentar** (historial) o aviso en el panel. |
| A3. Varios perfiles | Los indicadores se filtran por el perfil seleccionado. |

## Reglas de negocio y restricciones
- Solo se leen sesiones con `apoderadoUid == uid` (consulta y regla).
- Racha = días consecutivos con ≥ 1 sesión `completada`, hasta hoy o ayer.
- Promedio = duración total / cantidad de sesiones (redondeado).
- Sin gráficos avanzados (fuera de alcance).

## Criterios de aceptación
| ID | Criterio | Prueba |
|---|---|---|
| AC-005-01 | El panel muestra el perfil y los indicadores del perfil seleccionado. | P-11 |
| AC-005-02 | El historial lista las sesiones del perfil ordenadas por fecha descendente. | P-11 |
| AC-005-03 | Los indicadores se calculan correctamente (total, completadas, promedio, racha). | UT-01 |
| AC-005-04 | Un apoderado no ve sesiones de otro. | P-10 |
| AC-005-05 | Los datos persisten tras reiniciar la app. | P-05 |

## Casos de prueba relacionados
P-05, P-10, P-11, UT-01.
