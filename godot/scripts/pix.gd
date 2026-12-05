class_name Pix
extends Node2D
## Shared pixel-art drawing helpers. The world is drawn on a 256x144 grid
## (the Main node scales it up), using rectangles plus the character sprites.

const T := 1.0 / 3.0
## Top-left of each 4x4 character sheet (16x16 frames) inside sprites.png.
## Which frames sit one pixel lower (head bob), per facing row.
const HEADT := [[0, 1, 0, 1], [1, 0, 1, 0], [1, 0, 1, 0], [1, 0, 1, 0]]

var tp = 0.0  # animation clock


static var _art := {}
## Width of the visible world in pixels (256 on a 1280-wide screen, more on wide screens),
## and how far the fixed 256-wide rooms are shifted right to sit in the middle.
static var VW := 256.0
static var ROOM_OX := 0.0


## Optional artist art: returns the texture if the file exists, else null (cached).
func load_art(path: String):
	if not _art.has(path):
		_art[path] = load(path) if ResourceLoader.exists(path) else null
	return _art[path]


## Artist object art: res://art/objects/<name>.png replaces the built-in drawing
## at the same spot and size. Returns true if it drew something.
func obj(name: String, r: Rect2, flip := false, tint := Color.WHITE) -> bool:
	var t = load_art("res://art/objects/%s.png" % name)
	if t == null:
		return false
	if flip:
		draw_texture_rect(t, Rect2(r.position.x + r.size.x, r.position.y, -r.size.x, r.size.y), false, tint)
	else:
		draw_texture_rect(t, r, false, tint)
	return true


## Draw a texture scaled to width w with its bottom edge at y. Returns its drawn height.
func art_at(tex: Texture2D, x: float, bottom: float, w: float) -> float:
	var h = tex.get_height() * w / tex.get_width()
	draw_texture_rect(tex, Rect2(x, bottom - h, w, h), false)
	return h


func C(hex: String) -> Color:
	return Game.col(hex)


func R(x: float, y: float, w: float, h: float, c) -> void:
	draw_rect(Rect2(floorf(x), floorf(y), w, h), c if c is Color else C(c))


func Rf(x: float, y: float, w: float, h: float, c) -> void:
	draw_rect(Rect2(x, y, w, h), c if c is Color else C(c))


const PIXFONT := preload("res://art/fonts/press_start_2p.woff2")
const TS := 5.0  # world text is drawn at 5x and scaled down, so it stays crisp


