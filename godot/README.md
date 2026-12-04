# Groove Tycoon (Godot 4 version)

This is the Godot 4 version of Groove Tycoon. It is a separate project from the web version in the repository root: nothing here is shared, and changing one doesn't touch the other.

## Just want to play?

Download the zip for your computer (Windows, macOS or Linux) from the [Releases page](https://github.com/robert-talts/Groove-Records/releases/latest), unzip it and run `GrooveTycoon.exe`. The steps below are for opening the project in Godot.

## Opening it

1. Install [Godot 4.7](https://godotengine.org/download) or newer (the standard version, not .NET).
2. In the Godot Project Manager, click **Import** and pick `godot/project.godot` from this repository.
3. Press **F5** (or the play button) to run.

To make an app for Windows, Mac, Android or the web, use **Project → Export** in Godot (it will offer to download the export templates the first time).

## Controls

- **Walk** button (or W): control your shopkeeper. Click to walk, or use the arrow keys.
- In the shop: click a crate to restock it, the counter to serve, a lounge chair to sit, a pet to feed or pet it, and the door to go outside.
- Outside, the city is four districts on a tram ring: the canal (your shop, the robot park, the houseboats), De Wallen (coffeeshop, the Lucky 7 casino, the club), Museumplein (Van Gogh Museum, the university, the market) and the edge of town (Tulip Turf racetrack, warehouse raves, the Neuro Tune tower). Walk off either end of a street to reach the next one, or take the tram from a red T stop. **M** shows the city map.
- Click shops, vending machines, characters, chess tables, your houseboat, your parked bike, motorcycle or car, or the canal to fish. **B** gets on or off your ride or boat. Cars and motorcycles stay on the road; bikes and skateboards use the bike lane.
- **Settings** has the language (English, Deutsch, Español, Português, Italiano, Nederlands, 日本語, 中文), window size, brightness and effects.
- **Smoke** appears once you have joints (coffeeshop) or cigarettes (vending machines).
- Space pauses. The game fills the screen; the bar along the top shows the date, cash, rep and speed. Click **Menu** (or press **Tab**, or 1-0 for a page) to open the shop pages: Stock, Shop, Staff, Pets, Party, Chain, Goals, Research, Charts, Club and Houseboat. Esc or right-click closes it.
- **Newsstand:** a New York style kiosk on the canal sells this month's mini magazines (Vinyl Weekly, Gracht Gazette and the free Neuro News). They're written from what's happening in your game, with pixel pictures, and you read them full screen, flipping the pages. Vinyl Weekly's insider tip names next year's rising genre.
- **Record label:** from 35 rep, start Groove Records the label (Label page in the menu). Sign local artists the scout finds for a fee up front, then keep a share of their record sales every month. Their talent is only an estimate until you sign them, albums bring buzz (or flop), and contracts run three years.
- **DJ booth:** at night, click the decks in the club to play a short set. Match tempos, start songs on the bar, nudge the beats into line and crossfade. Every transition is scored, and good sets earn DJ XP towards the next DJ rank (Bedroom DJ to Legend of De Wallen).
- **Streamer mode** (Settings) turns off Neon Nights FM, the channel that plays the synthwave pack, so only the game's own generated music plays.
- The game autosaves every month; **Save** saves right away, and the title screen offers **Continue**.

## What's in it

Everything from the web version:

- **The shop:** genres whose popularity changes from 2070 to 2089, crates and stock, pricing, customers who browse, queue, pay, dance and sit in the lounge, rent and wages, reputation and vibe, monthly reports.
- **Upgrades and staff:** lounge, aquarium, listening pod, decor picker, pistol, fishing rod, bike, motorcycle and houseboat; clerk bots, buyer AI, security mech and DJ Fox.
- **Systems:** pets (with the auto-feeder), parties, research, yearly goals and perks, career ranks, branches across the solar system, random events, King's Day and ADE, a yearly armed robbery (shoot it out with the pistol: click to fire; miss and he may shoot back, landing you in hospital; the mayor and a news crew visit the next day), Don Vinnie's loans and rescue, and the 2090 ending.
- **The canal street:** the robot park with playable chess, the coffeeshop and smoking (with the wavy screen effect), vending machines you can buy for income, De Wallen, bike lane crashes, fishing, riding, steering the houseboat and its cabin.
- **The Lucky 7:** blackjack, Texas Hold'em, slots and Don Vinnie.
- **Radio Walkman:** 7 stations of generated electronic music (a small software synth in `scripts/music.gd`). Turn music on with the Music button; with the Walkman, change stations with the radio bar.
- **Romance** with Mira, Nova-9 and Zara (their lines are in `data/dialogue.json`), and the intro story.

## Visuals

The Godot version goes beyond the web version where the engine allows:

- Pixel fonts (Press Start 2P for signs, titles and stats; VT323 for the interface), drawn crisp at full resolution.
- Neon bloom and a slight colour fringe over the game area, and reflections with ripples on the canal.
- A distant 2070s skyline that scrolls slower than the street, with blinking beacons and hover-cars.
- Rain on rainy months: streaks, splashes on the sidewalk and rings on the canal, plus drops on the shop window.
- A smoother camera, and a restyled interface.
- Real 2D lights: windows, neon signs, screens, street lamps, chandeliers and party lights light up the people around them, and nights get properly dark.
- Dust drifting in the shop's spotlights, flickering neon, fade transitions, animated pop-ups and messages, a rolling cash counter and screen shake.
- Pixel-art interface: framed panels and buttons, tab icons, a pixel cursor, and a title screen over the canal at night.
- **Settings** (Esc): fullscreen, window size, music volume, and on/off for bloom, lights, reflections, scanlines, screen shake and retro palette dithering.
- Three save slots (Load game on the title screen), and controller support: left stick or d-pad moves, A uses, Y walk mode, B bike/boat, X smoke, LB dance, Start pauses. On keyboard, E or Enter uses what's in front of you, and D dances.
- **Illustrated intro story** with a dialogue box that shows character portraits from `art/portraits/` (see the README there).
- **Canal cutscene:** the first time you step outside each in-game day, the camera tours the canal with letterbox bars. Drop paintings into `art/cutscenes/` to replace the camera tour. Can be turned off in Settings.
- **Tulip Turf robo-racing:** a racetrack at the far end of the street, past a row of canal houses. Pick one of six robo-horses (better form, shorter odds), bet, and watch the race.
- **Bike lane:** cyclists and skateboarders ride both ways, and once a day two of them might crash.
- **Skateboard:** buy one in the Shop tab and ride it like the bike.
- **The club:** the old printing house between the Lucky 7 and Tulip Turf is Trouw, packed every night. Visit once; the second time you walk in, it's for sale. Buy it, name it (De Pers by default, renamable any time), then run it from the Club tab: set the entry price, hire bartenders, bouncers and a resident DJ, and keep the beer stocked. It pays out (or costs you) every night.
- **Don Vinnie's loans:** 1% vig a month on the balance (12% a year, half a credit card), collected by Sal at the end of each month. Miss a payment and it's added to the debt; miss more and the Don's guys wreck a crate, then the Don empties your till.
- **Achievements:** 18 achievements, shown in the Goals tab, saved per player, and sent to Steam when the GodotSteam extension is installed (set `STEAM_APP_ID` in `scripts/achievements.gd`).
- **Autosave:** the game saves at the end of every month and when you close the window, keeps the previous save as a backup, and loads the backup if a save is ever damaged.
- **Club balcony:** an upgrade in the Club tab (+150 capacity, a bigger crowd, a little rep). Smokers and drinkers lean on the rail, and you can climb the stairs to look out over the floor.
- **Club theme nights:** book a Guest DJ night, Canal Hardstyle rave, Bot-Pop disco or Sunday day party from the Club tab.
- **Free play:** after January 2090 you can keep playing with no end date.
- **Tutorial:** a one-minute guided start (Mom walks you through stocking a crate, walking and stepping outside), skippable any time.
- **Conversations:** the dialogue box with character portraits plays when you first meet Don Vinnie, Mira, Nova-9 and Zara (placeholder portraits for now).
- **Fullscreen:** press F11 (or Settings > Fullscreen).
- **Controls:** keyboard (arrows, E/Enter use, W walk, B ride, D dance, Space pause, Tab menu, 1-0 menu pages, Esc settings/back), mouse (right-click backs out or stops walking) and controller or Steam Deck (A use, B back/ride, Y walk, X smoke, LB dance, Start menu with LB/RB to change pages, R3 pause, Select settings; the D-pad moves through every menu, and the DJ booth, chess, vending machines, world map and Neon Snake all work on a pad). The full list is in Settings.

- **Seasons on the canal:** elms in fresh green with blossom in spring, deep green in summer, orange/red/gold in autumn with falling leaves and leaf litter, and bare branches in winter (with snow on them in snowy months). Bike racks full of parked bikes line the canal.
- **Sound:** synthesised effects plus Kenney's CC0 "Interface Sounds" for clicks, purchases, errors, pop-ups, slot ticks, glass clinks and achievements. Drop a WAV/OGG named like a sound into `audio/sfx/` to replace it (see the README there).
- **Title screen backdrop:** put `art/title/title_loop.ogv` (looping video) or `art/title/title_bg.png` there and it plays behind the logo and menu.

## Credits

- Interface sounds: Kenney (www.kenney.nl), CC0.
- Fonts: Press Start 2P, VT323, DotGothic16, Fusion Pixel and Noto Serif Tibetan (SIL Open Font License).
- Placeholder sprites recombined from BeeZeeBox asset packs (licensed).

## Building for release

**Publishing downloads:** on GitHub, open the **Actions** tab, pick **Build game release** and click **Run workflow**. GitHub builds the game from the latest code for Windows, macOS (Apple Silicon and Intel) and Linux, and publishes `GrooveTycoon_Windows.zip`, `GrooveTycoon_macOS.zip` and `GrooveTycoon_Linux.zip` on the Releases page (about 5 minutes). Leave the version empty to number it automatically, or type one like `v1.0.0`. The macOS build is ad-hoc signed, not notarized: players right-click it and choose Open the first time (Steam installs don't have this problem).

**Building on your own computer:**

`export_presets.cfg` has Windows, Linux and macOS presets. With the Godot 4.7 export templates installed (Editor > Manage Export Templates), build all three with:

```
GODOT=/path/to/godot ./godot/tools/build_all.sh
```

Builds land in `godot/export/` (ignored by git). The macOS build is ad-hoc signed; for a notarized Mac release you need an Apple Developer account. Steam does not require notarization, but Mac players get fewer warnings with it.
- **Walkman headphones:** the Headphones button on the radio bar cycles through 9 colours.
- Dance mode: while walking, press Dance (D key / LB) to bust a move anywhere. The shop has a light-up dance floor where a couple of customers are always grooving; dance with them for hearts.

## Files

- `project.godot`, `main.tscn`: the project and its single scene.
- `scripts/game.gd`: game data, economy, months and saving (autoloaded as `Game`).
- `scripts/main.gd`: input, walking, switching between shop and street, and the UI panel.
- `scripts/shop_view.gd`, `scripts/street_view.gd`, `scripts/casino_view.gd`, `scripts/hboat_view.gd`: drawing and simulation for each area.
- `scripts/activities.gd`: pop-up activities (casino games, chess, vending, coffeeshop, romance, houseboat, smoking).
- `scripts/chess.gd`, `scripts/chess_board.gd`, `scripts/card_view.gd`, `scripts/glyphs.gd`: the chess engine, board, cards and pixel icons.
- `data/dialogue.json`: romance characters and their lines.
- `scripts/pix.gd`: shared pixel-art drawing helpers and characters.
- `art/fonts/`: Press Start 2P and VT323, plus DotGothic16 (Japanese) and Fusion Pixel 12px SC (Chinese, merged from its per-block subsets), all SIL Open Font License, licence files included.
- `art/sprites.png`: the same BeeZeeBox sprite pieces the web version uses (see the root README for credits).

## Licence

All rights reserved: see [LICENSE](../LICENSE) in the repository root. Third-party fonts, sounds and sprites stay under their own licences.
