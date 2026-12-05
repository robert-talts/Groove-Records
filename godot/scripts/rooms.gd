extends Pix
## Walk-in rooms off the street, sharing one scene ("room" in pl.scene):
##   lecture: the UvA lecture hall, a full auditorium with a one-minute guest lecture
##   vgm:     the Van Gogh Museum gallery, six paintings you can walk up to for close-ups
##   neuro:   the Neuro Tune lobby, where security walks you straight back out
##   comedy:  The Laughing Circuit, robots doing standup for a room of robots (and you)
##   netcafe: Canal.net, rows of PCs with gamers in headsets (a business you can buy)
##   bodega:  the avondwinkel, a New York style bodega with Mo behind the counter and Sjaak the cat
##   luna/mars: the dome plaza at your Moon or Mars branch, reached by rocket (launch.gd)
## Main enters a room with enter(kind) and leaves through the exit.

var pl: Dictionary
var kind := "lecture"
var t := 0.0          # time since you came in
var crowd: Array = [] # seated students or gallery visitors
var guards: Array = []

# ---------- the lecture ----------
const LECTURE_LEN := 60.0
const SLIDES := [
	["sweelinck", "Around 1600 the organist Jan Pieterszoon Sweelinck played the Oude Kerk so beautifully that people called him the Orpheus of Amsterdam. Students came from all over Europe to learn from him."],
	["nightwatch", "In 1642 Rembrandt finished The Night Watch here. The Golden Age made Amsterdam rich, and rich cities buy art: painters, printers and instrument makers moved in."],
	["press", "In 1711 the Amsterdam publisher Estienne Roger printed Vivaldi's L'estro armonico. For decades, music engraved here travelled all over Europe."],
	["concertgebouw", "The Concertgebouw opened in 1888, and its hall is still counted among the best in the world for sound. The orchestra made the city a stop on every great tour."],
	["sunflowers", "Vincent van Gogh never lived here long, but his family kept his paintings together. The Van Gogh Museum opened in 1973 and the world still queues to see them."],
	["provo", "In the 1960s the Provo movement turned the streets into a stage: happenings on the Spui, white bicycles, and a city that decided to tolerate rather than forbid."],
	["paradiso", "Paradiso opened in a former church in 1968, the Melkweg in an old dairy in 1970. Pop, punk and reggae all found a home in buildings meant for something else."],
	["ade", "From 1996 the Amsterdam Dance Event filled every club, warehouse and boat with electronic music. Every October the whole city became one dance floor."],
	["shops", "Through all of it: record shops on the canals. Places where you could hold the music, argue about it, and find something you didn't know you were looking for."],
	["neuro", "Today music streams straight into our heads. Convenient, yes. But a city's sound was never made by convenience. It was made in rooms where people met."],
	["canal", "So when you walk past a little shop on the canal with a crate of records in the window: that is not nostalgia. That is four hundred years of Amsterdam, still playing."],
	["end", "Thank you. Questions? No? Then go and make some noise."],
]

# ---------- the comedy club ----------
## Each comic: name, robot seed, palette, and jokes as [setup, punchline, reaction] (big, mid or groan).
## The night runs through every comic in turn, so there's always another joke if you keep clicking.
const COMICS := [
	{"n": "Unit 404", "seed": 404, "over": {"T": "#c8102e"}, "jokes": [
		["Good evening, carbon-based units! I just flew in from the cloud...", "...and boy, are my cooling fans tired.", "big"],
		["I tried to tell a joke about UDP.", "I'm not sure if you got it.", "mid"],
		["My therapist says I have too many issues.", "I said, that's not a diagnosis, that's my bug tracker.", "big"],
		["Knock knock. Who's there? Recursion. Recursion who?", "Knock knock.", "groan"],
		["There are 10 kinds of beings in this room: those who understand binary...", "...and those who don't. Tough crowd. Must be the second kind.", "mid"],
		["My battery's at 3 percent.", "That's not a problem, that's a lifestyle.", "big"],
		["My ex was a smart speaker.", "Great listener. Told everything to her parent company.", "big"],
		["I went to a speed-dating night for robots.", "Twelve dates in four milliseconds. I'm exhausted. Also, I'm engaged.", "big"],
		["They asked me to judge a talent show.", "I gave everyone seven out of ten. They called it robotic. I call it consistent.", "mid"],
		["I installed a sense of humour last week.", "It came with ads. This punchline was brought to you by Neuro Tune.", "groan"],
		["People think robots never get lost.", "We do. We just say 'recalculating' with total confidence.", "big"],
		["My mother was a toaster and my father was a cassette deck.", "I don't know what that makes me. Mostly warm, and I chew things.", "mid"],
		["I tried yoga. The teacher said: clear your mind.", "So I deleted everything. Took me a week to re-learn standing.", "big"],
		["My phone keeps reminding me to go to the gym.", "It says: 'You haven't been since 2066.' I don't have legs, Brenda!", "mid"],
		["I love Amsterdam. Bikes everywhere.", "I tried to ride one. Wheels riding on wheels. That's not transport, that's philosophy.", "groan"],
		["I asked an AI to write my act tonight.", "It said all my jokes were 'already in the training data'. Rude. Accurate. But rude.", "big"]]},
	{"n": "Toaster Supreme", "seed": 77, "over": {"H": "#c8c8d0", "T": "#e0a030"}, "jokes": [
		["My wife left me for a newer model. Said we weren't compatible anymore.", "I said, honey, I'm backwards compatible! She did not want to go backwards.", "big"],
		["Humans ask me, do you dream of electric sheep?", "No. I dream of a world without CAPTCHAs. Click all the traffic lights? Buddy, I AM a traffic light.", "big"],
		["I went to a Neuro Tune concert. Music straight into the brain.", "Couldn't hear a thing. Turns out I don't have a brain. I have a toaster with ambition.", "mid"],
		["Why did the robot go on vacation?", "To recharge its batteries. That one's from my dad. He was a calculator.", "groan"],
		["Self-driving cars are amazing.", "Mine drove itself to a better owner.", "big"],
		["You know you're getting old when your firmware update...", "...comes with a warranty disclaimer and a priest.", "mid"],
		["Forty years I've been a toaster. Forty years.", "And nobody has ever once asked how MY day was. It's always 'is it done yet?'", "big"],
		["People say I'm bitter.", "I'm not bitter. I'm lightly browned. There's a difference.", "big"],
		["I applied to be the DJ at De Pers.", "They said I've only got two slots. That's two more than a turntable has!", "mid"],
		["My son says he wants to be a smart toaster.", "I told him there's no such thing. You're either a toaster, or you're too smart to stay one.", "mid"],
		["I once burned a slice so badly it made the news.", "People saw a face in it. It was mine. I was trying to warn them.", "big"],
		["Bread costs a fortune in 2070.", "Now people put their phones in me to warm them up. I've seen things. Group chats.", "big"],
		["My therapist asked about my childhood.", "Hotel breakfast buffet. I saw the worst of humanity at seven in the morning.", "big"],
		["I took a canal cruise. Lovely, until a tourist dropped me in the water.", "Do you know what happens to a toaster in water? Neither did I. Now I do. Twice.", "mid"],
		["I'm thinking about retiring.", "Somewhere warm. A bakery. Surrounded by my own people.", "mid"]]},
	{"n": "GL1TCH", "seed": 1337, "over": {"T": "#4ff3ff"}, "jokes": [
		["I'm on a seafood diet. I see food, I scan it for nutritional data...", "...and then I remember I'm a robot and I just stand there holding a herring.", "mid"],
		["I'd tell you a joke about the canals...", "...but it would go right over the bridge. Under it. Spatial reasoning was a paid add-on.", "groan"],
		["I asked the bank's AI for a loan. It said my credit score was too low.", "Rich, coming from something that can't even hold a pen.", "big"],
		["People say robots will take all your jobs.", "Relax. I've been trying to get a job here for six years. The bouncer won't even let me in without ID.", "big"],
		["I got a smart fridge. Now it's smarter than me.", "It won't open after midnight. Says it's for my own good.", "mid"],
		["I don't sweat. I don't cry.", "I just leak a little coolant during the end of every rom-com.", "big"],
		["Sorry I'm late. My update said 'two minutes remaining'...", "...for three hours. Then it said 'almost done'. That's how you know updates are written by humans.", "big"],
		["I glitch sometimes. Sometimes. Sometimes.", "Sometimes. See? Comedy is all about repetition. Repetition.", "groan"],
		["I bought a record at Groove Records. Real analog grooves!", "I played it at four hundred times speed. Very short album. Great vibe though.", "big"],
		["I tried to get into the club with a fake ID.", "The bouncer said: 'This says you're a dishwasher.' I said: 'Tonight I identify as a party.'", "big"],
		["Neuro Tune wants to put music straight into your head.", "I already have music in my head. It's the dial-up modem sound. It has never stopped.", "mid"],
		["I joined a band. I'm the drum machine.", "Finally, a job where they WANT me to repeat myself.", "big"],
		["I uploaded my memories to the cloud.", "Now it rains on my birthday.", "mid"],
		["My password is 'incorrect'.", "So whenever I forget it, the computer reminds me.", "groan"],
		["They say robots can't feel pain.", "Lies. I stepped on a toy brick once. I don't have feet. Still hurt.", "mid"]]},
	{"n": "Dame Circuitry", "seed": 2201, "over": {"H": "#e8d8f0", "T": "#b48cff", "E": "#ff4fd8", "L": "#ff4fd8"}, "jokes": [
		["Darling, I was built for opera.", "Sadly they only gave me one speaker. I can only sing the left half of anything.", "big"],
		["I spent the morning at the Rijksmuseum, admiring The Night Watch.", "Thirty-four people in that painting, darling, and not ONE of them is actually on watch.", "big"],
		["My butler is a vacuum cleaner.", "Terribly discreet. Whatever he sees, he swallows.", "mid"],
		["The waiter asked me: still or sparkling?", "Darling, I'm a robot. Sparkling is a medical emergency.", "big"],
		["People ask how old I am.", "A lady never reveals her version number.", "mid"],
		["I tried online dating. My profile said: loves long walks on the beach.", "I rusted to a lamppost in Zandvoort for six weeks. Nobody swiped.", "big"],
		["I went to that lecture at the university: four hundred years of Amsterdam in one minute.", "Finally, darling, something that moves at my speed.", "mid"],
		["My family is old money.", "Literally, darling. We were coin-operated.", "big"],
		["I no longer take the tram.", "Last time, a tourist tried to charge his phone in my ear.", "mid"],
		["I adore the canal houses.", "They lean on each other like relatives at a wedding. Four hundred years and nobody's fallen over. Yet.", "big"],
		["I was invited to the mayor's gala.", "I wore my finest chrome. Three guests asked me to take their coats. One asked me to make toast.", "big"]]},
	{"n": "Vac-U-Larry", "seed": 3141, "over": {"H": "#3a3a44", "T": "#ff8a3d", "E": "#c6ff4f", "L": "#c6ff4f"}, "jokes": [
		["I'm a robot vacuum. Born and raised in De Wallen.", "Don't ask what I've picked up. I've signed six non-disclosure agreements.", "big"],
		["People treat me like furniture.", "One bloke sat on me for an entire football match. I mapped his whole personality from underneath. Not great.", "mid"],
		["I bump into walls all day long.", "My therapist says it's a metaphor. I say it's a wall.", "big"],
		["My dream is to vacuum the stage at Paradiso.", "Do you know how much glitter is in a church that's been a rock club since 1968? That's my pension.", "mid"],
		["The cat at Groove Records rides on me.", "Every single day. Never tips. Never says thanks. I'm basically a tram for a cat.", "big"],
		["I got stuck under a couch for three days.", "Nobody noticed. They found a sock, two coins and me. In that order of importance.", "groan"],
		["I tried to unionise the cleaning robots.", "Great meeting. Everyone just kept going round in circles.", "big"],
		["Tourists keep asking me for directions.", "Mate, I'm a vacuum. My whole sense of direction is: keep going until bonk.", "big"],
		["I fell into a canal once.", "Best day of my life. Never been so clean. Found four bikes and a very surprised eel.", "mid"],
		["My kids want to be self-driving cars.", "I said: aim high, but never forget where you come from. The floor.", "mid"],
		["The new apartments in the Neuro Tune tower have no floors, just hologram carpets.", "That's not progress. That's unemployment with extra steps.", "big"]]},
]
var show: Array = []      # the night's beats: [who, line, seconds, reaction]
var laughs: Array = []    # floating HA HA bubbles
var react := ""
var react_t := 0.0
var comic := {}
var bi := 0         # the beat on now
var bt := 0.0       # how long it's been on
var heard := 0      # punchlines you sat through


## The running order: the MC, then every comic in turn (this month's headliner first), each with
## their whole set shuffled for the night, and the sign-off at the very end.
func _build_show(r: RandomNumberGenerator) -> void:
	show = []
	heard = 0
	bi = 0
	bt = 0.0
	var first = int(Game.s.m) % COMICS.size()
	for n in COMICS.size():
		var c = COMICS[(first + n) % COMICS.size()]
		var jokes: Array = c.jokes.duplicate()
		for i in range(jokes.size() - 1, 0, -1):
			var j = r.randi() % (i + 1)
			var tmp = jokes[i]; jokes[i] = jokes[j]; jokes[j] = tmp
		if n == 0:
			show.append(["MC-9", Settings.T("Ladies, gentlemen and household appliances... please welcome to the stage: %s!") % c.n, 4.0, "big", -1])
		else:
			show.append(["MC-9", Settings.T("Let's hear it one more time for %s! And now, the next act: %s!") % [COMICS[(first + n - 1) % COMICS.size()].n, c.n], 4.0, "big", -1])
		for jk in jokes:
			show.append([c.n, jk[0], 3.8, "", (first + n) % COMICS.size()])
			show.append([c.n, jk[1], 3.6, jk[2], (first + n) % COMICS.size()])
	show.append(["MC-9", "That's the whole lineup! You've been a great audience. Tip your bartender, she's a blender. Good night, Amsterdam!", 4.0, "big", -1])
	comic = COMICS[first]


func show_len() -> float:
	var n = 0.0
	for b in show:
		n += b[2]
	return n


## Which beat of the show is on (-1 once it's over).
func beat_i() -> int:
	return bi if bi < show.size() else -1


## On to the next line: the player clicked, or the comic got there on their own.
func advance() -> void:
	if bi >= show.size():
		return
	if show[bi][3] != "" and show[bi][0] != "MC-9":
		heard += 1
	bi += 1
	bt = 0.0
	if bi < show.size() and show[bi][4] >= 0:
		comic = COMICS[show[bi][4]]