## Pixel-font text at baseline y. maxw shrinks it to fit; glow adds a soft neon halo.
func text(x: float, y: float, s: String, size: int, c, center := true, maxw := 0.0, glow_c = null) -> void:
	s = Settings.T(s)
	var col = c if c is Color else C(c)
	var fs = int(size * TS)
	var w = PIXFONT.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / TS
	if maxw > 0 and w > maxw:
		fs = int(fs * maxw / w)
		w = maxw
	var base: Vector2 = get_meta("tx", Vector2.ZERO)
	var x0 = x - (w / 2.0 if center else 0.0)
	if glow_c != null:
		var gc: Color = glow_c
		for o in [Vector2(-0.5, 0), Vector2(0.5, 0), Vector2(0, -0.5), Vector2(0, 0.5)]:
			draw_set_transform(base + Vector2(x0, y) + o, 0, Vector2(1.0 / TS, 1.0 / TS))
			draw_string(PIXFONT, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(gc.r, gc.g, gc.b, 0.35))
	draw_set_transform(base + Vector2(x0, y), 0, Vector2(1.0 / TS, 1.0 / TS))
	draw_string(PIXFONT, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	draw_set_transform(base)


func rainy() -> bool:
	return (int(Game.s.m) * 7 + 3) % 4 == 0


func disc(x: float, y: float, c: Color, r := 2.5) -> void:
	draw_circle(Vector2(x, y), r, C("#0c0c10"))
	draw_arc(Vector2(x, y), r * 0.7, 0, TAU, 12, Color(1, 1, 1, 0.22), T)
	draw_circle(Vector2(x, y), r * 0.4, c)


## Townsfolk sheet (art/characters/people.png, built by tools/make_npcs.py from the shopkeeper's
## body): one 64-wide block per character, 4 walk frames x 4 rows (0 down, 1 up, 2 left, 3 right).
## Frames are 16 wide and a quarter of the sheet tall. The first PP_N are random townsfolk,
## PP_BOUNCER is Doug. Without the file the old atlas sprites are used.
const PP_N := 8
const PP_BOUNCER := 8


func people_tex():
	return load_art("res://art/characters/people.png")


## True when the townsfolk frames are taller than 16 px (customers then dig from behind crates).
func people_tall() -> bool:
	var t = people_tex()
	return t != null and t.get_height() > 64


func people_char(i: int, row: int, fr: int, x: float, y: float) -> bool:
	var t = people_tex()
	if t == null or (i + 1) * 64 > t.get_width():
		return false
	var fh = t.get_height() / 4
	draw_texture_rect_region(t, Rect2(roundf(x) - 8, roundf(y) - fh, 16, fh), Rect2(i * 64 + fr * 16, row * fh, 16, fh))
	return true


## A character by sprite index (the old atlas slots now map onto the townsfolk sheet).
## row: 0 down, 1 up, 2 left, 3 right.
func sprite_char(i: int, row: int, fr: int, x: float, y: float) -> void:
	people_char(i % PP_N, row, fr, x, y)


## The shopkeeper: sprite 0 plus black cap, sunglasses and a thin gold chain.
func shopkeeper(x: float, y: float, row: int, moving: bool, walk: float) -> void:
	var fr = int(walk * 8.0) % 4 if moving else 0
	Rf(x - 4, y - T, 8, 1 + T, Color(0, 0, 0, 0.32))
	# the shopkeeper's own sprite sheet (4 walk frames x 4 directions, 16x16)
	var sk = load_art("res://art/characters/shopkeeper.png")
	if sk:
		var ox = roundf(x) - 8
		var oy = roundf(y) - 16
		draw_texture_rect_region(sk, Rect2(ox, oy, 16, 16), Rect2(fr * 16, row * 16, 16, 16))
		if Game.up("walkman") > 0 and Music.on:
			var hp = C(str(Game.s.get("hp", "#ff4fd8")))
			var b = 1 if fr % 2 == 1 else 0
			if row < 2:
				R(ox + 4, oy + b, 8, 1, C("#c8d0dc")); R(ox + 2, oy + 4 + b, 2, 3, hp); R(ox + 12, oy + 4 + b, 2, 3, hp)
			else:
				var cx = ox + 6 if row == 3 else ox + 8
				R(ox + 6, oy + b, 4, 1, C("#c8d0dc")); R(cx, oy + 4 + b, 2, 3, hp)
		return
	sprite_char(0, row, fr, x, y)
	var ox = roundf(x) - 8
	var t = roundf(y) - 16 + HEADT[row][fr]
	var cap = C("#141414")
	var gold = C("#ffd24f")
	var shade = C("#0a0a12")
	var glint = C("#8fd8ff")
	if Game.up("walkman") > 0 and Music.on:
		var hp = C(str(Game.s.get("hp", "#ff4fd8")))
		if row < 2:
			Rf(ox + 3, t + 1, 10, T, C("#c8d0dc")); R(ox + 2, t + 4, 2, 3, hp); R(ox + 12, t + 4, 2, 3, hp)
		else:
			Rf(ox + 5, t, 6, T, C("#c8d0dc")); R(ox + 8 if row == 2 else ox + 6, t + 4, 2, 3, hp)
	if row == 0:
		R(ox + 4, t + 1, 8, 2, cap); Rf(ox + 3, t + 3, 10, T * 2, cap); Rf(ox + 7.33, t + 1.33, 1.33, T, gold)
		R(ox + 4, t + 6, 3, 2, shade); R(ox + 9, t + 6, 3, 2, shade); Rf(ox + 7, t + 6, 2, T, shade)
		Rf(ox + 4 + T, t + 6 + T, T, T, glint); Rf(ox + 9 + T, t + 6 + T, T, T, glint)
		Rf(ox + 6, t + 10, 4, T, gold); Rf(ox + 7.67, t + 10 + T, T * 2, T * 2, gold)
	elif row == 1:
		R(ox + 4, t + 1, 8, 3, cap); R(ox + 4, t + 4, 8, 3, C("#8a5a36")); R(ox + 6, t + 7, 4, 1, C("#f1c27d")); Rf(ox + 5, t + 8 + T, 6, T, gold)
	elif row == 2:
		R(ox + 4, t + 1, 8, 2, cap); Rf(ox + 1, t + 3, 7, T * 2, cap); R(ox + 6, t + 6, 2, 2, shade); Rf(ox + 8, t + 6, 3, T, shade); Rf(ox + 6, t + 9 + T, 3, T, gold)
	else:
		R(ox + 4, t + 1, 8, 2, cap); Rf(ox + 8, t + 3, 7, T * 2, cap); R(ox + 8, t + 6, 2, 2, shade); Rf(ox + 5, t + 6, 3, T, shade); Rf(ox + 7, t + 9 + T, 3, T, gold)


# ---------- pets: hand-drawn sprites, built into textures once ----------
## Letters: B body, D dark, L light, k black, c collar, t tongue, W white, S stripe, g green eye.
const PET_COL := {
	"dog": {"B": "#c8873e", "D": "#8a5524", "L": "#f2dcb0", "k": "#1a1210", "c": "#ff4fd8", "t": "#ff8a9a"},
	"cat": {"B": "#e8913e", "D": "#a8561e", "S": "#b8682a", "W": "#f6ead6", "k": "#3a1a14", "g": "#5dff9a"},
	# Sjaak, the bodega cat at the avondwinkel: a grey tabby with a white chest
	"bcat": {"B": "#7a7a84", "D": "#4a4a54", "S": "#5a5a64", "W": "#f0ece4", "k": "#1a1a20", "g": "#ffd24f"},
	# Doug Hefferman, the bouncer: a big guy in shades with his arms crossed
	"doug": {"H": "#7a4a26", "h": "#5a341a", "F": "#e8b88a", "f": "#c89468", "s": "#b08a68", "m": "#9a5a4a", "G": "#101018",
		"g": "#8fd8ff", "E": "#c8d0dc", "T": "#1c1c26", "t": "#0e0e16", "W": "#e8e4dc", "P": "#2a2c3e", "p": "#1c1e2c", "B": "#16110c"},
	# DJ Fox behind his decks: fox head, headphones, cigarette, indigo hoodie, gold chain
	"fox": {"O": "#c8561a", "o": "#94400f", "L": "#e07a34", "W": "#d8c6b0", "w": "#b09a84", "k": "#120c10", "E": "#ffb52a",
		"H": "#3e3656", "h": "#2a2440", "N": "#ff4fd8", "n": "#a02a8a", "S": "#1c1824", "P": "#2a1a14", "C": "#f0ece0", "R": "#ff5a2a", "G": "#ffd24f"},
}
const PET_OUT := {"dog": "#3a2414", "cat": "#3a1e10", "bcat": "#16161c", "doug": "#14100e", "fox": "#140c08"}
const PET_ART := {
	"dog_walk1": [
		"..........DD.DD.",
		"..........DBBBD.",
		".........BBBBBBB",
		".DD......BBkBBLL",
		"D..D.....BBBBLLk",
		"D..B.....BLLLLt.",
		".BBBBBBBBBccccB.",
		"..BBBBBBBBBBBBB.",
		"..BBLLLLLLLLBBB.",
		"..BB..BB...BB.B.",
		"..BB...BB.BB..B.",
		"..DD...DD.DD..DD"],
	"dog_walk2": [
		"..........DD.DD.",
		"..........DBBBD.",
		".........BBBBBBB",
		".DD......BBkBBLL",
		"D..D.....BBBBLLk",
		"D..B.....BLLLLt.",
		".BBBBBBBBBccccB.",
		"..BBBBBBBBBBBBB.",
		"..BBLLLLLLLLBBB.",
		"...BBBB...BBBB..",
		"...B..B...B..B..",
		"...D..D...D..D.."],
	"dog_sit": [
		"..........DD.DD.",
		"..........DBBBD.",
		".........BBBBBBB",
		".........BBkBBLL",
		".........BBBBLLk",
		".........BLLLLt.",
		"........BBccccB.",
		".......BBBLLLB..",
		"......BBBBLLLB..",
		".DD..BBBBBLLLB..",
		"..DDBBBBBB.BB...",
		"...DDDDDDD.DD..."],
	"dog_sleep": [
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"................",
		"....BBBBB...DD.D",
		"...BBBBBBB.DBBBD",
		"..BBBBBBBBBBBDBL",
		".DBBLLLLLBBBBBLk",
		".DDDBBBBBBBBBBB."],
	"dog_eat": [
		"................",
		"................",
		"................",
		".DD.............",
		"D..D............",
		"D..B..........DD",
		".BBBBBBBBBB..DBB",
		"..BBBBBBBBBBBBBB",
		"..BBLLLLLLLLBBkB",
		"...BBBB...BBBBLL",
		"...B..B...B..BLk",
		"...D..D...D..Dt."],
	"cat_walk1": [
		".........B..B.",
		".........BBBB.",
		"S.......BBBBBB",
		"S.......BgBBgB",
		"S.......BBWkWB",
		".S......BWWWB.",
		"..SBBSBBSBBBB.",
		"..BBBBBBBBWWB.",
		"..BBBBBBBBBBB.",
		"..BB..BB.BB.B.",
		"..DD...DD.DD.D"],
	"cat_walk2": [
		".........B..B.",
		".........BBBB.",
		"S.......BBBBBB",
		"S.......BgBBgB",
		"S.......BBWkWB",
		".S......BWWWB.",
		"..SBBSBBSBBBB.",
		"..BBBBBBBBWWB.",
		"..BBBBBBBBBBB.",
		"...BBB...BBB..",
		"...D.D...D.D.."],
	"cat_sit": [
		".......B..B...",
		".......BBBB...",
		"......BBBBBB..",
		"......BgBBgB..",
		"......BBWkWB..",
		"......BWWWWB..",
		".....BBSWWSB..",
		".....BBBWWBB..",
		"S...BBSBWWBB..",
		".S.BBBBBWWBB..",
		"..SSDDDDDDDD.."],
	"cat_sleep": [
		"..............",
		"..............",
		"..............",
		"..............",
		"..............",
		"..............",
		"...BBBB.B.B...",
		"..BBSBBBBBBB..",
		".BBBBSBBDBDB..",
		".BSBBBBBWkWB..",
		".SSSSSBBBBBB.."],
	"cat_eat": [
		"..............",
		"..............",
		"S.............",
		"S.............",
		"S.............",
		".S..........B.",
		"..SBBSBBSBB.BB",
		"..BBBBBBBBBBBB",
		"..BBBBBBBBBgBB",
		"..BB..BB.BBWkW",
		"..DD...DD.DWWW"],
}
const DOUG_ART := {"doug_idle": [
	".....HHHHHHHHH......",
	"....HHHHHhHHHHH.....",
	"...HHHhHHHHHhHHH....",
	"...HHFFFFFFFFHHH....",
	"...EFhhhFFFFhhhF....",
	"...GGGGGGFFGGGGGG...",
	"...GgGGGGFFGgGGGG...",
	"...EfFFFFfFFFFFf....",
	"....fFsFFfffFFsf....",
	"....ssFsFmmFsFss....",
	".....ssFssssFss.....",
	"......sfFFFFfs......",
	"..TTTTTEfFFfTTTTTT..",
	".TTTTTTTTffTTTTTTTT.",
	".TTWTWTWTWTWTWTWTTT.",
	".TFFFFFFFFFFFFFFFFT.",
	".TfFFFFfFFFFfFFFFfT.",
	".TTTFFTTTTTTTTFFTTT.",
	"..tTTTTTTTTTTTTTTt..",
	"...BBBBBBWWBBBBBB...",
	"...PPPPPPPpPPPPPP...",
	"...PPPPPP..PPPPPP...",
	"...PpPPPP..PPPPpP...",
	"...PPPPPp..pPPPPP...",
	"..BBBBBBB..BBBBBBB..",
	"..BBEBBBB..BBBBEBB.."]}
## DJ Fox from the waist up (the decks hide the rest), three-quarter view facing right, towards
## the shop door: headphones on (band over the top, cup on the side of his head), a cigarette.
const FOX_ART := {"fox_a": [
	"......k....k..........",
	".....kOk..kOk.........",
	".....OWOk.OWOk........",
	"....oOWOSSOWOO........",
	"....oOOSLLLLOOO.......",
	"...oOOSOLLLLOkOO......",
	"...nNNOOOOOOkEkOO.....",
	"...NNNOOOOOOOOOOOWW...",
	"...NNNOOOOOOOWWWWWWWk.",
	"...nNNOOOOOWWWWWWWWW..",
	"....oOWOOOWWWWWWkCCCCR",
	".....oWWWWWWWWWWW.....",
	"......wWWWWWWWw.......",
	".....hHHWWWWWHh.......",
	"....hHHHHWWWHHHHh.....",
	"...hHHHHHHGHHHHHHh....",
	"..hHHHHHHGHGHHHHHHh...",
	"..hHHHHHHHGHHHHHHHHh..",
	"..hHHHHHHHHHHHHHHHHh..",
	"..hHHHHHHHHHHHHHHHHhh.",
	".hHHHHHHHHHHHHHHHHHHHh",
	".PPhHHHHHHHHHHHHHHhPPP"]}
static var _pet_tex := {}


static func _fox_blink() -> Array:
	var r: Array = FOX_ART.fox_a.duplicate()
	r[6] = "...nNNOOOOOOkkkOO....."
	return r


func _pet_texture(name: String, kind: String) -> ImageTexture:
	if _pet_tex.has(name):
		return _pet_tex[name]
	var art_name = ("cat_" + name.substr(5)) if name.begins_with("bcat_") else name
	var rows: Array = PET_ART[art_name] if PET_ART.has(art_name) else (FOX_ART[name] if FOX_ART.has(name) else (_fox_blink() if name == "fox_blink" else DOUG_ART[name]))
	var w = 0
	for r in rows:
		w = maxi(w, r.length())
	var h = rows.size()
	var img = Image.create(w + 2, h + 1, false, Image.FORMAT_RGBA8)
	var pal: Dictionary = PET_COL[kind]
	for y in h:
		for x in rows[y].length():
			var ch = rows[y][x]
			if ch != ".":
				img.set_pixel(x + 1, y, Color(pal.get(ch, "#ff00ff")))
	# a dark outline around the shape (not under the feet)
	var out = Color(PET_OUT[kind])
	var src = img.duplicate()
	for y in h:
		for x in w + 2:
			if src.get_pixel(x, y).a > 0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < w + 2 and q.y < h and src.get_pixelv(q).a > 0:
					img.set_pixel(x, y, out)
					break
	var t = ImageTexture.create_from_image(img)
	_pet_tex[name] = t
	return t


## Draws a pet with its feet at (x, y). pose: walk, sit, sleep, eat. dir: 1 right, -1 left.
func pet_sprite(kind: String, pose: String, x: float, y: float, dir: int, walk := 0.0) -> void:
	var name = kind + "_" + pose
	if pose == "walk":
		name = kind + ("_walk1" if int(walk * 8.0) % 2 == 0 else "_walk2")
	if not PET_ART.has(name) and not DOUG_ART.has(name) and not (kind == "bcat" and PET_ART.has("cat_" + name.substr(5))):
		name = kind + "_sit"
	var t = _pet_texture(name, kind)
	var w = t.get_width()
	var h = t.get_height()
	var ox = roundf(x - w / 2.0)
	var oy = roundf(y - h + 1)
	Rf(x - w * 0.35, y, w * 0.7, 1, Color(0, 0, 0, 0.3))
	if dir >= 0:
		draw_texture_rect(t, Rect2(ox, oy, w, h), false)
	else:
		draw_texture_rect(t, Rect2(ox + w, oy, -w, h), false)


## A dance move for time t (seconds). Cycles bounce, spin and shuffle every 8 beats.
func dance_pose(t: float, seed: float = 0.0) -> Dictionary:
	var beat = t * 2.0 + seed
	var mv = int(beat / 8.0) % 3
	var bob = -roundf(absf(sin(beat * PI)) * 2.0)
	if mv == 0:
		return {"dx": 0.0, "dy": bob, "row": 0, "moving": true, "walk": beat / 4.0}
	if mv == 1:
		return {"dx": 0.0, "dy": bob * 0.5, "row": [0, 3, 1, 2][int(beat) % 4], "moving": false, "walk": 0.0}
	return {"dx": roundf(sin(beat * PI * 0.5) * 2.0), "dy": bob * 0.5, "row": 2 if cos(beat * PI * 0.5) < 0 else 3, "moving": true, "walk": beat / 4.0}


## A tiny pixel music note.
func note(x: float, y: float, c: Color) -> void:
	R(x + 1, y, 1, 4, c); R(x + 1, y, 2, 1, c); R(x, y + 3, 2, 2, c)


## Something held in the hand, with a sip/bite every few seconds.
## kind: beer, mug, can, volt, snack, waffle. row is the facing (0 down, 1 up, 2 left, 3 right).
func held(kind: String, x: float, y: float, row: int, seed := 0.0) -> void:
	if kind == "":
		return
	x = roundf(x); y = roundf(y)
	var hx = x + 4
	var hy = y - 7
	if row == 2:
		hx = x - 6
	elif row == 1:
		hx = x + 5; hy = y - 8
	var sip = row != 1 and fmod(tp + seed, 3.6) < 0.7
	if sip:
		hy = y - 11
		hx = x + (1 if row != 2 else -3)
	match kind:
		"beer":
			R(hx, hy, 2, 4, C("#e8a020")); R(hx, hy, 2, 1, C("#fff8e8")); Rf(hx, hy + 1, T, 3, Color(1, 1, 1, 0.45))
		"mug":
			R(hx, hy + 1, 3, 3, C("#e8e4dc")); R(hx, hy + 1, 3, 1, C("#5a3418")); R(hx + 3 if row != 2 else hx - 1, hy + 2, 1, 1, C("#e8e4dc"))
			if int(tp * 2 + seed) % 2 == 0:
				R(hx + 1, hy - 1, 1, 1, Color(1, 1, 1, 0.5))
		"can", "volt":
			R(hx, hy, 2, 4, C("#4ff3ff") if kind == "can" else C("#c6ff4f")); R(hx, hy, 2, 1, C("#c8d0dc"))
		"snack":
			R(hx, hy, 3, 4, C("#ff8a3d")); R(hx, hy + 2, 3, 1, C("#ffe24f"))
		"wine":
			R(hx, hy, 3, 2, C("#8a1a3a")); R(hx, hy, 3, 1, Color(1, 1, 1, 0.35)); R(hx + 1, hy + 2, 1, 2, C("#e8eef4")); R(hx, hy + 4, 3, 1, C("#e8eef4"))
		"cocktail":
			R(hx - 1, hy, 4, 1, C("#ff4fd8")); R(hx, hy + 1, 2, 1, C("#ff4fd8")); R(hx + 0.5, hy + 2, 1, 2, C("#e8eef4")); R(hx, hy + 4, 2, 1, C("#e8eef4"))
			R(hx + 2, hy - 1, 1, 1, C("#ffd27a"))
		"kroket":
			R(hx, hy, 2, 4, C("#a0642a")); R(hx, hy, 2, 1, C("#c88a4a")); R(hx, hy + 3, 2, 1, C("#e8e4dc"))
		"waffle":
			R(hx, hy + 1, 3, 2, C("#c8883a")); R(hx + 1, hy + 1, 1, 2, C("#8a5420"))


## The player character, dancing when dance mode is on.
func hero(p: Dictionary, x: float, y: float, row: int) -> void:
	if not p.get("dance", false) or p.moving:
		shopkeeper(x, y, row, p.moving, p.walk)
		held(str(p.get("hold", "")), x, y, row)
		return
	var d = dance_pose(tp)
	shopkeeper(x + d.dx, y + d.dy, d.row, d.moving, d.walk)
	held(str(p.get("hold", "")), x + d.dx, y + d.dy, d.row)
	for i in 2:
		var k = fmod(tp * 0.8 + i * 0.5, 1.0)
		var nc: Color = [C("#ff4fd8"), C("#4ff3ff")][i]
		nc.a = 1.0 - k
		note(roundf(x + 5 - i * 12 + sin(tp * 3.0 + i) * 2), roundf(y - 22 - k * 10), nc)


## Robots, cyborgs and aliens are drawn from rectangles; humans use sprites.
func person(o: Dictionary, x: float, y: float) -> void:
	var row = int(o.get("face", 0))
	var moving: bool = o.get("moving", false)
	var walk: float = o.get("walk", 0.0)
	if o.kind == "human":
		Rf(x - 4, y - T, 8, 1 + T, Color(0, 0, 0, 0.32))
		var fr = int(walk * 8.0) % 4 if moving else 0
		var pp = int(o.get("pp", (int(o.get("spr", 1)) * 7 + int(o.get("seed", 0))) % PP_N))
		if not people_char(pp, row, fr, x, y):
			sprite_char(int(o.spr), row, fr, x, y)
		return
	var s = (int(walk * 7.0) % 2) if moving else 0
	x = roundf(x); y = roundf(y)
	Rf(x - 3 - T, y - T, 7, 1 + T, Color(0, 0, 0, 0.32))
	if o.kind == "alien":
		var sk = C("#a8ff9a")
		if o.get("sit", false):
			R(x - 3, y - 3, 2, 2, sk); R(x + 1, y - 3, 2, 2, sk)  # knees up on the seat
		else:
			R(x - 1, y - 3, 1, 3 - s, sk); R(x + 1, y - 3, 1, 2 + s, sk)
		R(x - 2, y - 7, 4, 4, C("#2a3a4a")); R(x - 3, y - 7, 1, 3, sk); R(x + 2, y - 7, 1, 3, sk)
		R(x - 3, y - 12, 6, 4, sk); R(x - 2, y - 13, 4, 1, sk); R(x - 1, y - 8, 2, 1, sk)
		R(x - 2, y - 11, 2, 1, C("#05060c")); R(x + 1, y - 11, 2, 1, C("#05060c")); R(x - 2, y - 14, 1, 1, C("#6ac85a")); R(x + 1, y - 14, 1, 1, C("#6ac85a"))
		return
	var shell: Color = C(o.get("shell", "#c8d0dc"))
	var glow: Color = C(o.get("glow", "#4ff3ff"))
	var dk = C("#4a5468")
	if o.get("sit", false):
		# seated: thighs pointing forward as two knee blocks, hands resting on them
		R(x - 3, y - 4, 3, 2, dk); R(x + 1, y - 4, 3, 2, dk)
		R(x - 3, y - 4, 1, 1, C("#9aa6b8")); R(x + 3, y - 4, 1, 1, C("#9aa6b8"))
	else:
		R(x - 2, y - 4, 2, 4 - s, dk); R(x + 1, y - 4, 2, 3 + s, dk)
	if o.kind == "cyborg":
		R(x - 3, y - 9, 6, 5, C(o.get("shirt", "#3a5a7a"))); R(x - 2, y - 13, 4, 4, C(o.get("skin", "#f1c27d")))
		R(x, y - 13, 2, 4, C("#9aa6b8")); R(x + 1, y - 12, 1, 1, C("#ff3a3a")); R(x - 1, y - 12, 1, 1, C("#111")); R(x - 2, y - 14, 4, 1, C(o.get("hair", "#222")))
		return
	R(x - 3, y - 9, 6, 5, shell); R(x - 3, y - 7, 6, 1, dk); R(x - 1, y - 9, 2, 1, glow); R(x - 4, y - 9, 1, 4, C("#9aa6b8")); R(x + 3, y - 9, 1, 4, C("#9aa6b8"))
	R(x - 2, y - 13, 4, 4, shell); R(x - 2, y - 12, 4, 1, C("#0a0a14")); R(x - 1 + (int(tp * 2.0 + x) % 2), y - 12, 2, 1, glow)
	R(x, y - 15, 1, 2, C("#9aa6b8")); R(x, y - 16, 1, 1, glow)


func glow(x: float, y: float, r: float, c: Color, a: float) -> void:
	for i in range(4):
		var f = 1.0 - i / 4.0
		draw_circle(Vector2(x, y), r * f, Color(c.r, c.g, c.b, a * 0.25))


# ---------- art ported from the web version ----------
## Code-drawn street and shop props, by name, at their original sizes (w, h). These replaced an
## old bought sprite atlas; an artist PNG in art/objects/<name>.png still overrides any of them.
const SPR := {"sHotel": [7, 32], "sClub": [9, 31], "sFood": [9, 31], "sInn": [12, 28], "sEat": [10, 28], "sBar": [10, 28],
	"sEat247": [32, 31], "signOpen": [29, 12], "plant1": [5, 8], "trash1": [10, 15], "benchO": [42, 19],
	"sMarket": [39, 11], "sShopping": [47, 11], "sMart": [27, 10], "vend1": [14, 20], "vend2": [14, 20], "vend3": [14, 20], "vend4": [14, 20]}
const HOUSE := ["#5a2a24", "#3a2a22", "#6a3a2a", "#2a3446", "#e8dcc0", "#7a4a3a", "#24343a", "#8a5a3a"]
const VCOL := ["#111", "#111", "#c8102e", "#111", "#4ff3ff", "#111", "#ffd24f"]
var _vig: GradientTexture2D


func spr(n: String, x: float, y: float) -> void:
	x = roundf(x); y = roundf(y)
	# animated neon pictogram signs: a_<colour><frame>
	if n.begins_with("a_"):
		_neon_icon(n.substr(2, 2), int(n.substr(n.length() - 1)), x, y)
		return
	if not SPR.has(n):
		return
	var q = SPR[n]
	if obj(n, Rect2(x, y, q[0], q[1])):
		return
	match n:
		"sHotel": _vsign(x, y, 7, 32, "HOTEL", C("#ff4f6a"))
		"sClub": _vsign(x, y, 9, 31, "CLUB", C("#ff4fd8"))
		"sFood": _vsign(x, y, 9, 31, "FOOD", C("#ffb24f"))
		"sInn": _vsign(x, y, 12, 28, "INN", C("#5dff9a"))
		"sEat": _vsign(x, y, 10, 28, "EAT", C("#ff4f6a"))
		"sBar": _vsign(x, y, 10, 28, "BAR", C("#5dff9a"))
		"sMarket": _hsign(x, y, 39, 11, "MARKET", C("#ffb24f"))
		"sShopping": _hsign(x, y, 47, 11, "SHOPPING", C("#4ff3ff"))
		"sMart": _hsign(x, y, 27, 10, "MART", C("#ff4f6a"))
		"signOpen": _open_sign(x, y)
		"plant1": _pot_plant(x, y)
		"trash1": _bin(x, y)
		"benchO": _street_bench(x, y)
		"sEat247": _eat_board(x, y)
		"vend1", "vend2", "vend3", "vend4": _vend_machine(x, y, int(n.substr(4)))


func spr_w(n: String) -> int:
	return SPR[n][0] if SPR.has(n) else 0


## A vertical neon sign: letters stacked in a dark box with a glowing tube border.
func _vsign(x: float, y: float, w: float, h: float, word: String, c: Color) -> void:
	var on = sin(tp * 3.0 + x) > -0.92
	R(x + w / 2.0 - 0.5, y - 3, 1, 3, C("#2a2a32"))
	R(x, y, w, h, C("#0a0a12"))
	var tube = c if on else c.darkened(0.6)
	R(x, y, w, 1, tube); R(x, y + h - 1, w, 1, tube); R(x, y, 1, h, tube); R(x + w - 1, y, 1, h, tube)
	var n = word.length()
	var step = (h - 4.0) / n
	for k in n:
		text(x + w / 2.0, y + 3 + step * (k + 0.8), word[k], 3, c.lightened(0.4) if on else c.darkened(0.5), true, 0.0, c if on else null)


## A horizontal shop sign: a lit panel with the name in bold pixel letters.
func _hsign(x: float, y: float, w: float, h: float, word: String, c: Color) -> void:
	R(x, y, w, h, C("#12121c"))
	R(x, y, w, 1, c); R(x, y + h - 1, w, 1, c.darkened(0.3))
	R(x + 1, y + 1, w - 2, 1, Color(1, 1, 1, 0.12))
	text(x + w / 2.0, y + h - 2.5, word, 3, c.lightened(0.35), true, w - 2, c)


## The shop window's OPEN sign: pink neon letters in a blue tube frame, buzzing now and then.
func _open_sign(x: float, y: float) -> void:
	var on = int(tp * 7.0) % 23 != 0
	R(x, y, 29, 12, C("#05060c"))
	var f = C("#4ff3ff") if on else C("#1a4a5a")
	R(x, y, 29, 1, f); R(x, y + 11, 29, 1, f); R(x, y, 1, 12, f); R(x + 28, y, 1, 12, f)
	text(x + 14.5, y + 9, "OPEN", 5, C("#ff9ae8") if on else C("#5a2a4a"), true, 26, C("#ff4fd8") if on else null)


## A little potted plant.
func _pot_plant(x: float, y: float) -> void:
	R(x + 1, y + 5, 3, 3, C("#a0582a")); R(x, y + 5, 5, 1, C("#c87a3a"))
	R(x + 2, y + 1, 1, 4, C("#2f8a3a")); R(x, y + 2, 2, 1, C("#3faa4a")); R(x + 3, y, 2, 2, C("#3faa4a")); R(x + 1, y, 1, 1, C("#5dc85a"))


## A canal-side waste bin: green with a lid, a slot and a stripe.
func _bin(x: float, y: float) -> void:
	Rf(x, y + 14, 10, 1, Color(0, 0, 0, 0.3))
	R(x + 1, y + 3, 8, 11, C("#2a5a3a")); R(x, y + 1, 10, 2, C("#1e4a2c")); R(x + 3, y + 2, 4, 1, C("#0a1a10"))
	R(x + 1, y + 7, 8, 1, C("#e8c84a")); R(x + 2, y + 4, 1, 9, Color(1, 1, 1, 0.12))


## A park bench: wooden slats on cast-iron legs.
func _street_bench(x: float, y: float) -> void:
	Rf(x + 2, y + 18, 38, 1, Color(0, 0, 0, 0.3))
	for k in 3:
		R(x + 2, y + 3 + k * 3, 38, 2, C("#8a5a2a") if k % 2 == 0 else C("#7a4a22"))
	R(x + 2, y + 12, 38, 2, C("#9a6a32"))
	for lx in [x + 4, x + 36]:
		R(lx, y + 2, 2, 17, C("#1e1e24")); R(lx - 1, y + 17, 4, 2, C("#1e1e24"))


## The EAT 24/7 billboard on a pole: a burger and glowing letters.
func _eat_board(x: float, y: float) -> void:
	R(x + 15, y + 18, 2, 13, C("#3a3a44"))
	R(x, y, 32, 19, C("#0e0e18")); R(x, y, 32, 1, C("#ffd24f")); R(x, y + 18, 32, 1, C("#ffd24f")); R(x, y, 1, 19, C("#ffd24f")); R(x + 31, y, 1, 19, C("#ffd24f"))
	# the burger
	R(x + 3, y + 5, 9, 3, C("#e8a040")); R(x + 4, y + 4, 7, 1, C("#e8a040")); R(x + 3, y + 8, 9, 1, C("#3faa4a"))
	R(x + 3, y + 9, 9, 2, C("#6a3a1e")); R(x + 3, y + 11, 9, 2, C("#e8a040"))
	R(x + 5, y + 5, 1, 1, C("#fff0c8")); R(x + 8, y + 6, 1, 1, C("#fff0c8"))
	var on = int(tp * 2.0) % 2 == 0
	text(x + 22, y + 8, "EAT", 4, C("#ffe9a8"), true, 18, C("#ffb24f"))
	text(x + 22, y + 15, "24/7", 3, C("#ff9ae8") if on else C("#ff4fd8"), true, 18, C("#ff4fd8"))


## A street vending machine: coloured cabinet, a lit window of cans and snacks, a coin slot.
func _vend_machine(x: float, y: float, v: int) -> void:
	var body = [C("#c83a4a"), C("#3a7ac8"), C("#2a9a6a"), C("#c8a03a")][(v - 1) % 4]
	Rf(x, y + 19, 14, 1, Color(0, 0, 0, 0.35))
	R(x, y, 14, 20, body.darkened(0.35)); R(x + 1, y + 1, 12, 18, body)
	R(x + 1, y + 1, 12, 1, body.lightened(0.35))
	R(x + 2, y + 3, 7, 11, C("#0a1420"))
	var items = [C("#ff4a4a"), C("#4ff3ff"), C("#c6ff4f"), C("#ffd24f")]
	for r in 3:
		R(x + 2, y + 6 + r * 3, 7, 1, C("#5a6070"))
		for k in 3:
			R(x + 3 + k * 2, y + 4 + r * 3, 1, 2, items[(r + k + v) % 4])
	Rf(x + 2, y + 3, 2, 11, Color(1, 1, 1, 0.12))
	R(x + 10, y + 4, 2, 2, C("#0a1a0e")); R(x + 10, y + 4, 1, 1, C("#5dff9a") if int(tp * 2.0 + v) % 3 else C("#1a5a2a"))
	R(x + 10, y + 8, 2, 4, C("#2a2a32")); R(x + 10, y + 9, 1, 2, C("#0a0a0e"))
	R(x + 2, y + 15, 10, 3, C("#0a0a10"))


## Small animated neon pictograms on wall brackets (16x32): heart, cocktail, note, record,
## star or arrow depending on the colour code, cycling through three frames.
func _neon_icon(kind: String, fr: int, x: float, y: float) -> void:
	var c = {"re": C("#ff4f6a"), "cy": C("#4ff3ff"), "gr": C("#5dff9a"), "bl": C("#4f7aff"), "pk": C("#ff4fd8"), "or": C("#ffb24f")}.get(kind, C("#ff4fd8"))
	R(x + 7, y, 2, 6, C("#2a2a32")); R(x + 3, y + 5, 10, 1, C("#2a2a32"))
	R(x + 1, y + 6, 14, 20, C("#0a0a12"))
	var on = c if fr != 1 else c.lightened(0.3)
	var cx = x + 8
	var cy = y + 16
	match kind:
		"re":  # heart, pulsing
			var s = 1 if fr == 1 else 0
			R(cx - 4 - s, cy - 3, 3 + s, 3, on); R(cx + 1, cy - 3, 3 + s, 3, on); R(cx - 4 - s, cy, 8 + 2 * s, 2, on); R(cx - 2, cy + 2, 4, 2, on); R(cx - 1, cy + 4, 2, 1, on)
		"cy":  # cocktail glass with a blinking cherry
			R(cx - 5, cy - 5, 10, 1, on); R(cx - 4, cy - 4, 8, 1, on); R(cx - 2, cy - 3, 4, 2, on); R(cx - 0.5, cy - 1, 1, 5, on); R(cx - 3, cy + 4, 6, 1, on)
			if fr != 2:
				R(cx + 3, cy - 7, 2, 2, C("#ff4f6a"))
		"gr":  # a music note bobbing
			var b = [0, -1, 0][fr]
			R(cx, cy - 6 + b, 1, 8, on); R(cx, cy - 6 + b, 4, 1, on); R(cx + 3, cy - 5 + b, 1, 2, on); R(cx - 3, cy + 1 + b, 4, 3, on)
		"bl":  # a spinning record
			draw_circle(Vector2(cx, cy), 5.0, on.darkened(0.5)); draw_circle(Vector2(cx, cy), 1.6, on)
			var a = fr * 2.1
			R(cx + cos(a) * 3.5, cy + sin(a) * 3.5, 1, 1, C("#ffffff"))
		"pk":  # a star, twinkling
			R(cx - 0.5, cy - 6, 1, 12, on); R(cx - 6, cy - 0.5, 12, 1, on)
			if fr != 1:
				R(cx - 3, cy - 3, 1, 1, on); R(cx + 2, cy - 3, 1, 1, on); R(cx - 3, cy + 2, 1, 1, on); R(cx + 2, cy + 2, 1, 1, on)
		_:  # an arrow, sliding
			var dx = [-1, 0, 1][fr]
			R(cx - 5 + dx, cy - 1, 7, 2, on); R(cx + 1 + dx, cy - 3, 2, 6, on); R(cx + 3 + dx, cy - 2, 1, 4, on)
	glow(cx, cy, 9, c, 0.18)


func sky(f: float) -> Color:
	var K = [[0.0, Color8(120, 200, 255)], [0.55, Color8(90, 150, 230)], [0.8, Color8(255, 110, 170)], [1.0, Color8(20, 16, 60)]]
	for i in range(1, K.size()):
		if f <= K[i][0]:
			return K[i - 1][1].lerp(K[i][1], (f - K[i - 1][0]) / (K[i][0] - K[i - 1][0]))
	return K[3][1]


## Soft radial light: colour fades from alpha a at the centre to 0 at radius r.
func glow2(x: float, y: float, r: float, c: Color, a: float) -> void:
	var cc = Color(c.r, c.g, c.b, a)
	var ce = Color(c.r, c.g, c.b, 0)
	var n = 20
	for i in n:
		var a0 = TAU * i / n
		var a1 = TAU * (i + 1) / n
		draw_primitive(PackedVector2Array([Vector2(x, y), Vector2(x + cos(a0) * r, y + sin(a0) * r), Vector2(x + cos(a1) * r, y + sin(a1) * r)]),
			PackedColorArray([cc, ce, ce]), PackedVector2Array())


## Vertical gradient rectangle.
func vgrad(x: float, y: float, w: float, h: float, c0: Color, c1: Color) -> void:
	draw_primitive(PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h)]), PackedColorArray([c0, c0, c1]), PackedVector2Array())
	draw_primitive(PackedVector2Array([Vector2(x, y), Vector2(x + w, y + h), Vector2(x, y + h)]), PackedColorArray([c0, c1, c1]), PackedVector2Array())


