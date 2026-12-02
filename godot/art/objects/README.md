# Objects and props

Drop a PNG here with one of the names below and it replaces the built-in drawing
at the same spot. Sizes are in game pixels (the game runs at 256x144). Draw at
exactly that size, or a whole multiple of it (2x, 3x) for extra detail; it is
scaled to fit. Transparent background, hard pixels.

## Inside the shop

| File | Size | Notes |
|---|---|---|
| `crate.png` | 20x10 | The record crate box (front view). The records sticking out, the flipping animation and the genre-coloured label (an 8x3 patch in the middle, 6 px from the left, 3 px down) are drawn by the game. |
| `counter.png` | 59x27 | Counter with the till. The shopkeeper stands behind it. |
| `dj_booth.png` | 34x19 | DJ Fox's booth. The DJ name is written on the front by the game. |
| `tv.png` | 24x18 | TV on its stand. Keep the screen area (1,4 to 23,16) dark: the game animates it. |
| `fish_tank.png` | 30x25 | The tank frame. Leave the glass transparent: water and fish are drawn behind it. |
| `pod.png` | 14x30 | The neural listening pod. |
| `chair.png` | 14x6 | Front of a gravity chair (seat and arms). Draw it in white/grey: each chair is tinted its own colour. |
| `chair_back.png` | 10x7 | Back of a gravity chair (drawn behind the person sitting). Also tinted. |

## On the canal street

| File | Size | Notes |
|---|---|---|
| `tree_spring.png`, `tree_summer.png`, `tree_autumn.png`, `tree_winter.png` | 38x72 | Canal elm for each season (trunk bottom at the pavement). Falls back to `tree.png` (30x64) for all seasons. |
| `lamp.png` | 5x48 | Street lamp. The night glow is added by the game. |
| `cart.png` | 24x31 | Stroopwafel cart (with its umbrella). |
| `notice_board.png` | 19x30 | Notice board on legs. |
| `bike.png` | 16x11 | Bicycle, side view facing right (flipped automatically). Used for your bike and everyone in the bike lane. Riders are drawn on top. |
| `moto.png` | 16x11 | Motorcycle, facing right. |
| `skateboard.png` | 12x3 | Skateboard deck with wheels. |

## Replacing sprites from the asset pack

These names come from the current sprite sheet. A PNG with the same name
replaces it at the same size:

| File | Size | What it is |
|---|---|---|
| `vend1.png` to `vend4.png` | 14x20 | Street vending machines |
| `benchO.png` | 42x19 | Canal bench |
| `trash1.png` | 10x15 | Trash can |
| `plant1.png` | 5x8 | Plant on the counter |
| `signOpen.png` | 29x12 | OPEN sign in the shop window |
| `sEat247.png` | 32x31 | 24/7 food stand sign |
| `sHotel.png` 7x32, `sClub.png` 9x31, `sFood.png` 9x31, `sInn.png` 12x28, `sEat.png` 10x28, `sBar.png` 10x28 | | Vertical neon signs on the canal houses |
| `sMarket.png` 39x11, `sShopping.png` 47x11, `sMart.png` 27x10 | | Horizontal shop signs |
| `a_red0.png` ... `a_or2.png` | 16x32 | Shop awnings (red, cyan, green, blue, pink, orange; 3 styles each) |
| `arcade1.png` | 14x27 | Arcade cabinet |
