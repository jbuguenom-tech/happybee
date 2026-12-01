#!/usr/bin/env python3
"""Configura el proyecto Android generado por `flutter create` para HappyBee.

Aplica (de forma idempotente):
  1. Permiso CAMERA + INTERNET y <uses-feature camera required=false> en AndroidManifest.
  2. Etiqueta de la app "HappyBee".
  3. minSdk 24 (requerido por camera/CameraX y Firebase).
  4. Firma release leyendo android/key.properties (si no existe, cae a debug para
     poder compilar el APK; el AAB para Play DEBE firmarse con tu keystore).

Uso (desde la raíz del repo):  python tools/configure_android.py
"""
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(".")
ANDROID = ROOT / "android"
MANIFEST = ANDROID / "app/src/main/AndroidManifest.xml"


def patch_manifest():
    if not MANIFEST.exists():
        sys.exit(f"No existe {MANIFEST}. Ejecuta primero `flutter create`.")
    s = MANIFEST.read_text(encoding="utf-8")
    add = []
    if "android.permission.CAMERA" not in s:
        add.append('    <uses-permission android:name="android.permission.CAMERA"/>')
    if "android.permission.INTERNET" not in s:
        add.append('    <uses-permission android:name="android.permission.INTERNET"/>')
    if 'android.hardware.camera"' not in s:
        add.append('    <uses-feature android:name="android.hardware.camera" android:required="false"/>')
    if add:
        s = re.sub(r"(<manifest[^>]*>)", lambda m: m.group(1) + "\n" + "\n".join(add), s, count=1)
    s = re.sub(r'android:label="[^"]*"', 'android:label="HappyBee"', s, count=1)
    MANIFEST.write_text(s, encoding="utf-8")
    print("OK  AndroidManifest.xml")


def patch_kts(p: Path):
    s = p.read_text(encoding="utf-8")
    if "keystoreProperties" in s:
        print("OK  build.gradle.kts (ya configurado)")
        return
    s = "import java.util.Properties\nimport java.io.FileInputStream\n\n" + s
    loader = (
        "val keystoreProperties = Properties()\n"
        'val keystorePropertiesFile = rootProject.file("key.properties")\n'
        "if (keystorePropertiesFile.exists()) {\n"
        "    keystoreProperties.load(FileInputStream(keystorePropertiesFile))\n"
        "}\n\n"
    )
    if not re.search(r"^android\s*\{", s, re.M):
        sys.exit("No encontré el bloque android { } en build.gradle.kts; usa los pasos manuales de docs/release-guide.md")
    s = re.sub(r"^android\s*\{", loader + "android {", s, count=1, flags=re.M)
    signing = (
        "    signingConfigs {\n"
        '        create("release") {\n'
        '            keyAlias = keystoreProperties["keyAlias"] as String?\n'
        '            keyPassword = keystoreProperties["keyPassword"] as String?\n'
        '            storeFile = keystoreProperties["storeFile"]?.let { file(it as String) }\n'
        '            storePassword = keystoreProperties["storePassword"] as String?\n'
        "        }\n"
        "    }\n\n"
    )
    s = re.sub(r"(^android\s*\{[^\n]*\n)", lambda m: m.group(1) + signing, s, count=1, flags=re.M)
    s, n = re.subn(r"minSdk\s*=\s*[^\n]+", "minSdk = 24", s)
    if n == 0:
        print("AVISO: no encontré minSdk; configúralo en 24 manualmente")
    s, n2 = re.subn(
        r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)',
        'signingConfig = if (keystorePropertiesFile.exists()) signingConfigs.getByName("release") else signingConfigs.getByName("debug")',
        s,
    )
    if n2 == 0:
        print("AVISO: no encontré signingConfig debug en buildTypes; ver docs/release-guide.md")
    p.write_text(s, encoding="utf-8")
    print("OK  build.gradle.kts")


def patch_groovy(p: Path):
    s = p.read_text(encoding="utf-8")
    if "keystoreProperties" in s:
        print("OK  build.gradle (ya configurado)")
        return
    loader = (
        "def keystoreProperties = new Properties()\n"
        "def keystorePropertiesFile = rootProject.file('key.properties')\n"
        "if (keystorePropertiesFile.exists()) {\n"
        "    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))\n"
        "}\n\n"
    )
    s = re.sub(r"^android\s*\{", loader + "android {", s, count=1, flags=re.M)
    signing = (
        "    signingConfigs {\n"
        "        release {\n"
        "            keyAlias keystoreProperties['keyAlias']\n"
        "            keyPassword keystoreProperties['keyPassword']\n"
        "            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null\n"
        "            storePassword keystoreProperties['storePassword']\n"
        "        }\n"
        "    }\n\n"
    )
    s = re.sub(r"(^android\s*\{[^\n]*\n)", lambda m: m.group(1) + signing, s, count=1, flags=re.M)
    s = re.sub(r"minSdkVersion\s+[^\n]+", "minSdkVersion 24", s)
    s = re.sub(
        r"signingConfig\s+signingConfigs\.debug",
        "signingConfig keystorePropertiesFile.exists() ? signingConfigs.release : signingConfigs.debug",
        s,
    )
    p.write_text(s, encoding="utf-8")
    print("OK  build.gradle")


def main():
    patch_manifest()
    kts = ANDROID / "app/build.gradle.kts"
    groovy = ANDROID / "app/build.gradle"
    if kts.exists():
        patch_kts(kts)
    elif groovy.exists():
        patch_groovy(groovy)
    else:
        sys.exit("No encontré android/app/build.gradle(.kts)")
    print("\nListo. Siguiente: flutterfire configure (ver docs/installation.md)")


if __name__ == "__main__":
    main()
