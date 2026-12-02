extends Pix
## The record shop interior: drawing, customers and the shopkeeper.

const REG := Vector2(26, 93)
const DOOR := Vector2(238, 93)
const FLOOR := Rect2(72, 133, 60, 10)  # the light-up dance floor
# the gravity lounge: two staggered rows in the open floor at the bottom right, clear of the crates,
# the dance floor and the walk to the door
const LOUNGE := [Vector2(198, 112), Vector2(216, 114), Vector2(234, 112), Vector2(206, 133), Vector2(226, 134)]
# walkways round the lounge, so nobody cuts through a chair: an aisle down its left side, a lane
# above it (to the door), one between the two rows and one along the front of the bottom row
const AISLE_X := 188.0
const LANE_TOP := 102.0
const LANE_MID := 124.5
const LANE_FRONT := 142.0

var pl: Dictionary  # shared player state (set by Main)
var force_ask := false
var cust: Array = []
var queue: Array = []
var floats: Array = []
var serve_t = 0.0
var restock_t = 0.0
var pets = [{"k": "dog", "x": 44.0, "y": 132.0, "tx": 44.0, "ty": 132.0, "s": "sit", "t": 2.0, "dir": 1, "walk": 0.0, "heart": 0.0},
	{"k": "cat", "x": 30.0, "y": 120.0, "tx": 30.0, "ty": 120.0, "s": "sleep", "t": 5.0, "dir": -1, "walk": 0.0, "heart": 0.0}]
var robber = null
var puffs = []
const BOWL = {"dog": Vector2(6, 136), "cat": Vector2(17, 138)}

const SKIN := ["#ffdbac", "#f1c27d", "#e0ac69", "#c68642", "#8d5524"]
const SHIRT := ["#2a2a5a", "#3a5a7a", "#ff4fd8", "#4ff3ff", "#b48cff", "#c6ff4f", "#ff8a3d"]
const SHELL := ["#c8d0dc", "#7fa8c9", "#e0c060", "#c86a6a", "#8ac0a0", "#9a8ac8"]
const GLOW := ["#4ff3ff", "#ff4fd8", "#c6ff4f", "#ffb24f"]


func crate_pos(i: int) -> Vector2:
	var r = 1 if i >= 5 else 0
	return Vector2(70 + (i % 5) * 25, 118 if r else 98)


func crate_spot(i: int) -> Vector2:
	var p = crate_pos(i)
	# tall sprites stand behind the crate facing you, so the record flipping stays visible
	if people_tall():
		return Vector2(p.x + 10, p.y - 1)
	return Vector2(p.x + 10, p.y + 13)


func dig_face() -> int:
	return 0 if people_tall() else 1


func at_register() -> bool:
	if Game.staff("clerk") > 0 or not pl.walk_on:
		return true
	return pl.scene == "in" and pl.pos.distance_to(Vector2(26, 96)) < 6


# ---------- simulation ----------
func pick_genre(y: float) -> Dictionary:
	var gs = Game.GENRES.filter(func(g): return Game.pop(g, y) > 0.0)
	var tot = 0.0
	for g in gs:
		tot += Game.pop(g, y)
	var r = randf() * tot
	for g in gs:
		r -= Game.pop(g, y)
		if r <= 0:
			return g
	return gs[0]


func spawn() -> void:
	var y = Game.year()
	var g = pick_genre(y)
	var roll = randf()
	var kind = "alien" if roll < 0.05 else ["robot", "robot", "cyborg", "human", "human", "human"].pick_random()
	var c = {
		"g": g, "kind": kind, "spr": [1, 3].pick_random(), "pp": randi() % PP_N, "x": DOOR.x, "y": DOOR.y, "st": "in", "t": 0.0,
		"shell": SHELL.pick_random(), "glow": GLOW.pick_random(), "skin": SKIN.pick_random(), "shirt": SHIRT.pick_random(),
		"walk": 0.0, "moving": false, "face": 0, "wait": 0.0, "carry": 0, "bub": "", "bt": 0.0, "seat": -1,
		"ask": randf() < 0.2, "asked": false,
	}
	var i: int = Game.s.slots.find(g.id)
	if i < 0:
		i = randi() % Game.s.slots.size()
	if force_ask:
		# the tutorial wants a shopper with a question, and soon
		c.ask = true
		c.quick = true
		force_ask = false
	var sp = crate_spot(i)
	c.crate = i
	c.flip = randf() * 2.0
	c.tx = sp.x + randf_range(-3, 3)
	c.ty = sp.y + randf_range(0, 2)
	# some shoppers came for cassettes: they head for the tape wall (or look for one)
	if not force_ask and not c.get("quick", false) and randf() < Game.tape_share(y) * (1.0 if Game.up("cass") > 0 else 0.5):
		c.tape = true
		c.ask = false
		c.tx = 76.0 + randf() * 108.0
		c.ty = 96.0 + randf() * 2.0
	if Game.party != null:
		Game.party.guests += 1
	cust.append(c)


func browse(c: Dictionary) -> String:
	if c.get("tape", false):
		return _browse_tapes(c)
	var g: Dictionary = c.g
	var u = int(Game.s.stock.get(g.id, 0))
	if not Game.s.slots.has(g.id) or u <= 0:
		Game.s.mon.miss += 1
		var mk = "miss_empty" if Game.s.slots.has(g.id) else "miss_genre"
		Game.s.mon[mk] = int(Game.s.mon.get(mk, 0)) + 1
		Game.s.rep -= 0.2 if Game.s.slots.has(g.id) else 0.1
		return "miss"
	var chance = 0.6 * Game.buy_mult() * (1.3 if Game.party != null else 1.0)
	if c.get("helped", false):
		chance = 0.97
	if randf() > chance:
		return "browse"
	# half as many shoppers as before, so each one who buys takes home about twice as much
	var q = mini(u, randi_range(9, 17) if Game.party == null else randi_range(4, 9))
	Game.s.stock[g.id] = u - q
	if u - q <= 0:
		Game.say("Your %s crate is sold out! Restock it in the Stock tab." % g.n)
	c.qty = q
	c.amt = q * Game.lp(Game.year()) * Game.PRICES[Game.s.price].mult
	return "buy"


## A tape fan at the cassette wall: no wall or no tapes means a lost sale.
func _browse_tapes(c: Dictionary) -> String:
	var u = int(Game.s.get("tapes", 0))
	if Game.up("cass") == 0 or u <= 0:
		Game.s.mon.miss += 1
		if Game.up("cass") == 0:
			Game.s.mon.tape_miss = int(Game.s.mon.get("tape_miss", 0)) + 1
		Game.s.rep -= 0.1
		if Game.up("cass") > 0:
			Game.say("Out of cassettes! Order a box in the Stock tab.", false)
		return "miss"
	var chance = 0.6 * Game.buy_mult() * (1.3 if Game.party != null else 1.0)
	if randf() > chance:
		return "browse"
	var q = mini(u, randi_range(3, 8))
	Game.s.tapes = u - q
	c.qty = q
	c.amt = q * Game.tape_price() * Game.PRICES[Game.s.price].mult
	return "buy"


# ---------- shopper questions ----------
const HINT := {"rock": "neon night drives and retro synths", "soul": "smooth grooves with a ton of bass", "country": "twangy songs about life on Mars",
	"jazz": "clever, complicated, slightly weird music", "reggae": "slow, floaty low-gravity basslines", "disco": "dance tracks written by AIs",
	"punk": "loud, angry, anti-corporate noise", "newwave": "catchy, glittery hologram bands", "metal": "heavy, loud and clanky stuff",
	"synth": "calm, spacey zero-gravity vibes", "hiphop": "beats and rhymes you feel in your implants", "gabber": "insanely fast kicks for dancing till sunrise",
	"lofi": "rainy-window beats for studying"}
const ACTS := {"rock": ["Night Runner", "Chrome Sunset"], "soul": ["The Brass Androids", "Velvet Circuit"], "country": ["Dusty Rover", "Olympus Mons Boys"],
	"jazz": ["Qubit Quartet", "Miles Away"], "reggae": ["Crater Dub", "Selene Sound"], "disco": ["G.L.I.T.C.H.", "Mirrorball 9"],
	"punk": ["The Firewalls", "Rust Riot"], "newwave": ["Prism Kids", "Holo Hearts"], "metal": ["Gearbox", "Iron Lung 3000"],
	"synth": ["Lagrange", "Drift"], "hiphop": ["MC Synapse", "Lil Byte"], "gabber": ["Kick Kanaal", "Hardcore Henk"], "lofi": ["Rainy Bot", "Tram Window"]}


## Builds a question from a shopper: a favourite act, or a gift for a friend. The right answer is
## the genre they actually came for.
func make_q(c: Dictionary) -> Dictionary:
	var y = Game.year()
	var g: Dictionary = c.g
	var others = Game.GENRES.filter(func(x): return x.id != g.id and Game.pop(x, y) > 0)
	others.shuffle()
	var opts = [{"l": g.n, "ok": true}]
	for o in others.slice(0, 2):
		opts.append({"l": o.n, "ok": false})
	opts.shuffle()
	opts.append({"l": "Sorry, I'm not sure", "skip": true})
	var text: String
	if randf() < 0.5 and ACTS.has(g.id):
		text = "\"I loved the new %s album. What should I try next?\"" % ACTS[g.id].pick_random()
	else:
		text = "\"I'm looking for a gift. My friend loves %s. What should I get?\"" % HINT.get(g.id, "good music")
	return {"text": text, "opts": opts}


func ask_at(p: Vector2):
	for c in cust:
		if c.st == "ask" and absf(c.x - p.x) < 8 and p.y > c.y - 34 and p.y < c.y + 3:
			return c
	return null


## The player's answer: index into c.q.opts. Returns what the shopper says.
func answer(c: Dictionary, i: int) -> String:
	if not cust.has(c) or c.st != "ask":
		return ""
	var o: Dictionary = c.q.opts[i]
	Game.s.flags.ans = 1
	c.bub = ""; c.bt = 0.0
	if o.get("skip", false):
		leave(c)
		return "They shrug and wander out."
	if o.ok:
		c.helped = true
		c.st = "dig"; c.t = 0.6
		Game.s.rep = minf(100.0, Game.s.rep + 0.6)
		c.bub = "h"; c.bt = 1.2
		Sfx.play("coin", -10)
		return ["\"Perfect, thank you!\"", "\"Oh, nice pick. I'll take it.\"", "\"You really know your stuff.\""].pick_random()
	Game.s.rep -= 0.5
	leave(c, "x")
	return ["\"Hmm, not really what I meant.\"", "\"That's not it at all.\"", "\"Never mind, thanks.\""].pick_random()


