extends Pix
## Inside the Robot Park: three gravel paths across a big lawn, a duck pond with a footbridge, the
## fountain, benches, flower beds and a poffertjes stand. People wander in from the edges along
## the paths (some walking dogs, some jogging, some robots), now and then sit on a bench, and
## leave off the other side while new ones arrive. You can walk anywhere on the grass.

var pl: Dictionary
## The paths, as y rows across the park (people walk along these).
const PATHS := [80.0, 108.0, 134.0]
const POND := Rect2(150, 86, 74, 14)
const FOUNTAIN := Vector2(54, 98)
const BENCHES := [[30.0, 80.0], [118.0, 80.0], [96.0, 108.0], [200.0, 134.0], [236.0, 108.0]]
const KIOSK := Vector2(226, 70)
const GATE := Rect2(0, 128, 18, 16)

var people: Array = []
var spawn_t := 0.5
var ducks: Array = []
var crumbs := 0.0


func _ready() -> void:
	for i in 5:
		ducks.append({"x": POND.position.x + 8 + i * 13.0, "y": POND.position.y + 4 + (i % 2) * 5.0, "d": 1.0 if i % 2 == 0 else -1.0, "ph": randf() * 6.0})
	# start with a few people already out and about
	for i in 5:
		_spawn(randf_range(20, 236))


func _spawn(x0 := -999.0) -> void:
	var d = 1.0 if randf() < 0.5 else -1.0
	var kind = ["walk", "walk", "dog", "dog", "jog", "robot"].pick_random()
	var p = {"x": (-10.0 if d > 0 else 266.0) if x0 == -999.0 else x0, "y": PATHS.pick_random() + randf_range(-1, 1), "d": d,
		"v": {"walk": 11.0, "dog": 9.0, "jog": 30.0, "robot": 8.0}[kind] + randf_range(-2, 2), "kind": kind,
		"pp": randi() % PP_N, "walk": randf() * 3.0, "sit": 0.0, "seat": -1, "dogc": ["#a0643a", "#22202c", "#e8e4dc", "#c8883a"].pick_random(),
		"shell": ["#c8d0dc", "#7fa8c9", "#e0c060", "#9a8ac8"].pick_random(), "glow": ["#4ff3ff", "#ff4fd8", "#c6ff4f"].pick_random(), "hold": ["", "", "mug", "can", "waffle"].pick_random()}
	people.append(p)


func click(p: Vector2) -> Dictionary:
	if GATE.grow(6).has_point(p):
		return {"to": Vector2(10, 136), "act": "pexit"}
	if Rect2(KIOSK.x - 14, KIOSK.y - 20, 30, 26).has_point(p):
		return {"to": Vector2(KIOSK.x, KIOSK.y + 10), "act": "poffertjes"}
	if POND.grow(4).has_point(p):
		return {"to": Vector2(clampf(p.x, POND.position.x + 4, POND.end.x - 4), POND.end.y + 4), "act": "ducks"}
	for i in BENCHES.size():
		var b = BENCHES[i]
		if absf(p.x - b[0]) < 10 and absf(p.y - (b[1] - 4)) < 8:
			return {"to": Vector2(b[0], b[1] + 2), "act": "pbench"}
	return {"to": Vector2(clampf(p.x, 6, 250), clampf(p.y, 66, 142)), "act": ""}


## Can the player stand here? Grass and paths, but not in the pond or the fountain.
func walkable(p: Vector2) -> bool:
	if p.x < 4 or p.x > 252 or p.y < 66 or p.y > 142:
		return false
	if POND.grow(1).has_point(p):
		return false
	if p.distance_to(FOUNTAIN) < 11:
		return false
	return true


func feed_ducks() -> void:
	crumbs = 6.0


func _process(dt: float) -> void:
	tp += dt
	if not visible:
		return
	spawn_t -= dt
	if spawn_t <= 0 and people.size() < 9:
		spawn_t = 2.0 + randf() * 3.5
		_spawn()
	for p in people:
		if p.sit > 0:
			p.sit -= dt
			continue
		p.x += p.d * p.v * dt
		p.walk += dt
		# now and then someone takes a seat on a free bench they pass
		for i in BENCHES.size():
			var b = BENCHES[i]
			if p.seat == -1 and p.kind in ["walk", "dog"] and absf(p.y - b[1]) < 3 and absf(p.x - b[0]) < 1.0 and randf() < 0.35 and not people.any(func(o): return o.seat == i):
				p.seat = i; p.sit = 4.0 + randf() * 6.0; p.x = b[0]
		if p.seat >= 0 and p.sit <= 0:
			p.seat = -3  # done sitting; won't sit again
	people = people.filter(func(p): return p.x > -16 and p.x < 272)
	crumbs = maxf(0.0, crumbs - dt)
	for d in ducks:
		var tx = d.x
		if crumbs > 0 and pl.scene == "park":
			tx = clampf(pl.pos.x, POND.position.x + 6, POND.end.x - 6)
			d.x = move_toward(d.x, tx + (d.ph - 3.0) * 2.0, 10.0 * dt)
		else:
			d.x += d.d * 3.0 * dt
			if d.x < POND.position.x + 5 or d.x > POND.end.x - 5:
				d.d = -d.d
	queue_redraw()


