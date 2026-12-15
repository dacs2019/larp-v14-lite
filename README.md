# LarpCity v1.4-rc.1 ligero para GPU de 6 GB

Parches y configuración para [LarpCity](https://github.com/larpcity/larp) v1.4-rc.1 (`5bbbfdb6`) en Linux con Proton, pensados para tarjetas de 6 GB (probado en una RTX 4050 Laptop). Configuración de referencia: 1080p, DLSS Rendimiento (960×544), generación de cuadros 2x, presupuesto de tarjeta 6000 MB y de streaming 3000 MB.

Proyecto personal no oficial. No está afiliado ni respaldado por LarpCity ni por los titulares del juego. No contiene archivos del juego: cada usuario necesita su propia copia. Ver [AVISO.md](AVISO.md).

## Qué incluye

### `parches/larp-v14-combo3.patch`
Base sin trazado de rayos por software (para usar con RT desactivado). Incluye:

- **Esperas de pipelines (park):** cuando un pipeline aún se está compilando, en lugar de bloquear el cuadro hasta 3 s se salta ese draw (tope de espera de 250 ms). Quita los tirones largos al entrar a zonas nuevas.
- **Interfaz a resolución de salida (#5694):** dibuja la interfaz de 4K a 1920×1080 cuando la salida no pasa de 1080p; ahorra memoria.
- **Heaps de texturas compactos (#5691):** compacta los heaps de texturas con presupuesto elástico y heaps de 64 MB; reduce VRAM y rechazos.
- **Subida de texturas fuera del hilo de envío (#5698):** mueve las subidas a hilos de trabajo.

### `parches/larp-v14-softrt.patch`
Todo lo anterior más el **trazado de rayos por software**: 6 líneas en `crates/larp-shader/src/emit/sites/plan.rs` que, con `LARP_SOFT_RT=1`, hacen que el BVH del título se recorra en shader cuando la tarjeta no tiene RT por hardware. Recupera luz, sombras y reflejos con `nodxr` en vkd3d. Idea original de [gleb4456](https://github.com/gleb4456/LARP-no-rtx-fix).

### `fuente` (rama)
Código fuente completo de LarpCity `5bbbfdb6` con `larp-v14-softrt.patch` ya aplicado, listo para compilar. Es el código que corresponde a los parches y el que debe acompañar a cualquier binario que se comparta.

## Cómo aplicar y compilar

```bash
git clone https://github.com/larpcity/larp.git
cd larp
git checkout 5bbbfdb6
git apply /ruta/a/parches/larp-v14-softrt.patch   # o combo3 si no quieres RT por software
./linux/build.sh
```

O directamente desde la rama `fuente`:

```bash
git clone -b fuente https://github.com/dacs2019/larp-v14-lite.git larp-v14-fuente
cd larp-v14-fuente
./linux/build.sh
```

También se puede reconstruir con `scripts/armar-fuente.sh`. Requiere las dependencias de compilación del proyecto (Rust, `dxc` en el PATH, etc.). Ver el README de LarpCity.

## Configuración usada

Variables de entorno relevantes (en `linux.env` del perfil):

```
LARP_RESOLUTION=1920x1080
LARP_UPSCALER=dlss
LARP_UPSCALER_SCALE=performance
LARP_FRAME_GENERATION=2x
LARP_FRAME_GENERATOR=dlss
LARP_MFG_UNLOCKER=1
LARP_FRAME_RATE=60
LARP_REFLEX=boost
LARP_ALIAS_SHARE=1
LARP_VIEW_AGE=1
LARP_SUBRENDER_WORKERS=5
LARP_PACK_COPIES=1
LARP_PIPELINE_WAIT_MS=8
LARP_RT_POSITIONS_MB=64
LARP_ALLOW_NO_RT=1
LARP_TEXTURE_DETAIL=1
LARP_TEXTURE_AT_CACHE=1
LARP_SAFE_MODE=0
LARP_SOFT_RT=1
```

Con RT por software se lanza además con `VKD3D_CONFIG=nodxr,pipeline_library_app_cache` y `LARP_SHADER_REPLACE` apuntando a una carpeta vacía.

Ajustes del título recomendados (sección `[untested]` de `settings.ini`), en `config/ajustes-recomendados.ini`:

```ini
vrs_enabled = on
async_compute_enabled = on
map_msaa = on
shadow_long_shadows = off
shadow_particle_shadows = off
shadow_alpha_tinted_shadows = off
water_reflection_ssr = off
tree_tessellation_enabled = off
```

## Lanzador

`scripts/run-v14-softrt.sh` arma el entorno aislado y llama al lanzador de LarpCity con los presupuestos de 6000/3000. Variables:

| Variable | Uso | Por defecto |
|---|---|---|
| `LARP_LITE_DIR` | Carpeta de la instalación aislada (con `test/`, `cache/`, `data/`, `home/`, `linux.env`) | `$HOME/larp-lite/isolation` |
| `LARP_GAME` | Ruta al ejecutable del juego | (obligatoria) |
| `PROTONPATH` | Prefijo de Proton | GE-Proton11-17 |
| `SOFT_RT` | `1` con RT por software, `0` para RT desactivado | `1` |

## Rendimiento medido

RTX 4050 Laptop 6 GB, CachyOS, GE-Proton 11-17, 1080p con DLSS Rendimiento y FG 2x:

| Configuración | FPS reales | En pantalla | Notas |
|---|---:|---:|---|
| RT desactivado (`nodxr`, sin soft RT) | ~24 | ~41 | La más rápida; sin luz ni reflejos RT |
| RT por software | ~17 | ~34 | Luz, sombras y reflejos recuperados |
| RT por software + VRS | ~17,5 | ~35 | El VRS suma poco |

Sin errores Xid en el kernel durante las pruebas. Los ajustes de `config/ajustes-recomendados.ini` están aplicados en el perfil; la medición de 17,5 fps con VRS es previa a añadir el resto de ajustes.

## Créditos

- **LarpCity** (`larpcity/larp`) y **VIctory** de Marvisak y colaboradores, **CNF** (`larp`) y la comunidad de LarpCity.
- PRs #5694, #5691 y #5698 por sus autores.
- Aviso sobre esperas de pipelines: Beef y la comunidad de LarpCity; el park retoma la idea del fork v6-070.
- Trazado de rayos por software: gleb4456 (`LARP-no-rtx-fix`).
- Ajustes `[untested]`: Nordmad.

## Licencia

GPL-3.0-or-later, la misma del proyecto original. Ver `LICENSE`. Los parches y el código fuente de la rama `fuente` se distribuyen bajo esa licencia; si compartes un binario compilado, comparte también el código fuente correspondiente (rama `fuente` o `scripts/armar-fuente.sh`). Este repositorio no contiene archivos del juego ni binarios.