func _auto_answer(c: Dictionary) -> void:
	c.bub = ""; c.bt = 0.0
	if Game.staff("clerk") > 0 and randf() < 0.4 + 0.15 * Game.staff("clerk"):
		c.helped = true
		c.st = "dig"; c.t = 0.6
		floats.append({"x": c.x, "y": c.y - 22, "t": "+", "life": 1.0})
	else:
		Game.s.rep -= 0.2
		leave(c)


func pay(c: Dictionary) -> void:
	Game.s.cash += c.amt
	Sfx.play("till", -9, randf_range(0.97, 1.03), 1.2)
	Game.s.mon.rev += c.amt
	Game.s.mon.sold += c.qty
	Game.s.total_sold += c.qty
	Game.s.yr.sold += c.qty
	Game.s.rep = minf(100.0, Game.s.rep + 0.08 * (1.5 if Game.perk("talk") else 1.0))
	if Game.party != null:
		Game.party.rev += c.amt
		Game.party.sold += c.qty
	floats.append({"x": c.x, "y": c.y - 20, "t": "+" + str(int(round(c.amt))), "life": 1.6})


func leave(c: Dictionary, bub := "") -> void:
	c.st = "out"; c.tx = DOOR.x; c.ty = DOOR.y; c.bub = bub; c.bt = 1.8; c.seat = -1; c.wps = []


## Send a shopper to chair i along the walkways: over to the aisle, along the lane in front of
## that row, then a step back into the seat.
func seat_route(c: Dictionary, i: int) -> void:
	var wps = seat_via(Vector2(c.x, c.y), i)
	wps.append(seat_front(i))
	c.seat = i
	c.st = "to_seat"
	_next_wp(c, wps)


## The walkway points from p to the lane in front of chair i (not including the final spot).
func seat_via(p: Vector2, i: int) -> Array:
	var lane = LANE_MID if i < 3 else LANE_FRONT
	var wps = []
	if p.x > AISLE_X:
		wps.append(Vector2(p.x, minf(p.y, LANE_TOP)))
		wps.append(Vector2(AISLE_X, LANE_TOP))
	wps.append(Vector2(AISLE_X, lane))
	return wps


## The spot just in front of chair i, where you turn round before sitting back into it.
func seat_front(i: int) -> Vector2:
	var b: Vector2 = LOUNGE[i]
	return Vector2(b.x + 6, LANE_MID if i < 3 else LANE_FRONT)


## Get up: step out in front of the chair, along the lane to the aisle, up to the top lane, out.
func leave_seat(c: Dictionary) -> void:
	var i = int(c.seat)
	var b: Vector2 = LOUNGE[i]
	var lane = LANE_MID if i < 3 else LANE_FRONT
	leave(c)
	_next_wp(c, [Vector2(b.x + 6, lane), Vector2(AISLE_X, lane), Vector2(AISLE_X, LANE_TOP), DOOR])


func _next_wp(c: Dictionary, wps: Array) -> void:
	var p: Vector2 = wps.pop_front()
	c.tx = p.x; c.ty = p.y
	c.wps = wps


## Reached the current target: move on to the next waypoint if there is one. True when done.
func _arrived(c: Dictionary) -> bool:
	var wps: Array = c.get("wps", [])
	if wps.is_empty():
		return true
	_next_wp(c, wps)
	return false


func free_chair() -> int:
	if Game.up("lava") == 0:
		return -1
	var free = []
	for i in LOUNGE.size():
		if not cust.any(func(o): return o.seat == i) and pl.get("seat", -1) != i:
			free.append(i)
	return -1 if free.is_empty() else free.pick_random()


func dancers() -> int:
	return cust.filter(func(o): return o.get("floor", false) and o.st in ["to_dance", "dance"]).size()


func _to_floor(c: Dictionary) -> void:
	c.st = "to_dance"; c.floor = true
	c.tx = FLOOR.position.x + 5 + randf() * (FLOOR.size.x - 10); c.ty = FLOOR.position.y + 3 + randf() * (FLOOR.size.y - 4)


func on_floor(p: Vector2) -> bool:
	return FLOOR.grow(2).has_point(p)


func step(c: Dictionary, dt: float) -> bool:
	var d = Vector2(c.tx - c.x, c.ty - c.y)
	var v = 26.0 * dt
	c.moving = d.length() > 0.5
	if d.length() <= v:
		c.x = c.tx; c.y = c.ty; c.moving = false
		return true
	var n = d.normalized()
	c.x += n.x * v; c.y += n.y * v; c.walk += dt
	c.face = (2 if n.x < 0 else 3) if absf(n.x) > absf(n.y) else (1 if n.y < 0 else 0)
	return false


# ---------- special visitors: one-off guests who walk up to the counter and talk ----------
## [id, earliest month, look, name, lines]. Main applies what each visit does when it ends.
const VIPS := [
	["mayor", 0, {"kind": "human", "pp": 3}, "Mayor van Dijk", ["Ah, the new owner! Mayor van Dijk. I knew your mother, you know. Half the canal did.", "Amsterdam needs places like this, where people still touch music. Welcome, and good luck. You'll need a little of it."]],
	["henk", 3, {"kind": "human", "pp": 6}, "Henk", ["So you're the kid. Your mother and I used to argue about B-sides in this very spot. I always lost.", "I found a box of her old records in my attic. They belong here. Take them."]],
	["mira", 2, {"kind": "human", "pp": 5}, "Mira", ["Hi! I make the coffee at the Green Canal, two bridges down. Everyone keeps saying I have to see this place.", "Okay, wow. It smells like old paper and synthwave in here. I love it."]],
	["critic", 4, {"kind": "robot", "shell": "#c8d0dc", "glow": "#ff3a5a"}, "CRITIC-9000", ["GREETINGS. I AM CRITIC-9000. I REVIEW RECORD SHOPS FOR THE CANAL GAZETTE.", "SCANNING AMBIENCE. SCANNING CRATES. SCANNING YOUR FACE. ONE MOMENT."]],
	["inspector", 6, {"kind": "human", "pp": 3}, "City inspector", ["City inspection. Fire code, crowd limits, the usual. Don't mind me.", "Hmm. Let's see what we've got here."]],
	["kosmo", 8, {"kind": "human", "pp": 7}, "DJ Kosmo", ["Yo! DJ Kosmo. I play the Lunar Dome every weekend. I'm digging for something nobody else has.", "This place is the real deal. I'm telling everyone."]],
]


func vip_def(id: String) -> Array:
	for v in VIPS:
		if v[0] == id:
			return v
	return []


## Now and then, while you're in the shop, a special visitor walks in (each one only once).
func _maybe_vip(dt: float) -> void:
	if Game.party != null or cust.any(func(c): return c.has("vip") and c.st != "out") or not Game.s.flags.has("tut_done"):
		return
	var dk = "vipday%d_%d" % [Game.s.m, Game.day_i()]
	if Game.s.done.has(dk) or randf() > dt / 75.0:
		return
	for v in VIPS:
		if Game.s.flags.has("vip_" + v[0]) or int(Game.s.m) < v[1]:
			continue
		Game.s.flags["vip_" + v[0]] = 1
		Game.s.done[dk] = 1
		var c = {"vip": v[0], "g": Game.GENRES[0], "spr": 1, "x": DOOR.x, "y": DOOR.y, "tx": 84.0, "ty": 104.0, "st": "vip_in", "t": 0.0,
			"walk": 0.0, "moving": false, "face": 0, "wait": 0.0, "carry": 0, "bub": "", "bt": 0.0, "seat": -1, "ask": false, "asked": true}
		c.merge(v[2], true)
		if not c.has("shell"):
			c.shell = "#c8d0dc"; c.glow = "#4ff3ff"
		cust.append(c)
		Sfx.play("chime", -6)
		return


