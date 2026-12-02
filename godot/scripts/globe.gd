extends Control
## The franchise globe: a pixel-art Earth you can spin by dragging, with glowing pins for
## each branch city, delivery routes from Amsterdam, and the off-world branches in orbit.
## Emits picked(id) when a city is clicked.

signal picked(id: String)

const N := 112           # globe image size in pixels (scaled up 4x)
const PX := 4.0
const R := 54.0
## Land as column ranges per latitude band (48 columns of 7.5 degrees, rows from north to south).
const LAND := [
	[], [[10, 13], [15, 21], [32, 34], [38, 44]], [[2, 6], [7, 13], [15, 21], [27, 29], [30, 47]],
	[[1, 7], [7, 14], [16, 20], [23, 23], [26, 29], [29, 46]], [[4, 4], [6, 15], [22, 23], [25, 30], [30, 43], [45, 46]],
	[[6, 15], [22, 23], [23, 31], [31, 42], [43, 44]], [[7, 14], [22, 25], [25, 29], [29, 40], [42, 43]],
	[[7, 14], [21, 26], [27, 30], [30, 40], [42, 43]], [[9, 11], [13, 13], [21, 30], [32, 36], [36, 40]],
	[[10, 12], [21, 30], [33, 35], [37, 38]], [[12, 13], [15, 17], [21, 30], [38, 39]], [[14, 18], [22, 29], [37, 40]],
	[[14, 19], [24, 29], [37, 42]], [[14, 20], [25, 29], [40, 43]], [[15, 19], [25, 29], [30, 30], [38, 44]],
	[[15, 18], [25, 28], [38, 44]], [[15, 17], [26, 27], [39, 43]], [[15, 16], [46, 46]], [[15, 16]], [], [],
	[[5, 40]], [[0, 47]], [[0, 47]],
]
## Earth cities: [lat, lon]. Off-world ones orbit the globe instead.
const PLACES := {"ams": [52.4, 4.9], "det": [42.3, -83.0], "mia": [25.8, -80.2], "tok": [35.7, 139.7]}
const ORBIT := {"luna": [1.42, 0.22, "#c8ccd8"], "mars": [1.75, 0.13, "#e0603a"], "kep": [1.25, -0.35, "#9aa6b8"]}

var rot := -0.9
var tilt := -0.35
var sel := ""
var t := 0.0
var drag := false
var moved := 0.0
var land: PackedByteArray
var img: Image
var tex: ImageTexture
var cache_tilt := 999.0
var px_lat := PackedInt32Array()
var px_lon := PackedFloat32Array()
var px_shade := PackedFloat32Array()


func _init() -> void:
	custom_minimum_size = Vector2(N * PX + 120, N * PX + 40)
	mouse_filter = Control.MOUSE_FILTER_STOP
	land.resize(48 * 24)
	for r in LAND.size():
		for span in LAND[r]:
			for c in range(span[0], span[1] + 1):
				land[r * 48 + c] = 1
	img = Image.create(N, N, false, Image.FORMAT_RGBA8)
	tex = ImageTexture.create_from_image(img)


func _center() -> Vector2:
	return size / 2.0


## Per-pixel latitude, base longitude and lighting, recomputed only when the tilt changes.
func _prep() -> void:
	cache_tilt = tilt
	px_lat.resize(N * N); px_lon.resize(N * N); px_shade.resize(N * N)
	var ct = cos(tilt)
	var st = sin(tilt)
	var L = Vector3(-0.5, -0.55, 0.67).normalized()
	for y in N:
		for x in N:
			var i = y * N + x
			var nx = (x + 0.5 - N / 2.0) / R
			var ny = (y + 0.5 - N / 2.0) / R
			var d = nx * nx + ny * ny
			if d > 1.0:
				px_lat[i] = -1
				continue
			var nz = sqrt(1.0 - d)
			# undo the tilt (rotation about the x axis) to find the point on the globe
			var y2 = ny * ct - nz * st
			var z2 = ny * st + nz * ct
			var lat = asin(clampf(-y2, -1.0, 1.0))
			px_lat[i] = clampi(int((PI / 2.0 - lat) / PI * 24.0), 0, 23)
			px_lon[i] = atan2(nx, z2)
			px_shade[i] = clampf(Vector3(nx, ny, nz).dot(L) * 0.55 + 0.6, 0.25, 1.15)


