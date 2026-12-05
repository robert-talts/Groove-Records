# Groove Tycoon: Game Design Document

*A living document. Update it whenever a system changes, so it stays the single place that says how the game is meant to work. A Word copy (`GAME_DESIGN.docx`) is regenerated from this file with every update; see the changelog at the end.*

*Last updated: 4 December 2026.*

| | |
|---|---|
| **Working title** | Groove Tycoon |
| **Genre** | Management sim with life-sim exploration and arcade mini-games |
| **Engine** | Godot 4.7 (GDScript), GL Compatibility renderer |
| **Platforms** | Windows (primary), Linux, macOS; Steam later |
| **Players** | Single player |
| **Owner** | Robert Talts. All rights reserved (see `LICENSE`) |

---

## 1. Vision

You inherit a tiny record shop in an Amsterdam canal house in **2070**. Music now streams straight into people's brains through implants, and a megacorp wants the whole canal. Keep the shop alive for twenty years, build it into a chain that reaches the Moon, become a legendary DJ on the side, and decide what kind of person runs the last record shop in the city.

**The feeling we're after:** a warm, neon-soaked pixel world that rewards careful play. The economy is *tight*. Money is always a little short, and the side activities (gambling, racing, DJing, vending machines) can save a bad month or sink you.

### Design pillars

1. **Tough but fair economy.** Prices, rent and wages are tuned so a lazy month loses money. Difficulty comes from the systems rather than hidden rules, and the game always says why something went wrong (hints, monthly report).
2. **A living city.** The street keeps moving: cyclists, boats, trams, regulars with problems, weather, seasons, day and night. You can walk anywhere, so the city feels like a place and not a menu.
3. **Music is the soul.** The radio, the club, the DJ booth and the genres in your crates all tie back to music. Every system should make you care about what's playing.
4. **Short sessions, long arc.** A game month is nine real minutes. Each one has something to do, and the twenty-year story gives it all a direction.
5. **Hand-made look, code-drawn world.** Almost everything (buildings, people, cars, signs) is drawn by code in a 256×144 pixel world, with artist art dropped in where it exists.

---

## 2. Setting and tone

- **Place:** Amsterdam in 2070–2089: canals, gabled houses, bikes, trams and neon, with robots and cyborgs as ordinary citizens and customers.
- **Tone:** affectionate, funny and a little melancholy. Mom, the regulars and the robot DJs are warm. Neuro Tune is corporate and cold. Don Vinnie is tempting.
- **Visual style:** 8-bit/16-bit pixel art, synthwave colours (pink `#ff4fd8`, cyan `#4ff3ff`, lime `#c6ff4f`, amber `#ffb24f`), bloom, scanlines, rain, seasons. Optional "painted nights" turn the canal into a Van Gogh swirl.

---

## 3. Core loop

```
Stock crates with the right genres → serve customers (answer their questions, recommend records)
        ↓                                            ↑
Earn cash and reputation → pay rent and wages at month end → reinvest
        ↓                                            ↑
Upgrades, staff, research, branches ← side money (club, DJ sets, vending, races, casino)
```

- **Moment to moment:** walk the shop or the street, click to interact, answer shoppers' questions, keep crates full, react to events.
- **Month to month:** the monthly report, rent, goals, story beats, genre trends changing.
- **Year to year:** goals and perks, career rank, the story's chapters, the chain spreading across the world map.

---

## 4. Time and economy

| Rule | Value |
|---|---|
| One game day | 180 real seconds at 1× speed |
| One game month | 3 days (9 minutes) |
| Game length | Jan 2070 to Dec 2089 (240 months), then free play |
| Starting cash / rep | €2,500 / 25 |
| Inflation | Prices rise about 11% a year (`Game.K()`) |
| Speeds | Pause, 1×, 2×, 4×. Time stops behind pop-ups and conversations |

- **Income:** record sales (price tier Bargain, Fair or Premium), club takings, vending machines, branch income, DJ fees, winnings.
- **Costs:** rent (rises if Neuro Tune buys the building), staff wages, stock, upgrades, loans (Don Vinnie, 1% a month), fines.
- **Tuning principle:** upgrades and expansions cost about 3× what feels comfortable. The 20-year balance bot run (see `tools/`) should end with a modest fortune for good play and bankruptcy for passive play.

---

## 5. The shop

