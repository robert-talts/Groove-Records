extends Control
## The franchise globe: a pixel-art Earth you can spin by dragging, with glowing pins for
## each branch city, delivery routes from Amsterdam, and the off-world branches in orbit.
## Emits picked(id) when a city is clicked.

signal picked(id: String)

const N := 160           # globe image size in pixels (scaled up 3x)
const PX := 3.0
const R := 78.0
const MW := 512          # land map: art/globe/land.png, 512x256 (255 land, 128 shallows, 0 ocean)
const MH := 256
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
## Earth cities: [lat, lon]. Off-world ones orbit the globe instead.
const PLACES := {"ams": [52.4, 4.9], "det": [42.3, -83.0], "mia": [25.8, -80.2], "tok": [35.7, 139.7]}
const ORBIT := {"luna": [1.42, 0.22, "#c8ccd8"], "mars": [1.75, 0.13, "#e0603a"], "kep": [1.25, -0.35, "#9aa6b8"]}

var rot := -0.9
var tilt := -0.35
var sel := ""
var t := 0.0
var drag := false
var moved := 0.0
var img: Image
var tex: ImageTexture
var cache_tilt := 999.0
var frame := 0
var px_row := PackedInt32Array()
var px_lon := PackedFloat32Array()
var px_shade := PackedFloat32Array()
var px_spec := PackedFloat32Array()
static var base := PackedColorArray()   # colour of every map cell (biome, desert, shallows)
static var cloud := PackedFloat32Array()  # cloud cover per map cell, 0..1
static var lights := PackedByteArray()    # 1 where a city glows at night


func _init() -> void:
	custom_minimum_size = Vector2(N * PX + 120, N * PX + 30)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	img = Image.create(N, N, false, Image.FORMAT_RGBA8)
	tex = ImageTexture.create_from_image(img)
	_build_map()


func _center() -> Vector2:
	return size / 2.0


func _hash(x: int, y: int) -> float:
	var h = (x * 374761393 + y * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h % 10000) / 10000.0


func _desert(lat: float, lon: float) -> bool:
	return (lat > 14 and lat < 34 and lon > -17 and lon < 60) or (lat > 18 and lat < 36 and lon > -118 and lon < -100) \
		or (lat < -19 and lat > -32 and lon > 117 and lon < 145) or (lat < -18 and lat > -29 and lon > 14 and lon < 26) \
		or (lat > 38 and lat < 48 and lon > 88 and lon < 112) or (lat > 36 and lat < 46 and lon > 52 and lon < 68) \
		or (lat < -15 and lat > -30 and lon > -72 and lon < -68)


## Colours for each cell of the land map, plus clouds and city lights, worked out once.
func _build_map() -> void:
	if base.size() == MW * MH:
		return  # already built this session
	var src: Image = load("res://art/globe/land.png").get_image()
	src.convert(Image.FORMAT_L8)
	var d = src.get_data()
	base.resize(MW * MH); cloud.resize(MW * MH); lights.resize(MW * MH)
	for y in MH:
		var lat = 90.0 - (y + 0.5) * 180.0 / MH
		var al = absf(lat)
		for x in MW:
			var lon = -180.0 + (x + 0.5) * 360.0 / MW
			var i = y * MW + x
			var v = d[i]
			var n = _hash(x / 3, y / 3) * 0.6 + _hash(x, y) * 0.4
			var c: Color
			if v > 200:
				if al > 66:
					c = Color("#eef4ff") if al > 72 or n > 0.5 else Color("#c8d8cc")
				elif al > 54:
					c = Color("#2f6e48") if n > 0.35 else Color("#3c7e52")
				elif _desert(lat, lon):
					c = Color("#d8b868") if n > 0.3 else Color("#c8a052")
				elif al < 14:
					c = Color("#22843c") if n > 0.4 else Color("#2e9a46")
				else:
					c = Color("#3fa04e") if n > 0.45 else Color("#58b85a")
				# mountains and city lights, here and there
				if n > 0.93 and al < 66:
					c = c.darkened(0.25)
				var populous = (lat > 25 and lat < 60 and lon > -10 and lon < 40) or (lat > 25 and lat < 48 and lon > -100 and lon < -70) \
					or (lat > 20 and lat < 42 and lon > 100 and lon < 142) or (lat > 8 and lat < 30 and lon > 70 and lon < 90) or (lat < -20 and lat > -35 and lon > -50 and lon < -40)
				lights[i] = 1 if _hash(x + 7, y + 3) < (0.22 if populous else 0.025) and al < 62 else 0
			elif v > 100:
				c = Color("#3a9ad8") if n > 0.3 else Color("#46a8e0")
			else:
				c = Color("#1a4494") if al > 50 else Color("#1e50a6")
			base[i] = c
			# soft drifting cloud bands: storm belts near the tropics and the mid-latitudes
			var cv = sin(lon * 0.09 + lat * 0.05) * 0.5 + sin(lon * 0.031 - lat * 0.13 + 2.0) * 0.5 + (_hash(x / 6, y / 4) - 0.5) * 0.9
			var belt = exp(-pow((al - 52.0) / 12.0, 2)) * 0.5 + exp(-pow(al / 9.0, 2)) * 0.35
			cloud[i] = clampf(cv * 0.5 + belt - 0.25, 0.0, 1.0)