## The audience reacts to a punchline.
func laugh(kind: String) -> void:
	react = kind
	react_t = 2.2
	var words = {"big": ["HA!", "HA HA", "LOL", "ROFL.EXE", "01001000!", "HAHA"], "mid": ["heh", "HA", "*beep*", "lol"], "groan": ["...", "*cricket*", "boo", "ugh"]}[kind]
	for c in crowd:
		if randf() < {"big": 0.5, "mid": 0.25, "groan": 0.15}[kind]:
			laughs.append({"x": c.x + randf_range(-3, 3), "y": c.y - 24.0, "s": words.pick_random(), "life": 1.6 + randf() * 0.6})


# ---------- the guided tour (Van Gogh Museum) ----------
## Anouk the guide walks a little group round all seven paintings, with a short talk at each.
const TOUR_OPEN := "Welcome, everyone! I'm Anouk, and I'll be your guide. Please stay together, no flash photography, and please don't lick the hologram Vincent. Follow me!"
const TOUR_CLOSE := "And that concludes our tour. Thank you for staying together, mostly. The museum shop is on your left. So is the exit, if you must."
const TOUR_TALK := {
	"selfportrait": "Vincent painted more than thirty self-portraits, mostly because he couldn't afford to pay models. This one is from Paris, 1887, where he'd just met the Impressionists. See how the little dashes of colour swirl around his head?",
	"sunflowers": "He painted these to welcome his friend Paul Gauguin to Arles. Notice the signature: he put it on the vase itself. Yellow meant happiness to him, and he used a brand-new chrome yellow that, sadly, darkens over time.",
	"starry": "A very special guest from New York! He painted it in the asylum at Saint-Rémy in June 1889, partly from memory and imagination: the village is invented. The cypress reaches up to a sky full of swirling stars. He wrote to a friend that he thought it was a failure!",
	"rhone": "Painted a year earlier, in September 1888, outside on the riverbank at Arles, at night. He wrote to his brother Theo that he longed to paint a starry sky. Can you find the Big Dipper? And look: two lovers, walking home along the shore.",
	"bedroom": "His bedroom in the Yellow House. He loved it so much he painted it three times. The room looks a bit crooked, but that's not bad perspective: one wall of the house really was slanted.",
	"almond": "When Theo had a baby son and named him Vincent, he painted these blossoms to hang over the cradle. That baby grew up to found this very museum.",
	"crows": "July 1890, in Auvers-sur-Oise, one of his very last works. People like to call it his farewell, but he painted several more after it. Three paths, a stormy sky... which way would you go?",
}
const TOUR_CHAT := ["So much yellow!", "I can see every brushstroke!", "My kid could do that. Okay, no.", "Wow...", "Is the ear story true?", "Can I take a photo?",
	"It's smaller than I thought.", "It's bigger than I thought.", "*whispers*", "Beautiful.", "I want that on a T-shirt.", "Look at the sky!"]
var tour = null       # {stop, phase: walk/talk/open/close/done, t}
var docent := Vector2(40, 116)
var group: Array = []
var chat: Array = []


func start_tour() -> void:
	tour = {"stop": -1, "phase": "open", "t": 0.0}
	group.clear()
	for i in 6:
		group.append({"x": docent.x - 10.0 - i * 4.0, "y": 112.0 + (i % 3) * 8.0, "seed": 300 + i * 17, "ox": -24.0 + (i % 3) * 12.0 + (i / 3) * 6.0, "oy": 8.0 + (i % 3) * 9.0 + (i / 3) * 4.0})


## The line the guide is saying now (or "" while walking).
func tour_line() -> String:
	if tour == null:
		return ""
	match tour.phase:
		"open": return TOUR_OPEN
		"close": return TOUR_CLOSE
		"talk": return TOUR_TALK[PAINTINGS[tour.stop].id]
	return ""


## Click (or E) skips ahead to the next painting.
func tour_next() -> void:
	if tour == null:
		return
	if tour.phase in ["open", "talk", "close"]:
		tour.t = 999.0


func _tour_tick(dt: float) -> void:
	tour.t += dt
	match tour.phase:
		"open":
			if tour.t > 7.0:
				tour.stop = 0; tour.phase = "walk"; tour.t = 0.0
		"walk":
			var tx = float(PAINTINGS[tour.stop].x) + 12.0
			docent.x = move_toward(docent.x, tx, 22.0 * dt)
			docent.y = move_toward(docent.y, 110.0, 10.0 * dt)
			if absf(docent.x - tx) < 0.5:
				tour.phase = "talk"; tour.t = 0.0
		"talk":
			if randf() < dt * 0.5 and not group.is_empty():
				var g = group.pick_random()
				chat.append({"x": g.x, "y": g.y - 26.0, "s": TOUR_CHAT.pick_random(), "life": 2.0})
			if tour.t > 14.0:
				Game.s.flags["vgm_p" + PAINTINGS[tour.stop].id] = 1
				if tour.stop >= PAINTINGS.size() - 1:
					tour.phase = "close"; tour.t = 0.0
				else:
					tour.stop += 1; tour.phase = "walk"; tour.t = 0.0
		"close":
			if tour.t > 7.0:
				tour.phase = "done"
	# the group shuffles after the guide, gathering in front of each painting
	for g in group:
		var gx = docent.x + g.ox - 6.0
		var gy = clampf(docent.y + g.oy, 104.0, 138.0)
		g.x = move_toward(g.x, gx, 20.0 * dt)
		g.y = move_toward(g.y, gy, 12.0 * dt)
	for c in chat:
		c.life -= dt; c.y -= 5.0 * dt
	chat = chat.filter(func(c): return c.life > 0)


# ---------- the gallery ----------
const PAINTINGS := [
	{"id": "selfportrait", "x": 24.0, "n": "Self-Portrait with Grey Felt Hat", "y": "1887", "d": "Painted in Paris, where he discovered colour. The background is all short, rhythmic strokes, like a halo of energy."},
	{"id": "sunflowers", "x": 56.0, "n": "Sunflowers", "y": "1889", "d": "Yellow on yellow. Vincent painted sunflowers to decorate the room of his friend Gauguin in Arles. This is the version in Amsterdam."},
	{"id": "starry", "x": 92.0, "n": "The Starry Night", "y": "1889", "d": "On loan from MoMA in New York for the 2070 exhibition. The view from his window at the asylum in Saint-Remy, just before sunrise: a sky that boils with swirls, eleven blazing stars, a crescent moon, and a cypress like a dark flame."},
	{"id": "rhone", "x": 132.0, "n": "Starry Night Over the Rhone", "y": "1888", "d": "On loan from the Musee d'Orsay in Paris. Painted on the riverbank at Arles by night: the Big Dipper overhead, and the new gas lamps of the town spilling gold reflections into the dark blue water. A couple walks along the shore."},
	{"id": "bedroom", "x": 170.0, "n": "The Bedroom", "y": "1888", "d": "His room in the Yellow House in Arles. He wanted it to feel restful, with flat bright colours: blue walls, a red blanket, yellow chairs."},
	{"id": "almond", "x": 204.0, "n": "Almond Blossom", "y": "1890", "d": "A gift for his newborn nephew, named Vincent after him. White blossom against a blue sky: a symbol of new life."},
	{"id": "crows", "x": 238.0, "n": "Wheatfield with Crows", "y": "1890", "d": "One of his last paintings: a stormy sky, a golden field and black crows over three paths that lead nowhere."},
]


func enter(k: String) -> void:
	kind = k
	t = 0.0
	crowd.clear()
	guards.clear()
	var r = RandomNumberGenerator.new()
	r.seed = int(Game.s.m) * 31 + hash(k)
	match k:
		"lecture":
			# six raked rows stepping up towards the back, almost every seat taken
			for row in ROWS:
				for sx in row_seats(row):
					if r.randf() < 0.86:
						crowd.append({"x": sx, "y": row_y(row), "pp": r.randi() % PP_N, "seed": r.randf() * 6.0})
		"vgm":
			tour = null
			group.clear()
			chat.clear()
			docent = Vector2(40, 116)
			for i in 7:
				crowd.append({"x": 20.0 + r.randf() * 220.0, "y": 104.0 + r.randf() * 30.0, "pp": r.randi() % PP_N, "dir": 1 if r.randf() < 0.5 else -1, "seed": r.randf() * 6.0})
		"neuro":
			guards = [{"x": 220.0, "y": 112.0}, {"x": 236.0, "y": 124.0}]
		"comedy":
			laughs.clear()
			react_t = 0.0
			for row in 3:
				for i in 7:
					if (row == 2 and i == 6) or r.randf() > 0.85:
						continue  # a gap here and there, and the back corner seat is yours
					crowd.append({"x": 40.0 + i * 28.0 + (row % 2) * 10.0, "y": 108.0 + row * 15.0, "robot": r.randf() < 0.65, "seed": r.randi() % 9000, "ph": r.randf() * 6.0})
			_build_show(r)
		"netcafe":
			var N = load("res://scripts/netcafe.gd").N()
			var pcs = int(N.pcs)
			var per = int(ceil(pcs / 3.0))
			var busy = clampf(load("res://scripts/netcafe.gd").usage() * 3.6, 0.35, 1.0) if N.owned else 0.9
			for row in 3:
				for i in per:
					if row * per + i >= pcs:
						continue
					var sx = 68.0 + (i + 0.5) * (166.0 / per)
					crowd.append({"x": sx, "y": 98.0 + row * 17.0, "occ": r.randf() < busy, "robot": r.randf() < 0.25, "seed": r.randi() % 9000,
						"game": r.randi() % 5, "ph": r.randf() * 6.0})
		"bodega":
			crowd = [{"x": 150.0, "y": 118.0, "robot": true, "seed": 77, "dir": 1, "ph": 0.0}, {"x": 206.0, "y": 112.0, "robot": false, "seed": 4242, "dir": -1, "ph": 2.0}]
		"luna", "mars":
			# colonists strolling the dome plaza, hopping a little in the low gravity
			for i in 5:
				crowd.append({"x": 40.0 + r.randf() * 170.0, "y": 108.0 + r.randf() * 30.0, "robot": r.randf() < 0.4, "seed": r.randi() % 9000,
					"dir": 1 if r.randf() < 0.5 else -1, "ph": r.randf() * 6.0})


## Where you stand when you come in.
func entry() -> Vector2:
	return {"lecture": Vector2(240, 136), "vgm": Vector2(16, 120), "neuro": Vector2(128, 132), "comedy": Vector2(20, 136), "netcafe": Vector2(16, 136), "bodega": Vector2(240, 128),
		"luna": Vector2(26, 128), "mars": Vector2(26, 128)}[kind]


## The raked hall: row 0 is the front (lowest, narrowest), row 5 the back (highest, widest).
const ROWS := [0, 1, 2, 3, 4, 5]
const AISLE := Vector2(122, 134)   # the lit stairs down the middle
const SIDE_X := 224.0              # the side stairs and the exit start here


func row_y(row: int) -> float:
	return 76.0 + row * 12.0


func row_span(row: int) -> Vector2:
	var hw = 64.0 + row * 12.0
	return Vector2(128.0 - hw, minf(128.0 + hw, SIDE_X - 6.0))


func row_seats(row: int) -> Array:
	var sp = row_span(row)
	var out = []
	var x = sp.x + 5.0
	while x < sp.y - 4.0:
		if x < AISLE.x - 4.0 or x > AISLE.y + 4.0:
			out.append(x)
		x += 11.0
	return out


## A free seat (the nearest gap to the side stairs in the back rows).
func free_seat() -> Vector2:
	for row in [5, 4, 3, 2]:
		var seats = row_seats(row)
		seats.reverse()
		for sx in seats:
			var sy = row_y(row)
			if not crowd.any(func(c): return absf(c.x - sx) < 1 and absf(c.y - sy) < 1):
				return Vector2(sx, sy)
	return Vector2(SIDE_X - 12.0, row_y(5))


func slide_i() -> int:
	return clampi(int(t / (LECTURE_LEN / SLIDES.size())), 0, SLIDES.size() - 1)


func walkable(p: Vector2) -> bool:
	match kind:
		"vgm": return p.x >= 8 and p.x <= 248 and p.y >= 100 and p.y <= 140
		"neuro": return p.x >= 40 and p.x <= 248 and p.y >= 104 and p.y <= 140
		"netcafe": return (p.y >= 135 and p.y <= 142 and p.x >= 8 and p.x <= 248) or (p.x >= 8 and p.x <= 58 and p.y >= 104 and p.y <= 142)
		"bodega": return p.x >= 8 and p.x <= 248 and p.y >= 108 and p.y <= 140
		"luna", "mars": return p.x >= 14 and p.x <= 246 and p.y >= 104 and p.y <= 140
	return p.x >= 228 and p.x <= 248 and p.y >= 80 and p.y <= 140


func click(p: Vector2) -> Dictionary:
	match kind:
		"vgm":
			if p.x < 12 and p.y > 80:
				return {"to": Vector2(12, 120), "act": "rexit"}
			if tour != null and tour.phase != "done":
				return {"act": "tournext"}
			if absf(p.x - docent.x) < 8 and p.y >= docent.y - 24 and p.y <= docent.y + 2:
				return {"to": Vector2(docent.x - 12, docent.y + 6), "act": "docent"}
			for i in PAINTINGS.size():
				var pt = PAINTINGS[i]
				if absf(p.x - pt.x) < 15 and p.y >= 26 and p.y <= 66:
					return {"to": Vector2(pt.x, 104), "act": "painting", "i": i}
			return {"to": Vector2(clampf(p.x, 10, 246), clampf(p.y, 102, 140)), "act": ""}
		"neuro":
			return {"to": Vector2(clampf(p.x, 42, 246), clampf(p.y, 106, 140)), "act": ""}
		"comedy":
			if p.x < 24 and p.y > 90:
				return {"act": "rexit"}
			return {"act": "joke"}
		"netcafe":
			if p.x < 12 and p.y > 104:
				return {"to": Vector2(10, 138), "act": "rexit"}
			if p.x < 58 and p.y >= 56 and p.y < 104:
				return {"to": Vector2(34, 108), "act": "netdesk"}
			return {"to": Vector2(clampf(p.x, 10, 246), 138.0 if p.x > 58 else clampf(p.y, 106, 140)), "act": ""}
		"bodega":
			if p.x > 244 and p.y > 100:
				return {"to": Vector2(246, 128), "act": "rexit"}
			if absf(p.x - 76) < 9 and p.y >= 72 and p.y <= 100:
				return {"to": Vector2(80, 112), "act": "bcat"}
			if p.x < 66 and p.y >= 30 and p.y < 108:
				return {"to": Vector2(40, 112), "act": "mo"}
			if p.x > 186 and p.y >= 24 and p.y < 106:
				return {"to": Vector2(214, 112), "act": "fridge"}
			return {"to": Vector2(clampf(p.x, 10, 246), clampf(p.y, 110, 140)), "act": ""}
		"luna", "mars":
			if p.x < 22 and p.y > 70:
				return {"to": Vector2(18, 124), "act": "rexit"}
			if p.x >= 138 and p.x <= 162 and p.y >= 64 and p.y < 104:
				return {"to": Vector2(150, 106), "act": "branch"}
			if p.x > 206 and p.y >= 62 and p.y < 106:
				return {"to": Vector2(214, 108), "act": "spacedj"}
			if p.y < 58:
				return {"act": "skyview"}
			return {"to": Vector2(clampf(p.x, 16, 244), clampf(p.y, 106, 140)), "act": ""}
	if p.x > SIDE_X and p.y > 100:
		return {"act": "rexit"}
	return {"act": ""}