## Dark corners and faint scanlines over the whole 256x144 screen.
func screen_fx(dark := 0.35, w := 256.0) -> void:
	if _vig == null:
		var g = Gradient.new()
		g.set_color(0, Color(0, 0, 0.04, 0))
		g.set_color(1, Color(0, 0, 0.04, 1))
		g.add_point(0.5, Color(0, 0, 0.04, 0))
		_vig = GradientTexture2D.new()
		_vig.gradient = g
		_vig.fill = GradientTexture2D.FILL_RADIAL
		_vig.fill_from = Vector2(0.5, 0.55)
		_vig.fill_to = Vector2(1.05, 1.05)
		_vig.width = 128
		_vig.height = 72
	draw_texture_rect(_vig, Rect2(0, 0, w, 144), false, Color(1, 1, 1, dark))
	if Settings.d.scanlines:
		for yy in 144:
			draw_rect(Rect2(0, yy + T * 2, w, T), Color(0, 0, 0, 0.1))


## An album cover with one of 12 designs (and sometimes vinyl peeking out).
func cover(x: float, y: float, s: float, gid, i: int, v: int) -> void:
	var g = Game.genre(gid)
	var c = C(g.c)
	var d = posmod(i, 12)
	if d == 10 and s < 10:
		d = 11  # the text design is unreadable on tiny sleeves
	var dk = C("#141824")
	if v % 3 == 0:
		draw_circle(Vector2(x + s, y + s / 2), s * 0.46, C(VCOL[(i + v) % VCOL.size()]))
		draw_arc(Vector2(x + s, y + s / 2), s * 0.3, 0, TAU, 16, Color(1, 1, 1, 0.18), T)
		draw_circle(Vector2(x + s, y + s / 2), s * 0.12, c)
	match d:
		0:
			vgrad(x, y, s, s * 0.6, C("#3a1a6a"), C("#ff4f8a")); vgrad(x, y + s * 0.6, s, s * 0.4, C("#ff4f8a"), C("#ffb24f"))
			draw_circle(Vector2(x + s / 2, y + s * 0.62), s * 0.26, C("#ffe24f"))
			for k in 3:
				Rf(x, y + s * 0.7 + k * 1.1, s, T, C("#3a1a6a"))
		1:
			Rf(x, y, s, s, c); draw_circle(Vector2(x + s / 2, y + s * 0.42), s * 0.2, dk); Rf(x + s * 0.2, y + s * 0.62, s * 0.6, s * 0.38, dk)
		2:
			Rf(x, y, s, s, dk); draw_circle(Vector2(x + s / 2, y + s / 2), s * 0.42, c); draw_circle(Vector2(x + s / 2, y + s / 2), s * 0.3, dk); draw_circle(Vector2(x + s / 2, y + s / 2), s * 0.12, c)
		3:
			Rf(x, y, s, s, C("#e8e4dc"))
			draw_colored_polygon(PackedVector2Array([Vector2(x, y + s), Vector2(x + s / 2, y + s * 0.15), Vector2(x + s, y + s)]), c)
			draw_colored_polygon(PackedVector2Array([Vector2(x + s * 0.3, y + s), Vector2(x + s * 0.6, y + s * 0.45), Vector2(x + s * 0.9, y + s)]), dk)
		4:
			for a in 3:
				for b in 3:
					Rf(x + a * s / 3, y + b * s / 3, s / 3, s / 3, c if (a + b) % 2 else dk)
		5:
			Rf(x, y, s, s, c)
			for a in 4:
				for b in 4:
					draw_circle(Vector2(x + 1.2 + a * 2.4, y + 1.2 + b * 2.4), 0.35 + ((a + b) % 3) * 0.2, dk)
		6:
			Rf(x, y, s, s, dk)
			draw_colored_polygon(PackedVector2Array([Vector2(x + s * 0.6, y), Vector2(x + s * 0.25, y + s * 0.55), Vector2(x + s * 0.5, y + s * 0.55), Vector2(x + s * 0.35, y + s), Vector2(x + s * 0.8, y + s * 0.4), Vector2(x + s * 0.55, y + s * 0.4)]), C("#ffe24f"))
		7:
			Rf(x, y, s, s, C("#0a0e24"))
			for k in 5:
				Rf(x + fmod(k * 37, s), y + fmod(k * 23, s), T, T, Color.WHITE)
			draw_circle(Vector2(x + s / 2, y + s / 2), s * 0.25, c)
			draw_set_transform(Vector2(x + s / 2, y + s / 2) + get_meta("tx", Vector2.ZERO), -0.3, Vector2(1, 0.27))
			draw_arc(Vector2.ZERO, s * 0.45, 0, TAU, 20, C("#e8e4dc"), T * 4)
			draw_set_transform(get_meta("tx", Vector2.ZERO))
		8:
			Rf(x, y, s, s, c)
			draw_set_transform(Vector2(x + s / 2, y + s / 2) + get_meta("tx", Vector2.ZERO), 0, Vector2(1, 0.55))
			draw_circle(Vector2.ZERO, s * 0.4, Color.WHITE)
			draw_set_transform(get_meta("tx", Vector2.ZERO))
			draw_circle(Vector2(x + s / 2, y + s / 2), s * 0.18, C("#2a6aff")); draw_circle(Vector2(x + s / 2, y + s / 2), s * 0.08, Color.BLACK)
		9:
			Rf(x, y, s, s, C("#1a3a6a"))
			for k in 3:
				var pts = PackedVector2Array()
				for q in range(0, int(s * 2) + 1):
					pts.append(Vector2(x + q * 0.5, y + 2.5 + k * 2.6 + sin(q * 0.45 + k) * 0.8))
				draw_polyline(pts, c, T * 2)
		10:
			Rf(x, y, s, s, dk)
			text(x + 1, y + 4, g.n.split(" ")[0].substr(0, 4).to_upper(), 3, c, false)
			text(x + 1, y + 8, "LP", 3, Color.WHITE, false)
		_:
			Rf(x, y, s, s, c)
			draw_colored_polygon(PackedVector2Array([Vector2(x + s, y), Vector2(x + s, y + s), Vector2(x, y + s)]), dk)
			draw_circle(Vector2(x + s * 0.3, y + s * 0.3), s * 0.15, Color.WHITE)
	Rf(x, y, s, T, Color(1, 1, 1, 0.4)); Rf(x, y, T, s, Color(1, 1, 1, 0.2)); Rf(x + s, y + T, T * 2, s, Color(0, 0, 0, 0.5)); Rf(x + T, y + s, s, T * 2, Color(0, 0, 0, 0.4))


