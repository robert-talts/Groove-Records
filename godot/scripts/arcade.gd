extends RefCounted
## Console mini games for the houseboat: Space Debris (blast drifting junk), Groove Maze (a
## record eating notes while noise drones chase it), Neon Raid (a vertical shoot 'em up) and
## Neon Stack (falling blocks: fill a row to clear it).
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
			Game.say(Settings.T("New high score: %d!") % score, false)

	func restart() -> void:
		pass

	func hud(title: String) -> void:
		var f = ThemeDB.fallback_font
		draw_string(f, Vector2(10, 22), Settings.T("%s   SCORE %d   LIVES %d   BEST %d") % [title, score, lives, int(Game.s.flags.get(best_key, 0))], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffd27a"))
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
			# pick a new direction once each time a drone reaches the middle of a new tile
			var tile_d = d.p.round()
			var dnear = (d.p - tile_d).length() < 0.15
			if dnear and tile_d != d.get("at", Vector2(-99, -99)):
				d.at = tile_d
				d.p = tile_d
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
					d.at = Vector2(-99, -99)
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



# ---------- Neon Stack: falling blocks; fill a row to clear it ----------
class Stack extends ArcadeBase:
	const W := 10
	const H := 20
	const CELL := 18.0
	## The seven shapes, each as cell offsets in its spawn rotation.
	const SHAPES := [
		[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],
		[Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1)],
		[Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
		[Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],
	]
	const COLS := ["#4ff3ff", "#ffd24f", "#b48cff", "#5dff9a", "#ff4a6a", "#4f7aff", "#ff8a3d"]
	var board: Array = []
	var cur: Array = []
	var cur_k := 0
	var pos := Vector2i(3, 0)
	var next_k := 0
	var fall := 0.0
	var lines := 0
	var lvl := 1
	var flash := 0.0
	var flash_rows: Array = []
	var das := 0.0  # held left/right repeat delay

	func _init() -> void:
		super()
		custom_minimum_size = Vector2(560, H * CELL + 40)
		best_key = "best_stack"
		restart()

	func restart() -> void:
		score = 0; lives = 1; over = false; lines = 0; lvl = 1
		board = []
		for y in H:
			var r = []
			r.resize(W)
			r.fill(-1)
			board.append(r)
		next_k = randi() % SHAPES.size()
		_spawn()

	func _spawn() -> void:
		cur_k = next_k
		next_k = randi() % SHAPES.size()
		cur = SHAPES[cur_k].duplicate()
		pos = Vector2i(3, 0)
		if not _fits(cur, pos):
			game_over()

	func _fits(cells: Array, p: Vector2i) -> bool:
		for c in cells:
			var x = c.x + p.x
			var y = c.y + p.y
			if x < 0 or x >= W or y >= H:
				return false
			if y >= 0 and board[y][x] != -1:
				return false
		return true

	func _rotated() -> Array:
		if cur_k == 1:
			return cur  # the square doesn't turn
		var out = []
		for c in cur:
			out.append(Vector2i(2 - c.y, c.x) if cur_k != 0 else Vector2i(3 - c.y, c.x))
		return out

	func _lock() -> void:
		for c in cur:
			var y = c.y + pos.y
			if y >= 0:
				board[y][c.x + pos.x] = cur_k
		Sfx.play("thump", -14, 1.6)
		flash_rows = []
		for y in H:
			if not board[y].has(-1):
				flash_rows.append(y)
		if flash_rows.size() > 0:
			flash = 0.25
			Sfx.play("coin" if flash_rows.size() < 4 else "jackpot", -8)
		else:
			_spawn()

	func _clear_rows() -> void:
		var n = flash_rows.size()
		for y in flash_rows:
			board.remove_at(y)
			var r = []
			r.resize(W)
			r.fill(-1)
			board.insert(0, r)
		lines += n
		score += [0, 100, 300, 500, 800][n] * lvl
		lvl = 1 + lines / 10
		flash_rows = []
		_spawn()

	func _process(dt: float) -> void:
		queue_redraw()
		if over:
			return
		if flash > 0.0:
			flash -= dt
			if flash <= 0.0:
				_clear_rows()
			return
		var dx = 0
		if tapped("left"):
			dx = -1; das = 0.18
		elif tapped("right"):
			dx = 1; das = 0.18
		elif held("left") or held("right"):
			das -= dt
			if das <= 0.0:
				das = 0.05
				dx = -1 if held("left") else 1
		if dx != 0 and _fits(cur, pos + Vector2i(dx, 0)):
			pos.x += dx
		if tapped("up"):
			var r = _rotated()
			for kick in [0, -1, 1, -2, 2]:
				if _fits(r, pos + Vector2i(kick, 0)):
					cur = r; pos.x += kick
					Sfx.play("tick", -14, 1.3)
					break
		if tapped("fire"):
			# hard drop
			while _fits(cur, pos + Vector2i(0, 1)):
				pos.y += 1
				score += 2
			_lock()
			return
		var step = maxf(0.06, 0.8 - (lvl - 1) * 0.07)
		if held("down"):
			step = 0.04
		fall += dt
		if fall >= step:
			fall = 0.0
			if _fits(cur, pos + Vector2i(0, 1)):
				pos.y += 1
				if held("down"):
					score += 1
			else:
				_lock()

	func _cell(x: float, y: float, col: Color, a := 1.0) -> void:
		draw_rect(Rect2(x + 1, y + 1, CELL - 2, CELL - 2), Color(col, a))
		draw_rect(Rect2(x + 1, y + 1, CELL - 2, 3), Color(1, 1, 1, 0.35 * a))
		draw_rect(Rect2(x + 1, y + CELL - 4, CELL - 2, 3), Color(0, 0, 0, 0.3 * a))

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#07070f"))
		var ox = (size.x - W * CELL) / 2.0 - 60.0
		var oy = 30.0
		draw_rect(Rect2(ox - 3, oy - 3, W * CELL + 6, H * CELL + 6), Color("#ff4fd8"), false, 2.0)
		for x in W + 1:
			draw_line(Vector2(ox + x * CELL, oy), Vector2(ox + x * CELL, oy + H * CELL), Color(0.31, 0.95, 1, 0.07))
		for y in H + 1:
			draw_line(Vector2(ox, oy + y * CELL), Vector2(ox + W * CELL, oy + y * CELL), Color(0.31, 0.95, 1, 0.07))
		for y in H:
			for x in W:
				var k = board[y][x]
				if k != -1:
					var col = Color(COLS[k])
					if flash_rows.has(y) and int(flash * 20) % 2 == 0:
						col = Color.WHITE
					_cell(ox + x * CELL, oy + y * CELL, col)
		if not over and flash <= 0.0:
			# ghost of where the piece will land
			var gy = pos.y
			while _fits(cur, Vector2i(pos.x, gy + 1)):
				gy += 1
			for c in cur:
				draw_rect(Rect2(ox + (c.x + pos.x) * CELL + 2, oy + (c.y + gy) * CELL + 2, CELL - 4, CELL - 4), Color(COLS[cur_k]), false, 1.0)
			for c in cur:
				if c.y + pos.y >= 0:
					_cell(ox + (c.x + pos.x) * CELL, oy + (c.y + pos.y) * CELL, Color(COLS[cur_k]))
		# the side panel: next piece, lines, level
		var px = ox + W * CELL + 30
		var f = ThemeDB.fallback_font
		draw_string(f, Vector2(px, oy + 16), "NEXT", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#4ff3ff"))
		for c in SHAPES[next_k]:
			_cell(px + c.x * CELL, oy + 28 + c.y * CELL, Color(COLS[next_k]))
		draw_string(f, Vector2(px, oy + 110), Settings.T("LINES %d") % lines, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffd27a"))
		draw_string(f, Vector2(px, oy + 134), Settings.T("LEVEL %d") % lvl, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ffd27a"))
		draw_string(f, Vector2(px, oy + 172), "Left/Right move", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#93a8cc"))
		draw_string(f, Vector2(px, oy + 190), "Up turn", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#93a8cc"))
		draw_string(f, Vector2(px, oy + 208), "Down drop faster", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#93a8cc"))
		draw_string(f, Vector2(px, oy + 226), "Space slam down", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#93a8cc"))
		hud("NEON STACK")
