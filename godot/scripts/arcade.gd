extends RefCounted
## Console mini games for the houseboat: Space Debris (blast drifting junk), Groove Maze (a
## record eating notes while noise drones chase it) and Neon Raid (a vertical shoot 'em up).
## Each is a Control the console menu drops into a popup. Arrow keys or WASD, and Space.


## Shared bits: held-key polling that works whatever has focus, and swallowing those keys
## so the main game (pause on Space, walking on WASD) doesn't react while you play.
class ArcadeBase extends Control:
	var toys
	var score := 0
	var lives := 3
	var over := false
	var best_key := ""
	var prev := {}

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		custom_minimum_size = Vector2(640, 400)
		clip_contents = true

	func held(a: String) -> bool:
		var keys = {"left": [KEY_LEFT, KEY_A], "right": [KEY_RIGHT, KEY_D], "up": [KEY_UP, KEY_W], "down": [KEY_DOWN, KEY_S], "fire": [KEY_SPACE, KEY_J]}[a]
		for k in keys:
			if Input.is_physical_key_pressed(k):
				return true
		return false

	func tapped(a: String) -> bool:
		var h = held(a)
		var was = prev.get(a, false)
		prev[a] = h
		return h and not was

	func _input(e: InputEvent) -> void:
		if not is_visible_in_tree() or not (e is InputEventKey):
			return
		var kc = e.physical_keycode if e.physical_keycode != 0 else e.keycode
		if kc in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_A, KEY_D, KEY_W, KEY_S, KEY_SPACE, KEY_J, KEY_ENTER, KEY_F, KEY_Q, KEY_E]:
			if over and e.pressed and not e.echo and (kc == KEY_SPACE or kc == KEY_ENTER):
				restart()
			get_viewport().set_input_as_handled()

	func game_over() -> void:
		if over:
			return
		over = true
		Sfx.play("error", -6)
		if score > int(Game.s.flags.get(best_key, 0)):
			Game.s.flags[best_key] = score
			Game.say("New high score: %d!" % score, false)

	func restart() -> void:
		pass

	func hud(title: String) -> void:
		var f = ThemeDB.fallback_font
		draw_string(f, Vector2(10, 22), "%s   SCORE %d   LIVES %d   BEST %d" % [title, score, lives, int(Game.s.flags.get(best_key, 0))], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffd27a"))
		if over:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
			draw_string(f, Vector2(0, size.y / 2.0), "GAME OVER  ·  Space to play again", HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, Color("#ff4fd8"))


# ---------- Space Debris: a little ship among drifting space junk ----------
class Debris extends ArcadeBase:
	var ship := Vector2(320, 200)
	var vel := Vector2.ZERO
	var ang := -PI / 2.0
	var shots: Array = []
	var rocks: Array = []
	var cool := 0.0
	var safe := 2.0
	var wave := 1

	func _init() -> void:
		super()
		best_key = "best_debris"
		restart()

	func restart() -> void:
		score = 0; lives = 3; over = false; wave = 1
		ship = Vector2(320, 200); vel = Vector2.ZERO; ang = -PI / 2.0; shots = []; safe = 2.0
		_spawn_wave()

	func _spawn_wave() -> void:
		rocks = []
		for i in 3 + wave:
			var p = Vector2(randf() * 640, randf() * 400)
			if p.distance_to(ship) < 140:
				p = Vector2(p.x, fposmod(p.y + 220, 400))
			_add_rock(p, 34.0)

	func _add_rock(p: Vector2, r: float) -> void:
		var pts = []
		for k in 10:
			pts.append(r * (0.75 + randf() * 0.35))
		rocks.append({"p": p, "v": Vector2.from_angle(randf() * TAU) * (30.0 + 60.0 * (34.0 - r) / 34.0 + wave * 6.0), "r": r, "pts": pts, "spin": randf_range(-1.5, 1.5), "a": 0.0})

	func _process(dt: float) -> void:
		queue_redraw()
		if over:
			return
		safe -= dt
		cool -= dt
		if held("left"): ang -= 3.6 * dt
		if held("right"): ang += 3.6 * dt
		if held("up"):
			vel += Vector2.from_angle(ang) * 260.0 * dt
		vel *= pow(0.6, dt)
		ship = Vector2(fposmod(ship.x + vel.x * dt, 640), fposmod(ship.y + vel.y * dt, 400))
		if held("fire") and cool <= 0:
			cool = 0.22
			shots.append({"p": ship + Vector2.from_angle(ang) * 12, "v": Vector2.from_angle(ang) * 420 + vel, "life": 1.0})
			Sfx.play("click", -12, 1.4)
		for sh in shots:
			sh.p = Vector2(fposmod(sh.p.x + sh.v.x * dt, 640), fposmod(sh.p.y + sh.v.y * dt, 400))
			sh.life -= dt
		shots = shots.filter(func(sh): return sh.life > 0)
		var born = []
		for rk in rocks:
			rk.p = Vector2(fposmod(rk.p.x + rk.v.x * dt, 640), fposmod(rk.p.y + rk.v.y * dt, 400))
			rk.a += rk.spin * dt
			for sh in shots:
				if sh.life > 0 and sh.p.distance_to(rk.p) < rk.r:
					sh.life = 0
					rk.dead = true
					score += int(60 - rk.r)
					Sfx.play("thump", -8, 1.6)
					if rk.r > 14:
						born.append([rk.p, rk.r * 0.55]); born.append([rk.p, rk.r * 0.55])
					break
			if safe <= 0 and not rk.get("dead", false) and rk.p.distance_to(ship) < rk.r + 8:
				lives -= 1
				Sfx.play("splash", -4)
				if lives <= 0:
					game_over()
				ship = Vector2(320, 200); vel = Vector2.ZERO; safe = 2.5
		rocks = rocks.filter(func(rk): return not rk.get("dead", false))
		for b in born:
			_add_rock(b[0], b[1])
		if rocks.is_empty():
			wave += 1
			_spawn_wave()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#05060c"))
		for i in 60:
			draw_rect(Rect2(fmod(i * 97.0, 640), fmod(i * 61.0 + i * i, 400), 2, 2), Color(1, 1, 1, 0.3))
		for rk in rocks:
			var pts = PackedVector2Array()
			for k in 11:
				var a = rk.a + (k % 10) * TAU / 10.0
				pts.append(rk.p + Vector2.from_angle(a) * rk.pts[k % 10])
			draw_polyline(pts, Color("#c8d0dc"), 2.0)
		for sh in shots:
			draw_rect(Rect2(sh.p - Vector2(2, 2), Vector2(4, 4)), Color("#c6ff4f"))
		if not over and (safe <= 0 or int(safe * 8) % 2 == 0):
			var f = Vector2.from_angle(ang)
			var r = f.orthogonal()
			draw_colored_polygon(PackedVector2Array([ship + f * 14, ship - f * 9 + r * 9, ship - f * 5, ship - f * 9 - r * 9]), Color("#4ff3ff"))
			if held("up"):
				draw_line(ship - f * 7, ship - f * (14 + randf() * 6), Color("#ff8a3d"), 3.0)
		hud("SPACE DEBRIS")


# ---------- Groove Maze: a record eats notes; noise drones give chase ----------
class Maze extends ArcadeBase:
	const MAP := [
		"###################",
		"#o.......#.......o#",
		"#.##.###.#.###.##.#",
		"#.................#",
		"#.##.#.#####.#.##.#",
		"#....#...#...#....#",
		"####.### # ###.####",
		"#.......  .......##",
		"#.##.#.#####.#.##.#",
		"#o...#.......#...o#",
		"###################",
	]
	const TS := 32.0
	var grid: Array = []
	var pp := Vector2(9, 9)
	var pdir := Vector2.ZERO
	var want := Vector2.ZERO
	var drones: Array = []
	var scared := 0.0
	var level := 1
	var notes := 0

	func _init() -> void:
		super()
		custom_minimum_size = Vector2(19 * TS, 11 * TS + 30)
		best_key = "best_maze"
		restart()

	func restart() -> void:
		score = 0; lives = 3; over = false; level = 1
		_level()

	func _level() -> void:
		grid = []
		notes = 0
		for row in MAP:
			var r = []
			for ch in row:
				r.append(ch)
				if ch == "." or ch == "o":
					notes += 1
			grid.append(r)
		_reset_pos()

	func _reset_pos() -> void:
		pp = Vector2(9, 9); pdir = Vector2.ZERO; want = Vector2.ZERO; scared = 0.0
		drones = [{"p": Vector2(8, 6), "d": Vector2.UP, "c": Color("#ff3a5a")}, {"p": Vector2(10, 6), "d": Vector2.UP, "c": Color("#c6ff4f")}, {"p": Vector2(9, 7), "d": Vector2.LEFT, "c": Color("#b48cff")}]

	func open(c: Vector2) -> bool:
		var x = posmod(int(roundf(c.x)), 19)
		var y = int(roundf(c.y))
		return y >= 0 and y < 11 and grid[y][x] != "#"

	func _move(p: Vector2, d: Vector2, sp: float) -> Vector2:
		var np = p + d * sp
		# only stop at a wall when centred on a tile
		if d != Vector2.ZERO and not open(p.round() + d) and (np - p.round()).dot(d) > 0:
			return p.round()
		if np.x < -0.5: np.x += 19
		if np.x > 18.5: np.x -= 19
		return np

	func _process(dt: float) -> void:
		queue_redraw()
		if over:
			return
		for a in [["left", Vector2.LEFT], ["right", Vector2.RIGHT], ["up", Vector2.UP], ["down", Vector2.DOWN]]:
			if held(a[0]):
				want = a[1]
		var near = (pp - pp.round()).length() < 0.12
		if want != pdir and near and open(pp.round() + want):
			pp = pp.round(); pdir = want
		pp = _move(pp, pdir, (5.0 + level * 0.3) * dt)
		var tile = pp.round()
		var cell = grid[int(tile.y)][posmod(int(tile.x), 19)]
		if cell == "." or cell == "o":
			grid[int(tile.y)][posmod(int(tile.x), 19)] = " "
			notes -= 1
			score += 10 if cell == "." else 50
			if cell == "o":
				scared = 6.0
				Sfx.play("pop", -8)
			elif notes % 4 == 0:
				Sfx.play("tick", -14, 1.5)
			if notes <= 0:
				level += 1
				Sfx.play("coin", -4)
				_level()
				return
		scared -= dt
		for d in drones:
			var dnear = (d.p - d.p.round()).length() < 0.08
			if dnear:
				d.p = d.p.round()
				var opts = []
				for dir in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
					if dir != -d.d and open(d.p + dir):
						opts.append(dir)
				if opts.is_empty():
					opts = [-d.d]
				# chase you (or flee when scared), with some randomness so they're beatable
				opts.sort_custom(func(a, b): return (d.p + a).distance_to(pp) < (d.p + b).distance_to(pp))
				if scared > 0:
					opts.reverse()
				d.d = opts[0] if randf() < 0.7 else opts.pick_random()
			d.p = _move(d.p, d.d, (3.6 + level * 0.35) * (0.6 if scared > 0 else 1.0) * dt)
			if d.p.distance_to(pp) < 0.6:
				if scared > 0:
					score += 200
					d.p = Vector2(9, 7)
					Sfx.play("coin", -6)
				else:
					lives -= 1
					Sfx.play("splash", -4)
					if lives <= 0:
						game_over()
					else:
						_reset_pos()
					return

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#07070f"))
		var oy = 30.0
		for y in 11:
			for x in 19:
				var c = grid[y][x]
				var r = Rect2(x * TS, oy + y * TS, TS, TS)
				if c == "#":
					draw_rect(r.grow(-3), Color("#2a1a6a"))
					draw_rect(r.grow(-3), Color("#ff4fd8"), false, 2.0)
				elif c == ".":
					var cc = r.get_center()
					draw_line(cc + Vector2(1, -5), cc + Vector2(1, 3), Color("#ffd27a"), 2.0)
					draw_circle(cc + Vector2(-1, 3), 2.5, Color("#ffd27a"))
				elif c == "o":
					draw_circle(r.get_center(), 6.0 + sin(Time.get_ticks_msec() / 150.0) * 1.5, Color("#ffe24f"))
		# you: a spinning vinyl record
		var pc = Vector2(pp.x * TS + TS / 2, oy + pp.y * TS + TS / 2)
		draw_circle(pc, 12, Color("#141418"))
		draw_arc(pc, 8, 0, TAU, 20, Color(1, 1, 1, 0.25), 1.0)
		draw_circle(pc, 4, Color("#4ff3ff"))
		var spin = Time.get_ticks_msec() / 80.0
		draw_line(pc, pc + Vector2.from_angle(spin) * 11, Color(1, 1, 1, 0.5), 1.0)
		for d in drones:
			var dc = Vector2(d.p.x * TS + TS / 2, oy + d.p.y * TS + TS / 2)
			var col: Color = Color("#4a6ad0") if scared > 0 and int(scared * 6) % 2 == 0 or scared > 2 else d.c
			draw_rect(Rect2(dc - Vector2(11, 11), Vector2(22, 22)), col)
			for k in 4:
				draw_rect(Rect2(dc + Vector2(-11 + k * 6, 7 + (int(spin + k) % 2) * 2), Vector2(4, 3)), Color("#07070f"))
			draw_rect(Rect2(dc + Vector2(-6, -5), Vector2(4, 4)), Color.WHITE); draw_rect(Rect2(dc + Vector2(2, -5), Vector2(4, 4)), Color.WHITE)
		hud("GROOVE MAZE")


# ---------- Neon Raid: a vertical shoot 'em up ----------
class Raid extends ArcadeBase:
	var ship := Vector2(320, 360)
	var shots: Array = []
	var foes: Array = []
	var bolts: Array = []
	var caps: Array = []
	var cool := 0.0
	var spawn_t := 1.0
	var power := 0.0
	var safe := 1.5
	var t := 0.0

	func _init() -> void:
		super()
		custom_minimum_size = Vector2(640, 420)
		best_key = "best_raid"
		restart()

	func restart() -> void:
		score = 0; lives = 3; over = false; ship = Vector2(320, 380); shots = []; foes = []; bolts = []; caps = []; power = 0.0; safe = 1.5; t = 0.0

	func _process(dt: float) -> void:
		queue_redraw()
		t += dt
		if over:
			return
		safe -= dt
		power -= dt
		var mv = Vector2((1 if held("right") else 0) - (1 if held("left") else 0), (1 if held("down") else 0) - (1 if held("up") else 0))
		ship = (ship + mv * 260.0 * dt).clamp(Vector2(16, 60), Vector2(624, 404))
		cool -= dt
		if held("fire") and cool <= 0:
			cool = 0.14
			shots.append({"p": ship + Vector2(0, -14), "v": Vector2(0, -520)})
			if power > 0:
				shots.append({"p": ship + Vector2(-8, -8), "v": Vector2(-120, -500)})
				shots.append({"p": ship + Vector2(8, -8), "v": Vector2(120, -500)})
			Sfx.play("click", -14, 1.6)
		for s in shots:
			s.p += s.v * dt
		shots = shots.filter(func(s): return s.p.y > 20)
		# waves of drones weaving down the screen, faster as the score climbs
		spawn_t -= dt
		if spawn_t <= 0:
			spawn_t = maxf(0.35, 1.2 - score / 6000.0)
			var x0 = randf_range(60, 580)
			var kind = randi() % 3
			for k in (3 if kind == 0 else 1):
				foes.append({"p": Vector2(x0 + k * 34 - 34, 30 - k * 30), "x0": x0 + k * 34 - 34, "kind": kind, "hp": 1 if kind != 2 else 4, "ph": randf() * TAU, "fire": randf_range(0.8, 2.0)})
		for f in foes:
			f.p.y += (70.0 if f.kind != 1 else 110.0) * dt
			if f.kind == 0:
				f.p.x = f.x0 + sin(t * 2.5 + f.ph) * 60
			f.fire -= dt
			if f.fire <= 0 and f.p.y > 40:
				f.fire = randf_range(1.2, 2.4) if f.kind != 2 else 0.7
				bolts.append({"p": f.p + Vector2(0, 10), "v": (ship - f.p).normalized() * 180.0 if f.kind == 2 else Vector2(0, 200)})
			for s in shots:
				if s.p.distance_to(f.p) < 16 and not s.get("hit", false):
					s.hit = true
					f.hp -= 1
					if f.hp <= 0:
						f.dead = true
						score += [100, 150, 500][f.kind]
						Sfx.play("thump", -8, 1.5)
						if randf() < 0.12:
							caps.append({"p": f.p})
					break
			if safe <= 0 and not f.get("dead", false) and f.p.distance_to(ship) < 20:
				f.dead = true
				_hit()
		shots = shots.filter(func(s): return not s.get("hit", false))
		foes = foes.filter(func(f): return not f.get("dead", false) and f.p.y < 440)
		for b in bolts:
			b.p += b.v * dt
			if safe <= 0 and b.p.distance_to(ship) < 10:
				b.gone = true
				_hit()
		bolts = bolts.filter(func(b): return not b.get("gone", false) and b.p.y < 440 and b.p.y > 0)
		for c in caps:
			c.p.y += 60 * dt
			if c.p.distance_to(ship) < 20:
				c.got = true
				power = 8.0
				Sfx.play("coin", -6)
		caps = caps.filter(func(c): return not c.get("got", false) and c.p.y < 440)

	func _hit() -> void:
		lives -= 1
		safe = 2.0
		Sfx.play("splash", -4)
		if lives <= 0:
			game_over()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#05060c"))
		# a scrolling starfield in two speeds
		for i in 70:
			var sp = 40.0 if i % 2 else 110.0
			var y = fmod(i * 53.0 + t * sp, size.y)
			draw_rect(Rect2(fmod(i * 97.0, 640), y, 2, 2 + (i % 2) * 2), Color(1, 1, 1, 0.25 + 0.3 * (i % 2)))
		for c in caps:
			draw_circle(c.p, 8, Color("#c6ff4f")); draw_string(ThemeDB.fallback_font, c.p + Vector2(-5, 5), "P", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#05060c"))
		for f in foes:
			var col = [Color("#ff4fd8"), Color("#ffb24f"), Color("#ff3a5a")][f.kind]
			var r = 12.0 if f.kind != 2 else 18.0
			draw_colored_polygon(PackedVector2Array([f.p + Vector2(0, r), f.p + Vector2(-r, -r * 0.4), f.p + Vector2(0, -r * 0.8), f.p + Vector2(r, -r * 0.4)]), col)
			draw_circle(f.p, 3.5, Color("#05060c"))
		for b in bolts:
			draw_circle(b.p, 3.5, Color("#ff3a5a"))
		for s in shots:
			draw_rect(Rect2(s.p - Vector2(2, 6), Vector2(4, 12)), Color("#4ff3ff"))
		if not over and (safe <= 0 or int(safe * 8) % 2 == 0):
			draw_colored_polygon(PackedVector2Array([ship + Vector2(0, -16), ship + Vector2(-14, 12), ship + Vector2(0, 6), ship + Vector2(14, 12)]), Color("#4ff3ff") if power <= 0 else Color("#c6ff4f"))
			draw_line(ship + Vector2(0, 8), ship + Vector2(0, 14 + randf() * 6), Color("#ff8a3d"), 3.0)
		hud("NEON RAID")


# ---------- Dead Air: a first-person shooter in a neon maze full of "the Muted" ----------
## A raycaster: every screen column casts a ray through the map grid to find the nearest wall,
## and walls are drawn taller the closer they are. Zombies, ammo and medkits are flat sprites
## drawn in strips that hide behind nearer walls.
class DeadAir extends ArcadeBase:
	const MAP := [
		"################",
		"#..a.#....h....#",
		"#.##.#.####.##.#",
		"#.#....#..#..#.#",
		"#.#.##.#.##.#..#",
		"#...#......#.#.#",
		"###.#.####.#.#.#",
		"#...#.#..#...#.#",
		"#.###.#.z#.###.#",
		"#.....#..#.....#",
		"#.#####.##.###.#",
		"#..z....a.#..z.#",
		"#.##.####.#.##.#",
		"#h.#...z..#...X#",
		"#..#.##.....#..#",
		"################",
	]
	const RW := 200   # render columns
	const RH := 125.0
	var grid: Array = []
	var pos := Vector2(1.5, 1.5)
	var ang := 0.3
	var hp := 100
	var ammo := 30
	var kills := 0
	var level := 1
	var zs: Array = []      # zombies: {p, hp, cool, dead, t}
	var items: Array = []   # {p, kind: "a" ammo | "h" health}
	var zbuf := PackedFloat32Array()
	var flash := 0.0
	var hurt := 0.0
	var bob := 0.0
	var cool := 0.0
	var msg := ""
	var msg_t := 0.0
	var tex := {}

	func _init() -> void:
		super()
		custom_minimum_size = Vector2(640, 400)
		best_key = "best_deadair"
		zbuf.resize(RW)
		_make_sprites()
		restart()

	func restart() -> void:
		score = 0; over = false; level = 1; hp = 100; ammo = 30; kills = 0
		_level()

	func _level() -> void:
		grid = []
		zs = []; items = []
		for y in MAP.size():
			var row = []
			for x in MAP[y].length():
				var ch = MAP[y][x]
				row.append("#" if ch == "#" else ("X" if ch == "X" else "."))
				if ch == "z":
					zs.append({"p": Vector2(x + 0.5, y + 0.5), "hp": 3 + level, "cool": 0.0, "dead": false, "t": 0.0})
				elif ch == "a" or ch == "h":
					items.append({"p": Vector2(x + 0.5, y + 0.5), "kind": ch})
			grid.append(row)
		# more of the Muted every level, wherever there's floor far enough from you
		var extra = (level - 1) * 2
		var tries = 0
		while extra > 0 and tries < 400:
			tries += 1
			var p = Vector2(randi_range(1, 14) + 0.5, randi_range(1, 14) + 0.5)
			if grid[int(p.y)][int(p.x)] == "." and p.distance_to(Vector2(1.5, 1.5)) > 5:
				zs.append({"p": p, "hp": 3 + level, "cool": 0.0, "dead": false, "t": 0.0})
				extra -= 1
		pos = Vector2(1.5, 1.5); ang = 0.3
		_say("LEVEL %d · find the glowing exit" % level)

	func _say(s: String) -> void:
		msg = s; msg_t = 2.5

	func _make_sprites() -> void:
		var art = {
			"zombie": ["....GGGG....", "...GGGGGG...", "...GrGGrG...", "...GGGGGG...", "....GmmG....", ".....GG.....", "..PPPPPPPP..",
				".GPPPPPPPPG.", "G.PPpPPpPP.G", "G.PPPPPPPP.G", "..PPPPPPPP..", "..BBB..BBB..", "..BBB..BBB..", "..BB....BB..", "..BB....BB..", ".BBB....BBB."],
			"ammo": ["........", ".YYYYYY.", "YYyYYyYY", "YYyYYyYY", "YYYYYYYY", ".kkkkkk."],
			"health": ["..WWWW..", ".WWRRWW.", "WWWRRWWW", "WRRRRRRW", "WWWRRWWW", ".WWRRWW.", "..WWWW.."],
		}
		var pal = {"G": Color("#7ac85a"), "r": Color("#ff2a2a"), "m": Color("#2a1a1a"), "P": Color("#6a3a8a"), "p": Color("#4a2a6a"), "B": Color("#2a3a6a"),
			"Y": Color("#f2c230"), "y": Color("#a07a10"), "k": Color("#5a4010"), "W": Color("#f4f1e8"), "R": Color("#e0302a")}
		for k in art:
			var rows: Array = art[k]
			var img = Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
			for y in rows.size():
				for x in rows[y].length():
					if rows[y][x] != ".":
						img.set_pixel(x, y, pal[rows[y][x]])
			tex[k] = ImageTexture.create_from_image(img)

	func wall(c: Vector2) -> String:
		var x = int(c.x)
		var y = int(c.y)
		if y < 0 or y >= grid.size() or x < 0 or x >= grid[0].size():
			return "#"
		return grid[y][x]

	func _free(p: Vector2) -> bool:
		for o in [Vector2(0.2, 0.2), Vector2(-0.2, 0.2), Vector2(0.2, -0.2), Vector2(-0.2, -0.2)]:
			if wall(p + o) == "#":
				return false
		return true

	## Cast one ray: distance to the wall it hits, which side, how far along that wall, and what it is.
	func cast(a: float) -> Array:
		var d = Vector2.from_angle(a)
		var mp = Vector2i(int(pos.x), int(pos.y))
		var dd = Vector2(absf(1.0 / d.x) if d.x != 0 else 1e9, absf(1.0 / d.y) if d.y != 0 else 1e9)
		var step = Vector2i(1 if d.x > 0 else -1, 1 if d.y > 0 else -1)
		var sd = Vector2((mp.x + 1 - pos.x) * dd.x if d.x > 0 else (pos.x - mp.x) * dd.x, (mp.y + 1 - pos.y) * dd.y if d.y > 0 else (pos.y - mp.y) * dd.y)
		var side = 0
		for i in 64:
			if sd.x < sd.y:
				sd.x += dd.x; mp.x += step.x; side = 0
			else:
				sd.y += dd.y; mp.y += step.y; side = 1
			var w = wall(Vector2(mp))
			if w != ".":
				var dist = (sd.x - dd.x) if side == 0 else (sd.y - dd.y)
				var hit = pos + d * dist
				var u = hit.y - floorf(hit.y) if side == 0 else hit.x - floorf(hit.x)
				return [dist, side, u, w, mp]
		return [64.0, 0, 0.0, "#", mp]

	func _sees(p: Vector2) -> bool:
		var r = cast(pos.angle_to_point(p))
		return r[0] > pos.distance_to(p)

	func _process(dt: float) -> void:
		queue_redraw()
		if over:
			return
		msg_t -= dt; flash -= dt; hurt -= dt; cool -= dt
		var turn = (1 if held("right") else 0) - (1 if held("left") else 0)
		ang += turn * 2.4 * dt
		var fwd = (1 if held("up") else 0) - (1 if held("down") else 0)
		if fwd != 0:
			var np = pos + Vector2.from_angle(ang) * fwd * 2.6 * dt
			if _free(Vector2(np.x, pos.y)): pos.x = np.x
			if _free(Vector2(pos.x, np.y)): pos.y = np.y
			bob += dt * 9.0
		if held("fire") and cool <= 0:
			cool = 0.35
			if ammo <= 0:
				_say("OUT OF AMMO · find a yellow ammo box")
				Sfx.play("click", -8, 0.6)
			else:
				ammo -= 1
				flash = 0.08
				Sfx.play("thump", -4, 2.2)
				# hitscan: the nearest zombie close to the middle of the screen, if no wall is in the way
				var best = null
				var bd = 99.0
				for z in zs:
					if z.dead:
						continue
					var rel = z.p - pos
					var da = wrapf(rel.angle() - ang, -PI, PI)
					var dist = rel.length()
					if absf(da) < 0.35 / maxf(1.0, dist * 0.5) + 0.04 and dist < bd and _sees(z.p):
						best = z; bd = dist
				if best != null:
					best.hp -= 2 if bd < 3 else 1
					best.t = 0.15
					if best.hp <= 0:
						best.dead = true
						kills += 1
						score += 100
						Sfx.play("splash", -6, 1.4)
		# the Muted shamble towards you once they see you, and claw when they reach you
		for z in zs:
			if z.dead:
				continue
			z.t -= dt
			z.cool -= dt
			var dist = z.p.distance_to(pos)
			if dist < 9.0 and _sees(z.p):
				if dist > 0.7:
					var np = z.p + (pos - z.p).normalized() * (0.9 + level * 0.12) * dt
					if wall(np) != "#":
						z.p = np
				elif z.cool <= 0:
					z.cool = 1.0
					hp -= 8 + level * 2
					hurt = 0.3
					Sfx.play("error", -6, 0.7)
					if hp <= 0:
						hp = 0
						game_over()
		for it in items:
			if not it.get("got", false) and it.p.distance_to(pos) < 0.6:
				it.got = true
				if it.kind == "a":
					ammo += 12
					_say("+12 AMMO")
				else:
					hp = mini(100, hp + 30)
					_say("+30 HEALTH")
				Sfx.play("coin", -6)
		if wall(pos + Vector2.from_angle(ang) * 0.45) == "X" or grid[int(pos.y)][int(pos.x)] == "X":
			level += 1
			score += 500
			Sfx.play("coin", -2)
			_level()

	func _draw() -> void:
		var sx = size.x / RW
		var hy = 30.0  # room for the HUD line at the top
		var vh = size.y - hy
		var scale_y = vh / RH
		# ceiling and floor
		for b in 10:
			var q = b / 10.0
			draw_rect(Rect2(0, hy + q * vh / 2.0, size.x, vh / 20.0 + 1), Color("#0e0a1e").lerp(Color("#2a1a3a"), q))
			draw_rect(Rect2(0, hy + vh / 2.0 + q * vh / 2.0, size.x, vh / 20.0 + 1), Color("#1a1a22").lerp(Color("#3a3444"), q))
		var fov = 1.05
		for c in RW:
			var ra = ang + (float(c) / RW - 0.5) * fov
			var r = cast(ra)
			var dist = r[0] * cos(ra - ang)
			zbuf[c] = dist
			var h = minf(RH * 2.0, RH / maxf(0.05, dist))
			var y0 = hy + (RH - h) / 2.0 * scale_y
			var col: Color
			if r[3] == "X":
				col = Color("#4ff3ff").lerp(Color("#c6ff4f"), 0.5 + 0.5 * sin(Time.get_ticks_msec() / 200.0))
			else:
				var neon = (r[4].x * 7 + r[4].y * 3) % 5 == 0
				col = Color("#5a2a6a") if neon else Color("#6a3a2a")
				if fmod(r[2] * 4.0, 1.0) < 0.12:
					col = col.darkened(0.35)  # panel seams / brick joints
			if r[1] == 1:
				col = col.darkened(0.25)
			col = col.lerp(Color("#0e0a1e"), clampf(dist / 9.0, 0.0, 0.85))
			draw_rect(Rect2(c * sx, y0, sx + 0.5, h * scale_y), col)
			if r[3] != "X" and (r[4].x * 7 + r[4].y * 3) % 5 == 0:
				draw_rect(Rect2(c * sx, y0 + h * scale_y * 0.45, sx + 0.5, maxf(1.0, h * scale_y * 0.05)), Color("#ff4fd8").lerp(Color("#0e0a1e"), clampf(dist / 9.0, 0, 0.8)))
		# sprites, far ones first, drawn in strips that hide behind nearer walls
		var sprites = []
		for z in zs:
			sprites.append([z.p, "zombie", z])
		for it in items:
			if not it.get("got", false):
				sprites.append([it.p, "ammo" if it.kind == "a" else "health", null])
		sprites.sort_custom(func(a, b): return a[0].distance_to(pos) > b[0].distance_to(pos))
		for sp in sprites:
			var rel: Vector2 = sp[0] - pos
			var da = wrapf(rel.angle() - ang, -PI, PI)
			var dist = rel.length() * cos(da)
			if dist < 0.2 or absf(da) > fov:
				continue
			var t: ImageTexture = tex[sp[1]]
			var big = 1.0 if sp[1] == "zombie" else 0.45
			var hh = RH / dist * big
			var ww = hh * t.get_width() / t.get_height()
			var cx = (da / fov + 0.5) * RW
			var ground = hy + (RH / 2.0 + RH / dist / 2.0) * scale_y
			var top = ground - hh * scale_y
			var z = sp[2]
			if z != null and z.dead:
				# fallen: squashed flat on the floor
				top = ground - hh * scale_y * 0.25
			var tint = Color(1, 1, 1).lerp(Color("#0e0a1e"), clampf(dist / 10.0, 0, 0.7))
			if z != null and z.t > 0:
				tint = Color(1.6, 0.6, 0.6)
			var c0 = int(cx - ww / 2.0)
			var c1 = int(cx + ww / 2.0)
			for c in range(maxi(0, c0), mini(RW, c1 + 1)):
				if zbuf[c] < dist:
					continue
				var u = (c - (cx - ww / 2.0)) / ww
				var srcx = clampf(u * t.get_width(), 0, t.get_width() - 1)
				draw_texture_rect_region(t, Rect2(c * sx, top, sx + 0.5, ground - top), Rect2(srcx, 0, 1, t.get_height()), tint)
		# the sonic blaster, bobbing as you walk, with a muzzle flash
		var gb = sin(bob) * 6.0
		var gx = size.x / 2.0 - 30 + gb
		var gy = size.y - 70 + absf(cos(bob)) * 5.0
		if flash > 0:
			draw_circle(Vector2(size.x / 2.0 + gb, gy - 8), 18, Color(0.31, 0.95, 1.0, 0.8))
		draw_rect(Rect2(gx, gy, 60, 70), Color("#2a2a38"))
		draw_rect(Rect2(gx + 18, gy - 14, 24, 20), Color("#4a4a5a"))
		draw_rect(Rect2(gx + 24, gy - 18, 12, 6), Color("#4ff3ff"))
		draw_rect(Rect2(gx + 4, gy + 10, 52, 4), Color("#ff4fd8"))
		# crosshair, damage flash, HUD
		draw_rect(Rect2(size.x / 2.0 - 1, hy + vh / 2.0 - 6, 2, 12), Color(1, 1, 1, 0.7))
		draw_rect(Rect2(size.x / 2.0 - 6, hy + vh / 2.0 - 1, 12, 2), Color(1, 1, 1, 0.7))
		if hurt > 0:
			draw_rect(Rect2(0, hy, size.x, vh), Color(1, 0, 0, hurt))
		draw_rect(Rect2(0, 0, size.x, hy), Color("#05060c"))
		var f = ThemeDB.fallback_font
		draw_string(f, Vector2(10, 22), "DEAD AIR   HP %d   AMMO %d   KILLS %d   LEVEL %d   BEST %d" % [hp, ammo, kills, level, int(Game.s.flags.get(best_key, 0))], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffd27a"))
		if msg_t > 0:
			draw_string(f, Vector2(0, hy + 30), msg, HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, Color("#c6ff4f"))
		if over:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.6))
			draw_string(f, Vector2(0, size.y / 2.0), "THE MUTED GOT YOU  ·  Space to play again", HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, Color("#ff4fd8"))