func sim(dt: float) -> void:
	if pl.get("scene", "") == "in":
		_maybe_vip(dt)
	var df = 1.0 - 0.6 * cos(TAU * Game.dayf())
	# a normal day brings a steady trickle; a party or release night packs the place out
	var rate = 3.2 if Game.party != null else 0.5
	if randf() < dt * Game.visits() / Game.PACE * df * rate and cust.size() < (32 if Game.party != null else 14):
		spawn()
	for i in queue.size():
		# the first in line steps right up to the counter; the rest wait behind
		if i == 0:
			queue[i].tx = 64; queue[i].ty = 101
		else:
			queue[i].tx = 66 + (i - 1) * 8; queue[i].ty = 112
	for c in cust:
		c.bt -= dt
		var at = step(c, dt)
		if c.t > 0:
			c.t -= dt
		match c.st:
			"in":
				if at:
					c.st = "dig"; c.t = (0.8 if c.get("quick", false) else 3.0 + randf() * 2.0); c.face = 1 if c.get("tape", false) else dig_face()
			"vip_in":
				if at:
					c.st = "vip_wait"; c.face = 2
			"vip_wait":
				# up at the counter: start talking as soon as nothing else is on screen
				c.face = 2
				var mn = get_tree().current_scene
				if mn != null and mn.convo == null and mn.overlay == null and mn.story == null:
					c.st = "vip_talking"
					mn.vip_talk(c)
			"vip_talking":
				c.face = 2
			"ask":
				# waiting for an answer; after a while they give up (a clerk bot may step in)
				c.face = 0
				if c.t <= 0:
					_auto_answer(c)
			"dig":
				c.face = 1 if c.get("tape", false) else dig_face()
				c.flip = c.get("flip", 0.0) + dt
				if c.t <= 0 and c.get("ask", false) and not c.get("asked", false):
					c.asked = true
					c.q = make_q(c)
					c.st = "ask"; c.t = 14.0; c.bub = "ask"; c.bt = 14.0
				elif c.t <= 0:
					var o = browse(c)
					if o == "buy":
						# pull the records out of the crate, then carry them to the till
						c.st = "pull"; c.t = 0.7
					elif o == "miss":
						c.st = "sad"; c.t = 1.6; c.bub = "?"; c.bt = 1.6
					else:
						var ch = free_chair()
						if Game.party != null and randf() < 0.65:
							c.st = "to_dance"; c.tx = 70 + randf() * 110; c.ty = 120 + randf() * 20
						elif dancers() < (3 if Game.staff("dj") > 0 else 2) and randf() < 0.75:
							_to_floor(c)
						elif ch >= 0 and randf() < 0.6:
							seat_route(c, ch)
						else:
							leave(c)
			"pull":
				c.face = 1 if c.get("tape", false) else dig_face()
				if c.t <= 0:
					c.carry = 1; c.st = "q"; queue.append(c)
			"sad":
				if c.t <= 0:
					leave(c)
			"to_seat":
				if at and _arrived(c):
					# in front of the chair: turn to face the room, a beat, then sit back into it
					c.st = "sitdown"; c.t = 0.25; c.face = 0; c.moving = false
			"sitdown":
				c.face = 0
				if c.t <= 0:
					var sb: Vector2 = LOUNGE[c.seat]
					c.x = sb.x + 6; c.y = sb.y + 5
					c.tx = c.x; c.ty = c.y
					c.st = "seat"; c.t = 7.0 + randf() * 8.0
			"to_dance":
				if at:
					c.st = "dance"; c.t = (8.0 + randf() * 7.0) if c.get("floor", false) else (3.0 + randf() * 3.0)
			"dance":
				if c.t <= 0:
					leave(c, "h")
			"seat":
				if c.t <= 0:
					leave_seat(c)
			"q":
				c.wait += dt
				if queue[0] != c and c.wait > 30.0 * (1.5 if Game.perk("patient") else 1.0):
					queue.erase(c)
					if c.get("tape", false):
						Game.s.tapes = int(Game.s.get("tapes", 0)) + c.qty
					else:
						Game.s.stock[c.g.id] = int(Game.s.stock.get(c.g.id, 0)) + c.qty
					Game.s.rep -= 0.4; Game.s.mon.angry += 1; c.carry = 0
					leave(c, "x")
			"out":
				if at and _arrived(c):
					c.dead = true
	if not queue.is_empty():
		var h: Dictionary = queue[0]
		if h.st == "q" and Vector2(h.x - h.tx, h.y - h.ty).length() < 1.5:
			h.st = "pay"; serve_t = 0.0; h.face = 2
		if h.st == "pay" and at_register():
			serve_t += dt
			if serve_t >= Game.serve_dur():
				queue.pop_front(); pay(h); h.carry = 2
				var ch = free_chair()
				if dancers() < 2 and randf() < 0.45:
					_to_floor(h); h.bub = "h"; h.bt = 1.5
				elif ch >= 0 and randf() < 0.4:
					seat_route(h, ch); h.bub = "h"; h.bt = 1.5
				else:
					leave(h, "h")
				serve_t = 0.0
	if pl.get("dance", false) and pl.walk_on and pl.scene == "in" and on_floor(pl.pos) and not pl.moving:
		for c in cust:
			if c.st == "dance" and c.bt <= 0 and randf() < dt * 0.25:
				c.bub = "h"; c.bt = 1.2
	cust = cust.filter(func(c): return not c.get("dead", false))
	Game.s.rep = clampf(Game.s.rep, 0.0, 100.0)
	_pets(dt)
	_robber(dt)
	if Game.staff("buyer") > 0 or Game.rd("drones"):
		restock_t += dt
		if restock_t > 1.0:
			restock_t = 0.0
			for id in Game.s.slots:
				if id != null and int(Game.s.stock.get(id, 0)) < 20 and Game.s.cash >= Game.crate_cost():
					Game.buy_crate(id, 1)
			if Game.up("cass") > 0 and int(Game.s.get("tapes", 0)) < 10 and Game.s.cash >= Game.tape_box_cost():
				Game.buy_tapes(1)


func _process(dt: float) -> void:
	tp += dt
	for f in floats:
		f.y -= 7 * dt; f.life -= dt
	floats = floats.filter(func(f): return f.life > 0)
	for c in cust:
		if c.st == "seat" and int(c.x * 7 + c.y * 3) % 10 < 7 and randf() < dt * 2.2:
			puffs.append({"x": LOUNGE[c.seat].x + 9, "y": LOUNGE[c.seat].y - 5, "vx": randf_range(-2, 2), "life": 3.0, "r": 0.8})
	for q in puffs:
		q.life -= dt; q.y -= 5 * dt; q.x += q.vx * dt; q.r += dt * 1.7
	puffs = puffs.filter(func(q): return q.life > 0)
	queue_redraw()


# ---------- clicks in walk mode ----------
func click(p: Vector2) -> Dictionary:
	if p.x > 222 and p.y > 26 and p.y < 100:
		return {"to": Vector2(238, 99), "act": "exit"}
	if p.x >= 4 and p.x <= 62 and p.y >= 78 and p.y <= 107:
		return {"to": Vector2(26, 96), "act": "till"}
	if Game.up("lava") > 0:
		for i in LOUNGE.size():
			var b: Vector2 = LOUNGE[i]
			if p.x >= b.x - 2 and p.x <= b.x + 14 and p.y >= b.y - 8 and p.y <= b.y + 8:
				return {"to": seat_front(i), "act": "sit", "i": i, "via": seat_via(pl.pos, i)}
	if on_floor(p):
		return {"to": Vector2(clampf(p.x, FLOOR.position.x + 4, FLOOR.end.x - 4), clampf(p.y, FLOOR.position.y + 4, 142)), "act": "dance"}
	for i in Game.s.slots.size():
		var cp = crate_pos(i)
		if p.x >= cp.x - 2 and p.x <= cp.x + 22 and p.y >= cp.y - 8 and p.y <= cp.y + 11:
			var sp = crate_spot(i)
			return {"to": Vector2(sp.x, minf(142, sp.y + 3)), "act": "crate", "i": i}
	return {"to": Vector2(clampf(p.x, 6, 244), clampf(p.y, 99, 142)), "act": ""}


# ---------- drawing ----------
var win_walkers = []
var win_t = 0.0


func _era():
	var y = Game.year()
	var e = 0 if y < 2075 else 1 if y < 2080 else 2 if y < 2085 else 3
	var E = [{"w": "#1c2a3a", "l": "#3a5068", "n": "#4ff3ff", "f": ["#2a3446", "#222a3a"]}, {"w": "#2a1038", "l": "#5a1e70", "n": "#ff4fd8", "f": ["#2a1838", "#22122e"]},
		{"w": "#101830", "l": "#1e3a6a", "n": "#5a8cff", "f": ["#141e36", "#101830"]}, {"w": "#07070f", "l": "#1a1a3a", "n": "#c6ff4f", "f": ["#0e0e1a", "#141428"]}][e]
	if Game.up("decor") > 0:
		for d in Game.DECOR:
			if d.id == Game.s.decor and d.has("w"):
				E = {"w": d.w, "l": C(d.w).lightened(0.18).to_html(false), "n": d.neon, "f": d.f}
				e = [0, 1, 2, 2, 1][(Game.DECOR.find(d) - 1) % 5]
	return [e, E]