- **Genres:** ten genres (Synthwave, Chrome Funk, Colony Country, Quantum Jazz, Lunar Dub, Bot-Pop, Gridpunk, Holowave, Mech Metal, Orbital Ambient). Popularity shifts every year, and the Charts page shows the trend.
- **Crates:** each holds one genre and sells down. Empty crates cost sales.
- **Customers:** humans, cyborgs, robots and aliens. They browse, queue, pay, dance and sit. Some ask questions (a gold **?**): answer right and they buy.
- **Upgrades:** lounge chairs, aquarium, listening pod, neon, DJ Fox, cassette wall and more. DJ Fox mixes in the bottom-left corner, smoking, and now and then does live moves on the shop radio (filter sweeps, scratches, mixing into a new track). Switch the radio off inside the shop and he plays his own records instead: generated tracks on his deck, with a scratch every 10–20 seconds. Click him to say hi, chat, ask what he's into, or ask him to stop (or start) playing. Each adds **vibe**. Too much clutter for a small crowd draws a city inspector's fine.
- **Staff:** clerk bots, buyer AI, security mech, DJ Fox.
- **Pets:** Biscuit the dog and Pixel the cat. Feed and pet them for vibe, and walk the dog outside. Once you buy the houseboat, the pets move aboard.
- **Robbery (yearly):** once a year a robber hits the till. Grab the pistol from under the counter and click to shoot (3 shots, 4.5 seconds). Miss and he gets away with cash; sometimes he shoots back, and you wake up on the houseboat after a hospital bill. The next morning the mayor and a Canal News 24 crew visit, with dialogue and a city-wide rep boost.

---

## 6. The city

The street is a **ring of four districts**, Stardew-style. Walk off either end of a street to reach the next district, or take the tram (paid) from a red **T** stop. **M** shows the city map.

| District | What's there |
|---|---|
| **The canal** (home) | Your shop, the robot chess park, houseboats, cheese shop, souvenir shop, automat, the avondwinkel (walk-in bodega), the Canal.net internet café (walk-in, buyable) |
| **De Wallen** | The coffeeshop, the Huis van Geluk casino (an armed bouncer at the door), **The Laughing Circuit** robot comedy club, the club (the old printing house) with a parking bay, dealers, red neon |
| **Museumplein** | The Van Gogh Museum (walk-in gallery), the University of Amsterdam (walk-in lecture hall), and the market: two Albert Cuyp-style rows of 16 stalls |
| **Edge of town** | Tulip Turf racetrack, Loods 7 and 8 warehouse raves (rent one at 40 rep and book guest DJs), the Neuro Tune tower (walk-in lobby), a scrap dealer selling bulk lots, Garage Pistons |

### Walk-in rooms
Several buildings open into their own scene, which you walk around in and leave through the exit (or, when seated, with any movement key).

