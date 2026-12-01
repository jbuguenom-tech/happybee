# Arquitectura

## Visión general
App móvil Flutter (Android) conectada directamente a Firebase. No hay backend propio: la seguridad la imponen las **Security Rules**.

```
┌──────────────── Flutter (Dart) ────────────────┐         ┌──────────── Firebase ────────────┐
│  UI (screens/widgets)                          │         │  Authentication (correo/clave)   │
│     │ ConsumerWidget (Riverpod)                │         │  Cloud Firestore  + Rules        │
│  providers.dart  ── estado y streams           │ ◄─────► │  Cloud Storage    + Rules        │
│     │                                          │         └──────────────────────────────────┘
│  data/ (repositorios)  Auth · Child · Session  │
│     │                                          │         Hardware: cámara frontal (plugin camera)
│  models/ · core/ (config, zonas, stats, tema)  │
└────────────────────────────────────────────────┘
```

## Capas
| Capa | Carpeta | Responsabilidad |
|---|---|---|
| Presentación | `lib/screens`, `lib/widgets` | Pantallas y componentes. Sin acceso directo a Firebase. |
| Estado | `lib/providers.dart` | Providers Riverpod: repositorios, usuario actual, streams de perfiles y sesiones, perfil seleccionado. |
| Datos | `lib/data` | Repositorios que encapsulan Firebase (Auth, Firestore, Storage). |
| Dominio/núcleo | `lib/models`, `lib/core` | Modelos, estados, zonas, cálculo de indicadores, tema, formato. Lo puro es testeable sin Firebase. |

## Decisiones de arquitectura
| # | Decisión | Justificación |
|---|---|---|
| D-1 | **Riverpod** para estado | Los datos llegan como *streams* de Firestore; `StreamProvider` los expone con carga/error y se reinicia solo al cambiar de usuario. Sin `BuildContext` en la lógica. |
| D-2 | `AuthGate` en vez de un router | Solo hay dos estados de ruta raíz (con/sin sesión). Menos dependencias, protección de rutas explícita. |
| D-3 | Patrón repositorio | Aísla Firebase; facilita defender y modificar. |
| D-4 | Guardado de sesión **idempotente** | El `sessionId` se genera al abrir la pantalla y se usa como id del documento: reintentar nunca duplica. |
| D-5 | Guardar la **ruta** de la foto, no una URL | Una URL con token es pública para quien la tenga; con la ruta la lectura exige autenticación y regla. |
| D-6 | Registros inmutables (`update/delete: false`) | Integridad del historial. |
| D-7 | Filtrado por perfil en cliente | Una sola consulta `apoderadoUid == uid` evita índices compuestos. |
| D-8 | `AnimationController` como reloj | Un único reloj para temporizador y UI; pausar/reanudar es nativo. |
| D-9 | Cámara inicializada solo tras el aviso | El diálogo del SO aparece en contexto y tras informar. |
| D-10 | `wakelock_plus` | Evita que la pantalla se apague (y la cámara se libere) durante 2 minutos sin tocar. |
| D-11 | Fuentes: Louis George Café (títulos/botones), Heatwood ("Bee"), tipografía del sistema (texto) | Louis George Café solo viene en *Bold*; para párrafos se prioriza legibilidad. |

## Flujo de la sesión de cepillado
`intro` → (aviso de cámara) → `preparing` (permiso SO) → `running` (reloj + guía + captura aleatoria) → `saving` (subida + Firestore) → `done`.
El guardado se protege con `_finishing` (una sola finalización) y con el `sessionId` fijo.

## Seguridad
- Firestore: cada documento lleva `apoderadoUid`; las reglas comparan con `request.auth.uid`. Las sesiones validan además que el `childId` pertenezca al usuario (`get()` en la regla).
- Storage: `evidence/{uid}/…` solo accesible por ese uid; `image/jpeg` < 5 MB; sin borrado.
- Sin credenciales en el repo (`.gitignore`): keystore, `key.properties`, `google-services.json`, cuentas de servicio.
- `firebase_options.dart` contiene identificadores públicos del cliente (no son secretos); restringe la API key al paquete y SHA-1 en Google Cloud Console.

## Dependencias
`firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `camera`, `flutter_riverpod`, `wakelock_plus` (+ dev: `flutter_lints`, `flutter_launcher_icons`).
