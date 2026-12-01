# Plan de commits sugerido

> Haz los commits **a medida que avanzas**, no todos juntos: la evaluación revisa la evolución y la autoría. Cada bloque corresponde a un hito. Ejecuta los comandos de un bloque cuando termines ese trabajo y anota el hash en `tasks/implementation-plan.md` (`git log --oneline`).

```bash
# ---------- Hito 1 ----------
git add .gitignore README.md && git commit -m "chore: inicializar repositorio y .gitignore de seguridad"
git add requirements.md specs/ && git commit -m "docs: agregar requirements.md y especificaciones SDD 001-005"
git add docs/architecture.md docs/database-model.md && git commit -m "docs: definir arquitectura y modelo de datos"
git add tasks/ && git commit -m "docs: plan de implementacion y plan de pruebas"
git add assets/brand/ && git commit -m "docs: manual de marca, logos y tipografias"

# ---------- Hito 2 ----------
git add pubspec.yaml analysis_options.yaml tools/ android/ && git commit -m "build: crear proyecto Flutter y configurar Android"
git add lib/firebase_options.dart && git commit -m "feat: configurar Firebase (flutterfire)"
git add lib/core/theme lib/core/config.dart lib/widgets/common.dart && git commit -m "feat: tema y componentes con identidad HappyBee"
git add lib/data/auth_repository.dart lib/providers.dart lib/main.dart lib/app.dart lib/screens/welcome_screen.dart lib/screens/auth_screen.dart lib/models/enums.dart && git commit -m "feat: implementar autenticacion Firebase"

# ---------- Hito 3 ----------
git add lib/models/child.dart lib/data/child_repository.dart lib/screens/child_form_screen.dart && git commit -m "feat: crear perfil infantil"
git add firebase/firestore.rules firebase/firestore.indexes.json firebase/firebase.json.example && git commit -m "feat: reglas de seguridad de Firestore"

# ---------- Hito 4 ----------
git add lib/core/brushing_zones.dart lib/widgets/mouth_painter.dart && git commit -m "feat: guia visual de cepillado por zonas"
git add lib/models/brushing_session.dart lib/data/session_repository.dart && git commit -m "feat: registro de sesiones de cepillado"
git add lib/screens/brushing_session_screen.dart && git commit -m "feat: integrar camara del dispositivo en la sesion"
git add firebase/storage.rules && git commit -m "feat: reglas de Storage para evidencias"

# ---------- Hito 5 ----------
git add lib/core/stats.dart lib/core/formatters.dart lib/screens/home_screen.dart lib/screens/history_screen.dart lib/widgets/session_tile.dart && git commit -m "feat: panel del apoderado e historial"
git add test/ && git commit -m "test: pruebas unitarias de estadisticas, zonas y formato"
git add docs/installation.md docs/user-manual.md README.md && git commit -m "docs: actualizar README y manual de usuario"

# ---------- Hito 6 ----------
git add assets/play-store docs/release-guide.md docs/release-notes.md docs/privacy-policy.md && git commit -m "docs: material de Google Play y guia de distribucion"
git add screenshots/ && git commit -m "docs: capturas reales de la aplicacion"
git commit --allow-empty -m "build: generar version release"   # opcional
git tag -a v1.0.0 -m "HappyBee MVP 1.0.0" && git push origin main --tags
```
Mensajes de corrección: `fix: gestionar permiso de camara denegado`, etc.
