# El Último Frasco: Aventura entre sabores

![El Último Frasco](portada.png)

**English summary.** A free 2D pixel-art platformer about UN Sustainable Development Goal 2 (Zero Hunger), made in Godot 4.7. Three pickle characters with their own abilities play through a story of three levels, with facts about hunger and food waste cited from FAO, UNEP and WHO reports. All art is drawn by code and the chiptune music comes from a small synthesizer written in GDScript. It runs on Windows, Android and the web, with keyboard, gamepad and touch controls.

Videojuego educativo de plataformas 2D en pixel art sobre el ODS 2: Hambre Cero. Hecho en Godot 4.7.2. Es gratuito: no tiene compras, suscripciones ni anuncios.

Estado actual: **historia completa jugable**. La aventura va en orden y no se eligen niveles: introducción, lección del pepinillo, nivel 1 (Pepín), nivel 2 (Pepe), nivel 3 (Abuelo Pepón) y la cinemática final con el mensaje del ODS 2. El menú guarda el capítulo alcanzado y ofrece CONTINUAR o NUEVA PARTIDA.

## Cómo ejecutarlo

1. Abre una terminal en esta carpeta.
2. Ejecuta Godot (viene en `tools/`):

```powershell
.\tools\Godot_v4.7.2-stable_win64.exe --path .
```

Para abrir el editor en lugar del juego:

```powershell
.\tools\Godot_v4.7.2-stable_win64.exe --path . -e
```

## Controles

| Acción | Teclado | Mando | Táctil |
|---|---|---|---|
| Moverse | ← → o A D | Cruceta / stick | Flechas en pantalla |
| Saltar (mantener en el aire: el abuelo planea) | Espacio, W o ↑ | A | Botón de salto |
| Habilidad / mirar un objeto | E o X | X | Botón de acción |
| Pausa | Esc o P | Start | Botón II |

En celulares los botones táctiles aparecen solos. En Ajustes se pueden forzar o desactivar.

### Habilidades de cada pepinillo

| Personaje | Habilidades |
|---|---|
| Pepín (nivel 1) | Doble salto, rebote en paredes y carrera rápida con ACCIÓN (también en el aire) |
| Pepe (nivel 2) | Empuja cajas, embiste paredes agrietadas con ACCIÓN en el suelo y golpea el suelo con ACCIÓN en el aire |
| Abuelo Pepón (nivel 3) | Planea con el paraguas manteniendo SALTO, sube con el vapor de la tetera y observa con ACCIÓN para descubrir estantes y tarjetas ocultas |

## Estructura

| Carpeta | Contenido |
|---|---|
| `scripts/autoload/` | `art.gd` (todo el pixel art generado por código), `audio.gd` (sintetizador chiptune), `game.gd` (ajustes, guardado, controles) |
| `scripts/screens/` | Menú, ajustes, historia, créditos, ODS 2, cinemáticas, lección y fin de nivel |
| `scripts/level/` | Nivel, jugador, enemigos, coleccionables, HUD y controles táctiles |
| `scripts/data/` | `content.gd` (textos y datos con fuente y año) y `level_data.gd` (mapas de los niveles) |
| `scripts/ui/` | Tema retro, base de pantallas y codificador QR propio |
| `docs/ARQUITECTURA.md` | Arquitectura y dirección artística |
| `assets/` | Íconos de la app (`icons/`) y música y efectos ya generados (`audio/`) |
| `build/` | Versiones exportadas y `descargas/` listas para compartir |
| `dev/` | Herramientas de desarrollo y comprobaciones (mapas, compilación, empuje, capturas, íconos, audio). No se exporta. |

### Editar textos y créditos

- Créditos (creador, equipo, docente, herramientas y fuentes): `CREDITS` en `scripts/data/content.gd`.
- Datos educativos: `FACTS` en el mismo archivo. Cada dato lleva su fuente y año.

### Editar el nivel

Los niveles son mapas de texto en `scripts/data/level_data.gd`. Cada carácter es una casilla de 16×16 píxeles; la leyenda está al principio del archivo. Por ejemplo, `o` es una semilla, `a` una hormiga y `=` un estante.

