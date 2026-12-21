---
name: rg-luau
description: Retro Gadgets Luau API reference and engine gotchas for this RPG (CPU update loop, events, VideoChip drawing, ROM sprite sheets, input modules, FlashMemory saves, AudioChip, types). Use before writing or reviewing any Lua code in this project.
---

# Retro Gadgets Luau: referencia práctica

## Estructura del programa
- **Script raíz.** Es `GameController.lua`. El cuerpo se ejecuta **una vez**; después el motor llama a `update()` en cada tick.
- **Acceso a módulos.** Se llega a cada módulo con `gdt.<Modulo><N>`, por ejemplo `gdt.VideoChip0` o `gdt.LedButton5`.
- **Eventos.** Se reciben en la función global `eventChannel<N>(sender, event)`. El canal se asigna en el módulo (`EventChannel`); la cruceta usa el canal 1.
  - El CPU procesa **como mucho un evento por canal y tick**, antes de `update()`.
  - `DPadValueChangeEvent` salta al pulsar **y al soltar**. Al soltar llegan `X=0, Y=0`, y por eso `eventChannel1` las ignora.
- **`sleep(s)` bloquea todo el CPU.** No lo uses en gameplay. Para esperar, usa un temporizador con `gdt.CPU0.DeltaTime` o corrutinas (`coroutine.yield` dentro de una corrutina reanudada en `update()`).
- **`require("/Scripts/Carpeta/Nombre.lua")`.** La `/` inicial es la raíz del gadget; sin ella, la ruta es relativa a la carpeta del script que llama (`./`, `../`). En este proyecto se usa siempre la ruta absoluta. El resultado queda cacheado y el archivo debe hacer `return Tabla`. Hay `require` circulares (`Utils` ↔ `CombatSystem`); para evitarlos, se requiere dentro de la función.
- **CPU.** `gdt.CPU0.Time` da el tiempo total y `gdt.CPU0.DeltaTime` los segundos del último tick. No asumas 60 FPS.

## Tipos
- `vec2(x, y)` tiene `X` e `Y` en **solo lectura**.
  - Soporta `+`, `-` y `*` escalar.
  - **`vec2 - número` da error.**
  - El código del proyecto usa `.x`/`.y` en minúscula en `selectedItemIndex`. Funciona, pero conviene ser coherente con lo que ya hay en cada zona.
- `Color(r,g,b)` y `ColorRGBA(r,g,b,a)` van de 0 a 255; también existe `ColorHSV`.
  - Constantes: `color.black/white/red/green/blue/yellow/cyan/magenta/gray/clear`.
  - **Un tinte nunca es `vec3`**: usa `Color(...)`.
- `PixelData` está indexado desde 1.

## VideoChip
Pantalla principal: 128×64. El log mide 32 px de alto.

| Llamada | Notas |
|---|---|
| `chip:Clear(color)` | Borra todo. |
| `chip:DrawSprite(pos, sheet, sx, sy, tint, bg)` | `sx` y `sy` son **celdas** de la rejilla, desde 0. `tint=color.white` deja el sprite tal cual; `bg=color.clear`. |
| `chip:DrawText(pos, font, text, color, bg)` | El proyecto **no** la usa: usa `Utils:Tprint` con fuentes propias. |
| `chip:FillRect(p1, p2, c)` / `DrawRect(p1, p2, c)` | Dos esquinas, inclusivas. |
| `DrawLine`, `DrawCircle`/`FillCircle`, `DrawTriangle`/`FillTriangle` | Primitivas. |
| `DrawCustomSprite`, `RasterSprite`, `SetPixelData`, `BlitPixelData`, render buffers | Avanzadas. |
| `chip.Width`, `chip.Height` | Tamaño de la pantalla. |

El orden de pintado es el orden de llamada: lo último queda encima. El proyecto **no** limpia `video1` cada frame cuando hay un menú abierto, porque cada `Print*` hace su propio `Clear`.

## ROM y sprite sheets
- `gdt.ROM.User.SpriteSheets["Img/Icons/nombre.png"]` es el asset importado. La clave es la **ruta desde la raíz del gadget, sin `/` inicial**, y debe coincidir exactamente (mayúsculas incluidas). El nombre solo no funciona si la hoja está en una carpeta.
- Tamaño máximo de un sheet: **256×64**.
- El tamaño de celda se define en el Sprite Editor del juego, o con el sufijo `_8x8` en el nombre al importar.
  - El código pasa índices de celda, así que un tamaño de celda incorrecto en el ROM desplaza los sprites.
- `sheet:GetSpritePixelData(x, y)` devuelve los píxeles de una celda.
- Fuente del sistema: `gdt.ROM.System.SpriteSheets["StandardFont"]`. No se usa.