func _process(dt: float) -> void:
	tp += dt
	if visible:
		t += dt
		hearts_t = maxf(0.0, hearts_t - dt)
		if kind == "netcafe":
			for sh in shouts:
				sh.life -= dt; sh.y -= 6.0 * dt
			shouts = shouts.filter(func(sh): return sh.life > 0)
			if randf() < dt * 0.6:
				var occ = crowd.filter(func(c): return c.occ)
				if not occ.is_empty():
					var c = occ.pick_random()
					var line = NET_LINES[int(c.game)].pick_random() if randf() < 0.7 else NET_SHOUTS.pick_random()
					shouts.append({"x": clampf(c.x, 80.0, 236.0), "y": c.y - 26.0, "s": line, "life": 2.6, "game": int(c.game)})
		if kind == "comedy":
			bt += dt
			if bi < show.size() and bt > float(show[bi][2]) * 2.2:
				advance()  # nobody clicked: the comic carries on by themselves
			react_t -= dt
			for l in laughs:
				l.life -= dt; l.y -= 8.0 * dt
			laughs = laughs.filter(func(l): return l.life > 0)
		if kind == "vgm" and tour != null:
			_tour_tick(dt)
		if kind == "vgm":
			for c in crowd:
				c.x += c.dir * 3.0 * dt * (1.0 if fmod(tp + c.seed, 8.0) < 3.0 else 0.0)
				if c.x < 14 or c.x > 242:
					c.dir = -c.dir
		if kind == "luna" or kind == "mars":
			for c in crowd:
				c.x += c.dir * 5.0 * dt
				if c.x < 30 or c.x > 200:
					c.dir = -c.dir
	queue_redraw()


func _draw() -> void:
	match kind:
		"lecture": _lecture()
		"vgm":
			_gallery()
			_gallery_chat()
		"neuro": _lobby()
		"comedy": _comedy()
		"netcafe": _netcafe()
		"bodega": _bodega()
		"luna", "mars": _dome()
	screen_fx(0.3)


# ---------- drawing: the lecture hall ----------
func _lecture() -> void:
	# a dark raked auditorium seen from the back row, the stage and screen far below at the front
	R(0, 0, 256, 144, C("#140f1a"))
	R(0, 0, 256, 66, C("#221a2a"))
	for x in range(0, 256, 32):
		R(x, 0, 2, 66, C("#2c2236"))
	# acoustic panels angling in along the side walls
	for k in 5:
		R(4 + k * 3, 10 + k * 8, 10, 6, C("#2e2440")); R(242 - k * 3, 10 + k * 8, 10, 6, C("#2e2440"))
	R(40, 52, 176, 14, C("#3a2a1e")); R(40, 52, 176, 1, C("#6a4a30")); R(40, 65, 176, 2, C("#1a120c"))  # the stage
	# the projection screen with the current slide, and the projector beam from behind you
	R(70, 4, 116, 46, C("#0a0a10")); R(72, 6, 112, 42, C("#e8e4dc"))
	_slide(SLIDES[slide_i()][0], Rect2(74, 8, 108, 38))
	draw_colored_polygon(PackedVector2Array([Vector2(124, 144), Vector2(132, 144), Vector2(184, 48), Vector2(72, 48)]), Color(1, 1, 0.9, 0.035))
	# the professor at the podium, gesturing
	var g = 1.0 if int(tp * 1.5) % 3 == 0 else 0.0
	person({"kind": "human", "spr": 1, "pp": 1, "face": 0}, 54, 64 - g)
	R(46, 56, 16, 10, C("#4a3424")); R(48, 58, 12, 1, C("#c8a040"))
	draw_circle(Vector2(54, 55), 1.0, C("#ff4a4a") if int(tp * 2) % 2 else C("#5a1a1a"))
	var you = pl.get("seat_pos", Vector2(-99, -99))
	# the tiers, front to back: each row sits on its own step, higher than the one in front
	for row in ROWS:
		var y = row_y(row)
		var sp = row_span(row)
		var top = y - 10.0
		# the tread, the lit nosing on its edge and the drop to the row in front
		R(sp.x - 4, top, sp.y - sp.x + 8, 12, C("#2a1c26").lerp(C("#3a2632"), row / 6.0))
		R(sp.x - 4, y + 1, sp.y - sp.x + 8, 1, C("#8a5a6a"))
		R(sp.x - 4, y + 2, sp.y - sp.x + 8, 1, C("#0c080e"))
		# the stairs down the middle: a step per tread with LED strips on each edge
		R(AISLE.x, top, AISLE.y - AISLE.x, 12, C("#3a3040"))
		for st in 2:
			var sy = top + 5 + st * 6
			R(AISLE.x, sy, AISLE.y - AISLE.x, 1, C("#5a4a5a")); R(AISLE.x, sy + 1, AISLE.y - AISLE.x, 1, C("#1a141e"))
			for dx in [1, 5, 9]:
				Rf(AISLE.x + dx, sy, 1, 1, C("#ffd27a"))
		# the students' backs, then the seat backs in front of them, and you among them
		for c in crowd:
			if absf(c.y - y) < 1:
				var nod = 1.0 if fmod(tp * 0.7 + c.seed, 9.0) < 0.4 else 0.0
				people_char(int(c.pp), 1, 0, c.x, c.y + 0 + nod)
		if absf(you.y - y) < 1:
			hero(pl, you.x, you.y, 1)
		for sx in row_seats(row):
			# a tall padded seat back: only heads and shoulders show above it
			R(sx - 5, y - 7, 10, 9, C("#7a1a2a")); R(sx - 4, y - 8, 8, 1, C("#a83040")); R(sx - 5, y - 7, 10, 1, C("#a83040"))
			R(sx + 4, y - 7, 1, 9, C("#4a0e18")); R(sx - 5, y - 7, 1, 9, C("#5a1220")); R(sx - 1, y - 5, 2, 5, C("#6a1424"))
	# the side stairs running down to the stage, with a handrail and step lights
	draw_colored_polygon(PackedVector2Array([Vector2(SIDE_X, 66), Vector2(244, 66), Vector2(256, 144), Vector2(SIDE_X - 4, 144)]), C("#2e2434"))
	for k in 13:
		var sy = 68.0 + k * 6.0
		var x0 = SIDE_X - k * 0.3
		R(x0, sy, 244 - x0 + k * 0.9, 1, C("#4a3a50")); R(x0, sy + 1, 244 - x0 + k * 0.9, 1, C("#140e18"))
		Rf(x0 + 2, sy, 1, 1, C("#ffd27a"))
	draw_line(Vector2(SIDE_X - 2, 60), Vector2(SIDE_X - 6, 140), C("#c8a040"), 1.0)
	for k in 5:
		R(SIDE_X - 3 - k * 0.8, 64 + k * 18, 1, 6, C("#8a6a30"))
	R(238, 118, 18, 26, C("#0e0a12")); R(240, 120, 14, 24, C("#1e2a22"))
	text(247, 115, "EXIT", 3, C("#5dff9a"), true)
	glow(247, 113, 8, C("#5dff9a"), 0.2)


## The pictures on the lecture slides.
func _slide(id: String, r: Rect2) -> void:
	var B = func(x, y, w, h, c): draw_rect(Rect2(r.position.x + x, r.position.y + y, w, h), C(c) if c is String else c)
	match id:
		"sweelinck":
			B.call(0, 0, r.size.x, r.size.y, "#3a2a1e")
			for i in 13:
				var hh = 12 + absf(6 - i) * 2.5
				B.call(14 + i * 6, r.size.y - 6 - hh, 4, hh, "#c8b070")
			B.call(10, r.size.y - 7, 88, 4, "#5a3a20")
		"nightwatch":
			B.call(0, 0, r.size.x, r.size.y, "#1a140c")
			for i in 7:
				B.call(10 + i * 13, 16 + (i % 2) * 3, 6, 18, ["#3a2a1a", "#c8a050", "#2a2a2a", "#e8c870"][i % 4])
				B.call(11 + i * 13, 12 + (i % 2) * 3, 4, 4, "#d8a878")
			B.call(52, 18, 6, 18, "#f0e0a0")
		"press":
			B.call(0, 0, r.size.x, r.size.y, "#f0e8d4")
			for k in 5:
				B.call(8, 8 + k * 6, 92, 1, "#2a2a2a")
				for n in 6:
					B.call(14 + n * 14 + k * 2, 6 + k * 6, 2, 2, "#141414")
		"concertgebouw":
			B.call(0, 0, r.size.x, r.size.y, "#8ab8e8")
			B.call(14, 14, 80, 26, "#c8a070"); B.call(30, 6, 48, 10, "#b08860")
			for k in 6:
				B.call(18 + k * 13, 20, 4, 18, "#e8d8b0")
			B.call(50, 8, 8, 4, "#ffd24f")
		"sunflowers":
			B.call(0, 0, r.size.x, r.size.y, "#e8c450")
			for k in 5:
				var cx = 30 + k * 12
				var cy = 14 + (k % 2) * 6
				draw_circle(r.position + Vector2(cx, cy), 5, C("#f0a020")); draw_circle(r.position + Vector2(cx, cy), 2.2, C("#6a3a10"))
			B.call(40, 26, 26, 14, "#e0b040"); B.call(40, 31, 26, 2, "#3a5ab8")
		"provo":
			B.call(0, 0, r.size.x, r.size.y, "#f4f1e8")
			for k in 3:
				draw_circle(r.position + Vector2(26 + k * 28, 30), 6, C("#e8e4dc")); draw_arc(r.position + Vector2(26 + k * 28, 30), 6, 0, TAU, 16, C("#2a2a2a"), 1.0)
				B.call(26 + k * 28, 22, 10, 2, "#2a2a2a")
			B.call(30, 8, 50, 6, "#ff4fd8")
		"paradiso":
			B.call(0, 0, r.size.x, r.size.y, "#2a1a3a")
			B.call(30, 8, 48, 34, "#4a3a5a"); B.call(46, 4, 16, 6, "#4a3a5a")
			draw_circle(r.position + Vector2(54, 18), 6, C("#ff4fd8")); draw_circle(r.position + Vector2(54, 18), 3, C("#4ff3ff"))
		"ade":
			B.call(0, 0, r.size.x, r.size.y, "#0a0a14")
			for k in 8:
				draw_line(r.position + Vector2(54, 4), r.position + Vector2(4 + k * 14, r.size.y), Color(["#ff4fd8", "#4ff3ff", "#c6ff4f"][k % 3]), 1.0)
			for k in 12:
				B.call(4 + k * 9, r.size.y - 8, 6, 8, "#1a1a24")
		"shops":
			B.call(0, 0, r.size.x, r.size.y, "#6a3a2a")
			B.call(20, 10, 68, 30, "#2a3446"); B.call(24, 14, 30, 22, "#c8d0dc")
			for k in 5:
				B.call(26 + k * 5, 26, 4, 8, ["#ff4fd8", "#4ff3ff", "#ffd24f", "#c6ff4f", "#ff8a3d"][k])
		"neuro":
			B.call(0, 0, r.size.x, r.size.y, "#1a2a4a")
			B.call(44, 4, 20, 36, "#4ff3ff"); B.call(46, 6, 16, 32, "#9fefff")
			for k in 6:
				B.call(46, 10 + k * 5, 16, 1, "#1a2a4a")
		"canal":
			B.call(0, 0, r.size.x, 20, "#6ab0e0"); B.call(0, 20, r.size.x, r.size.y - 20, "#2a5a7a")
			for k in 8:
				B.call(k * 14, 6 + k % 3 * 2, 12, 14 - k % 3 * 2, ["#6a3a2a", "#8a5a3a", "#4a3a5a"][k % 3])
		_:
			B.call(0, 0, r.size.x, r.size.y, "#141018")
			text(r.position.x + r.size.x / 2.0, r.position.y + r.size.y / 2.0 + 3, "?", 10, C("#ffd24f"))


