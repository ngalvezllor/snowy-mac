# Análisis de Snowhush como referencia para Snowy Mod

Fecha: 23 de diciembre de 2026  
Referencia: `../Snowhush/Sources/Snowhush` (~19.700 líneas Swift en Mac; `core/` en Rust, `windows/` y `linux/` no se usan aquí).  
Licencia: PolyForm Noncommercial 1.0.0. Uso personal no comercial permitido; al copiar código literalmente, conservar el aviso de copyright/licencia. Lo más limpio es reimplementar las ideas en la arquitectura de Snowy.

---

## 1. Comparación global

| Aspecto | Snowy (este repo) | Snowhush (referencia) |
|---|---|---|
| **Qué es** | Remix personal de nieve interactiva para macOS. Bundle id `app.snowy.mod`, sin `SUFeedURL`, sin autoactualización. | App de escritorio multiplataforma (Mac Swift, core Rust para Win/Linux). Con Sparkle para actualizaciones. |
| **Capa de dibujo** | **Siempre detrás de todas las ventanas**, una sola capa a nivel escritorio. Decisión tomada, protegida en `AGENTS.md`. | Sobre las ventanas por defecto (tiene opción *Behind Windows*), más una ventana aparte para nieve *dentro* del wallpaper. |
| **Física de copos** | `SnowParticle` circular: posición, velocidad, radio, opacidad, fase, vida, masa. Se reciclan al tocar superficie y depositan masa en `SnowDrift` (alturas por columna). | Copos, granos y hojas sueltas (`LyingLeaf`). Movimiento con balanceo péndulo, aleteo vertical, giro y vuelco. |
| **Montones** | Alturas por columna; aspecto blanco/gris desde `driftFragment`. Sin fracción hoja/pétalo por columna. | `SnowLayer` con `Blend` (nieve/hoja/pétalo por columna), hojas apoyadas individuales sobre el montón, `litterAt` para mosaico de hojas. |
| **Ventanas** | `WindowTracker` a 0,10 s arrastrando / 0,5 s reposo. Radio de esquina fijo (26 px). Dock por SkyLight (ancho real) + radio altura×0,42. | ~62 Hz cuando se mueve, 0,2 s reposo. **Radios reales por ventana** vía SkyLight (`SLSWindowIteratorGetResolvedCornerRadii`, superelipse exponente ~2,5), caché por `CGWindowID`. Detecta widgets, selección arrastrada, banners de notificación. |
| **Modos de clima** | `WeatherMode` (snow, leaves, blossom, rain) ya existe (`T1`/`T2` hechos). Viaja en `FrameUniforms.mode`, pero los shaders aún dibujan todo como copo blanco circular. | `Mode` (snow, autumn, rain, blossom) con `leafy`/`blend`; al cambiar espera una ráfaga que vacíe la pantalla (`nextMode`/`modes`). |
| **Panel** | SwiftUI (`PanelView`, `PanelModel`), páginas laterales, SnowGlobe, SnowyMood, selector de intensidad (`Snowfall`) y herramienta (`SnowTool`). Sin selector de modo aún. | Menú con sliders, switches, wind pad, toggles de superficie, opacidad de partículas, etc. |
| **Render Metal** | `Snow.metal` = 42 líneas. `ParticleInstance` 16 bytes. `FrameUniforms` (viewport, time, mode). ~30 fps. Sin desenfoque de movimiento, sin forma de hoja, sin translucidez. | `Sprite` grande para todo lo que cae con un único `spriteFragment`; `pileFragment` para montones. Desenfoque de movimiento (hasta 8 muestras), translucidez a contraluz, borde oscuro, nervios, cara trasera más pálida. |
| **Extras** | Decoraciones pixel (árbol, muñeco de nieve…), globo de nieve en el panel, wallpapers, luces colgantes. | Fuegos artificiales, árbol de Navidad interactivo, muñecos de nieve, fantasmas/calabazas Halloween, escena de luz por hora (`SceneLight`), nieve persistente por Space (*Deep Interaction*), ocultar en capturas, pausa al bloquear/dormir pantalla. |

**Diferencia clave:** Snowy dibuja la nieve SIEMPRE detrás de todas las ventanas. Snowhush normalmente dibuja un overlay por encima. Por eso:
- Lo de **hojas, pétalos, fuegos artificiales, física de montones, radios reales, transiciones y luz** encaja directamente en Snowy.
- La **lluvia sobre el cristal** de Snowhush (gotas resbalando por la cara de la ventana) NO se vería en Snowy sin romper la regla de la capa. En Snowy la lluvia debe ser rayas, salpicaduras y charcos en suelo/Dock/bordes, o gotas colgando bajo bordes visibles fuera de la ventana.

---

## 2. Mapa general de Snowhush

