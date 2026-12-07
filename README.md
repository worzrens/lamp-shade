# E14 triangular shade

A 3D-printed shade for an upward-facing E14 holder, printed in parts and put
together without glue. Three identical walls widen towards the top, and a thin
triangular diffuser ties them together.

![exploded view](images/assembly.png)

Size: 180 x 156 mm at the top, 130 mm high.

## Parts

| Part       | Print | Notes                                        |
|------------|-------|----------------------------------------------|
| `base`     | 1     | vented connector ring with the wall groove   |
| `wall`     | 3     | printed flat, outer face on the bed          |
| `diffuser` | 1     | printed flat, barbed tabs on each side       |

## How it holds together

- Each wall slides into a groove on the base and clicks over a small bump.
- The diffuser rests on two ledges per wall.
- Three tabs per side pass through slots in the wall; their barbs catch outside.
- The existing locking ring clamps the base to the holder.

## Printing

- White or natural PETG, 0.4 mm nozzle, 0.2 mm layers, no supports
- `base`: 4 perimeters
- `wall`: 100 % infill (0.8 mm sheet, 2.8 mm over the ledges)
- `diffuser`: 0.48 mm trial plate, 0.2 mm first layer + one 0.28 mm layer

Print `base` and one `wall` first to check both the thread hole and the groove.

| Problem                   | Change in `lamp-shade.scad`           |
|---------------------------|---------------------------------------|
| Base hole too tight/loose | `hole_d`                              |
| Wall too tight / loose    | `groove_c`                            |
| Tabs too hard to push in  | decrease `barb` or raise `tab_clear`  |
| Tabs slip out             | increase `barb`                       |

## Assembly

1. Unplug the lamp and remove the bulb.
2. Slide the base over the thread and screw the locking ring down.
3. Fit the bulb.
4. Slide the three walls into the groove until they click.
5. Set the diffuser on the ledges, then ease each wall outwards a little and
   push it back so the tabs click through its slots.

**LED bulbs only.**

## Dimensions

| Parameter    | Value | Source                     |
|--------------|-------|----------------------------|
| `thread_d`   | 26 mm | measured                   |
| `thread_len` | 27 mm | measured                   |
| `bulb_d`     | 44 mm | measured                   |
| `bulb_h`     | 60 mm | measured                   |
| `cup_d`      | 32 mm | estimated from a photo     |
| `lock_d`     | 35 mm | assumed locking ring size  |

The locking ring must be under 39 mm across, or it covers the vent slots.

`twisted-rib.scad` is the earlier round design.

## Export

STL files are not tracked in git. To rebuild one (`base`, `wall`, `diffuser`):

```powershell
& "C:\Program Files\OpenSCAD\openscad.com" -o stl\wall.stl -D 'part=\"wall\"' lamp-shade.scad
```

## OrcaSlicer project

`lamp-shade.3mf` has one part per plate (base, three walls, diffuser) for a
Bambu Lab P1S with white PLA. Open it with *File > Open Project*. To rebuild it
after changing the model:

```powershell
.\make-3mf.ps1
```