## Per-pixel latitude row, base longitude and lighting, recomputed only when the tilt changes.
func _prep() -> void:
	cache_tilt = tilt
	px_row.resize(N * N); px_lon.resize(N * N); px_shade.resize(N * N); px_spec.resize(N * N)
	var ct = cos(tilt)
	var st = sin(tilt)
	var L = Vector3(-0.55, -0.5, 0.67).normalized()
	for y in N:
		for x in N:
			var i = y * N + x
			var nx = (x + 0.5 - N / 2.0) / R
			var ny = (y + 0.5 - N / 2.0) / R
			var dd = nx * nx + ny * ny
			if dd > 1.0:
				px_row[i] = -1
				continue
			var nz = sqrt(1.0 - dd)
			var y2 = ny * ct - nz * st
			var z2 = ny * st + nz * ct
			var lat = asin(clampf(-y2, -1.0, 1.0))
			px_row[i] = clampi(int((PI / 2.0 - lat) / PI * MH), 0, MH - 1)
			px_lon[i] = atan2(nx, z2)
			var lam = Vector3(nx, ny, nz).dot(L)
			# light in four dithered bands, the pixel-art way
			var s = lam * 0.6 + 0.55 + (BAYER[(y % 4) * 4 + (x % 4)] / 16.0 - 0.5) * 0.12
			px_shade[i] = clampf(floorf(s * 5.0) / 5.0 + 0.1, 0.18, 1.12)
			var h = (L + Vector3(0, 0, 1)).normalized()
			px_spec[i] = pow(maxf(0.0, Vector3(nx, ny, nz).dot(h)), 40.0)


func _render() -> void:
	if absf(cache_tilt - tilt) > 0.0001:
		_prep()
	var crot = rot + t * 0.02  # clouds drift a little faster than the ground
	var tw = int(t * 3.0)
	for i in N * N:
		var r = px_row[i]
		if r < 0:
			img.set_pixel(i % N, i / N, Color(0, 0, 0, 0))
			continue
		var lon = px_lon[i]
		var mx = int(fposmod(lon + rot + PI, TAU) / TAU * MW) % MW
		var k = r * MW + mx
		var col: Color = base[k]
		var sh = px_shade[i]
		var cx = int(fposmod(lon + crot + PI, TAU) / TAU * MW) % MW
		var cl = cloud[r * MW + cx]
		if cl > 0.28:
			col = col.lerp(Color("#f4f8ff"), clampf((cl - 0.28) * 2.4, 0.0, 0.85))
		col = Color(col.r * sh, col.g * sh, col.b * sh, 1.0)
		if sh < 0.42 and lights[k] == 1 and cl < 0.45:
			col = Color("#ffd27a") if (mx + r + tw) % 7 else Color("#fff0b0")
		elif px_spec[i] > 0.05 and base[k].b > base[k].g and cl < 0.4:
			col = col.lerp(Color(1, 1, 1), px_spec[i] * 0.7)
		img.set_pixel(i % N, i / N, col)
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
	frame += 1
	if frame % 2 == 0 or drag:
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
	elif e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right"):
		# keyboard / controller: step through the cities and the off-world branches
		var ids = PLACES.keys().filter(func(x): return x != "ams") + ORBIT.keys()
		var i = ids.find(sel)
		sel = ids[posmod(i + (1 if e.is_action_pressed("ui_right") else -1), ids.size())]
		if PLACES.has(sel):
			rot = deg_to_rad(float(PLACES[sel][1]))  # turn the globe to face it
		Sfx.play("click", -6)
		picked.emit(sel)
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
