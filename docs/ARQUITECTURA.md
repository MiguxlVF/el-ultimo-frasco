# EL ÚLTIMO FRASCO: Aventura entre sabores
Arquitectura y dirección artística (Etapa 1)

## Motor y plataformas

- **Godot 4.7.2** (MIT, gratuito, sin regalías), GDScript.
- Exporta a Windows (.exe), Android (.apk/.aab), Web (HTML5) e iOS (requiere una Mac con Xcode).
- Juego 100 % gratuito: sin compras, sin suscripciones, sin anuncios, sin contenido bloqueado por pago.

## Decisiones técnicas

| Decisión | Motivo |
|---|---|
| Todo el arte se genera por código como pixel art (`Art`) | Identidad propia, cero recursos de terceros, el APK pesa muy poco y no hay licencias que revisar. |
| Música y efectos se sintetizan por código (`Audio`) | Chiptune original, sin archivos externos. Las pistas se generan una vez y se guardan en caché. |
| Escenas construidas desde scripts | Archivos de texto fáciles de revisar y mantener; no hay `.tscn` frágiles editados a mano. |
| Niveles definidos como mapas ASCII (`level_data.gd`) | Diseñar o modificar un nivel es editar texto. Cada letra es un objeto. |
| Resolución base 640×360, `canvas_items` + `expand` | Se adapta a 16:9, 18:9, 20:9 y 4:3 sin barras ni botones fuera de pantalla. |
| Mundo a escala ×2 (cámara con zoom 2) | Los píxeles del arte se ven nítidos; la interfaz se dibuja a mayor resolución para que el texto se lea en celulares. |

## Estructura

```
project.godot
scenes/main.tscn            Escena raíz (cambia de pantalla con fundido)
scripts/
  autoload/game.gd          Estado, ajustes, guardado, controles, cambio de pantalla
  autoload/audio.gd         Sintetizador chiptune: música por nivel y efectos
  autoload/art.gd           Generador de pixel art: personajes, enemigos, cocina, interfaz
  data/content.gd           Textos: historia, datos educativos con año y fuente, créditos
  data/level_data.gd        Mapas de los niveles
  ui/ui_kit.gd              Tema retro, botones animados, paneles
  ui/qr.gd                  Codificador QR propio (enlace a la ONU)
  screens/                  Menú, ajustes, historia, créditos, ODS 2, cinemáticas, fin de nivel
  level/                    Nivel, jugador, enemigos, plataformas, coleccionables, HUD, controles táctiles
```

## Personajes: misma familia, mecánicas distintas

| | Pepín (nieto) | Pepe (padre) | Abuelo Pepón |
|---|---|---|---|
| Nivel | 1 · dificultad alta | 2 · media-alta | 3 · baja-media |
| Movimiento | Rápido, salto alto | Equilibrado | Pausado |
| Habilidad | **Doble salto** y **salto en pared** | **Empujar** cajas y **golpe al suelo** que rompe obstáculos; más vida | **Planear** con su paraguas y **observar** para revelar datos y caminos ocultos |
| Vida | 3 | 5 | 4 |

## Dirección artística

- **Paleta "Salmuera"**: verdes de encurtido (oscuro, medio, lima, brillo), madera cálida, crema de alacena, acero frío, azulejo turquesa y una luz ámbar de cocina. El contorno es un violeta muy oscuro en lugar de negro.
- **Personajes**: pepinillos con verrugas, brillo lateral y sombra. Pepín lleva gorra roja al revés y zapatillas; Pepe, bandana azul y bigote; el abuelo, cejas blancas, lentes redondos, boina y paraguas-bastón.
- **Animaciones**: reposo, caminar, correr, saltar, caer, recibir golpe, interactuar y celebrar.
- **Escenarios**: nivel 1 en alacenas bajas, encimera con fregadero y estantes; nivel 2 entre electrodomésticos; nivel 3 en la zona del comedor, más cálida. Fondo con parallax y luz ambiental.
- **Enemigos**: hormigas que patrullan, moscas que vuelan en ondas, gotas del grifo y ralladores como pinchos.
- **Interfaz**: paneles con aspecto de tabla de cortar y botones de azulejo que reaccionan al pasar el cursor y al pulsarlos.

## Educación integrada

- **Tarjetas de dato** repartidas por el nivel. Al recogerlas aparece un aviso breve que no pausa el juego; quedan guardadas en el recetario.
- **Objetos interactivos** del escenario (frutero, salero, cubo de basura) explican nutrición, sodio y desperdicio.
- **Lección del pepinillo** animada antes del nivel 1.
- **Sección "Conoce el ODS 2"** con metas, datos con fuente y año, QR y botón a la página oficial de la ONU.

## Etapas

1. Arquitectura y dirección artística ✔
2. Personajes y animaciones
3. Menú principal
4. Introducción cinematográfica
5. Prototipo del nivel 1
6. Pruebas del prototipo
7. a 11. Niveles 2 y 3, cinemática final, sistema educativo completo y optimización
