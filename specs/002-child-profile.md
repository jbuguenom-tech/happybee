# SPEC-002 — Perfil infantil

| Campo | Valor |
|---|---|
| ID | SPEC-002 |
| Nombre | Gestión del perfil infantil |
| Versión / Estado | 1.0 / Aprobada |
| Requerimientos | RF-03 |
| Tareas | T-020 … T-025 |

## Objetivo
Crear, consultar y actualizar perfiles infantiles asociados al apoderado autenticado, persistidos en Cloud Firestore y protegidos por Security Rules.

## Actor
Apoderado autenticado.

## Precondiciones y dependencias
SPEC-001 (sesión activa). Colección `children` y reglas desplegadas.

## Flujo principal
1. Un Panel sin perfiles muestra **Crear perfil infantil**.
2. El apoderado elige avatar, escribe nombre (≤ 40) y selecciona edad (7–12).
3. Al guardar se crea `children/{childId}` con `apoderadoUid = uid`.
4. El Panel muestra el perfil; el ícono ✏️ abre la edición y **Guardar cambios** actualiza el documento.
5. Con varios perfiles, se alterna con los *chips* superiores.

## Flujos alternativos / de error
| Caso | Comportamiento |
|---|---|
| A1. Nombre vacío | Validación; no se guarda. |
| A2. Sin conexión | La escritura queda en cola local y se sincroniza al reconectar. |
| A3. Intento de leer/editar un perfil ajeno | **Bloqueado por Firestore Rules** (`permission-denied`). |

## Reglas de negocio y restricciones
- `edad` entero 7–12; `nombre` 1–40 caracteres; `avatar` ≤ 20 caracteres.
- `apoderadoUid` no puede modificarse tras la creación.
- No se permite eliminar perfiles (`delete: false`).
- Solo datos ficticios en demostraciones.

## Criterios de aceptación
| ID | Criterio | Prueba |
|---|---|---|
| AC-002-01 | Se puede crear un perfil y queda en Firestore con `apoderadoUid` correcto. | P-04 |
| AC-002-02 | Se puede editar nombre, edad y avatar y los cambios se recuperan. | P-04 |
| AC-002-03 | Al cerrar y reabrir la app los datos persisten. | P-05 |
| AC-002-04 | Otro apoderado no puede leer ni modificar el perfil (regla del servidor). | P-10 |
| AC-002-05 | Datos fuera de rango (edad 5 o 20, nombre vacío) son rechazados por la regla. | P-15 |

## Casos de prueba relacionados
P-04, P-05, P-10, P-15.