| Pieza | Archivos | Idea principal |
|---|---|---|
| Entrada y pantallas | `main.swift`, `AppDelegate.swift`, `ScreenSnow.swift`, `Displays.swift` | Una `ScreenSnow` por display; pausa/descanso con pantalla dormida, bloqueada o tapada; `PowerMonitor` ajusta presupuesto (batería / ahorro / térmico). |
| Ventanas y superficies | `WindowTracker.swift`, `SnowLayer.swift` | Sondea ventanas a ~62 Hz cuando algo se mueve y cada 0,2 s en reposo. Superficies: suelo, ventanas, Dock (bandeja real), widgets, wallpaper y selección arrastrada. Radios reales por SkyLight (superelipse, exponente ~2,5). |
| Simulación | `SnowSimulation.swift` (4.611 líneas) | Copos, granos, hojas sueltas (`LyingLeaf`), montones por columnas (`SnowLayer` con `Blend` hojas/pétalos/nieve), lluvia y gotas de cristal, fantasmas de Halloween, árbol de Navidad, muñecos de nieve, fuegos artificiales. |
| Render | `Renderer.swift` + `Shaders.swift` (1.295 líneas) | Un `Sprite` grande para todo lo que cae (nieve, hojas, pétalos, lluvia, fantasmas, trozos de ventana) con un único `spriteFragment`; `pileFragment` para montones; campo RG16 para gotas de cristal. |
| Profundidad del wallpaper | `Wallpaper.swift`, `PictureSnow.swift`, `PictureRenderer.swift`, `PictureShaders.swift` | Lee una vez la imagen del escritorio (relieve, luz, zonas que sostienen nieve y profundidad `near`), nieva *dentro* de la imagen en una ventana a nivel escritorio (`desktopWindow + 1`) y guarda la nieve entre Spaces. |
| Festivos | `NewYear.swift`, `ChristmasTree.swift`, `Halloween.swift`, `HalloweenPumpkin.swift`, `Fireworks*.swift` | Temporadas con opción manual; árbol con ramas en muelle, adornos, regalos, manos con bengalas y fuegos artificiales; calabazas y fantasmas en Halloween. |
| Otros | `SceneLight.swift`, `Preferences.swift`, `ScreenshotWatch.swift`, `SnowballFight.swift`, `Snowman*.swift`, `Wind.swift`, `DockOverlay.swift`, `NotificationBanner.swift` | Luz según hora y color del wallpaper; ocultar en capturas; peleas de bolas de nieve con red P2P; viento errante; notificaciones que empujan la nieve. |

---

## 3. Hojas y pétalos de Snowhush: por qué se ven tan bien

Es lo mejor del proyecto y se puede adaptar por partes sin copiar el `Sprite` gigante.

### 3.1 Formas y colores "digitalizados" (`LeafShapes.swift`)

- `LeafShapes.swift` está generado por `scripts/leaves/shapes.py` a partir de fotos CC0/public domain.
- **8 tipos de hoja**: oak-green, oak-brown, oak-yellow, oak-long, maple-sharp, maple-red, aspen, maple-field.
- Cada hoja es un **contorno radial**: `LEAF_REACH[8][96]` — a 96 ángulos, cuánto alcanza la hoja desde su centro. Se interpola con `leafReach(kind, angle)`.
  - No hace falta una textura ni un mesh: dentro del fragment shader se calcula `inside = reach - distance`.
- Por hoja: `LEAF_FRAME` (centro/pecíolo, si es palmeada y escala), `LEAF_RINGS` (3 colores: centro, mitad, borde), `LEAF_EXTENT` (alcance máximo), `LEAF_VEINS`/`LEAF_LOBES` (venas principales hacia los lóbulos) y `LEAF_ODDS` (frecuencia: 10/15/15/15/6/6/13/20 %).
- **10 formas de pétalo de cerezo** (`PETAL_EDGE[10][32]`), con borde superior escotado; 3 tonos de rosa (`PETAL_RINGS`, `PETAL_TONES`), con probabilidades 50/15/35 %.
- La semilla por partícula (`Sprite.leaf`) elige tipo de hoja/pétalo, color y tamaño (`leafKind`, `petalShape`, `petalTone`).

### 3.2 Dibujo procedural (`Shaders.swift`: `bladeAt`, `curledLeafAt`, `curledPetalAt`, `flowerAt`)

- **Hoja plana (`bladeAt`)**: contorno con antialias según `fwidth`, color por anillos centro→mitad→borde (ligeramente variado por semilla), veteado y pecas solo si se ve lo bastante grande (`detail = smoothstep(0.03, 0.012, pixel)`), borde oscuro de ~1 px, nervio central + venas laterales (hoja pinnada) o venas hacia lóbulos (palmeada). La cara trasera es más pálida y apagada. Sube un poco la saturación para que destaque sobre el wallpaper.
- **Hoja curvada (`curledLeafAt`)**: la hoja se curva a lo ancho (`curl = 0.22`). Con `flip` (cuánto se ve la cara) y `turn` (giro), resuelve una **ecuación cuadrática** para ver qué punto de la hoja cae en cada píxel; puede haber dos pliegues (cara y dorso) y compone el de detrás con `over`. Calcula la **normal** a partir de la curva y la ilumina:
  - cara iluminada más clara, cara en sombra más oscura;
  - **translucidez a contraluz**: si la luz viene de detrás, la hoja brilla en su propio color;
  - mezcla un poco con la luz cálida de la vela (`candle`) si hay una luz cerca.
