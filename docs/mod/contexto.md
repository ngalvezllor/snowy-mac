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
- Seguimiento de ventanas: `WindowTracker.refreshIfNeeded` consulta cada 0,10 s arrastrando (10 Hz) y cada 0,5 s en reposo;
  los iconos del escritorio cada 0,20 s / 1,0 s. Dibujado a ~30 fps (posible causa del retraso al mover ventanas; sin comprobar).
- Panel (0.12): `PanelView.swift` es SwiftUI. La página de inicio tiene `PanelModule(title: "Snowfall")` con un
  `ForEach(Snowfall.allCases)` que llama a `model.setSnowfall(...)`. `SnowyPanelModel` publica el estado y expone
  callbacks (`onSnowfall`, `onWind`, `onTool`...). `DesktopCoordinator` los conecta, guarda `"snowfall"` en
  `UserDefaults` y aplica `snowfall`/`wind`/`tool` a cada display nuevo (líneas ~24-25 y ~257). Un selector de modo
  de clima iría igual: propiedad en el modelo, callback, `UserDefaults` y aplicarlo a los displays nuevos.
- Metal: `MetalRenderer.swift` rellena `FrameUniforms(viewport:time:mode:)` (antes `padding`) con
  `simulation.mode.shaderCode` (0 nieve, 1 hojas, 2 cerezo, 3 lluvia). `Mode` viaja en `FlakeOut` hasta
  `flakeFragment`. `driftFragment` NO recibe `FrameUniforms` (solo `driftVertex`/`flakeVertex`/`flakeFragment`);
  para teñir montones por modo hay que pasárselo también al fragment shader o codificar el modo en
  `SnowVertex.material` (`shade`, `alpha`).
- `SnowGlobe.swift` es una vista SwiftUI (`Canvas`) del globo de nieve del panel, no un 3D del escritorio.

## Archivos que NO hemos leído todavía
`PanelView.swift`, `MenuBarPanel.swift`, `PanelModel.swift`, `SnowGlobe.swift`, `SnowyMood.swift` (nuevos en 0.12), `GranularSnow.swift`, `GranularContour.swift`,
`SnowSimulation+Mesh.swift`, `SnowSimulation+Interaction.swift`. Léelos antes de modificar algo que dependa de ellos.
(16-12-2026: de `PanelView.swift`, `PanelModel.swift` y `SnowGlobe.swift` solo se han mirado trozos con grep; siguen pendientes de leer enteros.)

## Snowhush (referencia): dónde mirar
- `Sources/Snowhush/SnowSimulation.swift` (muy largo, ~4.600 líneas): física; la nieve acompaña a su ventana (capas "ledge"), función `carry` (da a cada capa un `offset` de deslizamiento/elevación con velocidad, gravedad y adherencia; si la elevación supera `breakLift`, la nieve sale volando) y lluvia sobre cristal (gotas que resbalan).
- Modos: `enum Mode { snow, autumn, rain, blossom }` con `leafy`/`blend`; al cambiar de modo espera a una ráfaga que vacíe la pantalla (`nextMode`/`modes`). Sus partículas usan un `Sprite` enorme (leaf, turn, flip, rain, petal, streak...) y un único `spriteFragment`; no es copiable tal cual a los structs mínimos de Snowy.
- `LeafShapes.swift`: tablas enormes de hojas y pétalos digitalizados de fotos (generadas por `scripts/leaves/shapes.py`); mejor reimplementar formas procedurales sencillas. `Blossom.swift` es solo el icono del menú.
- `WindowTracker.swift`: bandeja del Dock con SkyLight y radio de esquina real de cada ventana (`learnRadii`): `SLSWindowQueryWindows`, `SLSWindowQueryResultCopyWindows`, iterador + `SLSWindowIteratorGetResolvedCornerRadii`, con caché por `CGWindowID` y radio por defecto si falla. En Snowy encaja en `WindowTracker` → record → `DesktopScene.radius(for:)`.
- Lluvia: `Shaders.swift` tiene `rainAt`, `glassFragment`, `dropDistance`, `filmAt` y salpicaduras. OJO: Snowy dibuja DETRÁS de las ventanas, así que gotas resbalando por el cristal no se verían; solo lo visible en bordes/esquinas o fuera de la ventana.
- Dibuja por ENCIMA de las ventanas (por eso molesta en pantalla dividida). Snowy no debe copiar eso.
- Lectura rápida hecha el 16-12-2026: solo se han ojeado `SnowSimulation.swift`, `Shaders.swift`, `LeafShapes.swift`, `WindowTracker.swift` y `OverlayWindow.swift` (grep + fragmentos), no leídos enteros.

## Problemas conocidos
- Error de compilación con SDK/`CIContext.h`: actualizar Xcode y bajar el toolchain de Metal (Xcode > Settings > Components).
- "Refusing to replace a bundle not identified as Snowy": `rm -rf build/Snowy.app`.
- Con otro bundle id, la app propia y la oficial pueden ejecutarse a la vez (doble nieve): cierra una antes de abrir la otra.
- Al recompilar puede volver a pedir permisos (firma ad hoc). Hipótesis, sin confirmar.
- `git diff` abre un paginador: pulsa `q` para salir, o usa `git --no-pager diff`.
