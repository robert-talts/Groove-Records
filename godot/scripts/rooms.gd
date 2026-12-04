extends Pix
## Walk-in rooms off the street, sharing one scene ("room" in pl.scene):
##   lecture: the UvA lecture hall, a full auditorium with a one-minute guest lecture
##   vgm:     the Van Gogh Museum gallery, six paintings you can walk up to for close-ups
##   neuro:   the Neuro Tune lobby, where security walks you straight back out
##   comedy:  The Laughing Circuit, robots doing standup for a room of robots (and you)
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


## Where you stand when you come in.
func entry() -> Vector2:
	return {"lecture": Vector2(240, 136), "vgm": Vector2(16, 120), "neuro": Vector2(128, 132), "comedy": Vector2(20, 136)}[kind]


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
	return p.x >= 228 and p.x <= 248 and p.y >= 80 and p.y <= 140


func click(p: Vector2) -> Dictionary:
	match kind:
		"vgm":
			if p.x < 12 and p.y > 80:
				return {"to": Vector2(12, 120), "act": "rexit"}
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
	if p.x > SIDE_X and p.y > 100:
		return {"act": "rexit"}
	return {"act": ""}


func _process(dt: float) -> void:
	tp += dt
	if visible:
		t += dt
		if kind == "comedy":
			bt += dt
			if bi < show.size() and bt > float(show[bi][2]) * 2.2:
				advance()  # nobody clicked: the comic carries on by themselves
			react_t -= dt
			for l in laughs:
				l.life -= dt; l.y -= 8.0 * dt
			laughs = laughs.filter(func(l): return l.life > 0)
		if kind == "vgm":
			for c in crowd:
				c.x += c.dir * 3.0 * dt * (1.0 if fmod(tp + c.seed, 8.0) < 3.0 else 0.0)
				if c.x < 14 or c.x > 242:
					c.dir = -c.dir
	queue_redraw()


func _draw() -> void:
	match kind:
		"lecture": _lecture()
		"vgm": _gallery()
		"neuro": _lobby()
		"comedy": _comedy()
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
	items.append([132.0, func(): person({"kind": "robot", "shell": "#2a2a36", "glow": "#ffd24f"}, 128, 132)])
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
	return []


func ambient() -> Color:
	match kind:
		"lecture": return Color(0.55, 0.5, 0.62)
		"vgm": return Color(0.78, 0.76, 0.74)
		"comedy": return Color(0.5, 0.42, 0.5)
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