func _render() -> void:
	if absf(cache_tilt - tilt) > 0.0001:
		_prep()
	var ocean = Color("#1e4a9a")
	var ocean2 = Color("#3a7ad0")
	for i in N * N:
		var r = px_lat[i]
		if r < 0:
			img.set_pixel(i % N, i / N, Color(0, 0, 0, 0))
			continue
		var lon = fposmod(px_lon[i] + rot + PI, TAU)
		var c = int(lon / TAU * 48.0) % 48
		var sh = px_shade[i]
		var col: Color
		if land[r * 48 + c] == 1:
			var desert = (r >= 7 and r <= 9 and c >= 21 and c <= 31) or (r == 7 and c >= 8 and c <= 10) or (r >= 14 and r <= 15 and c >= 39 and c <= 43)
			col = Color("#e8f0ff") if r <= 2 or r >= 21 else Color("#d0b060") if desert else Color("#3fa04e") if (r + c) % 3 else Color("#5abf5e")
		else:
			col = ocean.lerp(ocean2, 0.35 + 0.25 * sin(c * 0.7 + r))
		img.set_pixel(i % N, i / N, Color(col.r * sh, col.g * sh, col.b * sh, 1.0))
	tex.update(img)


## A latitude/longitude as a point on the screen; z < 0 means it's round the back.
func _proj(lat_deg: float, lon_deg: float) -> Vector3:
	var lat = deg_to_rad(lat_deg)
	var lon = deg_to_rad(lon_deg) - rot
	var v = Vector3(cos(lat) * sin(lon), -sin(lat), cos(lat) * cos(lon))
	var y2 = v.y * cos(tilt) + v.z * sin(tilt)
	var z2 = -v.y * sin(tilt) + v.z * cos(tilt)
	var c = _center()
	return Vector3(c.x + v.x * R * PX, c.y + y2 * R * PX, z2)


func _orbit_pos(id: String) -> Vector2:
	var o = ORBIT[id]
	var a = t * o[1] + {"luna": 0.0, "mars": 2.2, "kep": 4.1}[id]
	var c = _center()
	return c + Vector2(cos(a) * R * PX * o[0], sin(a) * R * PX * o[0] * 0.38)


func _process(dt: float) -> void:
	t += dt
	if not drag:
		rot += dt * 0.12
	_render()
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			drag = true
			moved = 0.0
		else:
			drag = false
			if moved < 6.0:
				_pick(e.position)
		accept_event()
	elif e is InputEventMouseMotion and drag:
		rot -= e.relative.x * 0.008
		tilt = clampf(tilt + e.relative.y * 0.005, -0.9, 0.9)
		moved += e.relative.length()
		accept_event()


func _pick(p: Vector2) -> void:
	var best = ""
	var bd = 18.0
	for id in PLACES:
		if id == "ams":
			continue
		var q = _proj(PLACES[id][0], PLACES[id][1])
		if q.z > 0 and Vector2(q.x, q.y).distance_to(p) < bd:
			bd = Vector2(q.x, q.y).distance_to(p)
			best = id
	for id in ORBIT:
		if _orbit_pos(id).distance_to(p) < bd:
			bd = _orbit_pos(id).distance_to(p)
			best = id
	if best != "":
		sel = best
		Sfx.play("click", -6)
		picked.emit(best)


func _lv(id: String) -> int:
	return int(Game.s.br.get(id, 0))