func _bench(x: float, y: float, night: bool) -> void:
	R(x - 8, y - 5, 16, 2, C("#7a4a22")); R(x - 8, y - 2, 16, 2, C("#8a5a2a"))
	R(x - 7, y, 1, 2, C("#2a2a2a")); R(x + 6, y, 1, 2, C("#2a2a2a"))


func _tree(x: float, y: float, s: float, night: bool) -> void:
	var tr = C("#3a2a1e")
	R(x - 1.5 * s, y - 10 * s, 3 * s, 10 * s, tr)
	var c1 = C("#1e4a2a") if night else C("#2f7a3a")
	var c2 = C("#28603a") if night else C("#3f9a4a")
	for k in 5:
		var a = k * 1.3
		draw_circle(Vector2(x + cos(a) * 5 * s, y - 14 * s + sin(a) * 3 * s), 6 * s, c1)
	draw_circle(Vector2(x - 2 * s, y - 16 * s), 5 * s, c2)


func _dog(x: float, y: float, d: float, col: Color, t: float) -> void:
	x = roundf(x); y = roundf(y)
	var b = 1 if int(t * 8.0) % 2 == 0 else 0
	R(x - 3, y - 4, 7, 3, col); R(x + (3 if d > 0 else -5), y - 6, 3, 3, col)
	R(x + (5 if d > 0 else -5), y - 5, 1, 1, C("#111"))
	R(x - 3, y - 1, 1, 1 + b, col); R(x + 3, y - 1, 1, 2 - b, col)
	R(x + (-4 if d > 0 else 4), y - 5, 1, 2, col)


func _person(p: Dictionary) -> void:
	var face = 0 if p.sit > 0 else (3 if p.d > 0 else 2)
	var moving = p.sit <= 0
	var y = p.y - (2 if p.sit > 0 else 0)
	if p.kind == "robot":
		person({"kind": "robot", "shell": p.shell, "glow": p.glow, "face": face, "moving": moving, "walk": p.walk}, p.x, y)
		return
	person({"kind": "human", "spr": 1, "pp": p.pp, "face": face, "moving": moving, "walk": p.walk * (1.8 if p.kind == "jog" else 1.0)}, p.x, y)
	if p.hold != "" and p.kind != "jog":
		held(p.hold, p.x, y, face, p.walk)
	if p.kind == "dog":
		var dx = p.x + p.d * 11
		draw_line(Vector2(p.x + p.d * 3, y - 7), Vector2(dx + p.d * 2, y - 4), C("#c83a3a"), T)
		_dog(dx, y + 1, p.d, C(p.dogc), p.walk)