## The canal view seen through a window (scaled and clipped to x,y,w,h).
func canal_view(x: float, y: float, w: float, h: float, f: float, walkers := []) -> void:
	var s = h / 60.0
	var vw = ceilf(w / s)
	var night = f > 0.72
	var dusk = f > 0.6
	var clip = Rect2(x, y, w, h)
	var L = func(lx, ly, lw, lh, c):
		var r = Rect2(x + lx * s, y + ly * s, lw * s, lh * s).intersection(clip)
		if r.size.x > 0 and r.size.y > 0:
			draw_rect(r, c if c is Color else C(c))
	L.call(0, 0, vw, 44, sky(f))
	if night:
		for i in 8:
			L.call((i * 23) % int(vw), (i * 7) % 14 + 2, 1, 1, Color.WHITE)
	var off = -(int(Game.s.m) % 5)
	var hx = off
	var i = 0
	while hx < vw:
		var hw = 9 + (i * 7) % 4
		var hh = 20 + (i * 13) % 11
		var top = 40 - hh
		var hc = HOUSE[(i * 5) % HOUSE.size()]
		var g = i % 3
		L.call(hx, top, hw, hh, hc)
		if g == 0:
			L.call(hx + 1, top - 2, hw - 2, 2, hc); L.call(hx + 3, top - 4, hw - 6, 2, hc)
		elif g == 1:
			L.call(hx + 2, top - 3, hw - 4, 3, hc); L.call(hx + 3, top - 5, hw - 6, 2, hc)
		else:
			for k in range(1, hw / 2 + 1):
				L.call(hx + k, top - k, hw - 2 * k, 1, hc)
		var fr = "#7a6a5a" if hc == "#e8dcc0" else "#e8e4dc"
		var wy = top + 3
		while wy < 35:
			var wx = hx + 1
			while wx < hx + hw - 3:
				L.call(wx, wy, 3, 1, fr)
				L.call(wx, wy + 1, 3, 3, (("#ffd27a" if (wx * 3 + wy + i) % 3 else "#2a2a3a") if night else ("#e8a0b0" if dusk else "#8fb8d0")))
				L.call(wx + 1, wy + 1, 1, 3, fr)
				wx += 4
			wy += 6
		L.call(hx + hw / 2 - 1, 36, 3, 4, "#2a1a14")
		if i % 4 == 2:
			L.call(hx, top + hh - 7, hw, 1, "#ff4fd8" if night else "#b05aa8")
		hx += hw
		i += 1
	var tx = 8
	while tx < vw:
		L.call(tx + 3, 32, 2, 8, "#3a2a20"); L.call(tx, 25, 8, 8, "#2f5a3a"); L.call(tx + 1, 23, 6, 2, "#3a6a44")
		tx += 26
	L.call(0, 40, vw, 4, "#5a5a62"); L.call(0, 40, vw, 1, "#7a7a82")
	var bx = 4
	while bx < vw:
		L.call(bx, 41, 2, 2, "#1a1a1a"); L.call(bx + 4, 41, 2, 2, "#1a1a1a"); L.call(bx + 1, 40, 4, 1, ["#c83a3a", "#3a5a9a", "#1a1a1a"][bx % 3])
		bx += 13
	L.call(0, 44, vw, 16, "#0e1630" if night else ("#3a2a50" if dusk else "#2a4a5a"))
	hx = off
	i = 0
	while hx < vw:
		var hw2 = 9 + (i * 7) % 4
		var rc = C(HOUSE[(i * 5) % HOUSE.size()])
		L.call(hx, 45, hw2, 7, Color(rc.r, rc.g, rc.b, 0.27))
		hx += hw2
		i += 1
	if night:
		for k in 10:
			L.call((k * 17 + 3) % int(vw), 47 + (k % 3) * 3, 2, 1, Color(1, 0.82, 0.48, 0.6) if k % 3 else Color(1, 0.31, 0.85, 0.5))
	for k in 12:
		L.call(fmod(k * 19 + tp * 6, vw + 10) - 5, 46 + (k * 5) % 13, 4, 1, Color(1, 1, 1, 0.15))
	if rainy():
		for k in 24:
			L.call(fmod(k * 13 + tp * 8, vw), fmod(k * 29 + tp * 90, 60), 1, 3, Color(0.7, 0.82, 1, 0.45))
	for m in walkers:
		var mx = roundf(m.p * (vw + 20) - 10)
		if m.k == "bike":
			L.call(mx - 3, 38, 2, 2, "#1a1a1a"); L.call(mx + 1, 38, 2, 2, "#1a1a1a"); L.call(mx - 2, 37, 4, 1, "#555"); L.call(mx - 1, 33, 2, 4, m.c); L.call(mx - 1, 31, 2, 2, "#f1c27d")
		else:
			L.call(mx - 6, 50, 12, 2, "#e8e4dc"); L.call(mx - 5, 52, 10, 1, "#4ff3ff"); L.call(mx - 3, 48, 6, 2, m.c)