func _draw() -> void:
	var ee = _era()
	var e = ee[0]
	var E = ee[1]
	var f: float = 0.93 if Game.party != null else Game.dayf()
	var neon = C(E.n)
	win_t -= 1.0 / 60.0
	if win_t <= 0:
		win_t = 1 + randf() * 2.2
		var d = 1 if randf() < 0.5 else -1
		win_walkers.append({"k": "bike" if randf() < 0.62 else "boat", "d": d, "p": 0.0 if d > 0 else 1.0, "v": 0.07 + randf() * 0.06, "c": ["#ff4fd8", "#4ff3ff", "#ffb24f", "#e8e4dc", "#c6ff4f"].pick_random()})
	for w in win_walkers:
		w.p += w.d * w.v / 60.0 * (0.4 if w.k == "boat" else 1.0)
	win_walkers = win_walkers.filter(func(w): return w.p >= 0 and w.p <= 1)
	# wallpaper
	R(0, 0, 256, 70, E.w)
	if e == 0:
		for x in range(0, 256, 16):
			R(x, 0, 1, 70, E.l); R(x + 8, 0, 1, 70, C(E.w).lightened(0.08)); R(x + 3, 6, 1, 1, E.l); R(x + 3, 62, 1, 1, E.l)
	elif e == 1:
		for yy in range(4, 70, 10):
			R(0, yy, 256, 1, E.l)
			for x in range((yy * 7) % 20, 256, 40):
				R(x, yy, 3, 1, neon)
	elif e == 2:
		for x in range(0, 256, 12):
			R(x, 0, 1, 70, E.l)
		for yy in range(0, 70, 12):
			R(0, yy, 256, 1, E.l)
		for i in 12:
			if fmod(tp * 2 + i, 5.0) < 1:
				R((i * 67) % 252, (i * 29) % 64, 2, 2, neon)
	else:
		for i in 30:
			var x = (i * 61) % 250
			var yy = (i * 37) % 64
			R(x, yy, 8, 1, E.l); R(x + 8, yy, 1, 5, E.l)
			if i % 5 == 0:
				R(x + 8, yy + 5, 1, 1, C("#ff4fd8") if i % 2 else C("#4ff3ff"))
	R(0, 70, 256, 18, C("#141824"))
	for x in range(0, 256, 14):
		R(x, 74, 8, 1, C("#232a3a")); R(x, 77, 8, 1, C("#232a3a")); R(x, 80, 8, 1, C("#232a3a"))
	R(0, 70, 256, 1, neon); R(0, 87, 256, 1, C("#2a3446"))
	for x in range(0, 256, 8):
		for yy in range(88, 144, 8):
			R(x, yy, 8, 8, C(E.f[((x + yy) / 8) % 2]))
	for x in range(0, 256, 16):
		R(x, 88, 1, 56, Color(0.31, 0.95, 1, 0.08))
	for yy in range(96, 144, 16):
		R(0, yy, 256, 1, Color(0.31, 0.95, 1, 0.08))
	vgrad(0, 88, 256, 20, Color(1, 1, 1, 0.07), Color(1, 1, 1, 0)); vgrad(0, 108, 256, 36, Color(0, 0, 0, 0), Color(0, 0, 0, 0.25))
	_dance_floor()
	# shop sign
	R(68, 3, 124, 15, C("#05060c")); R(68, 3, 124, 1, neon); R(68, 17, 124, 1, neon); R(68, 3, 1, 15, neon); R(191, 3, 1, 15, neon)
	var sc = C("#ff4fd8") if Game.up("neon") > 0 else neon
	var flick = sin(tp * 23) < -0.97
	if not flick:
		glow2(130, 11, 40, sc, 0.25)
	text(130, 14.5, String(Game.s.name).to_upper(), 8, C("#ffd1f4") if Game.up("neon") > 0 else C("#c8f8ff"), true, 118, sc)
	# posters
	var pc = ["#ff4fd8", "#4ff3ff", "#c6ff4f", "#ffb24f", "#b48cff"]
	for i in 1:
		var x = 160
		var yy = 22
		var c = C(pc[i])
		R(x, yy, 16, 22, Color(0.04, 0.05, 0.12, 0.85)); R(x, yy, 16, 1, c); R(x, yy + 21, 16, 1, c); R(x, yy, 1, 22, c); R(x + 15, yy, 1, 22, c)
		var b = int(tp * 2 + i) % 2
		R(x + 5, yy + 4 + b, 6, 6, c); R(x + 7, yy + 6 + b, 2, 2, C("#05060c")); R(x + 3, yy + 14, 10, 1, c); R(x + 3, yy + 17, 7, 1, Color(1, 1, 1, 0.4))
	R(70, 58, 122, 2, neon); R(70, 60, 122, 1, Color(0.31, 0.95, 1, 0.25))
	_record_wall()
	_dust()
	# front window
	R(2, 9, 60, 61, C("#2a3446")); R(4, 11, 56, 57, C("#c8d0dc"))
	canal_view(5, 12, 54, 55, f, win_walkers)
	R(31, 12, 2, 55, C("#c8d0dc")); R(5, 37, 54, 2, C("#c8d0dc")); R(5, 12, 54, 1, Color(1, 1, 1, 0.35))
	if int(tp * 1.3) % 7:
		spr("signOpen", 17, 44)
	R(1, 67, 62, 3, C("#c8d0dc"))
	for fl in [[8, "#ff4f6a"], [12, "#ffb24f"], [16, "#ffe24f"], [20, "#ff4f6a"], [44, "#ff8a3d"], [48, "#ff4f6a"], [52, "#ffe24f"]]:
		R(fl[0], 63, 1, 4, C("#3a8a4a")); R(fl[0] - 1, 61, 3, 2, C(fl[1]))
	R(6, 66, 18, 1, C("#7a4a3a")); R(42, 66, 13, 1, C("#7a4a3a"))
	if Game.up("cass") > 0:
		_tape_wall(neon)
	if Game.up("lava") > 0:
		_tv(196, 71)
	if Game.up("fish") > 0:
		_tank(194, 42)
	if Game.up("stereo") > 0:
		for x in [64, 190]:
			var pp = int(absf(sin(tp * 8.0)) * 2.0)
			R(x, 24, 7, 13, C("#141824")); R(x + 1, 26 - pp / 2.0, 5, 4 + pp / 2.0, C("#3a4458")); R(x + 2, 27, 3, 2, neon); R(x + 1, 31, 5, 4, C("#3a4458")); R(x + 2, 32, 3, 2, neon)
	# door with the canal behind it
	R(222, 26, 32, 62, C("#2a3446"))
	canal_view(225, 29, 26, 38, f)
	R(228, 32, 2, 12, Color(1, 1, 1, 0.3)); R(231, 32, 1, 8, Color(1, 1, 1, 0.3)); R(225, 67, 26, 19, C("#1c2232")); R(237, 67, 1, 19, C("#4ff3ff")); R(225, 67, 26, 1, C("#4ff3ff"))
	if Game.up("neon") > 0:
		var rx = roundf(absf(cos(tp * 3)) * 6) + 1
		R(238 - rx, 44, rx * 2, 10, Color(1, 0.31, 0.85, 0.55)); R(238 - maxf(1, floorf(rx / 3)), 47, maxf(2, floorf(rx / 3) * 2), 4, C("#4ff3ff"))
	# items sorted by depth
	var items: Array = []
	for i in Game.s.slots.size():
		var cp = crate_pos(i)
		items.append([cp.y + 10, _crate.bind(i)])
	if Game.up("booth") > 0:
		items.append([97, _pod.bind(207, 67)])
	if Game.up("lava") > 0:
		for i in LOUNGE.size():
			items.append([LOUNGE[i].y - 0.5, _chair_back.bind(i)])
			items.append([LOUNGE[i].y + 8, _chair.bind(i)])
	if Game.staff("dj") > 0:
		items.append([120, _fox_dj.bind(44, 121)])
		items.append([128, _dj_booth])
	items.append([107, _counter])
	items.append([139, _bowls])
	for p in pets:
		items.append([p.y, _pet.bind(p)])
	if robber != null:
		items.append([robber.y, _draw_robber])
	for c in cust:
		# a shopper sitting down (or about to) is drawn between the chair back and its front
		var near_seat = c.st == "seat"
		items.append([LOUNGE[c.seat].y + 4 if near_seat else c.y, _cust.bind(c)])
	if pl.walk_on and pl.scene == "in" and pl.get("seat", -1) < 0:
		items.append([pl.pos.y, _player])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()
	_lights(f, neon)
	if rainy():
		for i in 14:
			var wx = 6 + (i * 17) % 52
			var wy = 13 + fmod(i * 23 + tp * (6 + i % 4) * 3, 52)
			Rf(wx, wy, T, 1 + (i % 3) * T, Color(0.86, 0.94, 1, 0.55)); Rf(wx, wy - 2, T, 2, Color(0.86, 0.94, 1, 0.15))
	for c in cust:
		_bubble(c)
	for q in puffs:
		draw_circle(Vector2(q.x, q.y), q.r, Color(0.85, 0.88, 0.85, q.life / 3.0 * 0.35))
	for fl2 in floats:
		text(fl2.x, fl2.y, fl2.t, 6, Color(0.5, 1.0, 0.4, clampf(fl2.life, 0, 1)))
	if Game.party != null:
		draw_rect(Rect2(0, 0, 256, 144), Color(0.04, 0.02, 0.16, 0.35))
		for i in 4:
			glow2(128 + sin(tp * (0.9 + i * 0.37) + i * 2) * 100, 116 + cos(tp * (1.1 + i * 0.23) + i) * 22, 30, [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f")][i], 0.3)
		R(203, 0, 1, 5, C("#888"))
		for yy in 6:
			for xx in 6:
				R(200 + xx, 5 + yy, 1, 1, C("#ffffff") if (xx + yy + int(tp * 6)) % 3 == 0 else C("#c8d0dc"))
		for i in 30:
			Rf(fmod(i * 37 + tp * (10 + i % 5 * 4), 256), fmod(i * 53 + tp * (18 + i % 7 * 3), 144), T * 2, T * 2, [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f")][i % 4])
	elif f > 0.8:
		draw_rect(Rect2(0, 0, 256, 144), Color(0.04, 0.02, 0.16, (f - 0.8) / 0.2 * 0.25))
	screen_fx(0.35 + maxf(0, (f - 0.6) / 0.4) * 0.15)


func _lights(f: float, neon: Color) -> void:
	var night = maxf(0, (f - 0.6) / 0.4)
	glow2(31, 50, 16, C("#ff4fd8"), 0.14)
	if Game.up("lava") > 0:
		glow2(208, 80, 22, Color.from_hsv(fmod(tp * 0.07, 1.0), 0.9, 1.0), 0.14)
	if Game.up("fish") > 0:
		glow2(209, 54, 20, C("#4f8cff"), 0.16)
	glow2(32, 96, 46, C("#8cd2ff"), 0.10 * (1 - night * 0.7))
	glow2(238, 92, 30, C("#8cd2ff"), 0.08 * (1 - night * 0.7))
	glow2(130, 59, 60, C("#4ff3ff"), 0.05 + night * 0.05)
	glow2(15, 86, 16, C("#4ff3ff"), 0.12)
	if Game.up("neon") > 0:
		glow2(238, 49, 20, C("#ff4fd8"), 0.18)
	if Game.up("booth") > 0:
		glow2(214, 107, 20, C("#4ff3ff"), 0.12)


func _record_wall() -> void:
	var held = Game.s.slots.filter(func(x): return x != null)
	if held.is_empty():
		held = ["rock"]
	var o = int(Game.s.m) * 5
	R(70, 47, 122, 1, C("#3a2a1a"))
	for i in 11:
		var x = 71 + i * 11
		cover(x, 48, 10, held[(i * 7 + o) % held.size()], i * 5 + o, i)
		Rf(x + 3, 58.5, 4, 1, C("#f4f1e8")); Rf(x + 3.6, 58.8, 2.8, T, C("#c83a3a"))
	if Game.up("posters") == 0:
		for r in 2:
			for c2 in 6:
				var x2 = 75 + c2 * 13
				var y2 = 22 + r * 12
				Rf(x2 + 4.5, y2 - 1, 1, 1, C("#7a8aa0"))
				cover(x2, y2, 10, held[(r * 6 + c2 + 3 + o) % held.size()], (r * 6 + c2) * 7 + o + 3, r * 6 + c2 + 2)
		text(152, 26, "STAFF PICKS", 3, C("#ffd27a"), false)
	else:
		for i in 4:
			_holo_poster(i, 74 + i * 20, 21)
	R(70, 19, 122, 1, C("#2a2a34"))
	for k in 5:
		var lx = 80 + k * 25
		R(lx - 1, 19, 3, 2, C("#3a3a48")); R(lx, 21, 1, 1, C("#ffe9a8"))
		draw_primitive(PackedVector2Array([Vector2(lx - 1, 21), Vector2(lx + 2, 21), Vector2(lx + 10, 60)]), PackedColorArray([Color(1, 0.91, 0.66, 0.16), Color(1, 0.91, 0.66, 0.16), Color(1, 0.91, 0.66, 0)]), PackedVector2Array())
		draw_primitive(PackedVector2Array([Vector2(lx - 1, 21), Vector2(lx + 10, 60), Vector2(lx - 9, 60)]), PackedColorArray([Color(1, 0.91, 0.66, 0.16), Color(1, 0.91, 0.66, 0), Color(1, 0.91, 0.66, 0)]), PackedVector2Array())


func _counter() -> void:
	if not (pl.walk_on and pl.scene == "in"):
		shopkeeper(REG.x, REG.y, 0, false, 0.0)
	for i in Game.staff("clerk"):
		person({"kind": "robot", "shell": SHELL[i], "glow": GLOW[i]}, 36 + i * 8, 96)
	var neon = C(_era()[1].n)
	if not obj("counter", Rect2(3, 80, 59, 27)):
		R(4, 90, 58, 3, C("#c8d0dc")); R(4, 93, 58, 14, C("#1c2232")); spr("plant1", 3, 82); R(4, 104, 58, 1, neon)
		for x in range(10, 62, 12):
			R(x, 95, 6, 1, C("#2a3446"))
		var paying = not queue.is_empty() and queue[0].st == "pay"
		R(9, 81, 12, 9, Color(0.31, 0.95, 1, 0.25)); R(9, 81, 12, 1, C("#4ff3ff")); R(14, 88, 2, 2, C("#7a8aa0")); R(10, 83, 10, 1, C("#c6ff4f") if paying and int(tp * 6) % 2 else C("#4ff3ff")); R(10, 85, 6, 1, C("#4ff3ff"))
	if not queue.is_empty() and queue[0].st == "pay" and at_register():
		var h: Dictionary = queue[0]
		var pr = clampf(serve_t / Game.serve_dur(), 0.0, 1.0)
		var skin = C("#f1c27d")
		var bx = 36.0 + (maxf(0, pr - 0.85) / 0.15 * 22.0)
		# the open bag waits on the counter
		R(bx, 83, 7, 7, C("#ff4fd8")); R(bx, 83, 7, 1, C("#ffd1f4")); R(bx + 2, 86, 3, 2, C("#ffffff"))
		if pr < 0.2:
			# the customer slides their records across the counter
			var q = pr / 0.2
			var sx = lerpf(h.x - 6, 26, q)
			var sy = lerpf(h.y - 10, 83, q)
			cover(sx, sy, 7, h.g.id, int(h.get("crate", 0)) * 7 + 3, 1)
		elif pr < 0.82:
			# the shopkeeper scans them, then slides them into the bag
			var q2 = (pr - 0.2) / 0.62
			var sx2 = 26.0 + maxf(0, q2 - 0.4) / 0.6 * 11.0
			var sy2 = 83.0 + maxf(0, q2 - 0.4) / 0.6 * 4.0
			var vis = 7.0 - maxf(0, q2 - 0.7) / 0.3 * 5.0
			cover(sx2, sy2, 7, h.g.id, int(h.get("crate", 0)) * 7 + 3, 1)
			if q2 > 0.4:
				# redraw the bag's front so the records slip inside it
				R(bx, 85, 7, 5, C("#ff4fd8")); R(bx + 2, 86, 3, 2, C("#ffffff"))
			if q2 < 0.4 and int(tp * 10) % 3 == 0:
				R(sx2, sy2 + 3, 7, T, C("#ff3a3a"))
			R(24, 88, minf(4, sx2 - 22), 1, skin)
		else:
			R(bx - 2, 86, 2, 1, skin)


func _crate(i: int) -> void:
	var p = crate_pos(i)
	var id = Game.s.slots[i]
	var g = Game.genre(id) if id != null else null
	var c = C(g.c) if g != null else C("#3a4458")
	var u = int(Game.s.stock.get(id, 0)) if id != null else 0
	var n = mini(7, int(ceil(u / 12.0)))
	for j in n:
		R(p.x + 2 + j * 2.3, p.y - 6 + (j % 2), 2, 7, c if j % 2 else C("#111"))
	Rf(p.x + 1, p.y + 10, 20, 1, Color(0, 0, 0, 0.35))
	for j in n:
		Rf(p.x + 2 + j * 2.3, p.y - 6 + (j % 2), T, 7, Color(1, 1, 1, 0.22))
	if obj("crate", Rect2(p.x, p.y, 20, 10)):
		R(p.x + 6, p.y + 3, 8, 3, c if g != null else C("#555"))
	else:
		R(p.x, p.y, 20, 10, C("#2a3446")); R(p.x, p.y, 20, 1, C("#7a8aa0")); Rf(p.x + 1, p.y + 1, 18, T, Color(1, 1, 1, 0.18)); Rf(p.x + 1, p.y + 8 + T, 18, T * 2, Color(0, 0, 0, 0.3)); Rf(p.x, p.y + T * 2, T, 10 - T * 2, Color(1, 1, 1, 0.1))
		R(p.x, p.y + 9, 20, 1, c); R(p.x, p.y, 1, 10, C("#3a4458")); R(p.x + 19, p.y, 1, 10, C("#3a4458")); R(p.x + 6, p.y + 3, 8, 3, c if g != null else C("#555")); R(p.x + 7, p.y + 4, 6, 1, Color(1, 1, 1, 0.4))
	if id != null and u <= 0 and sin(tp * 8.0) > 0:
		R(p.x + 1, p.y - 7, 18, 6, C("#e0302a")); R(p.x + 3, p.y - 5, 14, 2, C("#ffffff"))
	if id == null or n == 0:
		return
	for cu in cust:
		if cu.get("crate", -1) != i:
			continue
		var hand = C("#f1c27d") if cu.kind == "human" else C(cu.get("shell", "#c8d0dc"))
		if cu.st == "dig" and absf(cu.x - (p.x + 10)) < 8:
			# flip through the records one by one: each album lifts so you see its cover, then drops back
			var k: float = cu.get("flip", 0.0)
			var step = 1.3
			var j = int(k / step) % n
			var ph = fmod(k, step) / step
			var lift = sin(ph * PI) * 4.0
			var rx = p.x + 2 + j * 2.3
			R(rx - 3, p.y - 6 - lift, 7, 7, C("#141824"))
			cover(rx - 3, p.y - 6 - lift, 7, id, i * 7 + int(k / step), 1)
			Rf(rx - 3, p.y - 6 - lift, 7, T, Color(1, 1, 1, 0.35))
			R(rx - 4, p.y - 2 - lift * 0.6, 1, 2, hand); R(rx + 4, p.y - 2 - lift * 0.6, 1, 2, hand)
		elif cu.st == "pull":
			# pull the chosen records up and out toward their hands
			var q = clampf(1.0 - cu.t / 0.7, 0.0, 1.0)
			var rx2 = lerpf(p.x + 7, cu.x + 2, q)
			var ry2 = p.y - 6 - sin(q * PI) * 8.0 + q * 2.0
			cover(rx2, ry2, 7, id, i * 7 + 3, 1)
			R(rx2 - 1, ry2 + 3, 1, 2, hand); R(rx2 + 7, ry2 + 3, 1, 2, hand)


func _cust(c: Dictionary) -> void:
	if c.st == "seat":
		var b: Vector2 = LOUNGE[c.seat]
		var h = roundf(sin(tp * 2.0 + c.seat) * 0.6)
		# sunk into the seat: drawn lower, so the chair's deep front hides the legs and hips and
		# only the head and shoulders show above it
		var smoker = int(c.x * 7 + c.y * 3) % 10 < 7
		var drag = smoker and fmod(tp * 0.5 + c.seat * 0.37, 3.0) < 0.6
		# townsfolk have real seated frames (tools/make_sit.py): leaning back, or taking a drag
		var st = load_art("res://art/characters/people_sit.png")
		var pp = int(c.get("pp", 0))
		if c.kind == "human" and st != null and (pp + 1) * 32 <= st.get_width():
			var top = roundf(b.y + h) + SIT_TOP
			draw_texture_rect_region(st, Rect2(roundf(b.x + 6) - 8, top, 16, 16), Rect2(pp * 32 + (16 if drag else 0), 0, 16, 16))
			if smoker and not drag:
				# the cigarette rests between the fingers on the right knee, smouldering
				R(b.x + 10, top + 13, 2, 1, C("#f4f1e8"))
				R(b.x + 12, top + 13, 1, 1, C("#ff8a3d") if int(tp * 3 + c.seat) % 2 else C("#ffd27a"))
			return
		# robots, cyborgs and aliens have their own seated drawing: knees forward, lap on the seat
		person(c.merged({"moving": false, "face": 0, "sit": true}), b.x + 6, roundf(b.y + h) + 5)
		if smoker:
			# a cigarette in hand, raised to the lips now and then, its tip glowing
			var t = people_tex()
			var fh = t.get_height() / 4.0 if t != null else 16.0
			var feet = b.y + 5 + sit_drop() + h
			var cy = feet - fh * (0.62 if drag else 0.45)
			var cx = b.x + 6 + (2 if drag else 4)
			R(cx, cy, 2, 1, C("#f4f1e8"))
			R(cx + 2, cy, 1, 1, C("#ff8a3d") if drag or int(tp * 3) % 2 else C("#ffd27a"))
		return
	if c.st == "dance":
		var d = dance_pose(tp, c.x * 0.37 + c.y)
		person(c.merged({"face": d.row, "moving": d.moving, "walk": d.walk}), c.x + d.dx, c.y + d.dy)
	elif c.st == "sad":
		# shakes their head: not what they came for
		person(c.merged({"face": 2 if int(tp * 6) % 2 else 3, "moving": false}), c.x, c.y)
	elif c.st in ["q", "pay"] and not c.moving and not queue.is_empty() and queue[0] == c:
		person(c.merged({"face": 2}), c.x, c.y)
	elif c.st == "q" and not c.moving:
		# waiting in line: glance around now and then, nod to the music
		var g = fmod(tp * 0.4 + c.x * 0.13, 4.0)
		person(c.merged({"face": 2 if g < 0.5 else 3 if g > 3.4 else 0}), c.x, c.y)
	else:
		person(c, c.x, c.y)
	var handed = c.st == "pay" and at_register() and serve_t / Game.serve_dur() > 0.2
	if c.carry == 1 and not handed:
		_held_records(c)
	elif c.carry == 2:
		_held_bag(c)


## One cassette, 6x4, with a coloured label and the two reel holes.
func tape(x: float, y: float, c) -> void:
	R(x, y, 6, 4, C("#1c1c24"))
	Rf(x + T, y + T, 6 - T * 2, 1 + T, c)
	Rf(x + 1 + T, y + 2, 1, 1, C("#d8d8e0")); Rf(x + 3 + T * 2, y + 2, 1, 1, C("#d8d8e0"))
	Rf(x + 2 + T, y + 2 + T, 1 + T, T, C("#555"))
	Rf(x, y, 6, T, Color(1, 1, 1, 0.3))


## The cassette wall: two shelves of tapes along the back wall, labels in your crates' colours.
## The shelves empty out as stock runs down.
func _tape_wall(neon: Color) -> void:
	R(68, 71, 124, 16, C("#0c1020")); R(68, 71, 124, T, neon); Rf(68, 87 - T, 124, T, Color(0.31, 0.95, 1, 0.4))
	var sl = Game.s.slots.filter(func(x): return x != null)
	var pal = sl.map(func(id): return C(Game.genre(id).c)) if sl.size() > 0 else [C("#ff4fd8"), C("#4ff3ff")]
	var X = [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f"), C("#e8f4ff"), C("#b48cff")]
	var shown = mini(38, int(ceil(int(Game.s.get("tapes", 0)) / 2.0)))
	var n = 0
	for r in 2:
		R(69, 77 + r * 8, 122, 1, C("#3a4458"))
		for i in 19:
			if n >= shown:
				break
			n += 1
			var x = 71 + i * 6.3
			var c = pal[(i + r) % pal.size()] if (i + r * 3) % 4 == 0 else X[(i * 5 + r * 2 + int(Game.s.m)) % X.size()]
			tape(roundf(x * 3.0) / 3.0, 72 + r * 8, c)
	if shown == 0:
		text(130, 81, "OUT OF TAPES", 3, C("#ff8a8a"))


## A small stack of records carried at the hip, on the side they're facing.
func _held_records(c: Dictionary) -> void:
	var f = int(c.get("face", 0))
	var hx = c.x - 8 if f == 2 else c.x + 3
	var hy = c.y - 9 + (roundf(absf(sin(c.walk * 8.0))) if c.moving else 0.0)
	if f == 1:
		hx = c.x + 2
		hy -= 1
	if c.get("tape", false):
		for k in mini(3, int(c.get("qty", 3)) / 2 + 1):
			tape(hx, hy + 1 + k * 2 - 2, GLOW[(int(c.get("crate", 0)) + k) % GLOW.size()])
	else:
		cover(hx, hy, 6, c.g.id, int(c.get("crate", 0)) * 7 + 3, 1)
		Rf(hx, hy, 6, T, Color(1, 1, 1, 0.35))
	R(hx + (5 if f != 2 else 0), hy + 2, 1, 2, C("#f1c27d"))


## The shop's pink bag with a record poking out.
func _held_bag(c: Dictionary) -> void:
	var f = int(c.get("face", 0))
	var bx = c.x - 9 if f == 2 else c.x + 3
	var by = c.y - 8 + (roundf(absf(sin(c.walk * 8.0))) if c.moving else 0.0)
	R(bx + 1, by - 2, 4, 2, C(c.g.c)); R(bx + 2, by - 2, 2, 1, C("#141824"))
	R(bx, by, 6, 7, C("#ff4fd8")); R(bx, by, 6, 1, C("#ffd1f4")); R(bx + 2, by + 3, 2, 2, C("#ffffff"))
	R(bx + 1, by - 1, 1, 1, C("#c83aa0")); R(bx + 4, by - 1, 1, 1, C("#c83aa0"))


## Seated frames are 16 px tall with the lap on row 14: drawn this far above the chair's seat
## line, the lap rests on the cushion and the chair front hides the tucked-in shoes.
const SIT_TOP := -13


## How far a sitting person sinks below standing height (about a third of their sprite).
func sit_drop() -> float:
	var t = people_tex()
	return roundf((t.get_height() / 4.0 if t != null else 16.0) * 0.06)


func _clip_person(c: Dictionary, x: float, yy: float, cut: float) -> void:
	# townsfolk from the sheet are cropped at the bottom of the seat front, so no legs or feet
	# poke out below the chair; the chair front (drawn next) covers the hips
	var t = people_tex()
	if c.kind == "human" and t != null:
		var fh = t.get_height() / 4.0
		var pp = int(c.get("pp", (int(c.get("spr", 1)) * 7 + int(c.get("seed", 0))) % PP_N))
		if (pp + 1) * 64 <= t.get_width():
			var bottom = cut + 6.0  # the chair front's lower edge
			var hh = clampf(fh - (yy - bottom), 1.0, fh)
			draw_texture_rect_region(t, Rect2(roundf(x) - 8, roundf(yy) - fh, 16, hh), Rect2(pp * 64, 0, 16, hh))
			return
	person(c.merged({"moving": false, "face": 0}), x, yy)


func _bubble(c: Dictionary) -> void:
	if c.has("vip") and c.st != "out":
		var bob = roundf(sin(tp * 4.0) * 0.8)
		text(roundf(c.x), roundf(c.y) - 20 + bob, "*", 7, C("#ffd24f"))
	if c.bt <= 0 or c.bub == "":
		return
	var x = roundf(c.x) - 4
	var y = roundf(c.y) - (34 if people_tall() else 28)
	if c.bub == "ask":
		# a gold question block, bobbing and blinking: click it to answer
		var bob = roundf(sin(tp * 4.0) * 0.8)
		var gold = C("#ffd24f") if int(tp * 3.0) % 2 else C("#ffb024")
		R(x - 1, y - 1 + bob, 10, 10, C("#5a3410"))
		R(x, y + bob, 8, 8, gold)
		R(x, y + bob, 8, 1, C("#fff0a0")); R(x, y + bob, 1, 8, C("#fff0a0"))
		R(x + 7, y + bob, 1, 8, C("#c87810")); R(x, y + 7 + bob, 8, 1, C("#c87810"))
		R(x + 1, y + 1 + bob, 1, 1, C("#5a3410")); R(x + 6, y + 1 + bob, 1, 1, C("#5a3410")); R(x + 1, y + 6 + bob, 1, 1, C("#5a3410")); R(x + 6, y + 6 + bob, 1, 1, C("#5a3410"))
		R(x + 3, y + 2 + bob, 2, 1, C("#5a3410")); R(x + 5, y + 3 + bob, 1, 1, C("#5a3410")); R(x + 4, y + 4 + bob, 1, 1, C("#5a3410")); R(x + 4, y + 6 + bob, 1, 1, C("#5a3410"))
		return
	R(x, y, 8, 8, C("#e8f4ff")); R(x + 3, y + 8, 2, 1, C("#e8f4ff"))
	var col = C("#e0306a") if c.bub == "h" else C("#e0302a") if c.bub == "x" else C("#333")
	text(x + 4, y + 7, "♥" if c.bub == "h" else c.bub, 7, col)


func _player() -> void:
	hero(pl, pl.pos.x, pl.pos.y - (3.0 if pl.pos.y < 99 else 0.0), pl.face if pl.moving else 0)


func _dance_floor() -> void:
	var x0 = FLOOR.position.x
	var y0 = FLOOR.position.y
	var cols = [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f"), C("#b48cff")]
	var beat = int(tp * 2.0)
	R(x0 - 1, y0 - 1, FLOOR.size.x + 2, FLOOR.size.y + 2, C("#05060c"))
	for row in 2:
		for col in 6:
			var on = (col + row + beat) % 3 == 0 or (col * 7 + row * 3 + beat) % 5 == 0
			var cc: Color = cols[(col + row * 2 + beat) % 5]
			var tx = x0 + col * 10
			var ty = y0 + row * 5
			R(tx, ty, 10, 5, cc.darkened(0.2) if on else cc.darkened(0.82))
			Rf(tx, ty, 10, T, Color(1, 1, 1, 0.35 if on else 0.08))
			if on:
				R(tx + 1, ty + 1, 3, 1, Color(1, 1, 1, 0.4))
	Rf(x0 - 1, y0 - 1, FLOOR.size.x + 2, T, C("#4ff3ff")); Rf(x0 - 1, y0 + FLOOR.size.y + 1 - T, FLOOR.size.x + 2, T, C("#ff4fd8"))


## Holo posters: four animated gig posters projected on the wall, with a hologram shimmer.
func _holo_poster(i: int, x: float, y: float) -> void:
	var cols = [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f")]
	var c: Color = cols[i]
	var w = 18.0
	var h = 25.0
	var flick = sin(tp * 17.0 + i * 3.1) > 0.985
	var a = 0.55 if flick else 1.0
	# projector beam from the ceiling and the glowing panel
	draw_primitive(PackedVector2Array([Vector2(x + w / 2 - 1, y - 2), Vector2(x + w / 2 + 1, y - 2), Vector2(x + w, y), Vector2(x, y)]),
		PackedColorArray([Color(c, 0.3), Color(c, 0.3), Color(c, 0.08), Color(c, 0.08)]), PackedVector2Array())
	Rf(x, y, w, h, Color(c.r * 0.12, c.g * 0.12, c.b * 0.2, 0.88 * a))
	Rf(x, y, w, T, Color(c, a)); Rf(x, y + h - T, w, T, Color(c, a)); Rf(x, y, T, h, Color(c, a)); Rf(x + w - T, y, T, h, Color(c, a))
	var cx = x + w / 2.0
	match i:
		0:  # a spinning record
			var r = 5.0
			draw_circle(Vector2(cx, y + 9), r, Color(0.04, 0.04, 0.06, a))
			draw_arc(Vector2(cx, y + 9), r - 1.5, 0, TAU, 16, Color(1, 1, 1, 0.2 * a), T)
			draw_circle(Vector2(cx, y + 9), 1.8, Color(c, a))
			var ang = tp * 4.0
			Rf(cx + cos(ang) * 3.2 - T / 2, y + 9 + sin(ang) * 3.2 - T / 2, T * 2, T * 2, Color(1, 1, 1, 0.7 * a))
		1:  # a bouncing equaliser
			for k in 5:
				var hh = 2.0 + absf(sin(tp * (5.0 + k * 0.9) + k * 1.7)) * 9.0
				Rf(x + 3 + k * 2.6, y + 15 - hh, 1.8, hh, Color.from_hsv(fmod(0.85 + k * 0.05, 1.0), 0.7, 1.0, a))
		2:  # a singer in a sweeping spotlight
			var sw = sin(tp * 1.3) * 3.0
			draw_primitive(PackedVector2Array([Vector2(cx + sw, y + 2), Vector2(cx - 5 + sw, y + 16), Vector2(cx + 5 + sw, y + 16)]),
				PackedColorArray([Color(c, 0.5 * a), Color(c, 0.05), Color(c, 0.05)]), PackedVector2Array())
			R(cx - 1, y + 6, 3, 3, Color(0.02, 0.02, 0.05, a)); R(cx - 2, y + 9, 5, 6, Color(0.02, 0.02, 0.05, a))
			R(cx + 2, y + 7, 1, 3, Color(0.02, 0.02, 0.05, a)); Rf(cx + 2, y + 6, 1, 1, Color(1, 1, 1, 0.6 * a))
		3:  # a ringed planet with an orbiting moon
			draw_circle(Vector2(cx, y + 9), 3.6, Color(c, a))
			draw_circle(Vector2(cx - 1, y + 8), 1.4, Color(1, 1, 1, 0.35 * a))
			draw_arc(Vector2(cx, y + 9), 6.0, -0.35, PI - 0.35, 14, Color(1, 1, 1, 0.6 * a), T)
			var mo = tp * 1.5
			Rf(cx + cos(mo) * 7.0, y + 9 + sin(mo) * 2.5, 1, 1, Color(1, 1, 1, a))
	# the band's name as a line of glowing text blocks, and a date strip
	text(cx, y + 20.5, ["NIGHT RUNNER", "VELVET CIRCUIT", "HOLO HEARTS", "LAGRANGE"][i], 2, Color(1, 1, 1, 0.9 * a), true, w - 3)
	Rf(x + 4, y + 22, w - 8, T, Color(c, 0.7 * a))
	# hologram scanline sweeping down and faint horizontal lines
	var sy = fmod(tp * 9.0 + i * 6.0, h)
	Rf(x + T, y + sy, w - T * 2, T, Color(1, 1, 1, 0.25 * a))
	for k in range(2, int(h), 3):
		Rf(x + T, y + k, w - T * 2, T, Color(0, 0, 0, 0.18))


func _chair_back(i: int) -> void:
	var b: Vector2 = LOUNGE[i]
	var cc: Color = [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f"), C("#b48cff")][i]
	var h = roundf(sin(tp * 2.0 + i) * 0.6)
	if obj("chair_back", Rect2(b.x + 1, b.y - 6 + h, 10, 7), false, cc.lerp(Color.WHITE, 0.6)):
		return
	R(b.x + 1, b.y - 6 + h, 10, 7, C("#2a2440")); R(b.x + 2, b.y - 5 + h, 8, 5, cc)


func _chair(i: int) -> void:
	var b: Vector2 = LOUNGE[i]
	var cc: Color = [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f"), C("#b48cff")][i]
	var h = roundf(sin(tp * 2.0 + i) * 0.6)
	Rf(b.x, b.y + 9, 12, 1, Color(0, 0, 0, 0.35)); Rf(b.x + 3, b.y + 8 + h, 6, T, Color(0.31, 0.95, 1, 0.9))
	if pl.walk_on and pl.scene == "in" and pl.get("seat", -1) == i:
		var sks = load_art("res://art/characters/shopkeeper_sit.png")
		if sks:
			draw_texture_rect_region(sks, Rect2(roundf(b.x + 6) - 8, roundf(b.y + h) + SIT_TOP, 16, 16), Rect2(0, 0, 16, 16))
		else:
			shopkeeper(b.x + 6, b.y + 5 + sit_drop() + h, 0, false, 0)
	if not obj("chair", Rect2(b.x - 1, b.y - 1 + h, 14, 9), false, cc.lerp(Color.WHITE, 0.6)):
		_chair_front(b, cc, h)


## The deep seat front and arms: tall enough to hide the legs of whoever sits in it.
func _chair_front(b: Vector2, cc: Color, h: float) -> void:
	R(b.x, b.y + 2 + h, 12, 6, C("#3a3458")); R(b.x + 1, b.y + 2 + h, 10, 1, cc)
	R(b.x + 1, b.y + 5 + h, 10, 1, C("#2a2440"))
	R(b.x - 1, b.y - 1 + h, 2, 8, C("#3a3458")); R(b.x + 11, b.y - 1 + h, 2, 8, C("#3a3458"))
	R(b.x - 1, b.y - 1 + h, 2, 1, cc); R(b.x + 11, b.y - 1 + h, 2, 1, cc)


func _tv(x: float, yv: float) -> void:
	if not obj("tv", Rect2(x, yv - 3, 24, 18)):
		R(x + 10, yv - 3, 2, 3, C("#555")); R(x, yv, 24, 15, C("#111"))
	R(x + 1, yv + 1, 22, 12, Color.from_hsv(fmod(tp * 0.07, 1.0), 0.7, 0.25))
	for k in 6:
		var hh = 2.0 + absf(sin(tp * 6.0 + k * 1.3)) * 6.0
		Rf(x + 2 + k * 1.5, yv + 13 - hh, 1, hh, Color.from_hsv(fmod(k * 0.14 + tp * 0.2, 1.0), 1, 1))
	var b = 1 if absf(sin(tp * 5.0)) > 0.5 else 0
	R(x + 15, yv + 4 - b, 2, 2, C("#ffd27a")); R(x + 14, yv + 6 - b, 4, 4, C("#ff4fd8"))


func _tank(x: float, yv: float) -> void:
	R(x, yv, 30, 25, C("#2a3446")); R(x + 1, yv + 2, 28, 21, C("#1a5aa0"))
	R(x + 1, yv + 20, 28, 3, C("#c8a060"))
	for k in 4:
		var px: float = [x + 4, x + 7, x + 24, x + 27][k]
		for j in 8:
			Rf(px + sin(tp * 1.6 + j * 0.5 + px) * 0.8, yv + 20 - j, 1, 1, C("#2f8a3a"))
	var fish = [["#ff8a3d", 1, 7, 0.13], ["#4ff3ff", 2, 11, 0.19], ["#ffe24f", 3, 15, 0.11], ["#ff6ab0", 4, 9, 0.23], ["#c6ff4f", 6, 17, 0.27]]
	for f in fish:
		var span = 22.0
		var ph = fmod(tp * f[3] * 10.0 + f[1] * 9.0, span * 2.0)
		var dir = 1.0 if ph < span else -1.0
		var fx = x + 4 + (ph if ph < span else span * 2.0 - ph)
		var fy: float = yv + f[2] - 2 + sin(tp * 1.3 + f[1]) * 1.2
		var cc = C(f[0])
		draw_colored_polygon(PackedVector2Array([Vector2(fx - dir * 2.4, fy), Vector2(fx - dir * 4, fy - 1.4), Vector2(fx - dir * 4, fy + 1.4)]), cc)
		draw_circle(Vector2(fx, fy), 1.5, cc)
		Rf(fx + dir * 1.2, fy - 0.6, T, T, Color.BLACK)
	if not obj("fish_tank", Rect2(x, yv, 30, 25)):
		R(x, yv, 30, 2, C("#141824")); R(x, yv + 23, 30, 2, C("#141824"))


func _pod(x: float, yv: float) -> void:
	var occ = false
	if obj("pod", Rect2(x, yv, 14, 30)):
		return
	R(x, yv + 25, 14, 5, C("#2a3446")); R(x + 1, yv + 2, 12, 23, C("#1c2232")); R(x + 2, yv, 10, 2, C("#2a3446"))
	Rf(x + 2.3, yv + 3, 9.4, 21, Color(0.47, 0.86, 1, 0.22)); R(x + 1, yv + 22, 12, 1, C("#4ff3ff"))


func _fox_dj(x: float, yv: float) -> void:
	var bt = 1.0 if sin(tp * TAU * 2.0) > 0.2 else 0.0
	var hy = yv - bt
	person({"kind": "cyborg", "shirt": "#24242e", "skin": "#f1c27d", "hair": "#1c1c24"}, x, yv)
	var O = C("#e8701a")
	R(x - 3, hy - 17, 7, 7, O); R(x - 4, hy - 15, 9, 4, O); R(x - 2, hy - 11, 5, 2, C("#fff4e8")); R(x, hy - 11, 1, 1, C("#111"))
	R(x - 3, hy - 19, 2, 2, O); R(x + 2, hy - 19, 2, 2, O)
	var ec = C("#4ff3ff") if int(tp * 2.0) % 4 else C("#ff4fd8")
	R(x - 2, hy - 14, 1, 1, ec); R(x + 2, hy - 14, 1, 1, ec)
	Rf(x - 4, hy - 18, 9, T * 2, C("#1a1a1a")); R(x - 5, hy - 15, 2, 3, C("#1a1a1a")); R(x + 4, hy - 15, 2, 3, C("#1a1a1a"))


func _dj_booth() -> void:
	var x = 27.0
	var yv = 109.0
	if not obj("dj_booth", Rect2(x, yv, 34, 19)):
		R(x + 1, yv + 3, 32, 16, C("#141824")); R(x, yv, 34, 3, C("#2a3446")); Rf(x, yv, 34, T, C("#9aa6b8"))
		for k in 15:
			Rf(x + 3 + k * 2, yv + 15, 1.33, 1, Color.from_hsv(fmod(k * 0.066 + tp * 0.5, 1.0), 1, 1))
	text(x + 17, yv + 11, str(Game.s.get("dj_name", "DJ Fox")).to_upper(), 3, C("#ffb24f"), true, 30, C("#ff8a3d"))
	for d in [[x + 8, "#ff4fd8"], [x + 26, "#4ff3ff"]]:
		draw_set_transform(Vector2(d[0], yv), 0, Vector2(1, 0.33))
		draw_circle(Vector2.ZERO, 4.2, C("#0c0c10")); draw_circle(Vector2.ZERO, 1.2, C(d[1]))
		# the records spin: a groove highlight sweeps round
		var a = tp * 5.0 + d[0]
		draw_line(Vector2(cos(a), sin(a)) * 1.6, Vector2(cos(a), sin(a)) * 3.8, Color(1, 1, 1, 0.35), 0.5)
		draw_set_transform(Vector2.ZERO)


# ---------- pets ----------
func _pets(dt: float) -> void:
	for p in pets:
		var P0 = Game.s.pets[p.k]
		if p.heart > 0:
			p.heart -= dt
		if p.s == "walk" or p.s == "to_bowl":
			var d = Vector2(p.tx - p.x, p.ty - p.y)
			var sp = (13.0 if p.k == "cat" else 16.0) * (0.6 if P0.h < 20 else 1.0) * dt
			if absf(d.x) > 0.3:
				p.dir = 1 if d.x > 0 else -1
			if d.length() <= sp:
				p.x = p.tx; p.y = p.ty
				if p.s == "to_bowl":
					p.s = "eat"; p.t = 3.0; p.dir = 1
				else:
					p.s = ["sit", "sit", "idle"].pick_random(); p.t = 1 + randf() * 3
			else:
				var n = d.normalized()
				p.x += n.x * sp; p.y += n.y * sp; p.walk += dt
			continue
		p.t -= dt
		if p.t > 0:
			continue
		if p.s == "eat":
			p.s = "sit"; p.t = 2.0; p.heart = 1.5
			continue
		var r = randf()
		if Game.party != null and r < 0.55:
			p.s = "dance"; p.t = 2 + randf() * 2
		elif p.k == "cat" and r < 0.4:
			p.s = "sleep"; p.t = 4 + randf() * 6
		elif p.k == "dog" and r < 0.3:
			p.s = "sleep"; p.t = 3 + randf() * 4
		else:
			p.tx = 6 + randf() * (120 if p.k == "cat" else 205)
			p.ty = 112 + randf() * 30 if p.tx < 64 else 100 + randf() * 42
			p.s = "walk"


func go_bowl(k: String) -> void:
	for p in pets:
		if p.k == k:
			var b = BOWL[k]
			p.tx = b.x - (4 if k == "dog" else 2); p.ty = b.y + 2; p.s = "to_bowl"


func pet_at(p: Vector2):
	for q in pets:
		if absf(q.x - p.x) < 7 and p.y > q.y - 12 and p.y < q.y + 3:
			return q.k
	return null


func _bowls() -> void:
	for k in ["dog", "cat"]:
		var b = BOWL[k]
		R(b.x, b.y, 6, 2, C("#ff4fd8") if k == "dog" else C("#4ff3ff"))
		Rf(b.x, b.y, 6, T, Color(1, 1, 1, 0.4))
	if Game.rd("feeder"):
		var x = 26.0
		var yy = 139.0
		R(x - 3, yy - 6, 7, 5, C("#9aa6b8")); R(x - 2, yy - 5, 5, 2, C("#141824")); Rf(x - 1, yy - 4.67, 1, 1, C("#5dff9a")); Rf(x + 1, yy - 4.67, 1, 1, C("#5dff9a"))
		R(x - 2, yy - 1, 2, 1, C("#333")); R(x + 1, yy - 1, 2, 1, C("#333")); R(x, yy - 8, 1, 2, C("#9aa6b8")); R(x, yy - 9, 1, 1, C("#4ff3ff"))


func _pet(p: Dictionary) -> void:
	var P0 = Game.s.pets[p.k]
	var f = p.dir
	var hop = roundf(absf(sin(tp * 8)) * 2) if p.s == "dance" else 0.0
	var x = roundf(p.x)
	var y = roundf(p.y) - hop
	var Q = func(dx, dy, w, h, c): R(x + dx if f > 0 else x - dx - w + 1, y + dy, w, h, c)
	var mv = p.s == "walk" or p.s == "to_bowl"
	var st2 = mv and int(p.walk * 8) % 2 == 1
	var a = 1 if mv and st2 else 2
	var b2 = 1 if mv and not st2 else 2
	var wag = int(tp * (10 if p.s == "dance" or P0.h > 60 else 4)) % 2
	var hd = 3 if p.s == "eat" else 0
	var pose = "walk" if mv else "sleep" if p.s == "sleep" else "eat" if p.s == "eat" else "sit"
	if p.s == "dance":
		pose = "walk"
	pet_sprite(p.k, pose, x, y, f, p.walk if mv else (tp if p.s == "dance" else 0.0))
	# a wagging tail when happy: a pixel that flicks above the rump
	if (pose == "sit" or pose == "walk") and wag == 1 and P0.h > 60:
		var tx = x - (7 if p.k == "dog" else 6) * f
		R(tx, y - (9 if p.k == "dog" else 8), 1, 1, C("#c8873e") if p.k == "dog" else C("#b8682a"))
	if p.s == "sleep":
		text(x + 5 * f, y - 9 - fmod(tp * 4, 6), "z", 5, Color(0.9, 0.95, 1, 0.8))
	if P0.h < 25 and p.s != "to_bowl" and p.s != "eat" and int(tp * 2) % 2 == 0:
		R(x - 3, y - 19, 8, 6, C("#e8f4ff")); R(x - 2, y - 16, 6, 2, C("#ff4fd8"))
	if p.heart > 0:
		text(x, y - 14 - (1.5 - p.heart) * 4, "♥", 7, C("#ff4f6a"))


# ---------- robbery ----------
func start_robbery() -> void:
	robber = {"x": DOOR.x, "y": 96.0, "st": "in", "t": 0.0, "cop": null, "lift": false, "flash": 0.0}


func _robber(dt: float) -> void:
	if robber == null:
		return
	var r = robber
	r.t += dt
	if r.st == "in":
		var d = Vector2(72 - r.x, 104 - r.y)
		if d.length() <= 26 * dt:
			r.st = "wait"
			get_parent().get_parent().rob_event()
		else:
			var n = d.normalized()
			r.x += n.x * 26 * dt; r.y += n.y * 26 * dt
	elif r.st == "down" and r.t > 2.2 and r.cop == null:
		r.cop = Vector2(250, 70)
	elif r.st == "flee":
		r.x += 60 * dt
		if r.x > 250:
			robber = null
			return
	if r.cop != null:
		var c: Vector2 = r.cop
		var d2 = Vector2(r.x, r.y - 14) - c
		if not r.lift:
			if d2.length() < 1.5:
				r.lift = true
			else:
				r.cop = c + d2.normalized() * 40 * dt
		else:
			r.cop = c + Vector2(50, -14) * dt
			r.x = r.cop.x; r.y = r.cop.y + 14
			if r.cop.x > 262:
				robber = null
				return
	if r.flash > 0:
		r.flash -= dt


func _draw_robber() -> void:
	var r = robber
	var x = roundf(r.x)
	var y = roundf(r.y)
	if r.st == "down" and not r.lift:
		R(x - 8, y - 3, 12, 3, C("#1c1c24")); R(x + 4, y - 4, 4, 4, C("#141418"))
	else:
		person({"kind": "cyborg", "shirt": "#1c1c24", "skin": "#141418", "hair": "#141418", "moving": r.st == "in" or r.st == "flee", "walk": r.t, "face": 2}, x, y)
		Rf(x - 1, y - 12, 1, 1, Color.WHITE)
		if r.st != "flee":
			R(x - 6, y - 9, 3, 1, C("#555"))
	if r.cop != null:
		var c: Vector2 = r.cop
		R(c.x - 5, c.y, 10, 3, C("#2a3a6a")); R(c.x - 3, c.y + 1, 6, 1, C("#ff3a3a") if int(tp * 8) % 2 else C("#3a6aff"))
		if r.lift:
			R(c.x, c.y + 3, 1, 10, C("#9aa6b8"))
	if r.flash > 0:
		draw_line(Vector2(34, 87), Vector2(x, y - 8), Color(1, 0.95, 0.7, 0.9), T)
		R(33, 85, 3, 3, C("#ffe24f"))


# ---------- real lights (see lighting.gd) ----------
func lights() -> Array:
	var f: float = 0.93 if Game.party != null else Game.dayf()
	var night = clampf((f - 0.6) / 0.4, 0, 1)
	var neon = C(_era()[1].n)
	var flick = 0.0 if sin(tp * 23) < -0.97 else 1.0
	var L = [[32, 60, 46, C("#8cd2ff"), 0.45 * (1 - night * 0.8)], [238, 70, 34, C("#8cd2ff"), 0.35 * (1 - night * 0.8)],
		[130, 11, 56, C("#ff4fd8") if Game.up("neon") > 0 else neon, 0.55 * flick], [15, 86, 18, C("#4ff3ff"), 0.6], [31, 50, 20, C("#ff4fd8"), 0.5]]
	for k in 5:
		L.append([80 + k * 25, 44, 20, C("#ffe9a8"), 0.35])
	if Game.up("fish") > 0:
		L.append([209, 54, 24, C("#4f8cff"), 0.6])
	if Game.up("lava") > 0:
		L.append([208, 80, 28, Color.from_hsv(fmod(tp * 0.07, 1.0), 0.9, 1.0), 0.55])
	if Game.up("booth") > 0:
		L.append([214, 92, 22, C("#4ff3ff"), 0.5])
	if Game.up("neon") > 0:
		L.append([238, 49, 22, C("#ff4fd8"), 0.6])
	L.append([FLOOR.get_center().x, FLOOR.get_center().y, 34, cols_cycle(), 0.5])
	if Game.staff("dj") > 0:
		L.append([44, 108, 30, Color.from_hsv(fmod(tp * 0.2, 1.0), 0.8, 1.0), 0.6])
	if Game.party != null:
		for i in 4:
			L.append([128 + sin(tp * (0.9 + i * 0.37) + i * 2) * 100, 116 + cos(tp * (1.1 + i * 0.23) + i) * 22, 40, [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f")][i], 0.9])
	return L


func cols_cycle() -> Color:
	return [C("#ff4fd8"), C("#4ff3ff"), C("#c6ff4f"), C("#ffb24f"), C("#b48cff")][int(tp * 2.0) % 5]


func ambient() -> Color:
	var f: float = 0.93 if Game.party != null else Game.dayf()
	var night = clampf((f - 0.6) / 0.4, 0, 1)
	return Color(1, 1, 1).lerp(Color(0.72, 0.7, 0.86), night)


# ---------- dust in the spotlights ----------
func _dust() -> void:
	for k in 34:
		var x = 74 + fposmod(k * 37.0 + sin(tp * 0.3 + k) * 6, 112)
		var y = 22 + fposmod(k * 23.0 + tp * (1.5 + (k % 4) * 0.4), 38)
		var a = 0.25 + 0.25 * sin(tp * 2 + k)
		Rf(x, y, T, T, Color(1, 0.93, 0.75, a))
