# Plan de pruebas

## 1. Preparación
| Elemento | Detalle |
|---|---|
| Dispositivo | Android físico (recomendado) con cámara, o emulador con cámara virtual. |
| Cuentas | **Apoderado A** `apoderadoa@prueba.cl` y **Apoderado B** `apoderadob@prueba.cl` (contraseñas ≥ 6 caracteres). |
| Datos | Solo ficticios: perfil "Abejita", 8 años. Foto de prueba: adulto voluntario o un objeto, **nunca un menor real**. |
| Modo rápido | `flutter run --dart-define=SESSION_SECONDS=20` (sesión de 20 s). Para la defensa y el APK: 120 s. |
| Reglas | `firebase/firestore.rules` y `firebase/storage.rules` desplegadas. |
| Evidencia | Guardar capturas/videos en `screenshots/` con el ID de prueba (ej. `P-07.png`). |

## 2. Matriz de pruebas funcionales
Estado: ☐ pendiente · ✅ aprobada · ❌ fallida. Completar con fecha y enlace a la evidencia.

| ID | Escenario | Pasos | Resultado esperado | AC | Estado / evidencia |
|---|---|---|---|---|---|
| P-01 | Registro con datos válidos | Bienvenida → Crear cuenta → datos válidos | Cuenta visible en *Firebase Console → Authentication → Users* y en `users/{uid}` con `rol=apoderado` | AC-001-01 | ☐ |
| P-02 | Login válido | Cerrar sesión → Ya tengo cuenta → credenciales correctas | Acceso al Panel | AC-001-02 | ☐ |
| P-03 | Login inválido | Contraseña incorrecta | Mensaje "Correo o contraseña incorrectos." y sin acceso | AC-001-03 | ☐ |
| P-04 | Crear y editar perfil | Panel → Crear perfil → guardar → ✏️ cambiar nombre/edad | Documento en `children` creado y luego actualizado; el Panel refleja los cambios | AC-002-01/02 | ☐ |
| P-05 | Persistencia | Cerrar la app (deslizar) y abrirla | Sesión activa, perfil y sesiones siguen presentes | AC-001-05, AC-002-03, AC-005-05 | ☐ |
| P-06 | Iniciar sesión de cepillado | Panel → ¡Iniciar cepillado! → Empezar | Temporizador corre; zona activa cambia cada duración/6; cepillo animado | AC-003-01/02/03 | ☐ |
| P-07 | Captura aleatoria con cámara real | Permitir cámara y empezar → aceptar permiso → esperar | Aviso previo, diálogo del SO, snackbar "📸 ¡Foto tomada!"; archivo en *Storage → evidence/{uid}/{childId}/…jpg*; `estadoEvidencia=capturada` | AC-004-01/02/03 | ☐ |
| P-08 | Permiso denegado | Ajustes del SO → denegar cámara (o rechazar el diálogo) → sesión completa | La sesión se completa y guarda con `estadoEvidencia=permiso_denegado` y `evidenciaPath=null` | AC-004-04 | ☐ |
| P-09 | Finalizar sesión | Dejar correr hasta 00:00 | Documento con fecha, duración, estado `completada`, `childId` y `apoderadoUid` | AC-003-04 | ☐ |
| P-10 | Acceso a datos de otro apoderado | Con B, intentar leer el `childId` de A (ver §3) | Solicitud rechazada con `permission-denied` | AC-002-04, AC-005-04 | ☐ |
| P-11 | Panel e historial | Panel → Ver historial; abrir una sesión con foto | Indicadores correctos, lista descendente y foto visible | AC-005-01/02, AC-004-06 | ☐ |
| P-12 | Instalar APK release | `adb install` / copiar APK al teléfono | Se instala y ejecuta; repetir P-02, P-06, P-07 | — | ☐ |

### Pruebas adicionales (derivadas de las specs)
| ID | Escenario | Resultado esperado | AC | Estado |
|---|---|---|---|---|
| P-13 | Cerrar sesión | Vuelve a Bienvenida; el botón *Atrás* no regresa al Panel | AC-001-04 | ☐ |
| P-14 | Cambiar `rol` | En el Rules Playground, update de `users/{uid}` con `rol="admin"` → denegado | AC-001-06 | ☐ |
| P-15 | Datos inválidos | Playground: crear `children` con `edad=5` → denegado | AC-002-05 | ☐ |
| P-16 | Sin duplicados | Terminar una sesión y pulsar *Reintentar*/volver: en Firestore existe **un** documento por sesión | AC-003-05 | ☐ |
| P-17 | Salida anticipada | Terminar a los 5 s → `cancelada`; a los 15 s → `interrumpida` | AC-003-06 | ☐ |
| P-18 | Foto de otro usuario | Playground de Storage: B lee `evidence/{uidA}/…` → denegado | AC-004-05 | ☐ |
| P-19 | Sin conexión | Modo avión al finalizar | Mensaje de sincronización pendiente; al reconectar aparece 1 documento | AC-003-04 | ☐ |
| P-20 | Cámara no disponible | Emulador sin cámara o cámara en uso | Sesión guardada con `camara_no_disponible` | AC-004-04 | ☐ |

### Pruebas unitarias automáticas
| ID | Archivo | Qué verifica | AC |
|---|---|---|---|
| UT-01 | `test/stats_test.dart` | Total, completadas, promedio y racha | AC-005-03 |
| UT-02 | `test/zones_test.dart` | Zona activa según tiempo (120 s y 20 s) | AC-003-02 |
| UT-03 | `test/formatters_test.dart` | Formato de reloj, duración y fecha | — |
| UT-04 | `test/widget_test.dart` | Wordmark de marca se renderiza | — |

Ejecutar: `flutter test` → todas deben pasar.

## 3. Cómo probar las reglas de seguridad (P-10, P-14, P-15, P-18)
1. Crea las cuentas A y B y, con A, un perfil (`children/{childId}`) y una sesión con foto. Copia `childId` y el `uid` de A desde la consola.
2. **Firebase Console → Firestore → Reglas → Rules Playground**:
   - Tipo: `get` · Ruta: `/databases/(default)/documents/children/<childId>` · *Authenticated* con **uid de B** → resultado **Denegado**. Con uid de A → **Permitido**.
   - Repite con `/brushing_sessions/<sessionId>`.
   - P-14: tipo `update` en `/users/<uidA>` con A autenticado y datos `{nombre:"x", email:"a@a.cl", rol:"admin", createdAt: <timestamp>}` → **Denegado**.
   - P-15: tipo `create` en `/children/nuevo` con A y `{apoderadoUid:<uidA>, nombre:"X", edad:5, avatar:"bear"}` → **Denegado**.
3. **Storage → Reglas → Rules Playground** (simulador): `get` en `evidence/<uidA>/<childId>/<sessionId>.jpg` autenticado como B → **Denegado**; como A → **Permitido**.
4. Captura pantalla de cada resultado (evidencia del Hito 3 y 5).

## 4. Resumen de ejecución (completar)
| Total | Aprobadas | Fallidas | Pendientes |
|---|---|---|---|
| 20 funcionales + 4 unitarias | | | |

Defectos corregidos: _…_ · Defectos pendientes conocidos: _…_