# ---------- the pets (Biscuit and Pixel), in whichever room they live in ----------
## Each room that hosts them sets where they can roam (pet_area), any no-go boxes (pet_blocks)
## and where the bowls and auto-feeder stand. They live on the houseboat once you own it.
var pets = [{"k": "dog", "x": 44.0, "y": 132.0, "tx": 44.0, "ty": 132.0, "s": "sit", "t": 2.0, "dir": 1, "walk": 0.0, "heart": 0.0},
	{"k": "cat", "x": 30.0, "y": 120.0, "tx": 30.0, "ty": 120.0, "s": "sleep", "t": 5.0, "dir": -1, "walk": 0.0, "heart": 0.0}]
var pet_area := Rect2(6, 100, 205, 42)
var pet_blocks: Array = []
var pet_bowl := {"dog": Vector2(44, 136), "cat": Vector2(55, 138)}
var pet_feeder := Vector2(64, 139)


## Is the dog out on a walk with you (so he's not at home)?
func _dog_out() -> bool:
	var p = get("pl")
	return p != null and bool(p.get("dog", false))


## Put the pets somewhere sensible in this room (when they move in).
func place_pets() -> void:
	for p in pets:
		p.x = pet_area.position.x + randf() * pet_area.size.x
		p.y = pet_area.position.y + 4 + randf() * (pet_area.size.y - 4)
		p.tx = p.x; p.ty = p.y; p.s = "sit"; p.t = 1.0