func _draw() -> void:
	var f: float = Game.dayf()
	var night = f > 0.72 or f < 0.2
	var dusk = f > 0.55 and f <= 0.72
	# sky and a skyline beyond the trees
	var sky = C("#0e1630") if night else (C("#ff9a7a") if dusk else C("#8ac8ff"))
	R(0, 0, 256, 60, sky)
	for i in 12:
		var bh = 16.0 + ((i * 37) % 24)
		R(i * 22, 46 - bh, 20, bh + 14, C("#161c34") if night else C("#7a8aa8"))
		if night:
			for k in 3:
				R(i * 22 + 4 + k * 5, 50 - bh + 4, 2, 2, C("#ffd27a"))
	for i in 28:
		draw_circle(Vector2(i * 9.6, 58 + (i * 7) % 3), 7 + (i * 5) % 3, C("#173a26") if night else C("#3f7a4a"))
	# lawn with mown stripes
	var g1 = C("#24502c") if night else C("#3f8a3e")
	var g2 = C("#2a5a32") if night else C("#4a9a46")
	R(0, 62, 256, 82, g1)
	for i in range(0, 256, 16):
		R(i, 62, 8, 82, g2)
	for i in 120:
		var tx = (i * 29) % 256
		var ty = 64 + (i * 13) % 78
		R(tx, ty, 1, 1, C("#5ab052") if not night else C("#2e6638"))
		if i % 7 == 0:
			R(tx + 1, ty, 1, 1, [C("#ffe24f"), C("#ffffff"), C("#ff8ad8")][i % 3])
	# gravel paths, joined by a path running down past the fountain
	var gv = C("#6a6458") if night else C("#c8b890")
	var ge = C("#8a8070") if night else C("#e0d4b0")
	for py in PATHS:
		R(0, py - 3, 256, 6, gv); R(0, py - 3, 256, 1, ge)
	draw_colored_polygon(PackedVector2Array([Vector2(70, 80), Vector2(80, 80), Vector2(124, 134), Vector2(112, 134)]), gv)
	# flower beds
	for fb in [[12, 92], [100, 120], [180, 120], [140, 66]]:
		R(fb[0], fb[1], 22, 5, C("#4a2e1a"))
		for k in 7:
			R(fb[0] + 1 + k * 3, fb[1] + (k % 2), 2, 2, [C("#ff4f6a"), C("#ffe24f"), C("#ff4fd8"), C("#ffffff")][k % 4])
	# the pond, its ducks and a little footbridge
	R(POND.position.x - 2, POND.position.y - 1, POND.size.x + 4, POND.size.y + 2, C("#2a4a2a"))
	R(POND.position.x, POND.position.y, POND.size.x, POND.size.y, C("#1a3a6a") if night else C("#3a7ac8"))
	for k in 6:
		R(POND.position.x + fmod(k * 13 + tp * 4.0, POND.size.x - 4), POND.position.y + 2 + (k * 5) % 10, 4, T, Color(1, 1, 1, 0.3))
	for d in ducks:
		var dy = d.y + sin(tp * 2.0 + d.ph) * 0.4
		R(d.x - 2, dy, 4, 2, C("#e8e4dc")); R(d.x + (1 if d.d > 0 else -2), dy - 2, 2, 2, C("#2f8a4a")); R(d.x + (3 if d.d > 0 else -3), dy - 1, 1, 1, C("#ffb24f"))
	if crumbs > 0:
		for k in 6:
			R(pl.pos.x - 6 + k * 2, POND.end.y - 2 + (k % 2), 1, 1, C("#e8c890"))
	var bx = POND.position.x + 30
	R(bx, POND.position.y - 2, 12, POND.size.y + 4, C("#8a5a2a"))
	for k in 4:
		R(bx, POND.position.y - 2 + k * 5, 12, 1, C("#6a4020"))
	# fountain
	draw_circle(FOUNTAIN, 10, C("#8a8a92")); draw_circle(FOUNTAIN, 8, C("#3a7ac8") if not night else C("#1a3a6a"))
	R(FOUNTAIN.x - 1, FOUNTAIN.y - 10, 3, 10, C("#a8a8b0"))
	for k in 6:
		var q = fmod(tp * 1.5 + k / 6.0, 1.0)
		var sx = (k - 2.5) * 1.6 * q * 3.0
		R(FOUNTAIN.x + sx, FOUNTAIN.y - 10 - sin(q * PI) * 8.0, 1, 1, Color(0.7, 0.9, 1, 0.9 - q * 0.5))
	# the poffertjes stand
	R(KIOSK.x - 12, KIOSK.y - 14, 24, 14, C("#e8e4dc")); R(KIOSK.x - 13, KIOSK.y - 18, 26, 4, C("#c83a3a"))
	for k in range(0, 26, 4):
		R(KIOSK.x - 13 + k, KIOSK.y - 14, 2, 2, C("#f4f1e8"))
	text(KIOSK.x, KIOSK.y - 15.2, "POFFERTJES", 2, C("#fff0c8"), true, 26)
	R(KIOSK.x - 9, KIOSK.y - 10, 18, 5, C("#3a2214"))
	for k in 6:
		draw_circle(Vector2(KIOSK.x - 7 + k * 3, KIOSK.y - 8), 1.0, C("#e8b860"))
	# the gate back to the street
	R(GATE.position.x, GATE.position.y, 2, GATE.size.y, C("#1a1a1a")); R(GATE.end.x - 2, GATE.position.y, 2, GATE.size.y, C("#1a1a1a"))
	R(GATE.position.x, GATE.position.y, GATE.size.x, 2, C("#1a1a1a"))
	text(GATE.position.x + 9, GATE.position.y - 2, "STREET", 2, C("#ffd27a"))
	# everything that stands on the grass, sorted by depth
	var items = []
	for t in [[16, 72, 1.3], [96, 72, 1.1], [190, 74, 1.2], [246, 96, 1.0], [130, 100, 0.9], [20, 124, 1.0], [160, 128, 1.1]]:
		items.append([t[1], _tree.bind(t[0], t[1], t[2], night)])
	for b in BENCHES:
		items.append([b[1] - 1, _bench.bind(b[0], b[1], night)])
	for p in people:
		items.append([p.y, _person.bind(p)])
	if pl.walk_on and pl.scene == "park":
		items.append([pl.pos.y, func(): hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()
	# lamp posts glow at night
	if night:
		for lx in [40.0, 140.0, 220.0]:
			R(lx, 96, 1, 12, C("#2a2a2a")); R(lx - 1, 95, 3, 2, C("#ffe9a8"))
	screen_fx(0.4)


func lights() -> Array:
	var f = Game.dayf()
	if f > 0.72 or f < 0.2:
		return [[40, 95, 30, C("#ffe9a8"), 0.6], [140, 95, 30, C("#ffe9a8"), 0.6], [220, 95, 30, C("#ffe9a8"), 0.6], [KIOSK.x, KIOSK.y - 8, 20, C("#ffb24f"), 0.5]]
	return []


func ambient() -> Color:
	var f = Game.dayf()
	if f > 0.72 or f < 0.2:
		return Color(0.45, 0.5, 0.75)
	if f > 0.55:
		return Color(0.95, 0.75, 0.7)
	return Color(1, 1, 1)
