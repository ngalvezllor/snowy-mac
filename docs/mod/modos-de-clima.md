# Diseño de los modos de clima

Objetivo: añadir modos aparte de la nieve (hojas otoñales, flor de cerezo, lluvia; quizá hierba) con selector en el panel de la app.
`Snowfall` (ligera/estable/ventisca) es la INTENSIDAD; el modo es otro eje distinto. No los mezcles.

## Hechos técnicos
- `FrameUniforms` en Swift y Metal: `viewport: float2, time: float, padding: float` (16 bytes). `padding` está libre: puede pasar el modo (0 = nieve).
- `ParticleInstance`: `position, radius, opacity` (16 bytes). Hay un test de layout. No añadas campos sin actualizar test, struct de Swift y struct de Metal.
  Para variar forma o color de cada hoja sin cambiar el layout, usa un hash de `instance_id` y `time` en el shader.
- `SnowParticle` (SnowCore): position, velocity, radius, opacity, phase, remainingLife, mass. `newFlake` (SnowSimulation+Particles.swift) crea copos de radio 0,65 a 2,5 y velocidad de caída ~20 a 63 px/s.
- Los copos NO se apilan por sí mismos: al tocar una superficie se reciclan y depositan masa en el montón (`SnowDrift.depositMass`). Los montones son alturas por columna; su aspecto sale de `SnowVertex.material` en `driftFragment`.
- Hasta la v0.11, el menú se construía en `AppDelegate.swift` recorriendo `Snowfall.allCases`. Desde la 0.12 el menú es un panel SwiftUI (`PanelView.swift`); lo hay que leer antes de añadir un selector.

## Orden propuesto
1. Hojas: otro color y forma de copo, y montones de otro color. Es la base de todos los modos.
2. Pétalos de cerezo: variación de hojas (rosa, más ligeros).
3. Lluvia: modelo distinto. No reutilizar los montones. Empezar con gotas que caen como rayas y salpican al tocar; después, gotas que resbalan por los bordes de las ventanas y caen. 
4. Hierba sobre las ventanas (idea de Weatherling): al final.

## Reglas
- El tipo de modo es un enum puro en SnowCore (sin AppKit ni Metal).
- Cada paso debe compilar y pasar `swift test`. Añade tests en `Tests/SnowCoreTests` para la lógica nueva.
- Referencia de Snowhush para hojas y pétalos: `LeafShapes.swift`. Entiende la idea y reimplementa con código propio.