| Room | What happens |
|---|---|
| **UvA lecture hall** | A raked auditorium, like a cinema with stepped rows, lit stairs and a side staircase, packed with students. A one-minute guest lecture, "Amsterdam, City of Sound", runs through 12 illustrated slides: Sweelinck, The Night Watch, music printing, the Concertgebouw, Van Gogh, Provo, Paradiso and the Melkweg, ADE, record shops, Neuro Tune. Costs 40 × inflation, once a month. The full lecture gives +2 rep; leaving early gives a share. |
| **Van Gogh Museum** | Anouk the guide (navy blazer, red lanyard) runs group tours: click her and join, and she walks a group of six round all seven paintings, giving a short talk at each (the subtitle line) while the group gathers, looks up and chats ("Can I take a photo?", "Is the ear story true?"). You walk along automatically; click or E moves her on. A full tour marks every painting as studied and gives +1 rep once a month. Or explore alone: a gallery with seven paintings: Self-Portrait with Grey Felt Hat, Sunflowers, **The Starry Night** (on loan from MoMA), **Starry Night Over the Rhône** (on loan from the Musée d'Orsay), The Bedroom, Almond Blossom and Wheatfield with Crows. Walk up to one and press E (or click) for a full-screen pixel close-up with its plaque. Studying all seven gives +1 rep. The paintings are rendered by code with directional brushstrokes. |
| **Neuro Tune lobby** | Walk in, and after a few seconds the reception bot asks for your appointment. Two security bots scan you ("COMPETITOR") and march you back out. |
| **The Laughing Circuit** | Robot stand-up. A ticket (20 × inflation) seats you at the back. MC-9 introduces five robot comics in turn (Unit 404, Toaster Supreme, GL1TCH, Dame Circuitry, Vac-U-Larry), with 68 jokes in all. This month's headliner goes first, and each set is shuffled every night. **Click, E, Space or A brings the next line**, and lines also advance on their own. Punchlines get a rimshot and robot laughter (HA HA, ROFL.EXE), and groaners get crickets. Hearing 8+ jokes gives +1 rep, or +2 for the whole lineup. |

| **Canal.net** | An internet café drawn like a small gaming arena: acoustic wall panels with an RGB strip, a flickering CANAL.NET neon sign, framed game posters, an LED video wall with a live Starfall 7 match and scoreboard, and a server rack whose lights show the connection (amber DSL, green fibre, cyan quantum, purple neural mesh, with data pulses running along the ceiling cables). Three tiered rows of 5–10 PCs with RGB desk edges and keyboards; gamers seen from behind (hair or robot dome, glowing headset) in front of screens that each run their own animated game (racing, shooters, space, fantasy, chat), with win flashes. Speech bubbles pop up with comments on the game each player is on ("Drift!", "Who camps there?!", "Need a healer!", "brb, coffee"), and some gamers smoke, with smoke curling up past their screens. A VOLT drinks machine, a snack machine and an espresso machine (KOFFIE) stand against the back wall. Racing chairs and the snack bar (shelves, a neon drinks fridge, steaming noodle cups) show once bought. Kees sells it at the counter for €350,000 × inflation (50 rep). It runs itself and pays out monthly: takings = PCs × 420 h × how busy × the hourly rate (Cheap €2, Normal €3, Pricey €5); bills = rent, power per PC, bandwidth and the manager. Without a manager it makes only 60%. Upgrades: +5 PCs (€15,000), faster connection (copper DSL → fibre €20,000 → quantum fibre €45,000 → neural mesh €90,000), gaming chairs (€15,000, +25% busy), a snack bar (€20,000, +15%), all × inflation. Random months: tournaments, viruses. Unupgraded it loses a little each month; fully upgraded with a manager it makes about €8,000–11,000 a month, so the whole investment (about €585,000) takes 4.5–6 years to earn back. It gets a menu page once owned. |
| **The avondwinkel** | A New York style bodega: cigarette wall, lotto, coffee pot, plexiglass counter, crammed shelves, glowing fridges, checkerboard floor, an OPEN 24/7 sign. Mo has a new line for each of your first ten visits (the shop's story, the street, the cat), then lines that depend on the hour, the rain and your vending machines; after talking he sells refill cases. Sjaak, the grey tabby bodega cat, naps on the crisp boxes and can be petted. |

### Cars
- **Parking:** drive up to the club and the car pulls into the parking bay right of the De Pers door.
- **Horn:** Space (LB on a pad) honks with a real two-tone car horn (415 and 510 Hz electromagnetic horns, synthesised for the game in Python and stored as `audio/sfx/honk.wav`); motorbikes use it pitched up. Walkers startle.
- **Smoking while driving:** the driver's window rolls down, the cigarette pokes out with a glowing tip, and the smoke streams out of the window and trails behind the car.
- **Damage:** rear-ending another car dents yours (damage %), and a dented car loses top speed. At 100% it's wrecked: steam, a dead dashboard, and a tow offer straight away. Accept it and a Garage Pistons flatbed drives in with its orange beacon spinning, tilts its bed, winches the car up and drives off with it. The car comes back repaired, parked outside the garage at the edge of town. (If you leave the district before the truck has gone, it finishes on its own.)
- **Garage Pistons** (edge of town): a robot mechanic repairs damage for a price that scales with it; a tow plus repair costs more. The building is a two-storey Dutch repair garage with a roof sign, an "APK · BANDEN · REPARATIE" fascia, an open bay (a car up on a two-post lift, fluorescent tubes, a tool pegboard, a red tool chest, the mechanic welding underneath with sparks), a second bay with its shutter down, an office with an OPEN sign, and tyres, oil drums, an air pump and an APK board outside.

- **Vehicles:** bike, motorbike, skateboard and three synthwave cars. Cars and motorbikes stay on the road and bikes and skateboards use the bike lane. Vehicles stay parked in the district where you left them.
- **Regulars and quests:** canal NPCs with a gold **!** ask favours. Helping them builds the union (see Story).
- **Weather and seasons:** rain, snow, autumn leaves, the summer "Miami Vice" heatwave.

---

### The space trip (late game)
- With a Moon or Mars branch open and 70 rep, the world map's city panel offers **Fly there**: €40,000 × inflation to Lunar City, €90,000 × inflation to Mars Colony One.
- **The launch** (`launch.gd`, about 13 s, click to skip): the spaceport outside Amsterdam at night with the skyline and the Westerkerk spire, a white rocket with pink and cyan neon stripes and GROOVE down the side, floodlights, a 3-2-1 countdown with steam venting, liftoff with flames, smoke clouds and screen shake, the climb into black space through the clouds, then the porthole view with Earth shrinking and the destination growing.
- **The dome** (`rooms.gd`, kinds `luna`/`mars`): a glass dome with Earth hanging overhead (Moon) or a pink sky with Phobos and a rover on the dunes (Mars). Your Groove Records branch storefront (bigger at higher levels; click it for last month's takings), a robot DJ booth (click for a line), hydroponic planters, colonists hopping in the low gravity (you hop too), and the shuttle gate to fly home.
- **First visit each year:** +3 rep. The flight home (about 9 s) lands you back exactly where you left from.
- Kept small on purpose: a reward and a trailer moment, not a second city.

## 7. Activities

| Activity | Where | Risk / reward |
|---|---|---|
| Blackjack, Hold'em, slots, Don Vinnie | Casino (De Wallen) | Gambling. The Don lends money, and missed payments get ugly |
| Horse races | Tulip Turf | Bet on robot horses |
| Fishing | The canal | Line tension; rare catches |
| Robot chess | Canal park | Playable chess against bots |
| Vending machines | Six spots on the canal | Buy, stock (from the avondwinkel) and collect income |
| Newsstand | The canal, by the Van Gogh fingerpost | A New York style kiosk with three monthly mini magazines (Vinyl Weekly, Gracht Gazette, free Neuro News). They're generated from your game: charts, your shop, label artists, DJ rank, the club, Neuro Tune, the weather. Read full screen, flipping through a cover, three illustrated articles and an ad. Vinyl Weekly's insider column names next year's fastest-rising genre. |
| Houseboat | The canal | Live aboard, steer it, upgrade the cabin |
| Coffeeshop | De Wallen | Smoking gives a wavy screen effect |
| Club ownership | De Wallen | Buy the club for €500,000 × inflation (60 rep): entry price, bar stock, staff, theme nights, balcony (€120,000 × inflation). Nightly takings and running costs count at a quarter of a shop night, so a well-run club makes about €14,000 a month after drinks stock and pays back in 3–4 years. The music gets louder the closer you stand to the speaker stacks. The balcony can be walked with the keys (up at the foot of the stairs, down at the top). |
| The DJ booth | De Wallen | Click the stage to step up behind the decks next to the DJ, owner or not (not on band nights). From there the decks start a set, Dance hypes the room (the crowd shouts WOO!, ONE MORE!, HANDS UP!), and the floor or down steps back. Dancing at the club for 12 seconds earns +1 rep once a night, +2 from the booth. |
| **Live band night** | The club (theme night) | Book a band instead of the DJ (one of your label's artists if you have any). Entering plays a comic-book intro (title card, drummer, guitarist and singer panels with sound-effect lettering), then the band plays on stage. Loyal crowd, extra rep, and new fans for that label artist. |
| Market | Museumplein | Stroopwafels, herring and kibbeling, cheese, tulips, records, antiques, vintage clothes, poffertjes, bike parts and fruit. Each stall has a trader, a price board and browsing shoppers, with string lights at night. Any stall opens the crate-digging gamble. |
| **DJ sets** | **The club, at night** | **See §8** |

---

## 8. The DJ booth

**Goal:** a skill-based music mini-game that ties the club into the music theme and gives a long-term progression track of its own.

### When and where
- Click the DJ booth in the club **at night** (the evening third of the day or the very early morning). One set per night.
- You don't need to own the club. Owners also lift their club's rep with good sets.

### How a set works
- A set is a short playlist: **3 songs at the start, up to 7 at higher ranks**. Each song is a 16-bar DJ edit (about 30–40 seconds), made by the game's own music generator:
  - bars 1–4: drums only (mix in here)
  - the full song
  - the last 4 bars: no lead (mix out here). The drums stop at the end.
- **Two decks and a crossfader.** One song plays live while the next one waits on the other deck at a different tempo.
- **Controls:**

| Action | Key | On screen |
|---|---|---|
| Start the cued song | Space | Play |
| Tempo of the cued song | W / S (Shift for faster) | Tempo − / + |
| Nudge the cued song back or forward | ← / → | < Nudge / Nudge > |
| Crossfader | A / D | Slider |
| Kill the cued deck's bass | B | Bass button |
| Kill the live deck's bass | V | Bass button |
| EQ (low, mid, high per deck) | – | Three knobs per deck; right-click resets |
| Scratch the live record | Z (pull back) / X (push on), or drag the platter | LB / RB on a pad |

- **Aids on screen:** BPM readouts, the BPM gap, four beat lights per deck (the big one is the downbeat), a 16-bar song map with intro and outro marked, a **phase meter** that shows how far apart the beats are, a crowd-energy bar, and a hint line.
- **Scratching:** each change of direction is a scratch. On the beat (to the nearest 8th) it lifts crowd energy, with a SCRATCH COMBO every 4; off the beat it costs a little. The platter shows a hand and the record pitch-bends with the motion.
- **EQ:** each deck plays through its own bus with a 6-band EQ, driven by three knobs (low = 32/100 Hz, mid = 320 Hz/1 kHz, high = 3.2/10 kHz) from kill (−42 dB) through flat to +6 dB. The bass button turns the low knob all the way down. A deck's bass counts as gone for the clash score when the low knob is below −0.6, so an EQ swap is as good as a bass kill. Each newly loaded record starts with a flat EQ.
- **The Neon Nights crate:** with the synthwave pack installed (and streamer mode off), a tick box brings its songs into the set: about half the records come from the pack, chosen so each tempo can be reached from the last one. Pack songs play the 16 bars from their first downbeat, fading over the last bar. Tempo changes their speed like a turntable's pitch fader (so the pitch moves too), nudges seek a fraction of a step, and scratches bend the speed. Their beat grid (BPM and first downbeat) comes from `data/pack_beats.json`, made offline by `tools/beatgrid.py`: the BPM in the file name is trusted unless the beat is strong and clearly says otherwise.
- **Timing follows what you hear:** positions subtract the audio buffer and output latency, so the lights flash with the sound.

### Scoring: the quality of each transition (0–100)

| Part | Weight | What it measures |
|---|---|---|
| Tempo | 28% | Average BPM difference while both songs are audible (tolerance 3.0 BPM, tightening to 1.4 with rank) |
| Phase | 28% | Average beat offset while both are audible (tolerance 0.25 beats, tightening to 0.14) |
| Phrasing | 16% | How close to the first beat of a bar the new song came in, with a bonus for the top of a 4-bar phrase |
| Timing | 12% | Starting the mix 3–9 bars before the live song ends; earlier cuts the song, later risks silence |
| Smoothness | 16% | Bass clash time (both basslines loud together) and overlap length (at least 2 bars) |
| Penalties | | Dead air (−12 per second, up to −40) and letting the song run out before fading (−15) |

**Grades:** PERFECT 90+, SMOOTH 75+, DECENT 55+, ROUGH 35+, TRAINWRECK below that. If nothing is cued when a song ends, the music stops and the next song slams in as a trainwreck.

### Progression
- **XP per transition** = score − 35 (so ROUGH or worse earns nothing).
- **DJ ranks:**

| Rank | XP |
|---|---|
| Bedroom DJ | 0 |
| Warm-up DJ | 180 |
| Club Resident | 540 |
| Headliner | 1,200 |
| Festival Act | 2,250 |
| Superstar DJ | 3,900 |
| Legend of De Wallen | 6,300 |

- **Higher ranks:** more songs per set, wider tempo gaps between songs (±3 BPM, growing by 2 per rank), genre-hopping sets from Club Resident and any-genre sets from Festival Act, and tighter tolerances.
- **Rewards per set:** a fee of (30 + 45 × rank) × inflation × average score / 100, rep of (average − 50) / 25 scaled up by rank, and +2 rep on a rank up. A bad set costs rep.

### Planned
- A DJ rank shown on the club poster.
- Loops and effects at higher ranks.

### Your own rave at Loods 7
Renting Loods 7 (40 rep, once every 3 months, €1,500 × inflation) opens a booking screen for up to **3 acts**:

| Act | Genre | Fee | Draw | Needs | No-show |
|---|---|---|---|---|---|
| DJ Fox | Synthwave | free | 70 | on your staff | 0% |
| Static Pete | Gridpunk | €350 | 70 | 40 rep | 6% |
| DJ Kosmo | Lunar Dub | €800 | 120 | 50 rep | 8% |
| Hardcore Henk | Canal Hardstyle | €1,000 | 150 | 55 rep | 20% |
| Selector Moonbeam | Orbital Ambient | €1,300 | 160 | 60 rep | 10% |
| Funkatron 5000 | Chrome Funk | €2,100 | 220 | 70 rep | 12% |
| AURA-9 | Bot-Pop | €3,400 | 330 | 85 rep | 15% |

- Each act's draw is scaled by how hot their genre is (× 0.5 to 1.6). Crowd = (110 + draws + your own set) × (0.6 + rep × 0.006), ±15% on the night, at most 1,400.
- **Close the night yourself:** your draw is 25 + 40 × DJ rank. After the rave you play the closing set in the DJ booth (it counts as tonight's set), and the warehouse adds (average − 50) / 12 rep.
- Fees are paid up front; an act that doesn't show refunds half. Takings are €10 × inflation per raver (door and bar).
- Payoff: rep +2 + crowd / 90 (at most +10), shoppers × (1 + crowd / 2,500, at most +30%) for a month, and every act with a draw of 100 or more heats their genre (× 1.2) for two months.
- The money is tight on purpose: a small line-up at modest rep loses money, and a big one only pays when the genres are hot and nobody flakes.

---

## 8b. The record label

**Goal:** a long-term investment track. You sign local artists for a fee up front, then take a share of their record sales every month.

- **Starting the label:** costs €3,000 (× inflation) and needs 35 rep, from the **Label** page in the menu. A one-time tip points to it once you reach 35 rep.
- **Scouting:** each month the scout brings three local acts. Each has a genre (from the year's top six), a fanbase, an asking fee and the share of sales you'd keep (15–45%; better artists keep more for themselves).
  - Their true talent (1–5 stars) is hidden. The scout only gives a range (for example "2–4 stars"), and the fee is priced on that guess, so every signing is a gamble.
  - Once you've helped Bas the busker, he asks to join at a friend's price.
- **Roster:** 2 artists, plus one more for every 25 rep.
- **Each month, per artist:**
  - **Fans** grow or shrink by (talent − 3) × 3%, ±5% chance, and −4% when their genre is unpopular.
  - **Sales** = fans × 0.3 × genre popularity × (0.6 + rep/100) × 2.5 during album buzz.
  - **Your income** = sales × LP price × your share. It's paid at month end and shown in the report.
  - **Random events:** a breakout single (4%, fans ×1.5) or a scandal (3%, fans ×0.6).
- **Albums:** cost (800 + 300 × talent) × inflation, at most one a year per artist. A hit gives 4 months of buzz and a big fan bump; a flop gives few fans and 1 month of buzz.
- **Contracts:** run 36 months. In the last 3 months you can re-sign for (600 + fans × 3) × inflation; otherwise they leave for a bigger label. You can drop an artist at any time (no refund).
- **Balance** (a 3-year contract at 50 rep, median of 20 runs):

| Talent | Fee | Income |
|---|---|---|
| 1 star | €1,050 | ≈ €1,200 |
| 3 stars | €3,500 | ≈ €3,900 |
| 5 stars | €7,550 | ≈ €17,000 (€6,000–51,000) |

  Weak signings roughly break even and stars can make you rich, which keeps it a gamble.

## 9. Story: "Keep the Music Playing"

- **Antagonist:** Neuro Tune and Ms Vane, beaming music into four billion heads from an 80-floor glass tower at the edge of town.
- **Threads:**
  - **The union:** win over six canal shopkeepers to form a traders' union, as your grandfather did as leader of the Lithographers Union in New York City.
  - **Mom's lost album:** find four tapes, then press the album.
  - **Don Vinnie:** take his help, at a price.
- **Mechanics:** at most one story beat per month, played as a dialogue scene that sometimes ends in a choice. Its effects feed the economy (rent multiplier, rival pressure, album hype, the Don's cut).
- **Endings (December 2089):**
  - **Indie:** you stand alone.
  - **Co-op:** the union wins.
  - **Don:** you owe the mob.
  - **Sold:** you sell out to Neuro Tune at any time, and your shop becomes "Experience Hub 112".

---

## 10. Progression summary

| Track | Unit | Where it shows |
|---|---|---|
| Career rank | Yearly goals completed (Garage Hopeful → Hall of Famer) | Menu header |
| Yearly goals and perks | 3 goals a year; pick a perk | Goals page |
| Research | Tech tree (auto-feeder, Franchise OS…) | Research page |
| Chain | Branches across Earth, the Moon and Mars | Chain page and world map |
| Space trip | Fly to your Moon or Mars branch | World map → Fly there |
| DJ rank | DJ XP | DJ booth |
| Record label | Artists' fans and sales | Label page |
| Story | Chapters and union members | Goals page and dialogue |
| Achievements | 18 achievements (Steam-ready) | Goals page |

---

## 11. Difficulty

- **Default: hard.** New systems should be tuned harder rather than easier, then checked with the balance bot.
- Information is never hidden: tips, contextual hints and the monthly report explain losses.
- **Risky shortcuts exist** (loans, gambling, selling out) and each has a lasting cost.

---

## 12. Interface

- **Play view:** the game uses the whole 16:9 screen. A slim **top bar** shows the Menu button, date, cash, rep, speed buttons, Walk, Dance, Smoke and Music. Under it, a **radio strip** has station buttons and the now-playing line, with the robot DJs' shoutouts (and "LIVE IN THE SHOP" when DJ Fox is spinning).
- **Menu screen:** click **Menu** (or press **Tab**, or a number key for a page) to open a full screen with the stats header, the Walkman radio, and the pages: Stock, Shop, Staff, Pets, Party, Chain, Goals, Research, Charts, Club and Houseboat. Settings, Save, Title screen and Close sit in its header. Esc or right-click closes it.
- **Pop-ups:** centred panels. Esc, controller B or right-click backs out.
- **Dialogue:** a portrait box at the bottom with typewriter text.
- **Input:** mouse, keyboard (arrows or WASD) and controller/Steam Deck. On a pad, Start opens the menu (LB/RB switch pages, the D-pad moves between buttons and B closes it), R3 pauses and Select opens Settings. The DJ booth, chess, vending machines, world map and Neon Snake all have pad controls. **Typing on a pad:** when a text field gets focus while you're using a controller (or on a Steam Deck), a keyboard comes up: Steam's floating keyboard when GodotSteam is running (`showFloatingGamepadTextInput`), otherwise the game's own on-screen keyboard (D-pad to move, A types, B deletes, Y switches case, Start finishes; it starts in capitals at the beginning of a word). It covers the shop name, club name and chess wager. The Deck's 1280x800 screen shows the full game with thin bands top and bottom.

---

## 13. Audio

- **Generative radio:** seven stations (synthwave, chrome funk, lunar dub, bot-pop, gridpunk, neuro-rap, orbital ambient), each inventing endless songs (tempo, key, chords, bass, drums, melody, artist and title) with a small software synth. Songs run 24 bars, about a minute. Robot DJs talk between songs.
- **Neon Nights FM:** one channel that plays every song in `godot/audio/music/synthwave/` (the synthwave pack), shuffled. File names give the song name and, optionally, the tempo: `Artist - Title [118 BPM].ogg`.
- **Streamer mode** (Settings): switches Neon Nights FM off, so only the game's own generated music plays and streams or videos can't be claimed. DJ sets always use generated music.
- **Effects:** synthesised effects plus Kenney's CC0 interface sounds. Engine sounds for vehicles, and the club's thump through the walls on the street.

---

## 14. Art pipeline

- The world is drawn in code (`pix.gd` helpers). Artist art can replace pieces through drop-in folders, each with its own README: `art/portraits`, `art/cutscenes`, `art/buildings`, `art/objects`, `art/races`, `art/title`.
- Characters: the player and the old townsfolk come from sprite sheets in `art/characters`. Newer characters are **chunky outlined sprites built in code** (`pix.gd`), in the style of Doug the bouncer:
  - `folk(seed, …)`: townsfolk assembled from parts (7 hair styles, tee or jacket, trousers, skirt or shorts, skin, hair and clothing colours from a seed, optional shades), with back views and arms-up dance poses. Used in the club, the market and the comedy club.
  - `robo(seed, …)`: robots (box, dome and TV heads, chest lights, a bow tie), with back views and a lit mouth grille while talking.
  - `mafioso(who, …)`: the casino crew (the boss, Don Vinnie, a goon, the slick one with the cigar, the dealer) and the armed street bouncer.
- Fonts: Press Start 2P, VT323, DotGothic16 and Fusion Pixel (for Japanese and Chinese), all under the SIL OFL.

---

## 15. Localisation

- Fourteen languages: English plus German, French, Spanish, Brazilian Portuguese, Italian, Dutch, Polish, Turkish, Russian, Indonesian, Japanese, Simplified Chinese and Korean, covering the UI, dialogue and story.
- Strings are translated with `Settings.T()` or Godot's automatic translation of Controls. The files are `data/i18n/<lang>.json`, with the English text as the key. Build button labels from format strings (`"Bet %s"`), not by gluing English words to numbers, or they can't be translated.
- The comedy club is localised, not translated: jokes built on English wordplay (recursion knock-knock, "see food", "over the bridge") are swapped for local puns or jokes that land in each language, keeping each comic's persona. The first seven translations still have literal jokes; the native-speaker QC pass can replace them.
- Fonts: Press Start 2P and VT323 get Latin-extended and Cyrillic fallbacks; Japanese and Chinese use a CJK font; Korean uses a Galmuri11 subset (Hangul, Latin, Cyrillic, symbols).
- Every new player-facing string needs all thirteen translations before release.
- Store page texts for all fourteen languages are in `docs/steam/`.

---

## 16. Technical overview

| File | Role |
|---|---|
| `scripts/main.gd` | Scene setup, UI (top bar, menu screen, pop-ups), input, movement, cutscenes |
| `scripts/game.gd` | Game state (`Game.s`), economy, saves, events, upgrades |
| `scripts/shop_view.gd` / `street_view.gd` / `club_view.gd` / … | Drawing and simulation of each scene |
| `scripts/districts.gd` | Tram, museum, market, warehouse, tower, scrap dealer, garage |
| `scripts/rooms.gd` | Walk-in rooms: lecture hall, Van Gogh gallery, Neuro Tune lobby, comedy club |
| `scripts/gig_cut.gd` | The comic-book intro for live band nights |
| `scripts/newsstand.gd`, `label.gd` | The newsstand magazines and the record label |
| `scripts/dj.gd` | The DJ booth: decks, scoring, ranks |
| `scripts/music.gd` | The generative radio synth and the pack channel (also used per DJ deck) |
| `scripts/story.gd`, `quests.gd`, `activities.gd` | Story, side quests, pop-up activities |
| `scripts/settings.gd` | Options, languages, fonts |

- **Saves:** JSON, autosaved every 3 minutes of play (not while paused or in a story scene, with a small "Autosaved" note in the corner) and at every month end, with a backup copy. Old saves are migrated on load (missing keys are filled in).
- **Builds:** `.github/workflows/release-windows.yml` ("Build game release" in the Actions tab) builds Windows, macOS and Linux and publishes them as one GitHub Release. `tools/build_all.sh` builds locally.
- **Testing:** a scripted sweep visits every scene and pop-up, and a 20-year balance bot plays a whole game.

---

## 17. Roadmap and open questions

**Next up**
- [ ] Drop in the synthwave pack (Neon Nights FM). Check its licence for streaming and for keeping the files in a public repository.
- [ ] Playtest the DJ booth's tolerances and XP curve with real players.
- [ ] Artist portraits and cutscene paintings.

**Later**
- [x] DJ: EQ knobs, pack songs in sets, warehouse guest bookings.
- [ ] DJ: loops and effects at higher ranks; DJ rank on the club poster.
- [ ] Steam release: achievements (already wired), trailer. Store page texts in fourteen languages, tags, system requirements and content-survey drafts are ready in [docs/steam/](steam/README.md).
- [x] Controller and Steam Deck support (menu, DJ booth, chess, vending, world map, Neon Snake).
- [x] On-screen keyboard for naming the shop on Steam Deck (Steam's floating keyboard via GodotSteam, with the game's own pad keyboard as a fallback).

**Open questions**
- Should the menu screen pause the game? It doesn't today, so managing the shop still costs time.
- How often should the rival's pressure spike in the late game?

---

## Changelog

| Date | Change |
|---|---|
| 2026-12-05 | Step into the club's DJ booth even when you're not playing, and dance there; dancing at the club earns a little rep once a night. |
| 2026-12-05 | Canal.net: vending machines and an espresso machine, smoking gamers, and speech bubbles that comment on each player's game. |
| 2026-12-05 | Space trip: with a Moon or Mars branch and 70 rep, fly there from the world map (€40k / €90k): launch scene, a walk-in dome with your branch, a robot DJ and low-gravity colonists, and the flight home. Canal.net redrawn as a small gaming arena. |
| 2026-12-05 | Rebalance: the club costs €500k (60 rep) and earns a quarter as much per night (it used to pay back in two months); balcony €120k. Canal.net costs €350k (50 rep) with upgrades 6–10× pricier. Both now take years to pay back. |
| 2026-12-05 | DJ booth: 3-band EQ per deck, and the Neon Nights crate mixes synthwave pack songs into sets (beat grid in `data/pack_beats.json`). Loods 7: book up to three guest DJs for your own rave, close the night with your own set. On-screen keyboard for text fields on a controller, using Steam's floating keyboard on Steam Deck. |
| 2026-12-05 | Full translations for French, Polish, Turkish, Russian, Korean and Indonesian, with localised comedy-club jokes. New café, bodega, DJ Fox, tour, radio and casino strings translated in all languages. Steam store texts in fourteen languages. Fix: the radio strip now switches language straight away. |
| 2026-12-05 | Radio strip in the play view; DJ Fox plays live when the radio is off in the shop, and you can talk to him. Fix: crash/lag from an unreadable Korean font. |
| 2026-12-05 | Autosave every 3 minutes of play. |
| 2026-12-05 | Guided group tours at the Van Gogh Museum. |
| 2026-12-05 | Real two-tone car horn. Canal.net internet cafe (walk-in, buyable business). The avondwinkel is a walk-in bodega with Mo and Sjaak the cat. Release builds include the synthwave pack (encrypted in the repo). Fonts and language list for French, Polish, Turkish, Russian, Korean; Portuguese is now Brazilian Portuguese. |
| 2026-12-05 | Smoking in the car opens the window; smoke trails out of it behind the car. |
| 2026-12-04 | Animated tow truck for wrecked cars; the car comes back repaired outside Garage Pistons. |
| 2026-12-04 | Garage Pistons rebuilt as a realistic two-bay repair garage. |
| 2026-12-04 | Walk-in rooms: raked UvA lecture hall, Van Gogh gallery (Starry Night and Starry Night Over the Rhône on loan), Neuro Tune lobby with a security escort. The Laughing Circuit robot comedy club (click for the next joke, 5 comics, 68 jokes). Live band nights with a comic-book intro. Club volume by distance, balcony keys. DJ scratching. Albert Cuyp-style market. Chunky sprite generators for townsfolk, robots and the casino crew. Car parking, horn, damage and Garage Pistons. |
| Earlier | Newsstand, yearly robbery, record label, pets on the houseboat, Tibetan prayer flags, DJ Fox live mixing, Steam store texts, controller support, Mac and Linux builds. |