func _pets(dt: float) -> void:
	for p in pets:
		var P0 = Game.s.pets[p.k]
		if p.heart > 0:
			p.heart -= dt
		if p.s == "walk" or p.s == "to_bowl":
			var d = Vector2(p.tx - p.x, p.ty - p.y)
			var sp = (13.0 if p.k == "cat" else 16.0) * (0.6 if float(P0.get("h", 80.0)) < 20 else 1.0) * dt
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
			# the cat keeps to her end of the room; the dog roams everywhere
			p.tx = pet_area.position.x + randf() * pet_area.size.x * (0.6 if p.k == "cat" else 1.0)
			p.ty = pet_area.position.y + randf() * pet_area.size.y
			for bx in pet_blocks:
				var b: Rect2 = bx
				if b.has_point(Vector2(p.tx, p.ty)):
					p.ty = b.end.y + 2.0 if b.end.y + 2.0 <= pet_area.end.y else b.position.y - 2.0
			p.s = "walk"


func go_bowl(k: String) -> void:
	for p in pets:
		if p.k == k:
			var b = pet_bowl[k]
			p.tx = b.x - (4 if k == "dog" else 2); p.ty = b.y + 2; p.s = "to_bowl"


func pet_at(p: Vector2):
	for q in pets:
		if q.k == "dog" and _dog_out():
			continue
		if absf(q.x - p.x) < 7 and p.y > q.y - 12 and p.y < q.y + 3:
			return q.k
	return null


func _bowls() -> void:
	for k in ["dog", "cat"]:
		var b = pet_bowl[k]
		R(b.x, b.y, 6, 2, C("#ff4fd8") if k == "dog" else C("#4ff3ff"))
		Rf(b.x, b.y, 6, T, Color(1, 1, 1, 0.4))
	if Game.rd("feeder"):
		var x = pet_feeder.x
		var yy = pet_feeder.y
		R(x - 3, yy - 6, 7, 5, C("#9aa6b8")); R(x - 2, yy - 5, 5, 2, C("#141824")); Rf(x - 1, yy - 4.67, 1, 1, C("#5dff9a")); Rf(x + 1, yy - 4.67, 1, 1, C("#5dff9a"))
		R(x - 2, yy - 1, 2, 1, C("#333")); R(x + 1, yy - 1, 2, 1, C("#333")); R(x, yy - 8, 1, 2, C("#9aa6b8")); R(x, yy - 9, 1, 1, C("#4ff3ff"))


func _pet(p: Dictionary) -> void:
	if p.k == "dog" and _dog_out():
		return  # he's out with you on the canal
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
	var wag = int(tp * (10 if p.s == "dance" or float(P0.get("h", 80.0)) > 60 else 4)) % 2
	var hd = 3 if p.s == "eat" else 0
	var pose = "walk" if mv else "sleep" if p.s == "sleep" else "eat" if p.s == "eat" else "sit"
	if p.s == "dance":
		pose = "walk"
	pet_sprite(p.k, pose, x, y, f, p.walk if mv else (tp if p.s == "dance" else 0.0))
	# a wagging tail when happy: a pixel that flicks above the rump
	if (pose == "sit" or pose == "walk") and wag == 1 and float(P0.get("h", 80.0)) > 60:
		var tx = x - (7 if p.k == "dog" else 6) * f
		R(tx, y - (9 if p.k == "dog" else 8), 1, 1, C("#c8873e") if p.k == "dog" else C("#b8682a"))
	if p.s == "sleep":
		text(x + 5 * f, y - 9 - fmod(tp * 4, 6), "z", 5, Color(0.9, 0.95, 1, 0.8))
	if float(P0.get("h", 80.0)) < 25 and p.s != "to_bowl" and p.s != "eat" and int(tp * 2) % 2 == 0:
		R(x - 3, y - 19, 8, 6, C("#e8f4ff")); R(x - 2, y - 16, 6, 2, C("#ff4fd8"))
	if p.heart > 0:
		text(x, y - 14 - (1.5 - p.heart) * 4, "♥", 7, C("#ff4f6a"))