- **Pétalo curvado (`curledPetalAt`)**: igual pero con `curl = 0.35`, forma de cuchara, más fino; al ponerse a contraluz se ilumina rosa; al marchitarse se pone marrón desde los bordes (`withered`).
- **Flor entera (`flowerAt`)**: ~3,5 % de los pétalos (`fract(seed * 23.3) < 0.035`) son una flor de cerezo completa con 5 pétalos en copa, estambres, anteras naranjas, cáliz y rabillo curvo. La flor cae con la copa hacia arriba, gira como una hélice y se balancea menos que un pétalo.
- **Desenfoque de movimiento**: en `spriteVertex`, una hoja expone `0.024 s`; se dibuja un quad alargado en la dirección de la velocidad y el fragment shader promedia hasta **8 muestras** a lo largo del recorrido/giro/vuelco (`out.samples`). A 30 fps una hoja "resbala" en vez de saltar de frame en frame. Es un detalle enorme de calidad.

### 3.3 Física de caída (`SnowSimulation.swift`)

- Proporción de hojas: `leafShare = 0.07` frente a nieve (caen muchas menos porque cada hoja es grande y ocupa más).
- Tamaño: hojas 7–16 px según profundidad; pétalos 8,5–15 px; `drawnSize` multiplica hojas ×1,2 y flores ×2,1.
- Caída: `fallSpeed = 24 + depth·36 + rand(0..12)`, `swayRate = 1,1..2,0`, `swayAmount = 26..46 + depth·20`.
- Movimiento (`motion`): balanceo tipo péndulo (`cos(phase) + 0,3·cos(2,3·phase)`) y **aleteo vertical**: `flutter = 0,3 + 1,1·|cos(phase)|` → cae más rápido en el centro del balanceo y casi se frena en los extremos. El giro (`turn`) y el vuelco (`tumble`/`flip`) son funciones del tiempo y la semilla.
- Los granos de hoja (`Grain.kind.leafy`) también aletean al salir despedidos de un montón o al ser arrastrados por el cursor, y planean de lado (`cos(phase)·60` en X).
- El balanceo y aleteo se pueden aproximar en Snowy sin cambiar casi nada de la física actual: añadir un `flutter` a `step`/`newFlake` solo cuando el modo sea hojas/pétalos.

### 3.4 Montones de hojas (`Blend`, `LyingLeaf`, `litterAt`, `pileFragment`)

Esto es lo que hace que los montones "se vean hechos de hojas" y no solo teñidos:

- Cada columna de `SnowLayer` guarda `heights`, `leaves` y `petals`. `Blend(leaves, petals)` indica qué parte del montón es nieve, hoja o pétalo (permite modos mezclados).
- Al aterrizar una hoja:
  - Se crea una `LyingLeaf` (hoja apoyada) con semilla, tamaño, `rest`/`top`, deslizamiento, inclinación, giro, vuelco y tiempo de vida.
  - Su volumen se reparte en varias columnas (`steps = size/5`) con `leafBulk = 5,5` por píxel de longitud (`leafArea = 24` por hoja).
  - Se desliza un poco (`slide = clamp(drift·0,06, ±8)`), se posa sobre la pendiente (`atan(slope) + tilt + around`), y se asienta suavemente (`settling = 0,45 + |slide|/90`).
  - `leafCover = 2,5 px`: la masa del montón se dibuja solo por debajo de esa capa; encima se ven las hojas individuales (`LyingLeaf`) como sprites.
  - Las hojas que quedan enterradas se desvanecen; con `wilt` (Melt/Wither activo) envejecen y se marchitan.
  - Si el montón baja o la ventana se sacude, las hojas apoyadas **vuelan como granos** (`fly`), no desaparecen.
- El montón se ve como un mosaico de hojas mediante `litterAt(point, petals, wilt, density)`:
  - Rejilla de celdas (6,5 px hojas / 4,6 px pétalos); mira 3×3×3 celdas alrededor y elige la hoja más "alta" (`hash`) que cubra el punto para pintar la de encima.
  - Reutiliza `leafReach`, `leafKind`, `LEAF_RINGS` y `petalColor`, así el montón usa **las mismas formas y colores** que las hojas que caen.
  - Ilumina el borde (`rim`) y oscurece las capas profundas (`exp(-depth/18)`).
