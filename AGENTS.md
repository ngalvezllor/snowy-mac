# Snowy Mod: instrucciones para agentes

Proyecto personal para macOS 26 (Swift + Metal + AppKit/SwiftUI, SwiftPM). Es un remix de `snowy-mac` (base v0.12.x).
El usuario es principiante: responde siempre en español, explica en pocas líneas qué haces y propón un plan corto
antes de editar varios archivos. Si no estás seguro de cómo funciona algo, lee el archivo; no supongas. Si algo es
una hipótesis sin comprobar, dilo.

## Git
- Trabaja en la rama actual (`git branch --show-current`). Nunca en `main`.
- No hagas `git push`, `reset`, `merge` ni `rebase`: eso lo hace el usuario. `git add` sí; `git commit` solo si te lo piden.
- Remotos: `origin` = fork del usuario (ngalvezllor/snowy-mac), `upstream` = original (soloiaros/snowy-mac). No los toques.
- Referencia de SOLO LECTURA: `../Snowhush` (carpeta hermana de este proyecto; licencia PolyForm Noncommercial).
  Léela para entender ideas; no la edites y no pegues su código: reimplementa con código propio.

## Identidad (no revertir)
- Bundle id `app.snowy.mod`. No debe aparecer `app.snowy.desktop` en `App/`, `Sources/` ni `scripts/`.
- Sin `SUFeedURL` en `App/Info.plist`: la app no debe autoactualizarse.

## Mapa mínimo
- `Sources/SnowCore/`: física y geometría. SIN AppKit ni Metal (tests rápidos, sin interfaz).
- `Sources/Snowy/`: app macOS (ventanas, Metal, seguimiento de ventanas, panel del menú).
- No edites `build/`, `.build/`, `website/`, `windows/` ni `Tests/` (salvo que se pida añadir un test).

## Decisiones ya tomadas (no cambiar sin preguntar)
- La nieve se dibuja DETRÁS de todas las ventanas, a propósito. No mover la capa por encima.
- La nieve se traspasa a la ventana de abajo cuando una ventana baja y cruza otra. `handsOffSnowBetweenWindows` queda en `true`.
- Al cambiar de Space la escena se reinicia a propósito.
- `DockRoom.swift` usa una API privada de SkyLight a propósito; si falla devuelve nil y se usa la estimación antigua.
- Radio de esquina del Dock = altura × 0,42 (en `DesktopScene.swift`).

## Cuidado con Metal
- `FrameUniforms`, `SnowVertex` y `ParticleInstance` deben coincidir byte a byte entre Swift y `Shaders/Snow.metal`.
  Hay un test de layout (`testCPUVertexAndInstanceLayoutsMatchMetal`). No añadas campos sin actualizar ambos lados.

## Forma de trabajar
1. Cambios pequeños, atómicos y comprobables. Una tarea por sesión.
2. Tras cada cambio de código: `swift test 2>&1 | tail -5`. Deben pasar TODOS los tests.
3. Si el cambio toca interfaz, menú o Metal: `./scripts/build-app.sh`.
   Si dice "Refusing to replace a bundle not identified as Snowy": `rm -rf build/Snowy.app` y repetir.
4. Puedes delegar tests y compilación en `@checker` (devuelve solo el resumen) y pedir revisión a `@reviewer`.
5. No digas que algo está terminado sin mostrar el resultado real de los comandos y `git diff --stat`.

## Más contexto (léelo solo cuando haga falta)
- Estado, archivos y problemas conocidos: `docs/mod/contexto.md`
- Diseño de los modos de clima (hojas, pétalos, lluvia): `docs/mod/modos-de-clima.md`
- Tareas pendientes y prompts de ejemplo: `docs/mod/roadmap.md`