# ---------- the casino crew: bespoke sprites like Doug's, built from a head, a body and legs ----------
const MAF_HEAD := {
	"fedora": ["....HHHHHH....", "...HHHHHHHH...", "...HbbbbbbH...", ".HHHHHHHHHHHH.", "...KFFFFFFK...", "...FFkFFkFF...", "...FFFffFFF...", "....FFmmFF....", ".....FFFF....."],
	"bald": ["..............", "....FFFFFF....", "...FFFFFFFF...", "...FFFFFFFF...", "..fFFFFFFFFf..", "...GGGGGGGG...", "...FGGFFGGF...", "....FFmmFF....", "....fFFFFf...."],
	"slick": ["..............", "....KKKKKK....", "...KKKKKKKK...", "...KKKKKKKKK..", "...KFFFFFFK...", "...FFkFFkFF...", "...FFFffFFF...", "....FFmmFFCCCR", ".....FFFF....."],
	"neat": ["..............", "....KKKKKK....", "...KKKKKKKK...", "...KKKKKKKK...", "...KFFFFFFK...", "...FFkFFkFF...", "...FFFffFFF...", "....FFmmFF....", ".....FFFF....."]}
const MAF_BODY := {
	"suit": ["...SSWTTWSS...", ".SSSSWTTWSSSS.", ".SSSSSTTSSSSS.", ".SsSSSTTSSSsS.", ".SsSSSSSSSSsS.", ".SsSSSSSSSSsS.", ".FSSSSSSSSSSF.", "..SSSSSSSSSS.."],
	"open": ["...SSFFFFSS...", ".SSSSFYYFSSSS.", ".SSSSSWWSSSSS.", ".SsSSSWWSSSsS.", ".SsSSSSSSSSsS.", ".SsSSSSSSSSsS.", ".FSSSSSSSSSSF.", "..SSSSSSSSSS.."],
	"vest": ["...WWWTTWWW...", ".WWSSWTTWSSWW.", ".WWSSSWWSSSWW.", ".RWSSSWWSSSWR.", ".WWSSSSSSSSWW.", ".WWSSSSSSSSWW.", ".FWSSSSSSSSWF.", "..SSSSSSSSSS.."],
	"gun": ["...SSWTTWSS...", ".SSSSWTTWSSSS.", ".SSSSSTTSSSSS.", ".SsFFqggggggg.", ".SsSSgSSSSSsS.", ".SsSSSSSSSSsS.", ".SSSSSSSSSSSS.", "..SSSSSSSSSS.."]}
const MAF_LEGS := ["..PPPPPPPPPP..", "..PPPP..PPPP..", "..PPPP..PPPP..", "..PPpP..PpPP..", ".BBBBB..BBBBB."]
## Who's who: head, body, palette.
const MAF := {
	"boss": ["fedora", "suit", {"H": "#1a1a22", "b": "#a01a2a", "K": "#2a1a10", "F": "#d8a070", "f": "#b07a50", "k": "#141414", "m": "#8a4a3a",
		"S": "#2c2c3a", "s": "#4a4a5e", "W": "#e8e4dc", "T": "#a01a2a", "P": "#24242e", "p": "#18181e", "B": "#0e0e10"}],
	"vinnie": ["fedora", "suit", {"H": "#ece8dc", "b": "#141414", "K": "#9a9a9a", "F": "#e0ac80", "f": "#c08a60", "k": "#141414", "m": "#3a2a20",
		"S": "#ece8dc", "s": "#c8c4b8", "W": "#2a2a30", "T": "#c8a040", "P": "#e0dcd0", "p": "#c0bcb0", "B": "#8a6a40"}],
	"goon": ["bald", "suit", {"F": "#c8946a", "f": "#a0704a", "G": "#0a0a10", "m": "#7a4a3a",
		"S": "#121218", "s": "#26262e", "W": "#e8e4dc", "T": "#121218", "P": "#121218", "p": "#0a0a0e", "B": "#050506"}],
	"slick": ["slick", "open", {"K": "#0e0e14", "F": "#e8b88a", "f": "#c89468", "k": "#141414", "m": "#a05a4a", "C": "#e8dcc0", "R": "#ff5a2a",
		"S": "#5a1a2a", "s": "#3e1220", "W": "#f0e0c0", "Y": "#ffd24f", "P": "#3e1220", "p": "#2a0c16", "B": "#141010"}],
	"dealer": ["neat", "vest", {"K": "#3a2414", "F": "#f0c8a0", "f": "#d0a880", "k": "#141414", "m": "#a05a4a",
		"S": "#14141a", "W": "#f4f1e8", "T": "#c81a2a", "R": "#c81a2a", "P": "#14141a", "p": "#0a0a0e", "B": "#0a0a0c"}],
	"bouncer": ["bald", "gun", {"F": "#8a5a3a", "f": "#6a4228", "G": "#0a0a10", "m": "#4a2a1a", "g": "#a8b0c0", "q": "#5a5e6a",
		"S": "#121218", "s": "#26262e", "W": "#e8e4dc", "T": "#a01a2a", "P": "#121218", "p": "#0a0a0e", "B": "#050506"}]}
const MAF_PP := {9: "boss", 10: "vinnie", 11: "goon", 12: "slick", 13: "dealer"}
static var _maf_tex := {}


