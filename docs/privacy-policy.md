# Política de privacidad (versión de demostración)

**HappyBee** — última actualización: 01-12-2026. *Documento de demostración académica; antes de una publicación real debe revisarlo un profesional legal y ajustarse a la normativa aplicable (p. ej. Ley 19.628 / 21.719 en Chile, COPPA/GDPR-K según mercado).*

## Datos que tratamos
| Dato | Finalidad | Dónde |
|---|---|---|
| Nombre y correo del apoderado | Crear y autenticar la cuenta | Firebase Authentication, Firestore (`users`) |
| Nombre/apodo, edad y avatar del niño/a | Personalizar la experiencia y el seguimiento | Firestore (`children`) |
| Fecha, hora, duración y estado de cada sesión | Historial e indicadores | Firestore (`brushing_sessions`) |
| Fotografía de evidencia (opcional) | Verificar el cepillado; el apoderado la consulta | Firebase Storage (acceso restringido) |

## Permisos
- **Cámara:** solo durante una sesión activa y tras informar y obtener tu autorización. Se toma **una** foto por sesión. Puedes denegarlo y usar la app igual.
- **Internet:** sincronizar con Firebase.

## Principios
- Solo el apoderado titular accede a los datos de su cuenta (reglas de seguridad del servidor).
- No vendemos ni compartimos datos con terceros ni mostramos publicidad.
- Recomendamos usar apodos y no subir fotos identificables de menores.
- En demostraciones se usan **datos ficticios**.

## Tus derechos
Puedes solicitar acceso, rectificación o eliminación de tus datos escribiendo a: _contacto@happybee.example_ (correo de demostración).

## Menores
La app está dirigida a niños de 7 a 12 años **bajo la gestión de su apoderado**; los niños no crean cuenta.
