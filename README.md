# 🐝 HappyBee — MVP móvil

App Android (Flutter + Firebase) que ayuda a niños de 7 a 12 años a formar el hábito del cepillado, con seguimiento para sus apoderados.
Proyecto: CP-430-0 Desarrollo de Aplicaciones Móviles · Actividad 3 · Autor: **jbuguenom** · Metodología: **Spec-Driven Development**.

## Funcionalidades (alcance del MVP)
| RF | Funcionalidad |
|---|---|
| RF-01/02 | Registro, login y logout con Firebase Authentication |
| RF-03 | Perfil infantil (crear, consultar, actualizar) en Firestore |
| RF-05 | Registro de cepillado (fecha, hora, duración, estado, perfil) |
| RF-06/07 | Guía visual de ≈ 2 min con 6 zonas y animación de barrido |
| RF-08 | Foto aleatoria con **cámara real**, previo aviso y permiso → Firebase Storage |
| RF-26 | Panel e historial del apoderado |

Seguridad por **Firebase Security Rules** (cada apoderado solo accede a lo suyo).

## Tecnologías
Flutter 3.50 / Dart · Firebase Auth, Firestore, Storage · `camera` · Riverpod · Git/GitHub · APK release + AAB firmado.

## Estructura
```
requirements.md  specs/  tasks/  docs/  assets/brand/  assets/play-store/  screenshots/
firebase/ (reglas)  lib/  test/  tools/  android/ (generado)
```
Trazabilidad: `requirements.md` → `specs/` → `tasks/implementation-plan.md` → `tasks/test-plan.md`.

## Puesta en marcha (resumen)
```bash
flutter create --org cl.happybee --project-name happybee --platforms android .
python tools/configure_android.py
flutter pub get && dart run flutter_launcher_icons
flutterfire configure --project=<ID> --platforms=android --android-package-name=cl.happybee.happybee
firebase deploy --only firestore:rules,storage      # o pegar firebase/*.rules en la consola
flutter run                                         # --dart-define=SESSION_SECONDS=20 para pruebas
```
Detalle completo y Firebase paso a paso: [`docs/installation.md`](docs/installation.md).

## Pruebas
`flutter analyze && flutter test` · Matriz funcional P-01…P-20 en [`tasks/test-plan.md`](tasks/test-plan.md).

## Documentación
[Arquitectura](docs/architecture.md) · [Modelo de datos](docs/database-model.md) · [Manual de usuario](docs/user-manual.md) · [Distribución](docs/release-guide.md) · [Marca](assets/brand/brand-guidelines.md) · [Ficha Play](assets/play-store/listing.md) · [Privacidad](docs/privacy-policy.md) · [Plan de commits](docs/commit-plan.md)

## Descargas
- GitHub Release: _(pegar enlace de `v1.0.0`)_ · APK: `app-release.apk`

## Seguridad
No se versionan keystore, `key.properties`, `google-services.json` ni cuentas de servicio (ver `.gitignore`). Datos de demostración ficticios; sin fotos reales de menores.
