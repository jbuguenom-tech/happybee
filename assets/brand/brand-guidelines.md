# Manual básico de marca — HappyBee

## 1. Logotipo
| Versión | Archivo | Uso |
|---|---|---|
| Principal (color) | `logo/logo_principal.png` | Bienvenida, splash, material promocional sobre fondos claros |
| Isotipo (abeja + corazón, sin texto) | `logo/isotipo.png` | Barra superior, pantallas pequeñas, estados vacíos |
| Circular sobre fondo oscuro (texto blanco) | `logo/logo_circular_fondo_oscuro.png` | Fondos oscuros / redes |
| Versión blanca pequeña / negra pequeña | `logo/logo_blanco_small.png`, `logo/logo_negro_small.png` | Usos reducidos (baja resolución, 163×133) |
| Ícono de app | `icon/app_icon.png`, `icon/app_icon_foreground.png` | Launcher Android (abeja sobre `#6F9FAF`) |

Legible en fondo claro (versión principal) y oscuro (versión circular). Margen de seguridad mínimo: la altura del cuerpo de la abeja. No deformar, no recolorear la abeja, no usar el logo sobre amarillo.
> El archivo `Untitled-42.jpg` (CMYK, alas verde-menta) **no se usó**: sus alas no coinciden con el celeste corporativo.

## 2. Tipografía
| Rol | Fuente | Uso |
|---|---|---|
| Principal | **Louis George Café Bold** (`LouisGeorgeCafe`) | Títulos, botones, AppBar, comunicación corporativa |
| Secundaria | **Heatwood** (`Heatwood`) | Palabra "Bee" y aplicaciones creativas |
| Texto | Tipografía del sistema (Roboto) | Párrafos y formularios (Louis George solo existe en Bold) |

Archivos en `typography/`. Licencias: entregadas por el cliente; confirmar términos de uso en apps (ver `docs/declaracion-autoria.md`).

## 3. Paleta cromática
| Nombre | HEX | Muestra | Uso | Texto sobre el color |
|---|---|---|---|---|
| Amarillo Abeja | `#FCDA00` | 🟨 | Botones principales, resaltados, zona activa | Negro `#231F20` |
| Negro Franjas | `#231F20` | ⬛ | Texto, bordes | — |
| Celeste Alas | `#BAE4EF` | 🟦 | Fondos de avatar, chips, aros | Negro |
| Celeste Oscuro Alas | `#6F9FAF` | 🟦 | Bordes, íconos secundarios, fondo del ícono | Negro (evitar blanco: bajo contraste) |
| Celeste Transparencia | `#EBF4F7` | ⬜ | Fondos suaves, tarjetas informativas | Negro |
| Azul principal | `#2773BA` | 🟦 | Títulos, enlaces, íconos, elementos gráficos | Blanco |
| Crema | `#FDFAD7` | 🟨 | Fondo general de pantallas | Negro / Azul |
| Amarillo de marca | `#FEEF2F` | 🟨 | Color identificador (acentos, material de marca) | Negro |

Legibilidad: texto principal negro sobre crema/blanco (> 15:1); azul `#2773BA` sobre blanco/crema (≈ 4.8:1, apto para títulos y texto grande); evitar texto blanco sobre `#6F9FAF` y sobre amarillos.

## 4. Aplicaciones de marca
- **App:** fondo crema, AppBar con isotipo y título azul en Louis George, botón principal amarillo con texto negro, tarjetas blancas con borde celeste, guía de cepillado con zona activa en amarillo.
- **Ícono:** abeja sobre `#6F9FAF` (512×512 sin transparencia: `assets/play-store/icon-512.png`).
- **Feature graphic:** degradado `#EBF4F7→#BAE4EF`, titular azul en Louis George, logo principal (`assets/play-store/feature-graphic-1024x500.png`).
- **Capturas:** 6 capturas reales (`screenshots/`) con la misma UI.