func _maf_texture(who: String) -> ImageTexture:
	if _maf_tex.has(who):
		return _maf_tex[who]
	var d = MAF[who]
	var rows: Array = MAF_HEAD[d[0]] + MAF_BODY[d[1]] + MAF_LEGS
	var pal: Dictionary = d[2]
	var w = 14
	var h = rows.size()
	var img = Image.create(w + 2, h + 1, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in rows[y].length():
			var ch = rows[y][x]
			if ch != ".":
				img.set_pixel(x + 1, y, Color(pal.get(ch, "#ff00ff")))
	var src = img.duplicate()
	for y in h:
		for x in w + 2:
			if src.get_pixel(x, y).a > 0:
				continue
			for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q = Vector2i(x, y) + dd
				if q.x >= 0 and q.y >= 0 and q.x < w + 2 and q.y < h and src.get_pixelv(q).a > 0:
					img.set_pixel(x, y, Color("#0a0808"))
					break
	var t = ImageTexture.create_from_image(img)
	_maf_tex[who] = t
	return t


## One of the casino crew with feet at (x, y). dir -1 mirrors (faces left). A slow breathing bob.
func mafioso(who: String, x: float, y: float, dir := 1) -> void:
	var t = _maf_texture(who)
	var w = t.get_width()
	var h = t.get_height()
	var bob = 1.0 if fmod(tp * 0.5 + x * 0.13, 3.0) < 0.25 else 0.0
	var ox = roundf(x - w / 2.0)
	var oy = roundf(y - h + 1 + bob)
	Rf(x - 6, y, 12, 1, Color(0, 0, 0, 0.35))
	if dir >= 0:
		draw_texture_rect(t, Rect2(ox, oy, w, h), false)
	else:
		draw_texture_rect(t, Rect2(ox + w, oy, -w, h), false)


# ---------- chunky townsfolk: Doug-style outlined sprites built from parts, varied by a seed ----------
const FOLK_HEAD := {
	"short": ["..............", "....KKKKKK....", "...KKKKKKKK...", "...KKKKKKKK...", "...KFFFFFFK...", "...FFkFFkFF...", "...FFFffFFF...", "....FFmmFF....", ".....FFFF....."],
	"long": ["..............", "....KKKKKK....", "...KKKKKKKK...", "..KKKKKKKKKK..", "..KKFFFFFFKK..", "..KFFkFFkFFK..", "..KFFFffFFFK..", "..KKFFmmFFKK..", "..KK.FFFF.KK.."],
	"afro": ["...KKKKKKKK...", "..KKKKKKKKKK..", ".KKKKKKKKKKKK.", ".KKKKKKKKKKKK.", ".KKKFFFFFFKKK.", "..KFFkFFkFFK..", "...FFFffFFF...", "....FFmmFF....", ".....FFFF....."],
	"mohawk": ["......KK......", ".....KKKK.....", ".....KKKK.....", "...FFKKKKFF...", "...FFFFFFFF...", "...FFkFFkFF...", "...FFFffFFF...", "....FFmmFF....", ".....FFFF....."],
	"bun": ["......KKK.....", ".....KKKKK....", "....KKKKKK....", "...KKKKKKKK...", "...KFFFFFFK...", "...FFkFFkFF...", "...FFFffFFF...", "....FFmmFF....", ".....FFFF....."],
	"cap": ["..............", "....CCCCCC....", "...CCCCCCCC...", "...CCCCCCCCCC.", "...KFFFFFFK...", "...FFkFFkFF...", "...FFFffFFF...", "....FFmmFF....", ".....FFFF....."],
	"bald": ["..............", "....FFFFFF....", "...FFFFFFFF...", "...FFFFFFFF...", "..fFFFFFFFFf..", "...FFkFFkFF...", "...FFFffFFF...", "....FFmmFF....", ".....FFFF....."]}
const FOLK_BODY := {
	"tee": ["...SSSSSSSS...", ".SSSSSSSSSSSS.", ".SSSSSAASSSSS.", ".FFSSSAASSSFF.", ".FFSSSSSSSSFF.", ".F.SSSSSSSS.F.", "...SSSSSSSS...", "...PPPPPPPP..."],
	"jacket": ["...JJSSSSJJ...", ".JJJJSAASJJJJ.", ".JJJJSAASJJJJ.", ".JjJJSSSSJJjJ.", ".JjJJSSSSJJjJ.", ".FJJJSSSSJJJF.", "...JJSSSSJJ...", "...PPPPPPPP..."]}
const FOLK_LEGS := {
	"pants": ["..PPPPPPPPPP..", "..PPPP..PPPP..", "..PPPP..PPPP..", "..PPpP..PpPP..", ".BBBBB..BBBBB."],
	"skirt": ["..PPPPPPPPPP..", ".PPPPPPPPPPPP.", "...FF....FF...", "...FF....FF...", "..BBB....BBB.."],
	"shorts": ["..PPPPPPPPPP..", "..PPPP..PPPP..", "...FF....FF...", "...FF....FF...", "..BBBB..BBBB.."]}
const FOLK_SKIN := ["#f1c27d", "#e0ac69", "#c68642", "#8d5524", "#ffdbac", "#5a3a22"]
const FOLK_HAIR := ["#141414", "#3a2414", "#7a4a26", "#d8b060", "#c8102e", "#ff4fd8", "#4ff3ff", "#e8e4dc", "#141414", "#3a2414"]
const FOLK_SHIRT := ["#2a2a5a", "#3a5a7a", "#ff4fd8", "#4ff3ff", "#b48cff", "#c6ff4f", "#ff8a3d", "#1c1c24", "#e8e4dc", "#c8102e"]
const FOLK_PANTS := ["#2a2c3e", "#3a5a8a", "#1c1c24", "#5a4a3a", "#7a2a3a", "#2a4a3a"]
static var _folk_tex := {}


## The look for a seed: which head, body, legs, colours. over: palette overrides (e.g. a uniform).
static func folk_look(seed: int, over := {}) -> Dictionary:
	var r = RandomNumberGenerator.new()
	r.seed = seed * 2654435761 + 17
	var heads = FOLK_HEAD.keys()
	var skin = FOLK_SKIN[r.randi() % FOLK_SKIN.size()]
	var shirt = FOLK_SHIRT[r.randi() % FOLK_SHIRT.size()]
	var pal = {"F": skin, "f": Color(skin).darkened(0.18).to_html(false), "k": "#141414", "m": Color(skin).darkened(0.35).to_html(false),
		"K": FOLK_HAIR[r.randi() % FOLK_HAIR.size()], "C": FOLK_SHIRT[r.randi() % FOLK_SHIRT.size()], "G": "#101018",
		"S": shirt, "A": FOLK_SHIRT[r.randi() % FOLK_SHIRT.size()], "J": FOLK_PANTS[r.randi() % FOLK_PANTS.size()],
		"j": "#141420", "P": FOLK_PANTS[r.randi() % FOLK_PANTS.size()], "p": "#141420", "B": "#141010"}
	pal.merge(over, true)
	return {"head": heads[r.randi() % heads.size()], "body": "jacket" if r.randf() < 0.3 else "tee",
		"legs": ["pants", "pants", "skirt", "shorts"][r.randi() % 4], "shades": r.randf() < 0.25, "pal": pal}


func _folk_texture(seed: int, arms: bool, back: bool, over := {}) -> ImageTexture:
	var key = "%d_%s_%s_%s" % [seed, arms, back, str(over)]
	if _folk_tex.has(key):
		return _folk_tex[key]
	var L = folk_look(seed, over)
	var rows: Array = []
	for r in FOLK_HEAD[L.head] + FOLK_BODY[L.body] + FOLK_LEGS[L.legs]:
		rows.append(String(r))
	if L.shades and not back:
		rows[5] = rows[5].replace("FkFFkF", "GGFFGG")
	if back:
		# from behind: hair (or scalp) where the face was
		var hairy = L.head not in ["bald", "mohawk"]
		for y in range(3, 9):
			var row = ""
			for ch in rows[y]:
				row += ("K" if hairy else "F") if ch in "kmGf" or (ch == "F" and hairy and y < 8) else ch
			rows[y] = row
		rows[10] = rows[10].replace("AA", "SS"); rows[11] = rows[11].replace("AA", "SS")
	if arms:
		# hands in the air: arms up the sides of the head
		for y in range(3, 10):
			var rr: String = rows[y]
			rows[y] = rr.substr(0, 1) + ("F" if y < 6 else "S") + rr.substr(2, 10) + ("F" if y < 6 else "S") + rr.substr(13)
		for y in range(12, 15):
			rows[y] = rows[y].replace(".FF", "..S").replace("FF.", "S..").replace(".F.", "...")
	var pal: Dictionary = L.pal
	var w = 14
	var h = rows.size()
	var img = Image.create(w + 2, h + 1, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in mini(rows[y].length(), w):
			var ch = rows[y][x]
			if ch != ".":
				img.set_pixel(x + 1, y, Color(pal.get(ch, "#ff00ff")))
	var src = img.duplicate()
	for y in h:
		for x in w + 2:
			if src.get_pixel(x, y).a > 0:
				continue
			for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q = Vector2i(x, y) + dd
				if q.x >= 0 and q.y >= 0 and q.x < w + 2 and q.y < h and src.get_pixelv(q).a > 0:
					img.set_pixel(x, y, Color("#0a0808"))
					break
	var t = ImageTexture.create_from_image(img)
	_folk_tex[key] = t
	return t


## A chunky townsperson with feet at (x, y). dir -1 faces left, back shows them from behind,
## arms puts their hands in the air. Drawn about 23 px tall.
func folk(seed: int, x: float, y: float, dir := 1, arms := false, back := false, over := {}) -> void:
	var t = _folk_texture(seed, arms, back, over)
	var w = t.get_width()
	var h = t.get_height()
	var ox = roundf(x - w / 2.0)
	var oy = roundf(y - h + 1)
	Rf(x - 6, y, 12, 1, Color(0, 0, 0, 0.35))
	if dir >= 0:
		draw_texture_rect(t, Rect2(ox, oy, w, h), false)
	else:
		draw_texture_rect(t, Rect2(ox + w, oy, -w, h), false)


# ---------- chunky robots, in the same outlined style as the townsfolk ----------
const ROBO_HEAD := {
	"box": ["......A.......", "......L.......", "...HHHHHHHH...", "..HHHHHHHHHH..", "..HEEHHHHEEH..", "..HEEHHHHEEH..", "..HHHHHHHHHH..", "..HHMMMMMMHH..", "...HHHHHHHH..."],
	"dome": ["..............", ".....DDDD.....", "....DDDDDD....", "...DDDDDDDD...", "...HEEEEEEH...", "...HHHHHHHH...", "..AHHHHHHHHA..", "...HHMMMMHH...", "....HHHHHH...."],
	"tv": ["..A......A....", "...A....A.....", "..HHHHHHHHHH..", "..HVVVVVVVVH..", "..HVEVVVVEVH..", "..HVVVVVVVVH..", "..HVVMMMMVVH..", "..HHHHHHHHHH..", ".....NNNN....."]}
const ROBO_BODY := ["......NN......", ".BBBBBTTBBBBB.", ".BBPPPPPPPPBB.", "GBBPLPLPLPPBBG", "GBBPPPPPPPPBBG", "G.BBBBBBBBBB.G", "c.BBBBBBBBBB.c", "...BBBBBBBB..."]
const ROBO_LEGS := ["...JJJ..JJJ...", "...JJJ..JJJ...", "...JJJ..JJJ...", "..FFFF..FFFF..", "..FFFF..FFFF.."]
const ROBO_SHELL := ["#c8d0dc", "#7fa8c9", "#e0c060", "#c86a4a", "#8ac88a", "#b48cff", "#e8e4dc", "#5a6a7a"]
const ROBO_GLOW := ["#4ff3ff", "#ff4fd8", "#c6ff4f", "#ff3a3a", "#ffd24f"]
static var _robo_tex := {}


## A robot's look for a seed. over: palette overrides; tie: wear a bow tie.
static func robo_look(seed: int, over := {}) -> Dictionary:
	var r = RandomNumberGenerator.new()
	r.seed = seed * 40503 + 7
	var shell = Color(ROBO_SHELL[r.randi() % ROBO_SHELL.size()])
	var glow = ROBO_GLOW[r.randi() % ROBO_GLOW.size()]
	var pal = {"H": shell.to_html(false), "D": shell.lightened(0.25).to_html(false), "A": "#9aa6b8", "L": glow, "E": glow, "M": "#1a1a24",
		"V": "#10202a", "N": "#4a5468", "B": shell.darkened(0.2).to_html(false), "P": shell.darkened(0.45).to_html(false), "G": "#6a7488", "c": "#9aa6b8",
		"J": "#4a5468", "F": "#2a3040", "T": shell.darkened(0.2).to_html(false)}
	pal.merge(over, true)
	return {"head": ROBO_HEAD.keys()[r.randi() % ROBO_HEAD.size()], "pal": pal}


func _robo_texture(seed: int, back: bool, talk: bool, over := {}) -> ImageTexture:
	var key = "%d_%s_%s_%s" % [seed, back, talk, str(over)]
	if _robo_tex.has(key):
		return _robo_tex[key]
	var L = robo_look(seed, over)
	var pal: Dictionary = L.pal.duplicate()
	if talk:
		pal.M = pal.E
	var rows: Array = []
	for r in ROBO_HEAD[L.head] + ROBO_BODY + ROBO_LEGS:
		rows.append(String(r))
	if back:
		for y in range(0, 17):
			var row = ""
			for ch in rows[y]:
				row += {"E": "H", "M": "H", "V": "H", "L": "P", "T": "B"}.get(ch, ch) if not (y < 2 and ch == "L") else ch
			rows[y] = row
		rows[5] = rows[5].substr(0, 5) + "PPPP" + rows[5].substr(9)  # a vent on the back of the head
	var w = 14
	var h = rows.size()
	var img = Image.create(w + 2, h + 1, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in mini(rows[y].length(), w):
			var ch = rows[y][x]
			if ch != ".":
				img.set_pixel(x + 1, y, Color(pal.get(ch, "#ff00ff")))
	var src = img.duplicate()
	for y in h:
		for x in w + 2:
			if src.get_pixel(x, y).a > 0:
				continue
			for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q = Vector2i(x, y) + dd
				if q.x >= 0 and q.y >= 0 and q.x < w + 2 and q.y < h and src.get_pixelv(q).a > 0:
					img.set_pixel(x, y, Color("#0a0808"))
					break
	var t = ImageTexture.create_from_image(img)
	_robo_tex[key] = t
	return t


## A chunky robot with feet at (x, y). back: seen from behind; talk: mouth grille lit.
func robo(seed: int, x: float, y: float, dir := 1, back := false, talk := false, over := {}) -> void:
	var t = _robo_texture(seed, back, talk, over)
	var w = t.get_width()
	var h = t.get_height()
	var ox = roundf(x - w / 2.0)
	var oy = roundf(y - h + 1)
	Rf(x - 6, y, 12, 1, Color(0, 0, 0, 0.35))
	if dir >= 0:
		draw_texture_rect(t, Rect2(ox, oy, w, h), false)
	else:
		draw_texture_rect(t, Rect2(ox + w, oy, -w, h), false)