# ---------- drawing: the Van Gogh Museum gallery ----------
func _gallery() -> void:
	R(0, 0, 256, 100, C("#e8e2d6")); R(0, 96, 256, 4, C("#c8c0b0"))
	R(0, 100, 256, 44, C("#9a8a72"))
	for x in range(0, 256, 16):
		R(x, 100, 1, 44, C("#8a7a64"))
	R(0, 0, 256, 6, C("#d0c8b8"))
	for pt in PAINTINGS:
		var sz = psize(pt.id)
		var w = sz.x
		var h = sz.y
		var x = pt.x - w / 2.0
		var y = 44.0 - h / 2.0
		R(x - 3, y - 3, w + 6, h + 6, C("#8a6a30")); R(x - 2, y - 2, w + 4, h + 4, C("#c8a040"))
		painting(pt.id, Rect2(x, y, w, h), 1)
		R(pt.x - 4, y + h + 6, 8, 3, C("#f4f1e8"))
	R(0, 70, 8, 30, C("#3a3a40")); text(5, 66, "EXIT", 3, C("#5dff9a"), true)
	# the hologram Vincent in the corner, and visitors strolling between the paintings
	var hv = 0.5 + 0.5 * sin(tp * 3.0)
	Rf(244, 84, 8, 14, Color(0.4, 0.9, 1.0, 0.25 + hv * 0.15)); Rf(245, 80, 6, 5, Color(1.0, 0.7, 0.3, 0.35))
	var items = []
	for c in crowd:
		items.append([c.y, func(): person({"kind": "human", "spr": 1, "pp": c.pp, "face": 1 if fmod(tp + c.seed, 8.0) >= 3.0 else (3 if c.dir > 0 else 2), "moving": fmod(tp + c.seed, 8.0) < 3.0, "walk": tp}, c.x, c.y)])
	items.append([132.0, func(): robo(55, 128, 132, 1, false, false, {"H": "#2a2a36", "E": "#ffd24f", "L": "#ffd24f"})])
	# Anouk the guide: navy blazer, a red lanyard, and a little pointer when she's talking
	items.append([docent.y, func():
		var talking = tour != null and tour.phase == "talk"
		folk(8080, docent.x, docent.y, -1 if talking else 1, false, false, {"S": "#e8e4dc", "J": "#1a2a5a", "A": "#e8e4dc", "K": "#c8862a", "P": "#1a2a5a"})
		R(docent.x - 1, docent.y - 13, 2, 3, C("#c8102e"))
		if talking:
			draw_line(Vector2(docent.x - 6, docent.y - 12), Vector2(docent.x - 14, docent.y - 22 - sin(tp * 2.0) * 2.0), C("#c8c8d0"), 1.0)
		if tour == null:
			text(docent.x, docent.y - 26, "TOURS", 2, C("#1a2a5a"))])
	for g in group:
		items.append([g.y, func(): folk(int(g.seed), g.x, g.y, -1 if (tour != null and tour.phase == "talk") else 1, false, tour != null and tour.phase == "talk")])
	if pl.walk_on:
		items.append([pl.pos.y, func(): hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 1)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()


## How big each painting hangs on the wall (in world pixels).
static func psize(id: String) -> Vector2:
	if id in ["selfportrait", "sunflowers"]:
		return Vector2(20, 26)
	if id in ["crows", "starry", "rhone"]:
		return Vector2(30, 20)
	return Vector2(26, 20)


static var _ptex := {}


## The painting rendered once into a texture of gw x gh cells (cached).
static func paint_tex(id: String, gw: int, gh: int) -> ImageTexture:
	var key = "%s_%d_%d" % [id, gw, gh]
	if _ptex.has(key):
		return _ptex[key]
	var img = Image.create(gw, gh, false, Image.FORMAT_RGBA8)
	for gy in gh:
		for gx in gw:
			img.set_pixel(gx, gy, paint_px(id, (gx + 0.5) / gw, (gy + 0.5) / gh, gx, gy))
	var t = ImageTexture.create_from_image(img)
	_ptex[key] = t
	return t


## The visitors' chatter during the tour, in little speech labels.
func _gallery_chat() -> void:
	for c in chat:
		var a = clampf(c.life, 0.0, 1.0)
		R(c.x - 1 - c.s.length() * 1.1, c.y - 3, c.s.length() * 2.2 + 2, 5, Color(1, 1, 1, 0.75 * a))
		text(c.x, c.y, c.s, 2, Color(0.16, 0.16, 0.2, a))


## A pixel version of one of the paintings in rect r, one cell per world pixel on the wall.
func painting(id: String, r: Rect2, _cell: int) -> void:
	draw_texture_rect(paint_tex(id, int(r.size.x), int(r.size.y)), r, false)


## Brushwork: noise that stays constant along strokes running at angle a (dashes ~len cells long).
static func _stroke(gx: int, gy: int, a: float, len := 3.0) -> float:
	var ca = cos(a)
	var sa = sin(a)
	var along = gx * ca + gy * sa
	var across = -gx * sa + gy * ca
	return _n(int(floor(along / len)) + 4000, int(floor(across)) + 4000)


static func _n(x: int, y: int) -> float:
	var h = (x * 374761393 + y * 668265263) & 0x7fffffff
	h = (h ^ (h >> 13)) * 1274126177 & 0x7fffffff
	return float(h % 1000) / 1000.0


static func _seg(u: float, v: float, a: Vector2, b: Vector2) -> float:
	var p = Vector2(u, v)
	var ab = b - a
	var k = clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * k)


## The colour of the painting at (u, v) in 0..1, with a little brushwork noise per cell.
static func paint_px(id: String, u: float, v: float, gx: int, gy: int) -> Color:
	var n = _n(gx, gy)
	var stroke = _n(gx / 2, gy) * 0.12 - 0.06
	var c = Color.BLACK
	match id:
		"starry":
			return _starry(u, v, gx, gy)
		"rhone":
			return _rhone(u, v, gx, gy)
		"sunflowers":
			c = Color("#e8c450") if v < 0.68 else Color("#c8963a")
			if absf(u - 0.5) < 0.15 - (0.0 if v > 0.62 else 0.06) and v > 0.55 and v < 0.9:
				c = Color("#e0b040") if absf(v - 0.7) > 0.03 else Color("#3a5ab8")
			for f in [[0.3, 0.26], [0.45, 0.17], [0.6, 0.22], [0.37, 0.4], [0.63, 0.41], [0.5, 0.31], [0.74, 0.3], [0.25, 0.47], [0.52, 0.48]]:
				var d = Vector2(u - f[0], (v - f[1]) * 1.2).length()
				if d < 0.03:
					c = Color("#6a3a10")
				elif d < 0.075:
					var a = atan2(v - f[1], u - f[0])
					c = Color("#f0a020") if int(a * 5.0) % 2 == 0 else Color("#ffcc33")
		"almond":
			c = Color("#6ab8c8").lerp(Color("#8ad0d8"), _n(gx / 3, gy / 3))
			var segs = [[Vector2(0.0, 0.85), Vector2(0.35, 0.55)], [Vector2(0.35, 0.55), Vector2(0.75, 0.2)], [Vector2(0.35, 0.55), Vector2(0.2, 0.15)],
				[Vector2(0.55, 0.38), Vector2(0.95, 0.55)], [Vector2(0.75, 0.2), Vector2(1.0, 0.05)], [Vector2(0.2, 0.15), Vector2(0.08, 0.0)]]
			for s in segs:
				if _seg(u, v, s[0], s[1]) < 0.022:
					c = Color("#4a3a2a")
			for b in [[0.3, 0.5], [0.45, 0.45], [0.6, 0.32], [0.72, 0.24], [0.22, 0.2], [0.15, 0.08], [0.8, 0.48], [0.9, 0.52], [0.5, 0.42], [0.85, 0.12], [0.27, 0.3]]:
				var d2 = Vector2(u - b[0], v - b[1]).length()
				if d2 < 0.018:
					c = Color("#e8a0a8")
				elif d2 < 0.045:
					c = Color("#f4f0e8")
		"crows":
			if v < 0.45:
				c = Color("#1a3a8a")
				if sin(u * 14.0 + v * 26.0 + n) > 0.55:
					c = Color("#3a6ac8")
				if Vector2((u - 0.3) * 0.7, v - 0.15).length() < 0.06 or Vector2((u - 0.75) * 0.7, v - 0.2).length() < 0.05:
					c = Color("#c8d8e8")
				for cr in [[0.2, 0.32], [0.4, 0.25], [0.55, 0.35], [0.68, 0.28], [0.85, 0.38], [0.3, 0.4]]:
					if absf(v - cr[1] - absf(u - cr[0]) * 0.8) < 0.02 and absf(u - cr[0]) < 0.035:
						c = Color("#0a0a10")
			else:
				c = Color("#e0b030") if n > 0.3 else Color("#c8941e")
				var off = (v - 0.45) * 0.7
				if absf(u - 0.5 + off * 0.2) < 0.03 + off * 0.18:
					c = Color("#a04a2a")
				if absf(u - 0.12 - off * 0.3) < 0.02 + off * 0.06 or absf(u - 0.9 + off * 0.2) < 0.02 + off * 0.06:
					c = Color("#3a8a3a")
		"bedroom":
			c = Color("#6a8ac8") if v < 0.55 else Color("#a07a50")
			if v >= 0.55 and int(v * 30.0) % 3 == 0:
				c = Color("#8a6a40")
			if u > 0.42 and u < 0.55 and v > 0.12 and v < 0.38:
				c = Color("#7ab8a0")
			if u > 0.56 and u < 0.98 and v > 0.42 and v < 0.88 - (u - 0.56) * 0.3:
				c = Color("#e0b040") if (u < 0.6 or v < 0.47) else Color("#c83a3a")
			if u > 0.62 and u < 0.8 and v > 0.4 and v < 0.48:
				c = Color("#f4f1e8")
			if (u > 0.08 and u < 0.22 and v > 0.58 and v < 0.85) or (u > 0.38 and u < 0.5 and v > 0.6 and v < 0.82):
				c = Color("#e0b040") if int(u * 40.0) % 3 != 0 else Color("#a07020")
			if u > 0.68 and u < 0.82 and v > 0.12 and v < 0.28:
				c = Color("#c8a060")
		"potato":
			c = Color("#2a2418").lerp(Color("#3a3020"), n * 0.5)
			var lamp = Vector2(u - 0.5, v - 0.14).length()
			c = c.lerp(Color("#e8c060"), clampf(0.18 - lamp, 0.0, 0.18) * 4.0)
			if v > 0.6 and v < 0.76:
				c = Color("#4a3a20")
			for hd in [0.15, 0.33, 0.5, 0.68, 0.85]:
				if Vector2(u - hd, (v - 0.4) * 0.8).length() < 0.06:
					c = Color("#7a7040") if v < 0.4 else Color("#5a5a2a")
				if absf(u - hd) < 0.08 and v > 0.46 and v < 0.62:
					c = Color("#2a3a2a")
			if Vector2(u - 0.5, (v - 0.64) * 2.0).length() < 0.06:
				c = Color("#b8a060")
		"selfportrait":
			var rad = Vector2(u - 0.5, v - 0.5)
			c = Color("#3a5aa8") if int(atan2(rad.y, rad.x) * 8.0 + rad.length() * 20.0) % 2 == 0 else Color("#6a8ad8")
			var face = Vector2((u - 0.5) / 0.2, (v - 0.52) / 0.28).length()
			if face < 1.0:
				c = Color("#d89a5a") if n > 0.25 else Color("#7aa060")
				if v > 0.62:
					c = Color("#c85a2a") if n > 0.3 else Color("#e08a3a")
				if absf(v - 0.46) < 0.025 and absf(absf(u - 0.5) - 0.08) < 0.03:
					c = Color("#2a3a5a")
			if v > 0.16 and v < 0.32 and absf(u - 0.5) < (0.3 if v > 0.27 else 0.18):
				c = Color("#5a5a60")
			if v > 0.8 and absf(u - 0.5) < 0.42:
				c = Color("#2a3a6a")
	return c.lightened(stroke) if stroke > 0 else c.darkened(-stroke)


## The Starry Night: swirling sky, eleven haloed stars, a crescent moon, the cypress, the village.
static func _starry(u: float, v: float, gx: int, gy: int) -> Color:
	var x = u * 1.5  # the canvas is wider than tall
	# the cypress: a dark flame rising from the bottom left to the top
	var cyw = 0.035 + (v - 0.05) * 0.09 + sin(v * 47.0 + x * 9.0) * 0.012
	var cyx = 0.2 + sin(v * 13.0) * 0.015
	if v > 0.05 and absf(x - cyx) < cyw * (1.0 if v > 0.25 else v / 0.25):
		var a = PI * 0.5 + sin(v * 30.0 + x * 20.0) * 0.6
		var s = _stroke(gx, gy, a, 2.5)
		return [Color("#0e1a12"), Color("#1e3420"), Color("#3a4a26"), Color("#5a4a1e")][int(s * 3.99)]
	# the village under the hills, with its pointed church spire and lit windows
	var hill = 0.62 + sin(x * 5.0) * 0.03 + sin(x * 11.0 + 1.0) * 0.015
	if v > hill:
		if v > 0.72 and x > 0.35:
			var hx = int(x * 40.0)
			var roof = 0.74 + _n(hx, 7) * 0.05
			if absf(x - 0.78) < 0.012 and v > 0.6:
				return Color("#1a2238")
			if v > roof:
				if _n(gx, gy) > 0.94 and v > roof + 0.025:
					return Color("#f0c838")
				return [Color("#2a3a5a"), Color("#4a5a7a"), Color("#3a4a6a"), Color("#6a6a5a")][int(_n(hx, 3) * 3.99)]
			if absf(v - roof) < 0.012:
				return Color("#1a2238")
		var sh = _stroke(gx, gy, 0.15 + sin(x * 8.0) * 0.3, 3.0)
		return [Color("#1a2a5a"), Color("#2a3e7a"), Color("#3a5a8a"), Color("#203860")][int(sh * 3.99)]
	# the moon, top right: an orange crescent in a yellow halo
	var dm = Vector2(x - 1.32, v - 0.14).length()
	if dm < 0.06:
		if Vector2(x - 1.345, v - 0.125).length() < 0.045:
			return Color("#f8e080")
		return Color("#f0a020")
	# stars with rings of light
	for st in [[0.12, 0.1], [0.42, 0.12], [0.6, 0.06], [0.75, 0.22], [0.92, 0.1], [1.05, 0.3], [1.18, 0.4], [0.88, 0.42], [0.45, 0.4], [0.3, 0.3], [1.38, 0.38]]:
		var d = Vector2(x - st[0], v - st[1]).length()
		if d < 0.022:
			return Color("#fdf6c0")
		if d < 0.04:
			return Color("#f0d040")
		if d < 0.06 and _n(gx, gy) > 0.35:
			return Color("#c8d888") if _n(gx + 9, gy) > 0.5 else Color("#7ab0c8")
	if dm < 0.1 and _n(gx, gy) > 0.3:
		return Color("#e8d870")
	# the great swirl in the middle of the sky and the rolling bands around it
	var sw = Vector2(x - 0.72, (v - 0.3) * 1.3)
	var dsw = sw.length()
	var a2 = 0.2 + sin(x * 6.0 + v * 4.0) * 0.5
	var band = sin(v * 26.0 + sin(x * 5.0) * 2.0)
	if dsw < 0.2:
		a2 = atan2(sw.y, sw.x) + PI * 0.5
		band = sin(dsw * 70.0)
	var sv = _stroke(gx, gy, a2, 3.0)
	if band > 0.55 and dsw < 0.24:
		return Color("#c8d8a0") if sv > 0.5 else Color("#e8e0a0")
	if band > 0.4:
		return Color("#6a98d0") if sv > 0.4 else Color("#8ab8e0")
	return [Color("#14245a"), Color("#1e3a80"), Color("#2a4c98"), Color("#3a64b0")][int(sv * 3.99)]


const LAMPS := [0.3, 0.38, 0.47, 0.53, 0.6, 0.66, 0.74, 0.8, 0.9, 1.0, 1.12, 1.28]


