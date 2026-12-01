# Guía de distribución: APK, AAB firmado y GitHub Release

## 1. APK release
```bash
flutter clean
flutter pub get
flutter build apk --release
```
Salida: `build/app/outputs/flutter-apk/app-release.apk`. Instalar y probar:
```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
Con el teléfono: copia el APK y permite "instalar apps desconocidas". Repite **P-02, P-06 y P-07** y registra el resultado (P-12).

## 2. Keystore propio (NO subir a GitHub)
```bash
keytool -genkey -v -keystore ~/happybee-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Guárdalo **fuera del repo** (ej. `C:\keys\` o `~/keys/`) y respáldalo en un lugar seguro con sus contraseñas. Si lo pierdes no podrás actualizar la app.

Crea `android/key.properties` (ya ignorado por Git):
```properties
storePassword=<contraseña del keystore>
keyPassword=<contraseña de la clave>
keyAlias=upload
storeFile=/ruta/absoluta/a/happybee-upload.jks
```
`tools/configure_android.py` ya conecta `key.properties` con la firma *release*. Si prefieres hacerlo a mano, en `android/app/build.gradle.kts`:
```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) { keystoreProperties.load(FileInputStream(keystorePropertiesFile)) }

android {
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it as String) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
    buildTypes { release { signingConfig = signingConfigs.getByName("release") } }
}
```
> Con `key.properties` presente, **el APK release también se firma con tu keystore**. Compila el APK que publiques después de crearlo para que ambos artefactos compartan firma.

## 3. AAB firmado
```bash
flutter build appbundle --release
```
Salida: `build/app/outputs/bundle/release/app-release.aab`.

**Verificar la firma** (evidencia):
```bash
jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```
Debe decir `jar verified.` y mostrar tu certificado (no "Android Debug"). Captura la salida (evidencia Hito 6). Para el APK: `apksigner verify --print-certs app-release.apk` (en `Android/Sdk/build-tools/<versión>/`).

## 4. Etiqueta y GitHub Release
```bash
git tag -a v1.0.0 -m "HappyBee MVP 1.0.0"
git push origin main --tags
```
En GitHub: **Releases → Draft a new release** → tag `v1.0.0` → título "HappyBee MVP 1.0.0" → adjunta `app-release.apk` (**no** el AAB ni el keystore) → Publish. Con GitHub CLI:
```bash
gh release create v1.0.0 build/app/outputs/flutter-apk/app-release.apk --title "HappyBee MVP 1.0.0" --notes-file docs/release-notes.md
```
Anota el enlace en el README (sección *Descargas*) y en el formato del Hito 6.

## 5. Checklist de seguridad antes de publicar
- [ ] `git status` no muestra `.jks`, `key.properties`, `google-services.json` ni `.env`.
- [ ] `git log --all -- '*.jks' key.properties` no devuelve nada.
- [ ] El AAB/keystore no están adjuntos al Release ni a Moodle.
