# Contexto del proyecto (Snowy Mod)

## Qué es
Remix personal (no se distribuye ni se vende) de Snowy, una app de nieve interactiva para el escritorio de macOS.
Mac del usuario: MacBook Pro 14", macOS 26.x, Xcode reciente con el toolchain de Metal instalado.

## Estructura de carpetas
```
snowy-mod/
├── snowy-mac/    PROYECTO (aquí se abre opencode; contiene AGENTS.md, opencode.json y Package.swift)
├── Snowhush/     referencia de solo lectura (desde el proyecto: ../Snowhush)
└── *.txt         volcados antiguos de los dos repos; están desactualizados, NO los uses como fuente
```

## Repositorios
- Base: Snowy, https://github.com/soloiaros/snowy-mac (MIT). Swift + Metal, SwiftPM.
- Fork del usuario: https://github.com/ngalvezllor/snowy-mac (remoto `origin`). El original es `upstream`.
- Referencia de solo lectura: Snowhush, https://github.com/mbezruchko/Snowhush (PolyForm Noncommercial 1.0.0).
  La versión de Mac es solo Swift (`Sources/Snowhush`). La carpeta `core/` en Rust es para Windows/Linux y no se usa en Mac.
- Solo inspiración (código cerrado): CozyMac y Weatherling.
- Ramas: `main` sin tocar; trabajo en `mod` (o ramas de tarea como `mod-hojas`). `backup-0.11.4` es una copia de seguridad antigua.

## Cambios propios ya hechos
1. Identidad: bundle id `app.snowy.mod` (App/Info.plist, scripts/build-app.sh, scripts/package-release.sh, Sources/Snowy/SceneEditor.swift). Sin `SUFeedURL`.
2. Ancho real del Dock: `Sources/Snowy/DockRoom.swift` pide el rectángulo a SkyLight (`SLSGetDockRectWithReason`, API privada; nil si falla).
   `DockLayoutHint.measuredFrame` (SnowCore/DesktopGeometry.swift) lo transporta; `reservedBottomTray` (SnowCore/DesktopScene.swift) lo usa si cae
   dentro de la pantalla; `Sources/Snowy/WindowTracker.swift` lo rellena. Si no hay dato, se usa la estimación antigua.
3. Radio de esquina del Dock: altura × 0,42 (`radius(for:appearance:)` en DesktopScene.swift).
4. Interruptor `handsOffSnowBetweenWindows` en `SnowSimulation` (por defecto true = comportamiento original).
5. Fusionado `upstream/main` hasta la v0.12.x (panel de menú nuevo, SnowGlobe, SnowyMood).

## Cómo funciona Snowy (lo que hemos leído)
- La nieve se dibuja en una capa a nivel de escritorio, DETRÁS de las ventanas. Por eso no estorba en pantalla completa ni dividida.
- `SnowSimulation` (SnowCore) tiene: copos (`SnowParticle`), montones por ventana (`SnowDrift`, alturas por columna), nieve suelta granular (`GranularSnow`) y la escena (`updateScene`).
- `updateScene` captura traspasos de nieve entre ventanas (`captureSupportTransfers`) y choques (`captureCarriedSnowCollisions`) solo si el movimiento es del usuario.
- `DesktopScene.swift` decide superficies y cuerpos a partir de las ventanas (radios, Dock, pantalla completa). `DesktopCoordinator.swift` (Snowy) gestiona observadores, estado y visibilidad.
- Al cambiar de Space se borra la escena (`activeSpaceDidChangeNotification` en DesktopCoordinator), a propósito.
- Metal: `Sources/Snowy/Shaders/Snow.metal` son 42 líneas (driftVertex/driftFragment, flakeVertex/flakeFragment). `MetalRenderer.swift` lo alimenta.
- Seguimiento de ventanas: ~2 veces/s en reposo y hasta ~30 en movimiento; dibujado a 30 fps (posible causa del retraso al mover ventanas; sin comprobar).

## Archivos que NO hemos leído todavía
`PanelView.swift`, `MenuBarPanel.swift`, `PanelModel.swift`, `SnowGlobe.swift`, `SnowyMood.swift` (nuevos en 0.12), `GranularSnow.swift`, `GranularContour.swift`,
`SnowSimulation+Mesh.swift`, `SnowSimulation+Interaction.swift`. Léelos antes de modificar algo que dependa de ellos.

## Snowhush (referencia): dónde mirar
- `Sources/Snowhush/SnowSimulation.swift` (muy largo): física; la nieve acompaña a su ventana (capas "ledge"), función `carry` (lanzar nieve al mover hacia arriba) y lluvia sobre cristal (gotas que resbalan).
- `LeafShapes.swift`: tablas de hojas y pétalos en código Metal dentro de un string Swift. `Blossom.swift` es solo el icono del menú.
- `WindowTracker.swift`: bandeja del Dock con SkyLight y radio de esquina de cada ventana (también por SkyLight, con valor por defecto si falla).
- Dibuja por ENCIMA de las ventanas (por eso molesta en pantalla dividida). Snowy no debe copiar eso.

## Problemas conocidos
- Error de compilación con SDK/`CIContext.h`: actualizar Xcode y bajar el toolchain de Metal (Xcode > Settings > Components).
- "Refusing to replace a bundle not identified as Snowy": `rm -rf build/Snowy.app`.
- Con otro bundle id, la app propia y la oficial pueden ejecutarse a la vez (doble nieve): cierra una antes de abrir la otra.
- Al recompilar puede volver a pedir permisos (firma ad hoc). Hipótesis, sin confirmar.
- `git diff` abre un paginador: pulsa `q` para salir, o usa `git --no-pager diff`.