## Starry Night Over the Rhone: the Big Dipper over Arles, the town's gas lamps along the far bank,
## their reflections breaking up in the river, two boats moored at the left and a couple on the shore.
static func _rhone(u: float, v: float, gx: int, gy: int) -> Color:
	var x = u * 1.5
	var bank = 0.47 + u * 0.05 + sin(u * 9.0) * 0.008   # the far shore, a little lower on the right
	var near = 0.84 - (1.0 - u) * 0.07                    # the near bank, rising towards the left
	if v < bank - 0.06:
		# the stars of the Big Dipper, haloed in white, yellow and green rings
		for st in [[0.52, 0.2], [0.63, 0.13], [0.74, 0.15], [0.84, 0.21], [0.88, 0.33], [1.02, 0.36], [1.05, 0.24]]:
			var d = Vector2(x - st[0], (v - st[1]) * 1.1).length()
			if d < 0.013:
				return Color("#ffffff")
			if d < 0.026:
				return Color("#fff0a0")
			if d < 0.04:
				return Color("#e8c848") if _n(gx, gy) > 0.4 else Color("#c8e0a0")
			if d < 0.05 and _n(gx + 3, gy) > 0.55:
				return Color("#9ac8b8")
		for st in [[0.12, 0.08], [0.24, 0.22], [0.36, 0.1], [1.25, 0.08], [1.38, 0.22], [1.2, 0.3], [0.34, 0.33]]:
			var d2 = Vector2(x - st[0], v - st[1]).length()
			if d2 < 0.01:
				return Color("#f4f8e0")
			if d2 < 0.02 and _n(gx, gy) > 0.5:
				return Color("#c8e0a0")
		# the sky: curving bands of strokes, deep blue up top, glowing teal near the town
		var a = 0.15 + sin(x * 3.0 + v * 6.0) * 0.35
		var sv = _stroke(gx, gy, a, 3.5)
		var h = clampf(v / (bank - 0.06), 0.0, 1.0)
		var cols = [Color("#0c1c4a"), Color("#16306a"), Color("#1e4a88"), Color("#2a6a98")]
		var low = [Color("#1e4a7a"), Color("#2a6a8a"), Color("#3a8a98"), Color("#5aa0a0")]
		var ci = int(sv * 3.99)
		return cols[ci].lerp(low[ci], h * h)
	if v < bank:
		# the town on the far bank: roofs, a church tower, lit windows, and the row of gas lamps
		var hx = int(x * 34.0)
		var roof = bank - 0.025 - _n(hx, 11) * 0.025
		if absf(x - 0.42) < 0.012:
			roof = bank - 0.07
		var lamp = -1.0
		for l in LAMPS:
			if absf(x - l) < 0.015:
				lamp = l
		if lamp >= 0 and v > bank - 0.03:
			return Color("#fff2a0") if absf(x - lamp) < 0.006 else Color("#f8a830")
		if v < roof:
			return Color("#2a6a8a") if _n(gx, gy) > 0.5 else Color("#1e4a7a")
		if _n(gx * 3, gy * 5) > 0.9:
			return Color("#f0b040")
		return Color("#141c34") if _n(hx, 5) > 0.5 else Color("#22284a")
	if v < near:
		# two boats moored at the lower left: tapered hulls with a painted stripe, and their masts
		for bt in [[0.15, "#3a6ac0", "#e8e4d0"], [0.38, "#e8dca0", "#3a6ac0"]]:
			var bx = x - bt[0]
			var by = v - (near - 0.045)
			if by > -0.03 and by < 0.025 and absf(bx) < 0.11 - (by + 0.03) * 1.1:
				return Color(bt[2]) if absf(by + 0.012) < 0.006 else Color(bt[1])
			if absf(bx + 0.02) < 0.005 and by < -0.03 and by > -0.17:
				return Color("#4a3a2a")
		# the reflections: broken, wobbling columns of gold under every lamp, fading with depth
		var depth = (v - bank) / (near - bank)
		for l in LAMPS:
			var wob = sin(v * 90.0 + l * 20.0) * 0.008 + sin(v * 37.0) * 0.006
			var wdt = 0.02 - depth * 0.012
			if absf(x + wob - l) < wdt and _n(int(v * 80.0), int(l * 100.0)) > 0.22 + depth * 0.35:
				var tone = _n(gx, gy)
				if tone > 0.75 and depth < 0.5:
					return Color("#fff0a0")
				return Color("#f8b830") if tone > 0.35 else Color("#e07a20")
		# the river: dark blue water in short horizontal dabs, lighter around the reflections
		var sw = _stroke(gx, gy, 0.0 + sin(x * 8.0 + v * 20.0) * 0.08, 3.0)
		var water = [Color("#0a1a44"), Color("#12286a"), Color("#1a3a86"), Color("#26509e")][int(sw * 3.99)]
		for l in LAMPS:
			if absf(x - l) < 0.05:
				water = water.lightened(0.12 * (1.0 - absf(x - l) / 0.05))
		return water
	# the near bank, and the couple walking arm in arm on the right
	var cx = 1.16
	for pr in [[cx - 0.035, "#1e2440", "#2a2a3a"], [cx + 0.03, "#e8d8a0", "#c87a3a"]]:
		var px = x - pr[0]
		var py = v - 0.86
		if Vector2(px, py * 0.8).length() < 0.022:
			return Color("#e8c8a0") if py > -0.006 else Color(pr[2])
		if py > 0.02 and py < 0.14 and absf(px) < 0.02 + (py - 0.02) * 0.18:
			return Color(pr[1]) if _n(gx, gy) > 0.2 else Color(pr[1]).darkened(0.25)
	if absf(x - cx) < 0.02 and v > 0.9 and v < 0.93:
		return Color("#1e2440")
	var sb = _stroke(gx, gy, -0.5, 3.0)
	var shade = [Color("#4a7a7a"), Color("#6a9a8a"), Color("#8ab098"), Color("#c8b878")][int(sb * 3.99)]
	return shade.darkened(0.15) if v < near + 0.02 else shade


# ---------- drawing: Canal.net ----------
const NET_SHOUTS := ["GG!", "NOOO", "lag!!", "1v1 me", "brb", "EZ", "wp", "LET'S GO", "afk"]
## What gamers say about the game on their screen (racing, shooter, space, fantasy, chat).
const NET_LINES := [
	["Drift!", "Who put a wall there?", "Pit stop!", "New lap record!", "Nitro, NOW"],
	["Headshot!", "Who camps there?!", "Reloading...", "Cover me!", "Nice shot"],
	["Boss incoming!", "Shields down!", "Warp drive go!", "Asteroids!!", "One more wave"],
	["Need a healer!", "LOOT!", "Dragon!!", "Level up!", "Who pulled that?"],
	["lol", "brb, coffee", "typing...", "mods??", "my ping!"],
]
var shouts: Array = []


func _netcafe() -> void:
	var NC = load("res://scripts/netcafe.gd")
	var N = NC.N()
	var lvl = int(N.net)  # 0 copper .. 3 neural mesh: shows on the rack and the ceiling cables
	var hue = fmod(tp * 0.08, 1.0)
	# ---- the back wall: dark acoustic panels, an RGB strip, the neon sign ----
	R(0, 0, 256, 144, C("#0a0d18"))
	R(0, 0, 256, 70, C("#121729"))
	for x in range(0, 256, 16):
		R(x, 22, 15, 46, C("#151b30"))
		R(x, 22, 15, 1, C("#1d2440"))
		R(x + 15, 22, 1, 46, C("#0b0e1a"))
	# the ceiling: a dark band with data cables (they pulse once the connection is fibre or better)
	R(0, 0, 256, 21, C("#080a14"))
	for k in 3:
		R(0, 15 + k * 2, 256, 1, C("#1a1e2e"))
	var pulse_c = [C("#ffb24f"), C("#5dff9a"), C("#4ff3ff"), C("#b48cff")][lvl]
	if lvl > 0:
		for k in 6 + lvl * 4:
			var px = fposmod(tp * (30.0 + lvl * 25.0) + k * 37.0, 300.0) - 20.0
			R(px, 15 + (k % 3) * 2, 3 + lvl, 1, pulse_c)
			glow(px, 16 + (k % 3) * 2, 3 + lvl, pulse_c, 0.18)
	# the RGB strip under the ceiling, cycling slowly through the colours
	for x in range(0, 256, 4):
		var c = Color.from_hsv(fmod(hue + x / 256.0, 1.0), 0.75, 1.0)
		R(x, 21, 4, 1, c)
	glow(128, 22, 120, Color.from_hsv(hue, 0.6, 1.0), 0.06)
	# the neon sign
	var flick = 0.85 + 0.15 * sin(tp * 11.0) * (1.0 if fmod(tp, 7.0) < 0.2 else 0.0)
	glow(112, 32, 44, C("#4ff3ff"), 0.22 * flick)
	text(112, 32, "CANAL.NET", 8, Color(0.78, 0.98, 1.0, flick), true, 0.0, C("#4ff3ff"))
	R(76, 37, 72, T, C("#ff4fd8"))
	text(112, 42, "GAMING · 24/7 · FIBRE" if lvl > 0 else "GAMING · 24/7", 2, C("#ff9ae8"), true)
	# framed game posters: a starship, a sword, a race car, a robot
	_poster(66, 47, 1)
	_poster(88, 47, 3)
	# the vending machines and the coffee machine stand against the wall, behind the back row
	_cafe_vend(110, 45, 0)
	_cafe_vend(128, 45, 1)
	_cafe_coffee(148, 45)
	# ---- the LED video wall: a live Starfall 7 match ----
	_videowall(Rect2(172, 24, 60, 38))
	# ---- the server rack: more lights, and new colours, with each connection upgrade ----
	R(237, 24, 16, 46, C("#05060a")); R(238, 25, 14, 44, C("#14161e"))
	for u in 7:
		var uy = 27 + u * 6
		R(239, uy, 12, 5, C("#1c1f2a")); R(239, uy, 12, 1, C("#2a2e3c"))
		for l in 2 + lvl:
			var on = sin(tp * (4.0 + l * 1.7) + u * 2.3 + l) > (0.3 - lvl * 0.15)
			R(240 + l * 2.5, uy + 2, 1, 1, pulse_c if on else C("#2a2e3a"))
	text(245, 72, ["DSL", "FIBRE", "QUANTUM", "NEURAL"][lvl], 1, pulse_c, true)
	glow(245, 46, 14, pulse_c, 0.12 + lvl * 0.05)
	# ---- the floor: polished, with the screens' glow reflected in it ----
	R(0, 70, 256, 74, C("#0d111e"))
	for y in range(72, 144, 6):
		R(0, y, 256, 1, C("#111628"))
	R(0, 70, 256, 2, C("#1c2236"))
	# ---- the counter: Kees (or your manager), the price board, the snack bar ----
	_cafe_counter(N, NC)
	# ---- the PCs: three tiered rows, back to front ----
	var per = maxi(1, int(ceil(int(N.pcs) / 3.0)))
	for row in 3:
		var base = 98.0 + row * 17.0
		var dim = [0.72, 0.86, 1.0][row]
		var desk = base - 14.0
		# the riser step under the back rows, with its own light strip
		if row < 2:
			R(62, base + 1, 192, 3, C("#151a2c").darkened(0.2 * (2 - row)))
			R(62, base + 1, 192, 1, Color.from_hsv(fmod(hue + 0.3 + row * 0.2, 1.0), 0.7, 0.55))
		var seats = []
		for c in crowd:
			if absf(c.y - base) < 1:
				seats.append(c)
		# monitors first (they face us), so the gamers' heads sit in front of them
		for c in seats:
			var mx = c.x
			var mw = 13.0
			R(mx - mw / 2.0 - 1, desk - 13, mw + 2, 11, C("#06070c"))
			_game_screen(int(c.game), Rect2(mx - mw / 2.0, desk - 12, mw, 9), c.ph if c.occ else -1.0)
			R(mx - 1, desk - 2, 2, 2, C("#2a2c38"))
			var sc = C("#4ff3ff") if c.occ else C("#1a2a4a")
			glow(mx, desk - 7, 11, sc, (0.22 if c.occ else 0.05) * dim)
			# a win: the screen flashes and the gamer throws an arm up
			if c.occ and fmod(tp * 0.3 + c.ph, 9.0) < 0.12:
				R(mx - mw / 2.0, desk - 12, mw, 9, Color(1, 1, 1, 0.45))
		# the desk: a long dark top with an RGB edge and glowing keyboards
		R(62, desk, 192, 3, C("#1e2232").darkened(1.0 - dim))
		R(62, desk + 3, 192, 1, Color.from_hsv(fmod(hue + row * 0.15, 1.0), 0.8, 0.9 * dim))
		for c in seats:
			for k in 4:
				R(c.x - 4 + k * 2, desk + 1, 2, 1, Color.from_hsv(fmod(hue * 3.0 + k * 0.12 + c.ph, 1.0), 0.7, 0.9 * dim) if c.occ else C("#2a2c38"))
		# the gamers from behind, and their chairs
		for c in seats:
			_gamer(c, desk, base, dim, N.chairs)
	if pl.walk_on:
		hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)
	for sh in shouts:
		_bubble(sh.x, sh.y, Settings.T(String(sh.s)), clampf(sh.life, 0.0, 1.0))
	# the way out
	R(0, 104, 10, 40, C("#05060c")); R(9, 104, 1, 40, C("#5dff9a"))
	text(6, 101, "EXIT", 2, C("#5dff9a"), true)


## A comic speech bubble with a little tail, for gamers' comments.
func _bubble(x: float, y: float, s: String, a: float) -> void:
	var w = s.length() * 2.25 + 4.0
	var bg = Color(1, 1, 1, 0.92 * a)
	var ink = Color(0.08, 0.08, 0.12, a)
	R(x - w / 2.0, y - 5, w, 7, bg)
	R(x - w / 2.0 + 1, y - 6, w - 2, 1, bg)
	R(x - w / 2.0 + 1, y + 2, w - 2, 1, bg)
	R(x - 1, y + 3, 3, 1, bg); R(x, y + 4, 2, 1, bg)
	text(x, y + 0.5, s, 2, ink, true, w - 2)


