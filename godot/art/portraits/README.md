# Dialogue portraits

Drop a PNG here and it shows up in the dialogue box automatically, next to that
character's lines. The file name is the speaker's name in lower case:

- `mom.png` (intro story)
- `you.png` (the shopkeeper)
- `mira.png`, `zara.png`, `nova_9.png`, `don_vinnie.png`, `dj_fox.png`

Pixel-art portraits: 64x64 (up to 128x128), transparent background, hard pixels.
They are scaled up with crisp nearest-neighbour filtering.
Illustrated (non-pixel) portraits: anything larger than 128 px, e.g. 512x512.
They are scaled smoothly instead.

The box shows the portrait at 128x128 screen pixels inside a pink frame.
Without a file, the box just shows the name and text.

The PNGs here now are placeholder portraits (32x32 pixel art drawn at 64x64) to
prototype the dialogue box. Replace any of them with the artist's version.
