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
