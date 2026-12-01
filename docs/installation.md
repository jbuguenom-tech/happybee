# Instalación y configuración

## Requisitos
Flutter 3.50.x (Dart ≥ 3.8), Android Studio (SDK + emulador) o dispositivo Android, Git, Python 3 (para el script de Android), Node.js (para Firebase CLI), cuenta Google.

## 1. Clonar y generar la plataforma Android
```bash
git clone https://github.com/jbuguenom-tech/Happy-Bee.git
cd Happy-Bee
# (el contenido de este proyecto ya está en el repo)
flutter create --org cl.happybee --project-name happybee --platforms android .
python tools/configure_android.py      # permisos, minSdk 24, firma release, etiqueta
flutter pub get
dart run flutter_launcher_icons        # genera los íconos de la app
```
> `flutter create .` **no sobrescribe** `lib/`, `pubspec.yaml` ni `test/` existentes. El `applicationId` resultante es `cl.happybee.happybee`.

## 2. Configurar Firebase (desde cero)
1. Entra a <https://console.firebase.google.com> → **Agregar proyecto** (ej. `happybee-mvp`). Google Analytics: opcional.
2. **Authentication → Comenzar → Método de acceso → Correo electrónico/contraseña → Habilitar**.
3. **Firestore Database → Crear base de datos** → modo **producción** → región cercana (ej. `southamerica-east1`).
4. **Storage → Comenzar** → modo producción. (Si exige plan Blaze, actívalo: el uso del MVP entra en la capa gratuita; define un presupuesto/alerta.)
5. Instala las herramientas:
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   ```
6. Conecta la app (genera `lib/firebase_options.dart` y `android/app/google-services.json`):
   ```bash
   flutterfire configure --project=<ID_DE_TU_PROYECTO> --platforms=android --android-package-name=cl.happybee.happybee
   ```
   Verifica que `android/app/build.gradle(.kts)` aplique el plugin `com.google.gms.google-services` (la CLI reciente lo hace; si no, agrégalo siguiendo la documentación de FlutterFire).
7. Despliega las reglas (opción A, CLI):
   ```bash
   cp firebase/firebase.json.example firebase.json   # si no existe firebase.json
   firebase deploy --only firestore:rules,storage --project <ID_DE_TU_PROYECTO>
   ```
   Opción B (consola): pega `firebase/firestore.rules` en **Firestore → Reglas → Publicar** y `firebase/storage.rules` en **Storage → Reglas → Publicar**.
8. (Recomendado) En Google Cloud Console → *Credenciales*, restringe la API key de Android al paquete `cl.happybee.happybee` y a tu SHA-1.

> **Proyecto Firebase ya existente:** puedes reutilizar uno anterior; solo asegúrate de (a) habilitar Auth por correo, (b) tener Firestore y Storage, y (c) publicar **estas** reglas (reemplazan las anteriores).

## 3. Ejecutar
```bash
flutter devices
flutter run                                         # sesión de 120 s
flutter run --dart-define=SESSION_SECONDS=20        # sesión corta para pruebas
flutter analyze && flutter test
```
Cámara en emulador: *AVD → Advanced Settings → Camera → Front: Webcam0/VirtualScene*. Se recomienda dispositivo físico.

## Problemas frecuentes
| Síntoma | Causa / solución |
|---|---|
| Pantalla "No se pudo iniciar Firebase" | No ejecutaste `flutterfire configure` (`firebase_options.dart` es un placeholder). |
| `permission-denied` | Reglas no desplegadas o sesión no iniciada. |
| `[firebase_auth/operation-not-allowed]` | No habilitaste Correo/contraseña. |
| Storage `object-not-found` / `unauthorized` | Reglas de Storage no publicadas o Storage sin inicializar. |
| Falla de compilación Gradle tras actualizar Flutter | `flutter clean && flutter pub get`; `flutter pub upgrade`; revisa las notas de FlutterFire. |
| Conflicto de versiones de paquetes | `flutter pub upgrade --major-versions` y reejecuta `flutter analyze`. |
