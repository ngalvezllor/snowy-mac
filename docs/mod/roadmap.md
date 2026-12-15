# Roadmap

Marca con [x] lo terminado. Una tarea por sesión de opencode, en una rama nueva (por ejemplo `git switch -c mod-hojas`), con commit antes de empezar.

## Modos de clima
- [ ] T1 (SnowCore): enum `WeatherMode` (snow, leaves, blossom, rain) y propiedad `mode` en `SnowSimulation`, sin cambiar el comportamiento. Con un test.
- [ ] T2: pasar el modo a la GPU usando el campo `padding` de `FrameUniforms` (Swift y Metal). Comprobar que el layout sigue igual y que la nieve se ve igual.
- [ ] T3: copos con aspecto de hoja en modo `leaves` (color, forma, rotación) variando por hash de `instance_id`.
- [ ] T4: montones del color de las hojas en modo `leaves`.
- [ ] T5: selector de modo en el panel. ANTES hay que leer `PanelView.swift`, `PanelModel.swift` y `MenuBarPanel.swift`.
- [ ] T6: pétalos de cerezo.
- [ ] T7: lluvia (diseño aparte; ver modos-de-clima.md).

## Física y rendimiento
- [ ] Revisar el retraso al mover ventanas (frecuencia de consulta de ventanas y fps).
- [ ] Lanzar la nieve hacia arriba al mover una ventana de golpe (idea: `carry` de Snowhush).
- [ ] Radio de esquina exacto por ventana (hoy 26 fijo en ventanas modernas).
- [ ] Opcional: conservar la nieve al cambiar de Space.

## Extras tipo CozyMac
- [ ] Leer `SnowGlobe.swift` (ya existe en la 0.12): puede cubrir el globo de nieve.
- [ ] Muñeco de nieve, quitanieves, árbol con adornos, cabaña, zorro, farol, comedero; guardar lo colocado.

## Plantilla de prompt para una tarea
```
Tarea T1 del roadmap. Lee docs/mod/modos-de-clima.md.
Cambia solo Sources/SnowCore. Añade el enum WeatherMode y la propiedad mode en SnowSimulation,
con valor por defecto snow y sin cambiar nada más. Añade un test.
Antes de editar, dime en 3 líneas qué archivos tocarás. Después ejecuta swift test y enséñame el resultado y git diff --stat.
```