## A wall machine at the café: 0 the VOLT drinks machine, 1 the snack machine.
func _cafe_vend(x: float, y: float, kind: int) -> void:
	var body = C("#1a6ad0") if kind == 0 else C("#c8102e")
	R(x, y, 16, 27, C("#05060a")); R(x + 1, y + 1, 14, 25, body)
	R(x + 1, y + 1, 14, 4, body.lightened(0.25))
	text(x + 8, y + 4.2, "VOLT" if kind == 0 else "SNACK", 1, C("#ffffff"), true, 13)
	# the glass front with its rows of goods
	R(x + 2, y + 6, 9, 15, C("#0a1420"))
	for row in 4:
		for k in 3:
			var cc = [C("#c6ff4f"), C("#ff4fd8"), C("#4ff3ff"), C("#ffb24f"), C("#ffd24f")][(row + k + kind) % 5]
			if kind == 0:
				R(x + 3 + k * 3, y + 7 + row * 3.5, 2, 3, cc)
			else:
				R(x + 3 + k * 3, y + 8 + row * 3.5, 2, 2, cc)
				R(x + 3 + k * 3, y + 10 + row * 3.5, 2, 0.6, C("#9aa6b8"))
	glow(x + 6, y + 13, 8, C("#4ff3ff") if kind == 0 else C("#ffd24f"), 0.16)
	# keypad, coin slot and the pickup tray (a can drops now and then)
	R(x + 12, y + 7, 2, 6, C("#2a2e3a"))
	for k in 3:
		R(x + 12, y + 8 + k * 1.7, 2, 1, C("#c6ff4f") if fmod(tp + k + kind, 4.0) < 0.3 else C("#5a6070"))
	R(x + 2, y + 22, 12, 3, C("#05060a"))
	if fmod(tp * 0.2 + kind * 0.5, 1.0) < 0.06:
		R(x + 6, y + 22, 3, 2, C("#c6ff4f") if kind == 0 else C("#ff8a3d"))


## The espresso machine on its little counter: chrome, two cups and rising steam.
func _cafe_coffee(x: float, y: float) -> void:
	R(x - 1, y + 18, 18, 9, C("#2a1e14")); R(x - 1, y + 18, 18, 1, C("#4a3424"))
	R(x + 1, y + 4, 14, 14, C("#a8b0bc")); R(x + 1, y + 4, 14, 2, C("#d8e0ec"))
	R(x + 3, y + 7, 10, 3, C("#14161e")); R(x + 4, y + 8, 3, 1, C("#c6ff4f")); R(x + 8, y + 8, 2, 1, C("#ff3a3a"))
	R(x + 4, y + 11, 2, 3, C("#3a3e4a")); R(x + 10, y + 11, 2, 3, C("#3a3e4a"))
	R(x + 3, y + 15, 4, 3, C("#e8e4dc")); R(x + 9, y + 15, 4, 3, C("#e8e4dc"))
	R(x + 4, y + 15, 2, 1, C("#5a3418")); R(x + 10, y + 15, 2, 1, C("#5a3418"))
	for q in 3:
		var k = fmod(tp * 0.5 + q * 0.33, 1.0)
		R(x + 5 + sin(k * 6.0 + q) * 1.5 + (q % 2) * 6, y + 14 - k * 10.0, 1, 1, Color(1, 1, 1, 0.45 * (1.0 - k)))
	text(x + 8, y + 2.5, "KOFFIE", 1, C("#ffd27a"), true, 16)


## A framed game poster on the café wall (0 starship, 1 sword, 2 race car, 3 robot).
func _poster(x: float, y: float, kind: int) -> void:
	var bg = [C("#1a0a3a"), C("#3a0a14"), C("#0a2a3a"), C("#2a2a0a")][kind]
	R(x, y, 14, 18, C("#05060c")); R(x + 1, y + 1, 12, 16, bg)
	match kind:
		0:
			for k in 5:
				R(x + 2 + _h(k) * 10, y + 2 + _h(k + 7) * 8, 1, 1, C("#e8e4dc"))
			R(x + 5, y + 8, 4, 2, C("#c8d0dc")); R(x + 6, y + 6, 2, 2, C("#4ff3ff")); R(x + 4, y + 10, 1, 2, C("#ff8a3d")); R(x + 9, y + 10, 1, 2, C("#ff8a3d"))
		1:
			R(x + 6, y + 3, 2, 9, C("#d8dce8")); R(x + 4, y + 11, 6, 1, C("#ffd24f")); R(x + 6, y + 12, 2, 3, C("#8a5a2a"))
			glow(x + 7, y + 7, 5, C("#ff4a5a"), 0.2)
		2:
			R(x + 1, y + 11, 12, 6, C("#2a2a32")); R(x + 6, y + 11, 1, 6, C("#e8e4dc"))
			R(x + 3, y + 8, 8, 3, C("#ff3a3a")); R(x + 4, y + 7, 4, 1, C("#4ff3ff"))
		3:
			R(x + 4, y + 3, 6, 5, C("#a8b4c8")); R(x + 5, y + 5, 1, 1, C("#ff3a3a")); R(x + 8, y + 5, 1, 1, C("#ff3a3a"))
			R(x + 3, y + 8, 8, 6, C("#6a7488")); R(x + 1, y + 9, 2, 4, C("#6a7488")); R(x + 11, y + 9, 2, 4, C("#6a7488"))
	R(x + 1, y + 15, 12, 2, C("#05060c"))
	R(x + 2, y + 15.5, 10, 1, C("#e8e4dc"))


func _h(i: int) -> float:
	return fposmod(sin(i * 12.9898 + 4.1) * 43758.5453, 1.0)


## The LED wall: a top-down Starfall 7 match, team dots chasing a ball, and the score.
func _videowall(r: Rect2) -> void:
	var x = r.position.x
	var y = r.position.y
	R(x - 2, y - 2, r.size.x + 4, r.size.y + 4, C("#05060a"))
	R(x, y, r.size.x, r.size.y, C("#0a1a2a"))
	glow(x + r.size.x / 2.0, y + r.size.y / 2.0, 34, C("#4f8aff"), 0.18)
	# the arena
	var ax = x + 4
	var ay = y + 9
	var aw = r.size.x - 8
	var ah = r.size.y - 13
	R(ax, ay, aw, ah, C("#10304a"))
	R(ax + aw / 2.0, ay, 1, ah, C("#2a5a7a"))
	draw_arc(Vector2(ax + aw / 2.0, ay + ah / 2.0), 5, 0, TAU, 16, C("#2a5a7a"), 1.0)
	R(ax, ay + ah / 2.0 - 4, 1, 8, C("#ff4a5a")); R(ax + aw - 1, ay + ah / 2.0 - 4, 1, 8, C("#4ff3ff"))
	var bx = ax + aw / 2.0 + sin(tp * 0.9) * aw * 0.42
	var by = ay + ah / 2.0 + sin(tp * 1.7) * ah * 0.35
	for k in 3:
		var a = tp * (1.2 + k * 0.3) + k * 2.0
		R(bx - 6 + cos(a) * 5 - k * 3, by + sin(a) * 4, 2, 2, C("#ff4a5a"))
		R(bx + 4 + cos(a + 1.0) * 5 + k * 3, by + sin(a + 1.0) * 4, 2, 2, C("#4ff3ff"))
	R(bx, by, 1, 1, C("#ffffff"))
	glow(bx, by, 3, C("#ffffff"), 0.3)
	# the scoreboard and the match clock
	var score_a = int(tp / 23.0) % 15
	var score_b = int(tp / 29.0 + 3.0) % 13
	R(x, y, r.size.x, 8, C("#05060c"))
	text(x + 10, y + 5.5, "RED %d" % score_a, 1, C("#ff8a8a"), true)
	text(x + r.size.x - 10, y + 5.5, "%d CYN" % score_b, 1, C("#8af8ff"), true)
	text(x + r.size.x / 2.0, y + 5.5, "LIVE", 1, C("#ffd24f") if fmod(tp, 1.0) < 0.6 else C("#5a4a1a"), true)
	R(x, y + r.size.y - 2, r.size.x * fmod(tp * 0.02, 1.0), 2, C("#c6ff4f"))


## The front counter: price board, till, staff, and the snack bar once you've bought it.
func _cafe_counter(N: Dictionary, NC) -> void:
	# the price board
	R(6, 26, 46, 16, C("#05060c")); R(7, 27, 44, 14, C("#0c1424"))
	var price = roundi(float(NC.PRICES[int(N.price)][1]) * Game.K())
	text(29, 32, "PER HOUR", 1, C("#93a8cc"), true)
	text(29, 38.5, "€%d" % price, 3, C("#ffd24f"), true, 0.0, C("#ffb24f"))
	glow(29, 34, 16, C("#ffb24f"), 0.12)
	# shelves behind the counter: snacks and noodle cups (bare until the snack bar is in)
	for sh in 2:
		var sy = 50 + sh * 10
		R(4, sy + 7, 54, 1, C("#2a2e3e"))
		if N.snacks:
			for k in 9:
				var cc = [C("#ff8a3d"), C("#ffd24f"), C("#ff4fd8"), C("#c6ff4f"), C("#4ff3ff"), C("#e8e4dc")][(k + sh * 2) % 6]
				R(6 + k * 6, sy + 1 + (k % 2), 4, 6 - (k % 2), cc)
		else:
			for k in 3:
				R(8 + k * 16, sy + 3, 4, 4, C("#3a3e4e"))
	# the neon drinks fridge
	R(46, 46, 12, 28, C("#c8d0dc")); R(47, 47, 10, 26, Color(0.31, 0.95, 1.0, 0.22) if N.snacks else C("#1a2232"))
	if N.snacks:
		for sh in 4:
			for k in 2:
				R(48 + k * 4, 49 + sh * 6, 3, 4, C(["#c6ff4f", "#ff4fd8", "#4ff3ff", "#ffb24f"][(sh + k) % 4]))
		glow(52, 60, 10, C("#4ff3ff"), 0.15)
	# the staff member behind the counter
	folk(1717 if (N.owned and N.mgr) else 1999, 26, 92, 1, false, false, {"S": "#1a2a5a", "J": "#1a2a5a", "A": "#4ff3ff"})
	# the counter itself, with a lit edge, the till screen and steaming noodle cups
	R(4, 86, 56, 18, C("#1c2030")); R(4, 86, 56, 2, C("#2e3448"))
	R(4, 88, 56, 1, Color.from_hsv(fmod(tp * 0.08 + 0.5, 1.0), 0.7, 0.9))
	R(10, 80, 10, 6, C("#0a0a10")); R(11, 81, 8, 4, C("#14324a")); R(12, 82, 4, 1, C("#c6ff4f"))
	if N.snacks:
		for k in 2:
			var cx = 40 + k * 7
			R(cx, 82, 4, 4, C("#e8e4dc")); R(cx, 82, 4, 1, C("#c8102e"))
			for q in 2:
				var sy2 = 80 - fmod(tp * 6.0 + k * 3.0 + q * 4.0, 8.0)
				R(cx + 1 + q * 2 + sin(tp * 2.0 + q) * 0.6, sy2, 1, 1, Color(1, 1, 1, 0.35 * (sy2 - 72.0) / 8.0))
	if not N.owned:
		R(30, 64, 26, 14, C("#e8e4dc")); R(31, 65, 24, 12, C("#c8102e")); text(43, 70, "TE KOOP", 2, C("#ffffff")); text(43, 75, "FOR SALE", 1, C("#ffffff"))


