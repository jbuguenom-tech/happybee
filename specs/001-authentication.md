# SPEC-001 — Autenticación de apoderados

| Campo | Valor |
|---|---|
| ID | SPEC-001 |
| Nombre | Usuarios y autenticación |
| Versión / Estado | 1.0 / Aprobada |
| Requerimientos | RF-01, RF-02 |
| Tareas | T-010 … T-015 (ver `tasks/implementation-plan.md`) |

## Objetivo
Permitir que un apoderado cree una cuenta, inicie y cierre sesión usando Firebase Authentication (correo y contraseña), y proteger las pantallas internas.

## Actor
Apoderado.

## Precondiciones y dependencias
- Proyecto Firebase con proveedor *Correo electrónico/contraseña* habilitado.
- App conectada con `flutterfire configure`.
- Conectividad a Internet para registro e inicio de sesión.

## Flujo principal
1. En *Bienvenida* el usuario elige **Crear cuenta**.
2. Ingresa nombre, correo y contraseña (≥ 6 caracteres) y confirma.
3. Firebase Auth crea la cuenta; la app crea `users/{uid}` con `rol = "apoderado"`.
4. `AuthGate` detecta la sesión y muestra el **Panel**.
5. **Cerrar sesión** (confirmación) vuelve a *Bienvenida*.

## Flujos alternativos / de error
| Caso | Comportamiento |
|---|---|
| A1. Correo inválido / contraseña < 6 | Validación en el formulario, sin llamar a Firebase. |
| A2. Credenciales incorrectas (login) | Mensaje "Correo o contraseña incorrectos." Sin acceso. |
| A3. Correo ya registrado | Mensaje "Ya existe una cuenta con ese correo." |
| A4. Sin conexión | Mensaje "Sin conexión…". |
| A5. Reapertura de la app con sesión activa | Se restaura la sesión y se muestra el Panel. |
| A6. Falla al crear `users/{uid}` | No bloquea el acceso; se reintenta en el siguiente login. |

## Reglas de negocio y restricciones
- Único rol: `apoderado`. La regla de Firestore rechaza cualquier otro valor.
- Sin sesión no se muestra ninguna pantalla interna (protección de rutas por `AuthGate`).
- Los mensajes de error no revelan si un correo existe (se usa un mensaje genérico en login).

## Criterios de aceptación
| ID | Criterio | Prueba |
|---|---|---|
| AC-001-01 | Registro con datos válidos crea la cuenta en Firebase Authentication. | P-01 |
| AC-001-02 | Login con credenciales válidas da acceso al Panel. | P-02 |
| AC-001-03 | Login con credenciales inválidas se rechaza con mensaje comprensible. | P-03 |
| AC-001-04 | Cerrar sesión devuelve a Bienvenida y no permite ver el Panel. | P-13 |
| AC-001-05 | Tras cerrar y reabrir la app con sesión activa, se mantiene la sesión. | P-05 |
| AC-001-06 | `users/{uid}` se crea con `rol = apoderado` y no puede cambiarse a otro rol. | P-14 |

## Casos de prueba relacionados
P-01, P-02, P-03, P-05, P-13, P-14 (ver `tasks/test-plan.md`).