- Física distinta de la nieve, muy importante:
  - `repose` ×1,8 (las hojas forman montones más empinados).
  - Adhesión a la ventana 500 vs 3500 de la nieve; agarre 0,8 vs 3; deslizamiento 0,5 vs 2; `breakLift` 2 vs 10; `leafShaking` 0,8 vs 4. Las hojas se desprenden y se sacuden muchísimo más fácil.
  - Al sacudir una ventana, las hojas saltan en vez de asentarse.
- Al cambiar de modo o limpiar, una **ráfaga** (`gust`) barre primero todo (hojas volando como granos) y el modo nuevo empieza desde arriba cuando la pantalla está limpia.

### 3.5 Cómo llevarlo a Snowy sin romper la arquitectura

- Snowy hoy usa `ParticleInstance` de 16 bytes y un copo circular en `flakeFragment`. No conviene copiar `Sprite` entero (30+ floats).
- Plan incremental:
  1. **Semilla estable por partícula**: añadir `seed` (y si hace falta `turn`/`flip`) a `SnowParticle`/`ParticleInstance` y actualizar el test de layout. Ojo: el roadmap propone `hash(instance_id)`, pero en Snowy los copos se eliminan con `swapAt(last)`; al reordenarse el array, el hash cambiaría de forma y saltaría el dibujo. Una semilla guardada en la partícula evita ese parpadeo.
  2. **Hoja procedural en `flakeFragment`**: pasar `seed` y usar `uv` en coordenadas locales; implementar contorno radial (tabla de ~64–96 muestras generada o lóbulos procedurales), color por anillos, nervio y borde. Para empezar basta una forma de hoja de arce/roble con 2–3 variantes; después se pueden añadir más tipos.
  3. **Curvatura y luz**: para la hoja curvada se necesitan `turn`/`flip` por partícula; se pueden derivar de `seed` + tiempo, o guardar estado para que el giro sea coherente. El shader de Snowy ya recibe `time` en `FrameUniforms` (campo `mode` desde T2): se puede empaquetar o ampliar el struct si hace falta, actualizando layout.
  4. **Borrosidad de movimiento**: añadir 2–8 muestras en el shader según velocidad y giro (uniform/atributo). Barato y marca mucho la diferencia.
  5. **Montones**: en Snowy `SnowDrift` guarda alturas por columna y el mesh se genera en `SnowSimulation+Mesh.swift`. Para hojas:
     - guardar por columna la fracción de hojas (`leaves`/`petals`) en `SnowDrift`;
     - opcionalmente guardar `LyingLeaf` en SnowCore para dibujar hojas sueltas encima del montón (necesita un buffer de sprites aparte o añadirlas a `ParticleInstance` como partículas estáticas);
     - en `driftFragment`, pasar `FrameUniforms` (hoy no lo recibe) o usar `SnowVertex.material`/un nuevo uniform para llamar a `litterAt` y teñir/estampar hojas sobre el montón. Roadmap T4 ya avisa de esto.
  6. **Pétalos**: reutilizar el mismo shader con flag `petal` en la semilla/canal; forma de pétalo escotado, rosa, más ligero; flor completa ~3,5 %.
  7. **Física**: ajustar solo en modo hojas: `repose` mayor, menos adherencia, más `sway`, aleteo vertical, hojas al vuelo al sacudir/limpiar.

---

## 4. Acumulación de nieve en superficies (Snowhush vs Snowy)

Esta es la parte que el usuario considera que Snowhush resuelve de forma más natural que Snowy, aunque prefiere la interacción con el ratón de Snowy.

### 4.1 Cómo lo hace Snowhush (`SnowLayer.swift`)

Snowhush modela cada soporte (suelo, repisa de ventana, estante del Dock) como una **capa de columnas de altura** (`SnowLayer`), no solo una lista de alturas como en Snowy. Cada columna guarda:

- `heights[i]`: altura de nieve en la columna.
- `packed[i]`: cuánta de esa altura ya está "aplastada" (para no aplastar dos veces).
- `leaves[i]` y `petals[i]`: cuánta de la altura es hoja o pétalo; el resto es nieve.
- `bed[i]`: la cama debajo de cada columna (0 en borde plano, negativa donde la esquina redonda curva la cama hacia abajo).
- `visible[i]`: si la columna se ve desde la pantalla.
- `isDock`, `face`, `spray`, `film`: datos específicos del Dock y de la lluvia sobre cristal.
- `offset` / `offsetVelocity`: desplazamiento del cuerpo de nieve respecto a su soporte (la nieve "acompaña" a la ventana al moverse).
- `track` / `trackVelocity` / `jolt`: camino suavizado del borde de soporte; la nieve reacciona a aceleraciones, no a muestras bruscas.
- `drift`: cuánto se ha movido la nieve junto con el borde izquierdo de la ventana al arrastrarla.
- `carried`: si fue traída por un cambio de Space (no se raspa contra el borde de la pantalla).
- `outside` (izquierda/derecha): altura de nieve justo fuera de cada extremo, que sostiene la nieve del montón y evita que se derrame solo encima.