Después de editar un mapa, comprueba que esté bien formado (15 filas por tramo, un inicio, una salida y una tarjeta por cada dato del nivel):

```powershell
.\tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . -s dev/level_check.gd
```

Otras comprobaciones: `dev/compile_check.gd` (todos los scripts compilan) y `dev/push_check.gd` (la caja de Pepe avanza sin tirones).

## Descargas listas

En `build/descargas/` están las versiones exportadas, con instrucciones en `LEEME.txt`:

| Archivo | Plataforma | Tamaño |
|---|---|---|
| `ElUltimoFrasco_Windows.zip` | Windows 10/11 (64 bits): un solo `.exe` | 41 MB |
| `ElUltimoFrasco_Android.apk` | Android 7.0 o superior | 55 MB |
| `ElUltimoFrasco_Web.zip` | Navegadores de computadora y celular (se sube a itch.io o GitHub Pages) | 14 MB |

La versión web funciona sin hilos, así que corre en cualquier hosting estático y en el navegador del iPhone. Además es instalable: en el celular se puede agregar a la pantalla de inicio como una app. Para probarla en tu computadora hace falta un servidor local; abrir `index.html` con doble clic no funciona:

```powershell
python -m http.server 8060 --directory build/web
```

Después abre http://localhost:8060.

## Volver a exportar

Todo lo necesario ya está instalado: plantillas de Godot 4.7.2 (Windows, web y Android) en `%APPDATA%\Godot\export_templates`, Java 17 en `tools/jdk17`, Android SDK en `tools/android-sdk` y una clave de firma de prueba en `tools/keys/debug.keystore`. Las configuraciones están en `export_presets.cfg` y excluyen `dev/`, `tools/`, `odd/`, `docs/` y `build/`.

1. Si cambiaste la música o los efectos en `audio.gd`, genéralos de nuevo (el juego carga estos archivos para no componer música al abrir):

```powershell
.\tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . -s dev/bake_audio.gd
```

2. Exporta Windows y web:

```powershell
.\tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . --export-release "Windows" build/windows/ElUltimoFrasco.exe
```

```powershell
.\tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . --export-release "Web" build/web/index.html
```

3. Exporta Android (la clave se pasa por variables de entorno para no guardarla en el proyecto):

```powershell
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "$PWD\tools\keys\debug.keystore"; $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "androiddebugkey"; $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = "android"; .\tools\Godot_v4.7.2-stable_win64_console.exe --headless --path . --export-release "Android" build/android/ElUltimoFrasco.apk
```

Los íconos de la app salen de `dev/make_icons.gd`. iOS no se puede exportar desde Windows: Apple exige una Mac con Xcode.

### Publicar en Google Play

El APK está firmado con una clave de prueba: se instala en cualquier Android, pero Google Play pide una clave propia. Créala con `tools\jdk17\bin\keytool.exe` (elige tú la contraseña y guárdala bien: sin ella no podrás publicar actualizaciones) y usa esa ruta y contraseña en las variables del paso 3.

### Gratis para jugar no significa gratis publicar

El juego no cobra nada a quien lo juega, en ninguna versión. Lo que sí puede costar es publicarlo en algunas tiendas: Google Play cobra un registro único de desarrollador y la App Store de Apple una cuota anual. Distribuir el `.exe`, el `.apk` directo o la versión web en itch.io o GitHub Pages no cuesta nada.

## Fuentes de los datos

- FAO, FIDA, UNICEF, PMA y OMS. *El estado de la seguridad alimentaria y la nutrición en el mundo (SOFI) 2026*.
- PNUMA. *Índice de Desperdicio de Alimentos 2024*.
- USDA FoodData Central (pepino y pepinillo encurtido).
- PMA. *Estado de la alimentación escolar en el mundo 2022*.
- FAO. *El estado mundial de la agricultura y la alimentación* 2010-2011 y 2014.
- Naciones Unidas. *Declaración Universal de Derechos Humanos* (1948), artículo 25.
- OMS: notas sobre alimentación sana (2020) y reducción de sodio (2023).
- Naciones Unidas: https://www.un.org/sustainabledevelopment/hunger/
