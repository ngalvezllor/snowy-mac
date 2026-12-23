# Roadmap

Marca con [x] lo terminado. Una tarea por sesión de opencode, en una rama nueva (por ejemplo `git switch -c mod-hojas`), con commit antes de empezar.

## Modos de clima
- [x] T1 (SnowCore): enum `WeatherMode` (snow, leaves, blossom, rain) y propiedad `mode` en `SnowSimulation`, sin cambiar el comportamiento. Con un test.
- [x] T2: pasar el modo a la GPU usando el campo `padding` de `FrameUniforms` (Swift y Metal). Comprobar que el layout sigue igual y que la nieve se ve igual.
- [ ] T3: copos con aspecto de hoja en modo `leaves` (color, forma, rotación) variando por hash de `instance_id`.
- [ ] T4: montones del color de las hojas en modo `leaves`.
- [ ] T5: selector de modo en el panel. ANTES hay que leer `PanelView.swift`, `PanelModel.swift` y `MenuBarPanel.swift`.
- [ ] T6: pétalos de cerezo.
- [ ] T7: lluvia (diseño aparte; ver modos-de-clima.md).
- [ ] T8: transición suave al cambiar de modo: que la nieve/hojas actuales caigan o se vayan con una ráfaga
  antes de que aparezca el modo nuevo (idea: `nextMode`/`modes` + ráfaga de Snowhush). De momento, en T5
  basta con cambiar de golpe o llamar a `simulation.clear()`; esta tarea lo pule después.

## Física y rendimiento
- [ ] Medir el retraso al mover ventanas: separar el refresco de ventanas (`WindowTracker`: 0,10 s arrastrando
  = 10 Hz; 0,5 s en reposo) del dibujado (~30 fps) para ver cuál de los dos pesa más.
- [ ] Minimizar el retraso al mover ventanas: probar subir la frecuencia de refresco al arrastrar (p. ej.
  a 1/30 o 1/60 s) y/o los fps de dibujado, comparando antes/después. Comprobar antes si el cuello de botella
  es el refresco o el render.
- [ ] Lanzar la nieve hacia arriba al mover una ventana de golpe (idea: `carry` de Snowhush).
- [ ] Acumulación de nieve más natural en superficies: estudiar `SnowLayer` de Snowhush (ángulo de reposo,
  relajación de pendientes, mezcla nieve/hoja/pétalo por columna, deshielo gradual `thaw`, hojas que se marchitan)
  y portar las ideas a `SnowDrift` de Snowy sin romper la interacción con el ratón (pala/guante), que gusta más.
- [ ] Opcional: conservar la nieve al cambiar de Space.

## Viento y ambiente
- [ ] Viento errante automático (`Wind.wandering` de Snowhush): cambia de objetivo cada ~45 s con easing entre
  fuerzas y direcciones, ráfagas sutiles, semilla fija por lanzamiento para que soplar parecido en todas las pantallas.
  Puro `SnowCore`, sin Metal, fácil de testear.
- [ ] Luces de escena (`SceneLight` de Snowhush): tinte según hora del día y color medio de la parte baja del
  wallpaper; aplicar a `driftFragment`/`flakeFragment` para mejorar el ambiente.

## Fuegos artificiales
- [ ] Módulo `Fireworks` puro en `SnowCore` (Spark/Shell/Flash, `step(dt:perMinute:midnight:)`, `lights`, `sparkle`),
  con tests de cadencia, vida, límites y colores deterministas.
- [ ] Render instanciado de quads en `MetalRenderer`/`Snow.metal` reutilizando el patrón `flakeVertex`/`flakeFragment`.
  Activar en temporada de fin de año o desde el panel; queda detrás de ventanas, así que no molesta.

## Bolas de nieve (local, sin P2P)
- [ ] Modo bolas de nieve local: Command-click (o herramienta nueva) lanza una bola que sigue una parábola y, al
  impactar una ventana o el suelo, deja un montón pequeño de nieve o un salpicado. Sin red, sin P2P, sin privacidad.
- [ ] Opcional: muñeco de nieve estático en el escritorio (decoración ya existente) que se rompe al recibir bolas
  y se repara con el tiempo.

## Extras tipo CozyMac
- [ ] Leer `SnowGlobe.swift` (ya existe en la 0.12): puede cubrir el globo de nieve.
- [ ] Muñeco de nieve, quitanieves, árbol con adornos, cabaña, zorro, farol, comedero; guardar lo colocado.

## Pulido y ahorro
- [ ] Melt / Wither: interruptor "Melt snow" en el panel; deshielo lento por columnas y hojas/pétalos que se
  marchitan desde los bordes.
- [ ] Ocultar en capturas (`sharingType = .none`) y pausa al bloquear/dormir pantalla (`PowerMonitor` estilo Snowhush).
- [ ] Lluvia sin cristal: rayas, salpicaduras, charcos en suelo/Dock y gotas colgando de bordes visibles fuera de
  la ventana. **No** gotas sobre el cristal (rompería la regla de capa de Snowy).

## Mejora futura (no prioritaria — no implementar de momento)
- [ ] Representación individual de copos al estilo Snowhush v0.16+: estructura `Flake` privada por copo con
  posición, velocidad, fallSpeed, size, depth, alpha, soft, phase, swayRate, swayAmount, settles, mass, tint,
  blown, leaf, kind, water; actualización individual en `advanceFlakes`; conversión a `Sprite` para el render.
  Más variedad por copo (profundidad, balanceo individual, suavidad) pero requiere cambiar el layout de
  `ParticleInstance` y el test de layout asociado, además de reescribir la generación/actualización de copos en
  `SnowCore`. Ver `docs/mod/snowhush-analisis.md` sección 11.

## Plantilla de prompt para una tarea
```
Tarea T1 del roadmap. Lee docs/mod/modos-de-clima.md.
Cambia solo Sources/SnowCore. Añade el enum WeatherMode y la propiedad mode en SnowSimulation,
con valor por defecto snow y sin cambiar nada más. Añade un test.
Antes de editar, dime en 3 líneas qué archivos tocarás. Después ejecuta swift test y enséñame el resultado y git diff --stat.
```