### Operaciones clave de acumulación en Snowhush

**`deposit(area:at:x wide:blend:)`** — Añade nieve (o hojas/pétalos según `Blend`) centrada en `x`, esparcida con un kernel (3 o 5 columnas con pesos 0.25/0.5/0.25 o 0.0625/0.25/0.375/0.25/0.0625). Devuelve lo que cayó fuera de la capa.

**`heap(area:against:edge inward:slope:blend:)`** — Amontona nieve contra un muro (plough) en forma de cuña que cae pendiente abajo desde el borde. Se resuelve por búsqueda binaria de la altura total.

**`relax(repose:rounding:)`** — El corazón de lo "natural". Desplaza nieve entre columnas vecinas cuando la pendiente supera el ángulo de reposo (`repose * columnWidth`), redondea crestas y muescas promedio de vecinos, y deja pendientes uniformes intactas. Si la capa está abierta en los bordes (`opensAtEdges`), la nieve que se pasa del extremo se derrama a `spill`. Las columnas "sostenidas" (`supported`) por el cursor no se mueven hasta que este se va.

**`thaw(dt:down:floor:rate:settle:)`** — La nieve se derrite lentamente hasta un suelo dado. Las hojas se marchitan (wither): una columna con hojas retiene menos suelo. El derretimiento es progresivo y no fuerza frames completos si la pérdida es sub-píxel.

**`set(i, height)`** — Al quitar nieve de una columna, se lleva las hojas en proporción; al añadir, es nieve pura.

**`writeSmoothed(into:)`** — Escribe la superficie alisada para la GPU: cada columna promedia con sus vecinas (0.25/0.5/0.25), igual para hojas y pétalos. Una columna vacía hereda el tipo de su vecina para que el shader no mezcle el extremo de un montón con nieve que no existe.

### 4.2 Cómo lo hace Snowy hoy (`SnowDrift.swift`, `SnowSimulation+Mesh.swift`)

Snowy usa `SnowDrift`: alturas por columna (`heights`), base por superficie (`surface`), y un mesh generado en `SnowSimulation+Mesh.swift`. Los copos al tocar una superficie depositan masa en `depositMass`. No hay:

- Fracción hoja/pétalo por columna.
- Hojas apoyadas individuales sobre el montón (`LyingLeaf`).
- Relajación de pendientes (angle of repose) ni redondeo de crestas.
- Deshielo gradual (thaw) ni marchitado (wither).
- Camino suavizado del soporte (`track`) ni reacción a aceleraciones (`jolt`).

### 4.3 Conclusión para Snowy

La acumulación de Snowhush es más natural porque modela el montón como un campo de altura con **física de relajación** (pendientes que se desloman, crestas que se redondean, derrame en bordes) y **mezcla de materiales** (nieve/hoja/pétalo por columna). Snowy puede adoptar estas ideas sin romper su arquitectura: `SnowDrift` ya guarda alturas por columna; bastaría añadirle fracción de hojas/pétalos, un paso de `relax` y opcionalmente un paso de `thaw`. La interacción con el ratón (barrido con pala/guante) de Snowy es más directa y gusta más, así que se conserva.

---

## 5. Viento errante automático ("wandering wind")

### Cómo lo hace Snowhush (`Wind.swift`)

Snowhush define un `Wind` con `strength` (0 a 1) y `direction` (grados desde arriba). Además del viento fijo del menú, tiene un **viento errante** (`wandering(at:)`) que:

- Cambia de objetivo cada 45 segundos (`wanderPeriod`).
- Usa una semilla fija por lanzamiento (`seed = UInt64.random`), igual para todas las pantallas, así sopla parecido en todas.
- Cada objetivo tiene fuerza y dirección aleatorias deterministas (función `unit(k, salt)` con multiplicadores de constantes de hashing 64-bit).
- La fuerza es: calma (0.03–0.15), brisa (0.2–0.5) o vendaval (0.55–0.85), según un tiro aleatorio.
- La dirección tiende a ser lateral (abajo del horizontal) o empinada solo de vez en cuando.
- Entre objetivos se interpola con easing (`t*t*t*(t*(6t-15)+10)`, suave en ambos extremos) sobre 12–20 segundos.
- Superpone ráfagas (`gusts`) con dos senos lentos (`sin(time*0.83) * sin(time*0.29+1.3)`) que varían ±12 %.

En el menú (`MenuWindPad.swift`) se muestra el viento errante y solo se sigue mientras el menú está abierto.

### Qué aportaría a Snowy

Snowy ya tiene `WindSettings` y `WindControl`, pero el viento es fijo o controlado manualmente. Añadir un **viento errante automático** (cambia cada ~45 s, easing entre objetivos, ráfagas sutiles) daría más vida a la caída de nieve/hojas sin que el usuario tenga que tocar nada. Es puro código en `SnowCore`, sin Metal, fácil de testear.