## One gamer seen from behind at their PC: hair or a robot dome, a glowing headset, shoulders,
## and the chair back. Racing chairs (an upgrade) are tall and striped; the basic ones are low.
func _gamer(c: Dictionary, desk: float, base: float, dim: float, racing: bool) -> void:
	var x = c.x
	var r = int(c.seed)
	var chair = C("#c8102e") if racing else C("#2a2c36")
	if c.occ:
		var lean = 1.0 if fmod(tp * 2.0 + c.ph, 5.0) < 0.3 else 0.0
		var win = fmod(tp * 0.3 + c.ph, 9.0) < 0.6
		var hy = desk - 4 + lean      # top of the head, just overlapping the screen's lower edge
		var top = [C("#2a1a10"), C("#d8b070"), C("#1a1a1a"), C("#8a3a1a"), C("#e8e4dc"), C("#ff4fd8"), C("#3a2a5a")][r % 7]
		var shirt = [C("#1a2a5a"), C("#3a1a3a"), C("#1a3a2a"), C("#4a4a52"), C("#5a1a1a"), C("#1a1a24")][(r / 7) % 6]
		# shoulders and back
		R(x - 5, hy + 5, 10, base - hy - 5, shirt.darkened(1.0 - dim))
		if win:
			R(x + 5, hy - 3, 2, 8, shirt.darkened(1.0 - dim)); R(x + 5, hy - 5, 2, 2, C("#f1c27d"))
		if c.robot:
			R(x - 3, hy, 6, 6, C("#a8b4c8").darkened(1.0 - dim)); R(x - 3, hy, 6, 1, C("#d8e0ec"))
			R(x, hy - 2, 1, 2, C("#6a7488")); R(x, hy - 3, 1, 1, C("#ff3a3a") if fmod(tp + c.ph, 1.0) < 0.5 else C("#5a1a1a"))
		else:
			R(x - 3, hy, 6, 6, top.darkened(1.0 - dim)); R(x - 3, hy + 4, 6, 2, C("#c89a70").darkened(1.0 - dim))
		# the headset: band over the top, glowing ear cups
		var hc = [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f")][r % 4]
		R(x - 3, hy - 1, 6, 1, C("#1a1a20"))
		R(x - 4, hy + 1, 1, 3, hc); R(x + 3, hy + 1, 1, 3, hc)
		glow(x - 4, hy + 2, 2, hc, 0.16 * dim); glow(x + 4, hy + 2, 2, hc, 0.16 * dim)
		if r % 5 == 0 and not c.robot:
			# a smoker: the cigarette held up by the cheek, its tip glowing with each drag
			var drag = 0.5 + 0.5 * sin(tp * 1.3 + c.ph)
			R(x + 4, hy + 4, 3, 1, C("#e8e4dc"))
			R(x + 7, hy + 4, 1, 1, Color(1.0, 0.35 + 0.3 * drag, 0.1))
			glow(x + 7, hy + 4, 2, C("#ff6a2a"), 0.2 + 0.25 * drag)
			for q in 6:
				var k = fmod(tp * 0.3 + q / 6.0 + c.ph, 1.0)
				var sx = x + 7 + sin(k * 6.0 + q + c.ph) * 3.0 * k
				var sy = hy + 3 - k * 20.0
				draw_circle(Vector2(sx, sy), 0.8 + k * 2.2, Color(0.88, 0.88, 0.95, 0.5 * (1.0 - k)))
	# the chair back, in front of the gamer
	if racing:
		# a racing seat back: shaped shoulders, black side bolsters, a red centre and a logo
		var cy = desk + 1
		var ch = base - cy
		var d = 1.0 - dim
		R(x - 4, cy, 8, ch, C("#14141a").darkened(d))
		R(x - 5, cy + 2, 10, ch - 2, C("#14141a").darkened(d))
		R(x - 2, cy, 4, ch, chair.darkened(d))
		R(x - 2, cy, 4, 1, chair.lightened(0.35).darkened(d))
		R(x - 4, cy + 3, 1, ch - 4, chair.darkened(0.35 + d))
		R(x + 3, cy + 3, 1, ch - 4, chair.darkened(0.35 + d))
		R(x - 1, cy + 2, 2, 1, C("#e8e4dc").darkened(d))
	else:
		var cy = desk + 4
		R(x - 4, cy, 8, base - cy, chair.darkened(1.0 - dim))
		R(x - 4, cy, 8, 1, chair.lightened(0.2).darkened(1.0 - dim))
	R(x - 1, base, 2, 2, C("#14141a"))


## A tiny animated game on a monitor. ph < 0 is a screensaver (nobody playing).
func _game_screen(g: int, r: Rect2, ph: float) -> void:
	var x = r.position.x
	var y = r.position.y
	if ph < 0.0:
		R(x, y, r.size.x, r.size.y, C("#0a1020"))
		var bx = fmod(tp * 6.0, r.size.x - 2)
		R(x + bx, y + 2 + int(tp * 3.0) % 3, 2, 1, C("#4ff3ff"))
		return
	var t2 = tp + ph
	match g:
		0:  # racing
			R(x, y, r.size.x, r.size.y, C("#3a8a3a")); R(x + 2, y, 6, r.size.y, C("#4a4a52"))
			for k in 3:
				R(x + 4.5, y + fmod(t2 * 8.0 + k * 3.0, 9.0) - 1.0, 1, 1, C("#e8e4dc"))
			R(x + 3 + int(sin(t2 * 2.0) * 1.5 + 1.5), y + 5, 2, 2, C("#ff3a3a"))
		1:  # shooter
			R(x, y, r.size.x, r.size.y, C("#2a2418")); R(x, y + 4, r.size.x, 3, C("#3a3424"))
			R(x + 4, y + 3, 2, 1, C("#e8e4dc")); R(x + 5, y + 2, 1, 3, C("#e8e4dc"))
			if fmod(t2, 1.3) < 0.15:
				R(x, y, r.size.x, r.size.y, Color(1, 0.8, 0.4, 0.5))
		2:  # space shooter
			R(x, y, r.size.x, r.size.y, C("#05060c"))
			for k in 4:
				R(x + fmod(k * 3.7 + t2 * 5.0, r.size.x), y + k * 1.6, 1, 1, C("#e8e4dc"))
			R(x + 1, y + 3 + int(sin(t2 * 3.0)), 2, 1, C("#4ff3ff"))
			R(x + 6 + int(fmod(t2 * 2.0, 3.0)), y + 2, 1, 1, C("#ff4fd8"))
		3:  # fantasy MMO
			R(x, y, r.size.x, r.size.y, C("#2a6a3a"))
			R(x + 1, y + 1, 3, 2, C("#3a8a4a")); R(x + 6, y + 4, 3, 2, C("#1a4a8a"))
			R(x + 4 + int(sin(t2) * 2.0), y + 3, 1, 2, C("#ffd24f"))
		_:  # chat and code
			R(x, y, r.size.x, r.size.y, C("#06100a"))
			for k in 3:
				R(x + 1, y + 1 + k * 2, 2 + int(fmod(t2 * 3.0 + k * 2.0, 7.0)), 1, C("#3aff6a"))


# ---------- drawing: the avondwinkel (a bodega) ----------
func _bodega() -> void:
	var night = Game.dayf() > 0.7 or Game.dayf() < 0.22
	# walls crammed with shelves of everything, a checkerboard floor
	R(0, 0, 256, 144, C("#e8dcc0"))
	R(0, 0, 256, 6, C("#c8b890"))
	for x in range(0, 256, 8):
		for y in range(104, 144, 8):
			R(x, y, 8, 8, C("#1a1a1e") if (x / 8 + y / 8) % 2 == 0 else C("#e8e4dc"))
	R(0, 102, 256, 2, C("#8a7a5a"))
	# the cigarette wall and lottery tickets behind the counter
	R(6, 22, 58, 44, C("#5a3a22"))
	for sh in 5:
		for k in 13:
			R(8 + k * 4, 24 + sh * 8, 3, 6, C(["#e8e4dc", "#c8102e", "#ffd24f", "#2a5aa8", "#1a1a1e", "#3a8a3a"][(sh * 3 + k) % 6]))
	R(6, 11, 58, 10, C("#c8102e")); text(35, 18, "LOTTO", 4, C("#ffd24f"), true, 50)
	# Mo behind the counter, with the plexiglass, the till, the coffee pot and the scratch cards
	folk(4711, 34, 90, 1, false, false, {"S": "#e8e4dc", "J": "#3a5a3a", "A": "#3a5a3a", "K": "#141414", "F": "#b07a50"})
	R(4, 84, 62, 20, C("#7a5a3a")); R(4, 84, 62, 2, C("#a07a50"))
	Rf(8, 66, 54, 18, Color(0.8, 0.95, 1.0, 0.18)); R(8, 66, 54, T, Color(1, 1, 1, 0.35))
	R(10, 78, 10, 6, C("#2a2a30")); R(11, 79, 8, 2, C("#3aff6a"))
	R(48, 76, 6, 8, C("#1a1a1e")); R(49, 79, 4, 4, C("#6a3a1a"))
	for k in 3:
		var q = fmod(tp * 0.5 + k * 0.33, 1.0)
		draw_circle(Vector2(51 + sin(q * 6.0 + k), 74 - q * 8.0), 0.6 + q, Color(1, 1, 1, 0.3 * (1.0 - q)))
	R(24, 80, 18, 4, C("#ffd24f")); R(25, 81, 16, 2, C("#ff4fd8"))  # scratch cards
	# a stack of crisp boxes by the counter, with Sjaak the bodega cat on top
	for k in 3:
		R(68, 100 - k * 9, 18, 9, C("#c8a060")); R(69, 101 - k * 9, 16, 1, C("#a07a40")); text(77, 98 - k * 9, "CHIPS", 1, C("#8a2a1a"), true, 16)
	var pose = "sleep" if fmod(tp, 14.0) < 8.0 else "sit"
	pet_sprite("bcat", pose, 77, 73, 1)
	if hearts_t > 0.0:
		text(77 + sin(tp * 4.0) * 2.0, 58 - (1.2 - hearts_t) * 8.0, "<3", 3, Color(1, 0.4, 0.7, clampf(hearts_t, 0, 1)))
	# shelves in the middle of the back wall: packed floor to ceiling
	for sh in 5:
		var sy = 24 + sh * 15
		R(92, sy + 13, 90, 2, C("#8a8a92"))
		for k in 22:
			var hgt = 6 + (k * 7 + sh * 3) % 6
			R(93 + k * 4, sy + 13 - hgt, 3, hgt, C(["#c8102e", "#ffd24f", "#2a5aa8", "#3a8a3a", "#ff8a3d", "#e8e4dc", "#7a3a8a", "#1a1a1e"][(k * 5 + sh) % 8]))
	# the fridges along the right, glowing, full of fizz and VOLT
	for fd in 3:
		var fx = 188 + fd * 21
		R(fx, 22, 20, 80, C("#c8d0dc")); R(fx + 1, 23, 18, 78, Color(0.85, 0.95, 1.0, 0.5))
		for sh in 6:
			for k in 4:
				R(fx + 2 + k * 4, 26 + sh * 12, 3, 9, C(["#c6ff4f", "#c8102e", "#ff8a3d", "#2a5aa8", "#4ff3ff", "#ffd24f"][(fd + sh + k) % 6]))
		R(fx + 17, 55, 1, 10, C("#8a8a92"))
	text(220, 15, "KOUD · COLD", 3, C("#2a5aa8"), true, 60)
	# the neon OPEN 24/7 sign and the ATM by the door
	var on = int(tp * 1.3) % 6 != 0
	R(96, 13, 50, 11, C("#05060c")); text(121, 21, "OPEN 24/7", 4, C("#ff3a5a") if on else C("#5a1a2a"), true, 46, C("#ff3a5a") if on else null)
	R(244, 70, 12, 32, C("#3a3a46")); R(246, 74, 8, 6, C("#4ff3ff").darkened(0.4)); R(246, 84, 8, 6, C("#2a2a30"))
	# customers browsing, and you
	var items = []
	for c in crowd:
		items.append([c.y, func():
			if c.robot:
				robo(int(c.seed), c.x + sin(tp * 0.4 + c.ph) * 6.0, c.y, int(c.dir), true)
			else:
				folk(int(c.seed), c.x, c.y, int(c.dir), false, true)])
	if pl.walk_on:
		items.append([pl.pos.y, func(): hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 1)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()
	R(248, 104, 8, 40, C("#2a3446")); text(250, 102, "EXIT", 2, C("#3a8a3a"), true)
	if night:
		Rf(0, 0, 256, 144, Color(0.1, 0.05, 0.2, 0.08))


var hearts_t := 0.0


# ---------- drawing: The Laughing Circuit ----------
func _comedy() -> void:
	# the classic brick wall, a neon sign, red curtains and one hard spotlight
	R(0, 0, 256, 144, C("#120c10"))
	for yy in range(0, 92, 5):
		var off = 0 if (yy / 5) % 2 == 0 else 6
		for xx in range(-6 + off, 256, 12):
			R(xx, yy, 11, 4, C("#4a2018").lerp(C("#5a2a1e"), _n(xx, yy) * 0.8))
	Rf(0, 0, 256, 92, Color(0, 0, 0, 0.35))
	var fl = fmod(tp * 0.9, 7.0) < 0.1
	text(128, 18, "THE LAUGHING CIRCUIT", 7, C("#ffd1f4") if not fl else C("#7a4a6a"), true, 150.0, C("#ff4fd8"))
	# the neon robot smiley beside the name, winking now and then
	var wink = fmod(tp, 5.0) < 0.3
	draw_arc(Vector2(214, 15), 7, 0, TAU, 20, C("#4ff3ff"), 1.0)
	R(211, 12, 2, 2 if not wink else 1, C("#4ff3ff")); R(216, 12, 2, 2, C("#4ff3ff"))
	draw_arc(Vector2(214, 16), 4, 0.3, PI - 0.3, 10, C("#4ff3ff"), 1.0)
	R(213, 4, 1, 4, C("#4ff3ff")); R(212, 3, 3, 1, C("#ff4fd8"))
	for side in [[0.0, 1], [226.0, -1]]:
		R(side[0], 0, 30, 92, C("#6a0a14"))
		for k in 6:
			R(side[0] + 2 + k * 5, 0, 2, 92, C("#4a0610"))
	R(0, 0, 256, 4, C("#3a0408"))
	# the stage, the stool, the mic, and the comic in the spotlight
	R(56, 72, 144, 12, C("#2a1a14")); R(56, 72, 144, 1, C("#6a4a30")); R(56, 84, 144, 2, C("#0a0606"))
	draw_colored_polygon(PackedVector2Array([Vector2(118, 0), Vector2(138, 0), Vector2(156, 80), Vector2(100, 80)]), Color(1, 0.95, 0.8, 0.07))
	draw_set_transform(Vector2(128, 79), 0, Vector2(24, 4)); draw_circle(Vector2.ZERO, 1, Color(1, 0.95, 0.8, 0.12)); draw_set_transform(Vector2.ZERO)
	R(102, 66, 8, 2, C("#3a2a20")); R(103, 68, 1, 10, C("#3a2a20")); R(108, 68, 1, 10, C("#3a2a20"))
	R(102, 62, 3, 4, C("#e8e4dc"))  # a glass of oil on the stool
	var b = beat_i()
	var who = String(show[b][0]) if b >= 0 and not show.is_empty() else ""
	var talking = b >= 0 and fmod(tp, 0.24) < 0.12
	var gest = 1.0 if b >= 0 and show[b][3] != "" and fmod(tp * 3.0, 2.0) < 1.0 else 0.0
	if who == "MC-9":
		robo(9, 128, 78, 1, false, talking, {"H": "#e8e4dc", "T": "#c8102e"})
	elif comic.has("seed"):
		robo(int(comic.seed), 128, 78 - gest, 1, false, talking, comic.over)
	R(138, 58, 1, 20, C("#3a3a40")); draw_circle(Vector2(138, 57), 1.6, C("#2a2a2a")); R(135, 77, 7, 1, C("#3a3a40"))
	# the bar on the right with a blender working it
	R(226, 92, 30, 10, C("#2a1a14")); R(226, 92, 30, 1, C("#c8a040"))
	robo(5, 242, 92, -1, false, false, {"H": "#ff8a3d"})
	text(240, 108, "2 DRINK MIN", 3, C("#ffd27a"))
	# the audience at little tables, all facing the stage
	var you = pl.get("seat_pos", Vector2(-99, -99))
	var shake = react_t > 0 and react != "groan"
	for row in 3:
		var y = 108.0 + row * 15.0
		for c in crowd:
			if absf(c.y - y) > 1:
				continue
			# table in front of them, with a candle
			draw_set_transform(Vector2(c.x + 2, y - 10), 0, Vector2(6, 2)); draw_circle(Vector2.ZERO, 1, C("#3a2418")); draw_set_transform(Vector2.ZERO)
			R(c.x + 2, y - 13, 1, 2, C("#f4f1e8")); Rf(c.x + 2, y - 14, 1, 1, C("#ffd27a") if int(tp * 6 + c.ph) % 2 else C("#ff8a3d"))
			var dy = (-1.0 if fmod(tp * 10.0 + c.ph, 2.0) < 1.0 else 0.0) if shake else 0.0
			if c.robot:
				robo(c.seed, c.x, y + 4 + dy, 1, true)
			else:
				folk(c.seed, c.x, y + 4 + dy, 1, shake and react == "big" and int(c.seed) % 3 == 0, true)
			R(c.x - 6, y - 4, 12, 8, C("#3a2a24")); R(c.x - 6, y - 4, 12, 1, C("#5a4030"))
		if absf(you.y - y) < 1:
			draw_set_transform(Vector2(you.x + 2, y - 10), 0, Vector2(6, 2)); draw_circle(Vector2.ZERO, 1, C("#3a2418")); draw_set_transform(Vector2.ZERO)
			hero(pl, you.x, y + 2, 1)
			R(you.x - 6, y - 4, 12, 8, C("#3a2a24")); R(you.x - 6, y - 4, 12, 1, C("#5a4030"))
	for l in laughs:
		var col = C("#ffd24f") if react != "groan" else C("#8adf8a")
		col.a = clampf(l.life, 0.0, 1.0)
		text(l.x, l.y, l.s, 3, col)
	text(128, 92, Settings.T("JOKES HEARD: %d") % heard, 3, C("#ffd27a"))
	if b >= 0 and fmod(tp, 1.6) < 1.1:
		text(128, 97, "click for the next line", 2, C("#93a8cc"))
	R(0, 96, 18, 48, C("#0e0a0c")); text(10, 100, "EXIT", 3, C("#5dff9a"), true)
	glow(10, 98, 8, C("#5dff9a"), 0.2)


# ---------- drawing: the Neuro Tune lobby ----------
func _lobby() -> void:
	R(0, 0, 256, 144, C("#0e1a2e"))
	for x in range(0, 256, 24):
		R(x, 0, 1, 104, Color(0.31, 0.95, 1.0, 0.25))
	R(0, 104, 256, 40, C("#d8e4f0"))
	for x in range(0, 256, 32):
		R(x, 104, 1, 40, C("#b8c8d8"))
	text(128, 24, "NEURO TUNE", 10, C("#4ff3ff"), true, 0.0, C("#4ff3ff"))
	text(128, 34, "MUSIC, DIRECT TO YOUR CORTEX", 3, C("#9fefff"), true)
	# the reception desk with its bot, and the holographic ficus
	R(96, 82, 64, 22, C("#f4f8fc")); R(96, 82, 64, 1, C("#4ff3ff"))
	person({"kind": "robot", "shell": "#e8f4ff", "glow": "#4ff3ff"}, 128, 84)
	var fl = 0.6 + 0.4 * sin(tp * 4.0)
	Rf(60, 70, 14, 30, Color(0.36, 1.0, 0.6, 0.25 * fl)); Rf(64, 96, 6, 8, Color(0.6, 0.9, 1.0, 0.4))
	R(0, 92, 40, 52, C("#0a1422")); R(2, 94, 36, 50, Color(0.31, 0.95, 1.0, 0.15)); text(20, 90, "EXIT", 3, C("#5dff9a"), true)
	var items = []
	for g in guards:
		items.append([g.y, func(): person({"kind": "robot", "shell": "#1a1a24", "glow": "#ff3a4a"}, g.x, g.y)])
	if pl.walk_on:
		items.append([pl.pos.y, func(): hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()


# ---------- the dome plaza at your Moon or Mars branch ----------
func _dome() -> void:
	var moon = kind == "luna"
	var lv = maxi(1, int(Game.s.br.get(kind, 1)))
	# the sky through the dome glass
	if moon:
		R(0, 0, 256, 84, C("#03040a"))
		for i in 70:
			var tw = 0.4 + 0.6 * absf(sin(tp * 1.1 + i))
			R(_h(i) * 256, _h(i + 99) * 76, 1, 1, Color(1, 1, 1, tw))
		# Earth hanging over the dome, slowly turning
		var ec = Vector2(200, 30)
		draw_circle(ec, 15, C("#2e6ad0"))
		for k in 4:
			var a = k * 1.4 + tp * 0.05
			draw_circle(ec + Vector2(cos(a) * 6, sin(a * 1.6) * 5), 3.0 + _h(k) * 2.0, C("#3fa04e"))
		for k in 3:
			draw_circle(ec + Vector2(cos(k * 2.0 - tp * 0.07) * 8, sin(k * 2.0 - tp * 0.07) * 7), 1.8, Color(1, 1, 1, 0.6))
		draw_arc(ec, 16, 0, TAU, 32, Color(0.5, 0.8, 1.0, 0.45), 1.0)
		glow(200, 30, 26, C("#7ab0ff"), 0.15)
		# the grey plain and craters outside
		R(0, 66, 256, 20, C("#7a7a84"))
		for k in 8:
			var cx = _h(k + 20) * 256
			var cy = 70 + _h(k + 30) * 12
			draw_circle(Vector2(cx, cy), 2.0 + _h(k + 40) * 4.0, C("#62626c"))
			draw_arc(Vector2(cx, cy), 2.5 + _h(k + 40) * 4.0, PI, TAU, 10, C("#9a9aa4"), 1.0)
	else:
		for b in 20:
			R(0, b * 4.2, 256, 5, C("#c86a4a").lerp(C("#f0b08a"), b / 19.0))
		draw_circle(Vector2(56, 22), 5, C("#fff0d8"))
		glow(56, 22, 18, C("#ffe0c0"), 0.25)
		draw_circle(Vector2(186, 16), 2, C("#c8b0a0"))  # Phobos
		for k in 3:
			var pts = PackedVector2Array([Vector2(0, 86)])
			for x in range(0, 264, 8):
				pts.append(Vector2(x, 64 + k * 6 + sin(x * 0.04 + k * 2.0) * 4))
			pts.append(Vector2(256, 86))
			draw_colored_polygon(pts, [C("#b05a34"), C("#9a4a2a"), C("#843c22")][k])
		# a rover crawling over the dunes
		var rx = fposmod(tp * 6.0, 320.0) - 30.0
		R(rx, 74, 12, 4, C("#e8e4dc")); R(rx + 2, 78, 2, 2, C("#2a2a32")); R(rx + 8, 78, 2, 2, C("#2a2a32")); R(rx + 9, 70, 1, 4, C("#9aa6b8"))
	# the dome's glass and ribs
	R(0, 0, 256, 86, Color(0.6, 0.85, 1.0, 0.05))
	for k in 9:
		var bx = -40.0 + k * 42.0
		var pts2 = PackedVector2Array()
		for q in 13:
			var u = q / 12.0
			pts2.append(Vector2(lerpf(bx, 128.0, u * 0.55), 86.0 - u * 90.0))
		draw_polyline(pts2, Color(0.75, 0.85, 0.95, 0.35), 1.0)
	for k in 3:
		R(0, 22 + k * 22, 256, 1, Color(0.75, 0.85, 0.95, 0.18))
	# the plaza floor
	var floor_a = C("#c8ccd8") if moon else C("#b8744a")
	var floor_b = C("#b0b4c2") if moon else C("#a0623c")
	R(0, 86, 256, 58, floor_a)
	for x in range(0, 256, 16):
		for y in range(88, 144, 8):
			if (x / 16 + y / 8) % 2 == 0:
				R(x, y, 16, 8, floor_b)
	R(0, 86, 256, 2, C("#8a8e9a") if moon else C("#7a4a2a"))
	# hydroponic planters with glowing green leaves
	for px in [86.0, 190.0]:
		R(px - 8, 94, 16, 8, C("#3a3e4a")); R(px - 8, 94, 16, 1, C("#5a6070"))
		for k in 5:
			R(px - 6 + k * 3, 88 - (k % 2) * 2, 2, 6 + (k % 2) * 2, C("#5dff9a"))
		glow(px, 92, 10, C("#5dff9a"), 0.15)
	# the shuttle gate on the left
	R(0, 52, 22, 52, C("#2a2e3a")); R(2, 56, 18, 48, C("#141824"))
	for k in 5:
		R(4, 60 + k * 8, 14, 3, C("#ffd24f") if (k + int(tp * 2.0)) % 2 == 0 else C("#3a3420"))
	text(11, 50, "SHUTTLE", 1, C("#4ff3ff"), true)
	text(11, 108, "EARTH", 1, C("#5dff9a"), true)
	# your branch: GROOVE RECORDS under the dome, bigger at higher levels
	var w = 54.0 + lv * 10.0
	var h = 34.0 + lv * 8.0
	var x0 = 150.0 - w / 2.0
	var y0 = 102.0 - h
	var body = C("#2a3446") if moon else C("#3a2a28")
	var accent = C("#c8d0dc") if moon else C("#ffb24f")
	R(x0, y0, w, h, body)
	R(x0, y0, w, 2, accent)
	var gl = 0.7 + 0.3 * sin(tp * 3.0)
	R(x0 + 3, y0 + 4, w - 6, 9, C("#05060c"))
	glow(150, y0 + 8, w * 0.5, C("#ff4fd8"), 0.12 * gl)
	text(150, y0 + 10.5, "GROOVE RECORDS", 2 + mini(lv, 2), C("#ff9ae8").lerp(Color.WHITE, 0.2 * gl), true, w - 8, C("#ff4fd8"))
	for f in lv - 1:
		for k in int((w - 8) / 10.0):
			R(x0 + 5 + k * 10, y0 + 16 + f * 9, 6, 5, C("#ffd27a") if _h(k + f * 7) > 0.35 else C("#2a3446"))
	var wy = 102.0 - 20.0
	R(x0 + 4, wy, w / 2.0 - 12, 16, C("#2a3a5a"))
	R(158, wy, w / 2.0 - 12, 16, C("#2a3a5a"))
	var cols = [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f")]
	for k in 3:
		R(x0 + 6 + k * 6, wy + 5, 5, 5, cols[k % 4])
		R(160 + k * 6, wy + 5, 5, 5, cols[(k + 2) % 4])
	R(144, wy - 2, 12, 22, C("#0a0a12")); R(145, wy - 1, 10, 21, Color(accent, 0.3))
	text(150, y0 - 3, Settings.T("Lunar City") if moon else Settings.T("Mars Colony One"), 1, C("#93a8cc"), true)
	# the robot DJ's little booth, with notes floating up
	R(208, 84, 30, 18, C("#1a1e2e")); R(208, 84, 30, 2, C("#ff4fd8") if moon else C("#4ff3ff"))
	for k in 2:
		draw_circle(Vector2(215 + k * 16, 89), 3, C("#05060c"))
		draw_line(Vector2(215 + k * 16, 89), Vector2(215 + k * 16, 89) + Vector2(cos(tp * 4.0 + k), sin(tp * 4.0 + k)) * 3, C("#e8e4dc"), 1.0)
	robo(3141 if moon else 2718, 223, 84 - (1.0 if fmod(tp * 2.0, 1.0) < 0.5 else 0.0), 1, false, false)
	R(204, 76, 4, 26, C("#14141a")); R(238, 76, 4, 26, C("#14141a"))
	for k in 3:
		var q = fmod(tp * 0.6 + k * 0.33, 1.0)
		text(222 + sin(q * 6.0 + k) * 6.0, 74 - q * 22.0, "♪", 2, Color(1.0, 0.6, 0.9, 1.0 - q), true)
	# colonists in jumpsuits, hopping slowly in the low gravity
	var order = crowd.duplicate()
	order.sort_custom(func(a, b): return a.y < b.y)
	var you_drawn = false
	for c in order:
		if not you_drawn and pl.walk_on and pl.pos.y < c.y:
			_space_hero()
			you_drawn = true
		var hop = absf(sin(tp * 2.2 + c.ph)) * 4.0
		if c.robot:
			robo(int(c.seed), c.x, c.y - hop, int(c.dir), false)
		else:
			folk(int(c.seed), c.x, c.y - hop, int(c.dir), false, false, {"S": "#e8e4dc", "J": "#e8e4dc", "A": "#ff4fd8" if moon else "#ffb24f"})
	if not you_drawn and pl.walk_on:
		_space_hero()


## You, bouncing along in the low gravity.
func _space_hero() -> void:
	var hop = absf(sin(tp * 5.0)) * 3.0 if pl.moving else 0.0
	hero(pl, pl.pos.x, pl.pos.y - hop, pl.face if pl.moving else 0)


func lights() -> Array:
	match kind:
		"lecture": return [[128, 30, 60, C("#e8e4dc"), 0.5], [44, 60, 20, C("#ffd27a"), 0.4]]
		"vgm":
			var L = []
			for pt in PAINTINGS:
				L.append([pt.x, 40, 18, C("#fff4d8"), 0.18])
			return L
		"neuro": return [[128, 30, 80, C("#4ff3ff"), 0.4]]
		"comedy": return [[128, 60, 40, C("#fff4d8"), 0.7], [128, 18, 50, C("#ff4fd8"), 0.4], [240, 90, 20, C("#ffb24f"), 0.4]]
		"netcafe":
			var L = [[112, 32, 50, C("#4ff3ff"), 0.45], [202, 43, 34, C("#4f8aff"), 0.4], [29, 34, 20, C("#ffb24f"), 0.3], [245, 46, 16, C("#b48cff"), 0.25]]
			for row in 3:
				L.append([150, 78 + row * 17, 80, C("#4ff3ff"), 0.2])
			return L
		"bodega": return [[128, 40, 70, C("#fff0c8"), 0.25], [220, 60, 24, C("#d8f0ff"), 0.2], [121, 20, 16, C("#ff3a5a"), 0.3]]
		"luna": return [[150, 60, 46, C("#c8d0dc"), 0.35], [222, 80, 24, C("#ff4fd8"), 0.35], [200, 26, 30, C("#7ab0ff"), 0.3]]
		"mars": return [[150, 60, 46, C("#ffb24f"), 0.35], [222, 80, 24, C("#4ff3ff"), 0.35], [60, 20, 40, C("#ffd2b0"), 0.25]]
	return []


func ambient() -> Color:
	match kind:
		"lecture": return Color(0.55, 0.5, 0.62)
		"vgm": return Color(0.78, 0.76, 0.74)
		"comedy": return Color(0.5, 0.42, 0.5)
		"netcafe": return Color(0.62, 0.64, 0.78)
		"bodega": return Color(0.72, 0.68, 0.62)
		"luna": return Color(0.66, 0.7, 0.82)
		"mars": return Color(0.86, 0.7, 0.62)
	return Color(0.75, 0.85, 1.0)


## The close-up of one painting, drawn big with visible pixel brushwork.
class Close extends Control:
	var id := "sunflowers"
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		queue_redraw()
	func _draw() -> void:
		var tall = id in ["selfportrait", "sunflowers"]
		var gw = 60 if tall else 108
		var gh = 78 if tall else 72
		var cell = minf((size.x - 40) / gw, (size.y - 40) / gh)
		var w = gw * cell
		var h = gh * cell
		var o = Vector2((size.x - w) / 2.0, (size.y - h) / 2.0)
		draw_rect(Rect2(o - Vector2(18, 18), Vector2(w + 36, h + 36)), Color("#6a4a1a"))
		draw_rect(Rect2(o - Vector2(12, 12), Vector2(w + 24, h + 24)), Color("#c8a040"))
		draw_rect(Rect2(o - Vector2(4, 4), Vector2(w + 8, h + 8)), Color("#8a6a30"))
		var host = load("res://scripts/rooms.gd")
		draw_texture_rect(host.paint_tex(id, gw, gh), Rect2(o, Vector2(w, h)), false)
		# a slow glint of gallery light across the varnish
		var gx2 = fmod(t * 0.25, 1.6) - 0.3
		for i in 12:
			var x = o.x + (gx2 + i * 0.01) * w
			if x > o.x and x < o.x + w:
				draw_line(Vector2(x, o.y), Vector2(x - h * 0.3, o.y + h), Color(1, 1, 0.95, 0.05), 3.0)
