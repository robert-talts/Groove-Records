# Characters

`shopkeeper.png` is the player character: a 64x64 sheet of 16x16 frames.

- Rows (top to bottom): facing down (towards you), up (away), left, right.
- Columns: 4 walk frames. Frame 1 is also used when standing still.
  Frames 2 and 4 are drawn one pixel lower for a little bob.
- Feet touch the bottom edge of each 16x16 cell, centred horizontally.

Replace the file with a new sheet in the same layout and the game uses it
everywhere (shop, street, casino, houseboat, cutscenes, dancing). The Walkman
headphones are drawn on top by the game (band across the top of the cap,
ear cups at rows 4-6), so leave the ears uncovered.

## Townsfolk

`people.png` holds the customers, clubbers and passers-by: one 64x64 block per
character (same 4x4 layout as the shopkeeper), side by side. It's built by
`tools/make_npcs.py` from the shopkeeper's body, so everyone shares his walk cycle;
each character gets its own head per direction and a recoloured outfit.

    python3 tools/make_npcs.py art/characters/shopkeeper.png art/characters/people.png

Order: punk, collector, raver, suit, beanie, longhair, oldman, afro (the random
townsfolk, 0-7), Doug (8), then the casino crowd: the boss (9), Don Vinnie (10), a
goon (11), the slick one with a cigar (12) and the card dealer (13). An artist can repaint the sheet directly in the same layout;
taller frames work too (frame height = sheet height / 4).