---

## 6. Fuegos artificiales

### Cómo lo hace Snowhush (`Fireworks.swift`)

Modelo puro, fácil de portar a `SnowCore`:

- `Spark`: posición, velocidad, color, edad, vida, tamaño, arrastre (`drag`), gravedad, `crackles` (parpadea al final), `shell` (cohete que estalla), `flash` (destello ancho), `near` (profundidad en el wallpaper), `scale`.
- `brightness = 1 - share²`, con parpadeo aleatorio si `crackles` al final.
- `Shell`: `peony`, `willow`, `ring`, `crackle`.
- Física: `velocidad *= exp(-drag·dt)`, `velocidad.y -= gravity·dt`, `posición += velocidad·dt`. Los cohetes sueltan brasas de cola al subir y estallan cuando `velocidad.y < 40·scale` o `age > 3`.
- 4 tipos de estallido:
  - **Peony/Crackle**: 100 chispas en círculo con muestreo de profundidad (`along = speed·sqrt(1-depth²)`) para simular esfera vista de lado; dos colores; `crackle` añade parpadeo.
  - **Willow**: 64 chispas doradas, más lentas y largas (2.6–3.4 s), mucho arrastre y gravedad.
  - **Ring**: 48 chispas en anillo inclinado y achatado aleatoriamente.
  - Destello (`Flash`) en el punto de estallido que se apaga con `exp(-dt/0.35)`.
- Límite de 1.600 chispas; cadencia mínima 3 s entre cohetes (`wait(perMinute)`).
- **Bengalas** (`held`): chispas doradas diminutas soltadas por manos de regalos en Nochevieja.
- Cadencia de temporada: 3/min de base (1 dic–8 ene), sube hasta 20/min cerca de medianoche, cohete extra inmediato en `midnight`.
- Profundidad: si el wallpaper tiene profundidad, ~2/3 de los cohetes salen dentro de la imagen, más pequeños/lentos y ocultos tras lo más cercano.

### Render (`TreeShaders.swift` + `TreeRenderer.encode`)

- Un quad instanciado por chispa (`sparkVertex`), alargado hacia atrás según la velocidad (cola), con halo.
- `sparkFragment`: núcleo gaussiano + halo, cola que se desvanece, color + blanco en centro, alpha aditivo; destellos como resplandor radial (`exp(-d²·2.5)`).
- Una sola draw call instanciada; capas solo mientras hay chispas.

### Encaje en Snowy

Muy buena adición, bajo riesgo:

- Módulo `Fireworks` puro en `SnowCore` (Spark/Shell/Flash, `step(dt:perMinute:midnight:)`, `lights`, `sparkle`); tests fáciles (cadencia, vida, límites, colores deterministas).
- Render en `MetalRenderer`/`Snow.metal` con pipeline instanciado de quads (reutilizando patrón `flakeVertex`/`flakeFragment`) y un buffer por frame.
- Como Snowy dibuja detrás de ventanas, no hace falta lista de `covers` para el caso normal (sí para ocultar tras el borde de la pantalla).
- Los destellos pueden teñir la nieve de abajo pasando 3 luces en `FrameUniforms` o un buffer uniform.
- Activar en temporada de fin de año con interruptor, o botón "Fuegos artificiales" en el panel. No molesta en pantalla completa/dividida porque queda detrás de ventanas.

---

## 7. Bolas de nieve (sin P2P)

El usuario quiere poder hacer bolas de nieve, pero **sin la pelea P2P** de Snowhush porque es demasiado compleja.

### Cómo lo hace Snowhush (`SnowballFight.swift`, `SnowballRoom.swift`, `Snowman.swift`)

- `SnowballRoom`: red P2P (Rust en `net/`), sala de amigos, cada jugador tiene un muñeco de nieve con 5 corazones × 3 impactos = 15 vidas. Command-click en el wallpaper lanza una bola; al impactar un muñeco se le quita vida; al quedarse sin, se deshace y reaparece en otro lado. Último en pie gana la ronda.
- `SnowballFight`: figures por jugador, bot con IA, globo de puntuación, monitor global de eventos de ratón (`NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown)` con `.command` para lanzar), catcher de clicks sobre el wallpaper, `SnowmanGround` (celdas caminables del relieve del wallpaper).
- `Snowman.swift`: `step(dt:now:canThrow:throwBall:)` — el muñeco camina, lanza bolas, gestiona sombrero.

### Qué se podría llevar a Snowy (sin red)

Snowy ya tiene:

- Decoraciones pixel (muñeco de nieve en `DecorationCatalog`), globo de nieve en el panel, escena de escritorio con ventanas.

Se podría añadir un **"modo bolas de nieve" local**:

- Command-click (o click con una herramienta nueva "Bola de nieve") en el escritorio lanza una bola que sigue una parábola y, al impactar una ventana o el suelo, deja un montón pequeño de nieve o un salpicado.
- Opcional: un muñeco de nieve estático en el escritorio (decoración ya existente) que se "rompe" al recibir bolas y se repara con el tiempo.
- Todo local, sin red, sin P2P, sin privacidad. Es un extra lúdico ligero que encaja con el espíritu tranquilo de Snowy.

---

## 8. Otras funcionalidades de Snowhush que merecen la pena

| Idea | Cómo lo hace Snowhush | Encaje en Snowy | Prioridad |
|---|---|---|---|
| Radios de esquina reales por ventana | SkyLight `SLSWindowIteratorGetResolvedCornerRadii`, superelipse exponente ~2,5, caché por `CGWindowID` | **El usuario está contento con el radio actual (26 fijo / altura×0,42 Dock), así que no es prioridad.** | Baja (ya resuelto) |
| Nieve que acompaña a la ventana (`carry`) | Muelle `smoothDamp` sobre `track`; `offset`/`offsetVelocity` en X/Y; gravedad + inercia + fricción; si `lift > breakLift` sale volando | Roadmap: "lanzar la nieve hacia arriba al mover ventana". Se puede portar a `SnowDrift`. | Alta |
| Transición de modo con ráfaga | `nextMode` + `modes`; `blowAway` barre con frente que mueve copos/granos/hojas/montones; no empieza el modo nuevo hasta limpiar | T8 del roadmap; la idea del frente + `holding` es directamente aplicable | Alta |
| Destellos/luces de escena | `SceneLight`: luz según hora (día/tarde/noche), tinte de sombra del color medio de la parte baja del wallpaper, `rim` naranja en Halloween, parpadeo de velas | Snowy ya tiene `SnowGlobe` con cielo por hora; llevar tinte de wallpaper/luz a `driftFragment`/`flakeFragment` mejora mucho el ambiente | Media-Alta |
| Desvanecimiento al cerrar/minimizar ventana | Nieve cae en trozos (`lump`) que se rompen en polvo al aterrizar (`burst`/`Mote`) | Snowy ya transfiere nieve entre ventanas; añadir lumps + polvo al desaparecer una ventana es vistoso | Media |
| Melt / Wither | `thaw` lento controlado por `meltSnow`; hojas/pétalos se marchitan desde los bordes; con Melt activo el montón no crece sin límite | Snowy no tiene Melt; añadir interruptor "Melt snow" en panel es sencillo si se hace thaw por columnas | Media |
| Ocultar en capturas y ahorro | `sharingType = .none` salvo opción; pausa con pantalla dormida/bloqueada/tapada; `PowerMonitor` con batería/térmico; solo redibuja si cambia | Snowy tiene `RenderPolicy`, pero no parece pausar por bloqueo/tapada ni ocultar en capturas; añadir `sharingType` es una línea por ventana | Media |
| Viento errante y pad | `Wind.wandering` cambia cada 45 s con suavizado y ráfagas; mando tipo pad en el menú | Snowy ya tiene `WindSettings`/`WindControl`; se puede adoptar el paseo aleatorio compartido entre pantallas | Media |
| Widgets, selección arrastrada, notificaciones | `WindowTracker` detecta widgets del escritorio, selección arrastrada como superficie y banners de notificación que empujan la nieve | Roadmap opcional; útil para enriquecer interacción sin tocar render | Media |
| Halloween (fantasmas + calabazas) | Fantasmas formados por el propio montón (shader `ghost`), carteles, calabazas con luz de vela que tiñe la nieve | Snowy ya tiene decoraciones pixel art; se puede añadir un modo estacional ligero (calabaza en el panel + tinte) sin la complejidad del shader de fantasmas | Media |
| Lluvia y gotas de cristal | Copos de lluvia como rayas; salpicaduras; gotas que corren por la cara de la ventana con campo RG16, película, gotas colgando en bordes | En Snowy (nieve detrás de ventanas) la lluvia puede hacer rayas + salpicaduras + charcos en suelo/Dock y gotas colgando de bordes visibles; **no** gotas sobre el cristal salvo que se rompa la regla de capa | Media |
| Bolas de nieve locales | Command-click lanza bola; impacto deja montón o salpicado; muñeco de nieve se rompe y repara | Sin red, sin P2P; encaja con espíritu tranquilo de Snowy | Media |
| Deep Interaction | Lee imagen del escritorio (relieve, luz, cimas, soporte, profundidad), ventana a nivel escritorio, nieve persistente por Space | Proyecto más ambicioso; requiere análisis de imagen y varias ventanas. Solo a largo plazo | Baja |

---

## 9. Qué NO copiar de Snowhush (por diseño de Snowy)

