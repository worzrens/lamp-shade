# E14 hexagonal kumiko lantern

A 3D-printed lantern shade for an upward-facing E14 holder. Six corner posts
stand in the base, paper-backed kumiko panels slide down between them, and the
top ring clicks on. No glue except for the paper.

![exploded view](images/assembly.png)

Size: 122 x 106 mm, 141 mm high. The posts are about 4 mm wide per face, with braces at both ends.

## Parts

| Part    | Print | Colour | Notes                                     |
|---------|-------|--------|-------------------------------------------|
| `base`  | 1     | dark   | open vented plate with the post sockets   |
| `post`  | 6     | dark   | braced corner post, printed upright       |
| `ring`  | 1     | dark   | top ring, printed top face down           |
| `panel` | 6     | light  | kumiko lattice, printed flat              |
| `top`   | 1     | light  | top lattice, printed flat                 |

## Printing

`lamp-shade.3mf` is set up for a Bambu Lab P1S with PLA, 0.2 mm layers and no
supports. Choose the filament colour for each plate before printing.

| Plate           | Contents               | Time    | Filament |
|-----------------|------------------------|---------|----------|
| Frame (dark)    | base, top ring         | 2 h 15  | 65 g     |
| Posts (dark)    | 6 posts with brim      | 2 h 00  | 21 g     |
| Lattice (light) | 6 panels, top lattice  | 1 h 05  | 24 g     |

Print the base, one post and one panel first to check the fit.

| Problem                     | Change in `lamp-shade.scad`            |
|-----------------------------|----------------------------------------|
| Post loose in the base      | decrease `base_c` or raise `bump`      |
| Post too tight in the base  | raise `base_c`                         |
| Ring hard to lift off       | raise `ring_c`                         |
| Ring too loose              | decrease `ring_c`                      |
| Panel binds in the slots    | raise `slot_w` or `panel_c`            |
| Base hole too tight/loose   | `hole_d`                               |

## Paper

Use craft or lantern paper (washi), not edible rice paper. Glue it to one face
of each panel; that face goes inwards. Glue it flat with a thin coat and trim it
just inside the edges, off the top and bottom tongues. The slots have only
0.5 mm to spare for paper and glue.

If you paper the top lattice, trim to its outline and leave the gaps around it
open so warm air can escape.

## Assembly

1. Unplug the lamp. Slide the base over the thread and screw the locking ring
   down.
2. Press the six posts into the base until they click, slots facing each other.
3. Slide the panels down the slots until the tongue drops into the base groove.
4. Fit the bulb.
5. Set the ring on the posts and panels and press until it clicks.
6. Snap the top lattice into the ring.

To change the bulb, lift the ring off, or just pop out the top lattice.

**LED bulbs only.** PLA softens at about 55-60 C.

## Dimensions

| Parameter    | Value | Source   |
|--------------|-------|----------|
| `thread_d`   | 26 mm | measured |
| `thread_len` | 27 mm | measured |
| `bulb_d`     | 44 mm | measured |
| `bulb_h`     | 60 mm | measured |

## Rebuild

STL files are not tracked in git. To rebuild them and the project:

```powershell
.\make-3mf.ps1
```

## Earlier designs

`twisted-rib.scad` is the first round design. The three-sided shade is in the
Git history (commit `b53a364`).