## Entrada
| Módulo | API |
|---|---|
| LedButton | `ButtonState` (mantenido), `ButtonDown` y `ButtonUp` (**true un solo tick**), `LedState`, `LedColor` |
| ScreenButton | Igual que LedButton, más una pantalla de 16×16 asignada a un VideoChip mediante `Offset` |
| DPad | `X` e `Y` valen -100, 0 o 100. Arriba es `Y>0` y abajo es `Y<0`. Envía `DPadValueChangeEvent`. |
| Keypad | `ButtonsDown[col][row]`, indexado desde 1 |
| Switch | `State` |

**Trampa clásica del proyecto.** `ButtonDown` sigue siendo true en todas las funciones que lo lean durante ese tick. Si un handler abre un menú y otro handler, más tarde en el mismo `update()`, también lee `buttonZ.ButtonDown`, el menú recién abierto se confirma solo. Soluciones:
1. Un flag `xxxJustOpened` que se limpia en el siguiente tick (patrón actual).
2. **Recomendado:** leer `buttonZ.ButtonDown` una sola vez al principio de `update()`, guardarlo en una variable local `zPressed`, y "consumirlo" (`zPressed = false`) en cuanto un handler lo use.

## Salidas y otros módulos
- Led: `State`, `Color`. LedStrip, LedMatrix y SegmentDisplay están disponibles.
- LCD (`gdt.Lcd0`): 2×16 caracteres, con `Text`, `BgColor` y `TextColor`.
- **AudioChip**
  - Métodos:
    - reproducir y parar: `Play(sample, ch)`, `PlayLoop(sample, ch)`, `Stop(ch)`, `Pause(ch)`, `UnPause(ch)`;
    - estado: `IsPlaying(ch)`, `IsPaused(ch)`;
    - posición: `GetPlayTime(ch)` y `SeekPlayTime(t, ch)`, en segundos;
    - volumen: `SetChannelVolume(0-100, ch)` y `GetChannelVolume(ch)`;
    - tono: `SetChannelPitch(mult, ch)`.
  - Propiedades: `ChannelsCount` (4, 16 o 32 según el tamaño del chip) y `Volume`. Los canales empiezan en 0.
  - Cada canal es **monofónico**. Al acabar emite `AudioChipChannelEvent` (`Channel`).
  - Los samples son `gdt.ROM.User.AudioSamples["x.ogg"]`.
    - Propiedades: `Length` (s), `Channels`, `Frequency`.
    - Un sample en una carpeta se pide por su ruta, sin `/` inicial: `AudioSamples["Audio/Sfx/SfxCoin.ogg"]`.
    - Dentro del gadget son muestras float32 sin comprimir (4 bytes por muestra), a cualquier frecuencia y con 1 o 2 canales. En este proyecto van en mono a 11025 o 16000 Hz y los sube `rgsync audio` (ver CLAUDE.md, Sonido). La Multitool del juego también los importa desde la carpeta `Import`.
  - **No llames al chip directamente:** usa `Scripts/Core/Sound.lua` (ver CLAUDE.md, Sonido). Ya controla los canales, la cola, los fundidos y los samples que falten.
- **FlashMemory**
  - `Save(tabla)` devuelve un bool; `Load()` devuelve una tabla.
  - Capacidad de 4 KB, 32 KB o 256 KB. `Size` y `Usage` son de solo lectura.
  - Guarda **solo datos planos** (números, strings, bools, tablas anidadas), nunca metatablas ni funciones.
  - Cada cartucho guarda en su propia FlashMemory (`Cartridge:Flash()`: `FlashMemory3` en el 1). `FlashMemory0` es de la consola.
  - Serializa al jugador así: `{stats, inventory, equipment, skills, chapter, ...}`, y reconstruye con `Player:new` al cargar.

## Checklist antes de dar código al usuario
- [ ] Ningún `sleep` en el bucle de juego.
- [ ] Los tiempos usan `DeltaTime`.
- [ ] Ninguna lectura de `ButtonDown` puede dispararse dos veces en el mismo tick.
- [ ] Nada lee `BD.x` al cargar un módulo ni lo guarda en un `local` de módulo: `BD` está vacío hasta que hay cartucho y `BD:Fill` lo cambia. Las hojas del cartucho se leen de `BD.sheets`.
- [ ] Las rutas de `SpriteSheets[...]` y `require(...)` existen (`tools\rgsync.cmd status` avisa de las `REFERENCIAS ROTAS`).
- [ ] Los índices de celda están dentro del sheet, según el tamaño de celda de la skill `rg-sprites`.
- [ ] Nada de `vec3` como color, ni `vec2 - número`.
- [ ] Cada función nueva que llama otro archivo existe de verdad. Busca con grep: ya ha habido llamadas a métodos inexistentes (como `plusMana`, ahora arreglado).
- [ ] Explica al usuario cómo probarlo in-game: qué botón pulsar y qué debería ver.
