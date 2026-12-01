# Modelo de datos

Modelo de referencia de la actividad, con **dos adaptaciones justificadas** (marcadas ⚠).

## Cloud Firestore

### `users/{uid}`
| Campo | Tipo | Notas |
|---|---|---|
| nombre | string | 1–60 |
| email | string | |
| rol | string | siempre `"apoderado"` (inmutable) |
| createdAt | timestamp | servidor |

### `children/{childId}`
| Campo | Tipo | Notas |
|---|---|---|
| apoderadoUid | string | dueño; inmutable |
| nombre | string | 1–40 |
| edad | int | 7–12 |
| avatar | string | id (`bear`, `fox`, `panda`, …) |
| createdAt / updatedAt | timestamp | servidor |

### `brushing_sessions/{sessionId}`
| Campo | Tipo | Notas |
|---|---|---|
| childId | string | perfil asociado (debe pertenecer al usuario) |
| apoderadoUid | string | dueño |
| fecha | timestamp | inicio de la sesión (fecha y hora) |
| duracion | int | segundos efectivos |
| duracionObjetivo | int | ⚠ añadido: segundos planificados (120) |
| estado | string | `completada` · `interrumpida` · `cancelada` |
| evidenciaPath | string \| null | ⚠ reemplaza `evidenciaUrl`: ruta en Storage (`evidence/{uid}/{childId}/{sessionId}.jpg`) |
| estadoEvidencia | string | `capturada` · `permiso_denegado` · `camara_no_disponible` · `error_subida` · `omitida_por_usuario` · `sin_captura` |

**Justificación ⚠:** (1) `evidenciaPath` en lugar de URL: una URL de descarga lleva un token que permite acceso a cualquiera que la posea, contradiciendo el "acceso restringido". La app descarga con credenciales. (2) `duracionObjetivo` permite saber si una sesión fue de 120 s o de una duración de prueba.

## Firebase Storage
```
evidence/{uid}/{childId}/{sessionId}.jpg     (image/jpeg, < 5 MB)
```

## Diagrama
```
users (1) ───< children (N) ───< brushing_sessions (N)  ──(evidenciaPath)──► Storage evidence/…
  uid            apoderadoUid          childId + apoderadoUid
```

## Consultas e índices
- `children` donde `apoderadoUid == uid`.
- `brushing_sessions` donde `apoderadoUid == uid` (orden y filtro por perfil en cliente).
- Solo igualdad sobre un campo → **no requiere índices compuestos**.
