# Groove Tycoon (Godot 4 version)

This is the Godot 4 port of Groove Tycoon. It is a separate project from the web version in the repository root: nothing here is shared, and changing one doesn't touch the other.

## Opening it

1. Install [Godot 4.3](https://godotengine.org/download) or newer (the standard version, not .NET).
2. In the Godot Project Manager, click **Import** and pick `godot/project.godot` from this repository.
3. Press **F5** (or the play button) to run.

To make an app for Windows, Mac, Android or the web, use **Project → Export** in Godot (it will offer to download the export templates the first time).

## Controls

- **Walk** button (or W): control your shopkeeper. Click the floor to walk, or use the arrow keys.
- Click a crate to walk over and restock it, the counter to go back to the register, a lounge chair to sit, and the door to go out onto the canal street (or walk into it).
- Space pauses. The buttons under the game run the shop: Stock, Shop (upgrades), Staff and Charts.
- The game autosaves every month; **Save** saves right away, and the title screen offers **Continue**.

## What's in this first stage

- The shop: genres with popularity that changes from 2070 to 2089, crates and stock, pricing, customers who browse, queue and pay, rent and wages, reputation and vibe, monthly summaries, game over and the 2090 ending.
- Upgrades (extra crates, posters, speakers, gravity lounge, aquarium, holo sign, listening pod) and staff (clerk bots, buyer AI, DJ Fox).
- Walking around the shop and out onto the canal street, with houses, your shop front, pedestrians, cyclists and the canal.
- Saving and loading.

## Still to port from the web version

Pets, parties, the coffeeshop and smoking, vending machines, bike and motorcycle, houseboat, fishing, the Lucky 7 casino (blackjack, poker, slots), Don Vinnie's loans, the robbery, romance, the robot chess park, research, goals and perks, and the intro story.

## Files

- `project.godot`, `main.tscn`: the project and its single scene.
- `scripts/game.gd`: game data, economy, months and saving (autoloaded as `Game`).
- `scripts/main.gd`: input, walking, switching between shop and street, and the UI panel.
- `scripts/shop_view.gd`, `scripts/street_view.gd`: drawing and simulation for each area.
- `scripts/pix.gd`: shared pixel-art drawing helpers and characters.
- `art/sprites.png`: the same BeeZeeBox sprite pieces the web version uses (see the root README for credits).