func _draw() -> void:
	var c = _center()
	# stars, the far side of the orbits, then the globe with its atmosphere
	for i in 40:
		var sp = Vector2(fmod(i * 97.0, size.x), fmod(i * 53.0 + i * i, size.y))
		draw_rect(Rect2(sp, Vector2(2, 2)), Color(1, 1, 1, 0.25 + 0.25 * sin(t * 2.0 + i)))
	for id in ORBIT:
		draw_arc(c, R * PX * ORBIT[id][0], 0, TAU, 64, Color(0.31, 0.95, 1, 0.08), 1.0)
	var behind = []
	var front = []
	for id in ORBIT:
		var op = _orbit_pos(id)
		(behind if op.y < c.y else front).append(id)
	for id in behind:
		_orbit_body(id)
	for k in 4:
		draw_circle(c, R * PX + 6 + k * 4, Color(0.31, 0.75, 1.0, 0.07))
	draw_texture_rect(tex, Rect2(c - Vector2(N, N) * PX / 2.0, Vector2(N, N) * PX), false)
	# delivery routes from Amsterdam to each branch on Earth, with packets moving along them
	var home = PLACES.ams
	var hv = _unit(home[0], home[1])
	for id in PLACES:
		if id == "ams" or _lv(id) == 0:
			continue
		var tv = _unit(PLACES[id][0], PLACES[id][1])
		var pts = []
		for k in 25:
			var q = float(k) / 24.0
			var v = hv.slerp(tv, q).normalized() * (1.0 + sin(q * PI) * 0.08)
			pts.append(_proj_v(v))
		for k in 24:
			if pts[k].z > 0 and pts[k + 1].z > 0:
				draw_line(Vector2(pts[k].x, pts[k].y), Vector2(pts[k + 1].x, pts[k + 1].y), Color(1, 0.31, 0.85, 0.7), 2.0)
		var pk = int(fmod(t * 6.0, 24.0))
		if pts[pk].z > 0:
			draw_circle(Vector2(pts[pk].x, pts[pk].y), 3.5, Color("#ffe24f"))
	# city pins
	var hp = _proj(home[0], home[1])
	if hp.z > 0:
		_pin(Vector2(hp.x, hp.y), Color("#ff4fd8"), 3, true, "Amsterdam")
	for id in PLACES:
		if id == "ams":
			continue
		var q = _proj(PLACES[id][0], PLACES[id][1])
		if q.z > 0:
			_pin(Vector2(q.x, q.y), Color("#5dff9a") if _lv(id) > 0 else Color("#4ff3ff"), _lv(id), id == sel, _name(id))
	for id in front:
		_orbit_body(id)
	draw_string(ThemeDB.fallback_font, Vector2(10, size.y - 10), "Drag to spin the globe · click a city", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#93a8cc"))


func _unit(lat_deg: float, lon_deg: float) -> Vector3:
	var lat = deg_to_rad(lat_deg)
	var lon = deg_to_rad(lon_deg)
	return Vector3(cos(lat) * sin(lon), -sin(lat), cos(lat) * cos(lon))


func _proj_v(v: Vector3) -> Vector3:
	var lon = atan2(v.x, v.z)
	var lat = asin(clampf(-v.y / v.length(), -1, 1))
	var p = _proj(rad_to_deg(lat), rad_to_deg(lon))
	var c = _center()
	return Vector3(c.x + (p.x - c.x) * v.length(), c.y + (p.y - c.y) * v.length(), p.z)


func _name(id: String) -> String:
	for cty in Game.CITIES:
		if cty.id == id:
			return cty.n
	return id


func _pin(p: Vector2, col: Color, lv: int, big: bool, label: String) -> void:
	var pulse = 0.5 + 0.5 * sin(t * 4.0 + p.x)
	draw_circle(p, 9.0 + pulse * 4.0, Color(col, 0.18))
	draw_circle(p, 5.0, Color("#0a0a14"))
	draw_circle(p, 3.5, col)
	for k in lv:
		draw_arc(p, 8.0 + k * 3.0, 0, TAU, 20, Color(col, 0.8), 1.5)
	if big:
		draw_arc(p, 14.0, 0, TAU, 24, Color("#ffe24f"), 2.0)
	draw_string(ThemeDB.fallback_font, p + Vector2(10, -8), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.9))


func _orbit_body(id: String) -> void:
	var p = _orbit_pos(id)
	var col = Color(ORBIT[id][2])
	if id == "kep":
		draw_rect(Rect2(p - Vector2(18, 3), Vector2(12, 6)), Color("#2a4a9a"))
		draw_rect(Rect2(p + Vector2(6, -3), Vector2(12, 6)), Color("#2a4a9a"))
		draw_rect(Rect2(p - Vector2(5, 5), Vector2(10, 10)), col)
	else:
		draw_circle(p, 13.0 if id == "luna" else 10.0, col)
		draw_circle(p + Vector2(-3, -3), 4.0, Color(1, 1, 1, 0.18))
	var lv = _lv(id)
	if lv > 0 or id == sel:
		draw_arc(p, 18.0, 0, TAU, 24, Color("#ffe24f") if id == sel else Color("#5dff9a"), 2.0)
	draw_string(ThemeDB.fallback_font, p + Vector2(16, -12), _name(id) + ("  lv %d" % lv if lv > 0 else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1, 0.9))