- **Dibujar encima de las ventanas.** Prohibido por decisión tomada en Snowy (`AGENTS.md`).
- **Gotas de lluvia resbalando sobre el cristal.** No se verían porque la capa está detrás de las ventanas. La lluvia en Snowy debe ser rayas/salpicaduras/charcos/gotas colgando de bordes visibles.
- **El `Sprite` gigante de 30+ campos.** No encaja en los structs mínimos de Snowy (`ParticleInstance` de 16 bytes). Mejor reimplementar ideas, no copiar structs.
- **Pelea de bolas de nieve / red P2P.** Muy grande, con red y privacidad; no encaja con el alcance actual. Sí se puede hacer una versión local simple.
- **Deep Interaction completa** (nieve dentro del wallpaper, persistente por Space, análisis de relieve de la imagen). Es el proyecto más ambicioso; solo a muy largo plazo.

---

## 10. Notas de licencia

Snowhush es PolyForm Noncommercial 1.0.0. Si se copia código literalmente, dejar el aviso de copyright/licencia de Snowhush en el archivo o en un `NOTICE`. El proyecto es personal y no comercial, así que está permitido. Las tablas de `LeafShapes.swift` vienen de fotos CC0/public domain y están generadas por `scripts/leaves/shapes.py`; se pueden regenerar o reimplementar formas procedurales equivalentes en SnowCore/Metal sin arrastrar el `Sprite` de 30 campos.

---

## 11. Nueva en Snowhush (v0.16+): representación individual de copos

En la actualización reciente de Snowhush, los copos de nieve se representan **individualmente** como estructuras `Flake` privadas, una por cada copo en pantalla, en lugar de agruparlos o simplificarlos. Cada `Flake` lleva sus propios campos:

- `position`, `velocity`, `fallSpeed`: cinética individual por copo
- `size`, `depth`: tamaño y cercanía (afecta escala, velocidad, opacidad)
- `alpha`, `soft`: opacidad y suavidad/desenfoque de movimiento
- `phase`, `swayRate`, `swayAmount`: balanceo individual (péndulo)
- `settles`: si el copo se posa en el suelo o sigue cayendo
- `mass`, `tint`, `tintAmount`: masa y tinte de color
- `blown`: dirección de la ráfaga que lo atrapa (0 hasta que ocurre)
- `leaf`: semilla para forma/color de hoja (0 para nieve)
- `kind`: modo al que pertenece (snow, autumn, rain, blossom)
- `water`: para gotas de lluvia que caen del cristal

Cada `Flake` se actualiza individualmente en `advanceFlakes(dt:)`, y al renderizar se convierte en un `Sprite` mediante `writeSprites(into:capacity:)`. Los copos se generan con `makeFlake(kind:y:)` según su tipo (nieve, hoja, pétalo, gota de lluvia), y se eliminan con `swapAt` + `removeLast` cuando salen de la pantalla.

**Diferencia con Snowy:** Snowy usa `SnowParticle` con menos campos y un `ParticleInstance` de 16 bytes (posición, radio, opacidad) enviado a la GPU en un solo buffer. Snowhush lleva más estado por copo en CPU y lo convierte a `Sprite` para el render. Esto permite más variedad por copo (profundidad, balanceo individual, suavidad) pero es más costoso en memoria y ancho de banda de CPU→GPU.

**Conclusión para Snowy:** Es una mejora de calidad visual (más variedad por copo, profundidad, balanceo individual) pero implica cambiar el layout de `ParticleInstance` y el test de layout asociado, además de reescribir la lógica de generación y actualización de copos en `SnowCore`. No es prioritario ahora: Snowy ya tiene `WeatherMode` + `FrameUniforms.mode` y el camino trazado es hojas/pétalos primero. Se anota aquí como posible mejora futura.

## 12. Prioridad sugerida para Snowy (orden práctico)

1. **T3–T4–T6: hojas y pétalos de calidad** copiando las ideas de `LeafShapes`/`curledLeafAt`/`litterAt`:
   - semilla estable por copo, forma procedural con contorno radial, giro/vuelco/curvatura, aleteo vertical y desenfoque de movimiento;
   - montones con fracción hojas/pétalos y `litterAt` (o textura procedural equivalente) + hojas apoyadas (`LyingLeaf`).
2. **T5: selector de modo en el panel** (ya planificado) y **T8: ráfaga de transición** al estilo `blowAway`/`nextMode`.
3. **Fuegos artificiales**: módulo puro en SnowCore + render instanciado en el MetalRenderer; activables en fin de año o desde el panel. Buen retorno visual con poco riesgo.
4. **Viento errante automático** y **nieve que acompaña a la ventana (`carry`)** (dos tareas del roadmap de física).
5. **Pulido de ambiente**: `SceneLight` (tinte del wallpaper + hora), lluvia sin cristal (rayas/salpicaduras), Melt/Wither, ocultar en capturas, pausa al bloquear/dormir pantalla.
6. **Bolas de nieve locales** (sin P2P).
7. **Largo plazo**: Deep Interaction (nieve dentro del wallpaper), Halloween/Fantasmas y árbol interactivo.
