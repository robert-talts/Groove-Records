extends Pix
## Inside the Huis van Geluk: poker table, blackjack table, slot machines and the Don's booth.

var pl: Dictionary


func click(p: Vector2) -> Dictionary:
	if p.x < 26 and p.y > 44 and p.y < 112:
		return {"to": Vector2(10, 116), "act": "cexit"}
	if p.x >= 124 and p.x <= 196 and p.y >= 96 and p.y <= 126:
		return {"to": Vector2(160, 130), "act": "bj"}
	if p.x >= 26 and p.x <= 104 and p.y >= 96 and p.y <= 128:
		return {"to": Vector2(64, 134), "act": "poker"}
	if p.x >= 196 and p.y >= 62 and p.y <= 108:
		return {"to": Vector2(214, 112), "act": "boss"}
	if p.x >= 106 and p.x <= 128 and p.y >= 74 and p.y <= 102:
		return {"to": Vector2(117, 106), "act": "slots"}
	return {"to": Vector2(clampf(p.x, 8, 248), clampf(p.y, 104, 142)), "act": ""}


func _process(dt: float) -> void:
	tp += dt
	queue_redraw()


## The casino crowd, from the townsfolk sheet: 9 the boss, 10 Don Vinnie, 11 a goon,
## 12 the slick one with the cigar, 13 the dealer. Falls back to the old look without the sheet.
func _mafia(pp: int, x: float, y: float, face := 0) -> void:
	if people_tex() == null:
		_mob(x, y, "#e0ac69", pp == 10)
		return
	person({"kind": "human", "spr": 1, "pp": pp, "face": face}, x, y)
	# the slick one's cigar smoke curls up
	if pp == 12:
		for k in 2:
			var q = fmod(tp * 0.6 + k * 0.5, 1.0)
			draw_circle(Vector2(x + 5 + sin(q * 6.0 + k) * 1.5, y - 9 - q * 10.0), 0.8 + q * 1.5, Color(0.85, 0.85, 0.9, 0.45 * (1.0 - q)))


func _mob(x: float, y: float, skin: String, white := false) -> void:
	person({"kind": "cyborg", "shirt": "#e8e4dc" if white else "#1c1c24", "skin": skin, "hair": "#141414"}, x, y)
	var hc = C("#e8e4dc") if white else C("#141414")
	R(x - 3, y - 14, 6, 1, hc); R(x - 2, y - 16, 4, 2, hc); Rf(x - 2, y - 14 - T, 4, T, C("#111") if white else C("#8a1a1a"))


func _draw() -> void:
	R(0, 0, 256, 80, C("#2a0a12"))
	for x in range(0, 256, 12):
		for yy in range(4, 78, 12):
			R(x + 5, yy, 2, 1, C("#4a1420")); R(x + 4, yy + 1, 4, 1, C("#4a1420"))
	R(0, 80, 256, 20, C("#3a1e10"))
	for x in range(0, 256, 16):
		R(x + 1, 82, 14, 16, C("#4a2814"))
	R(0, 80, 256, 1, C("#c8a040"))
	for x in range(0, 256, 8):
		for yy in range(100, 144, 8):
			R(x, yy, 8, 8, C("#0e3a24") if ((x + yy) / 8) % 2 else C("#0a2e1c"))
	text(64, 44, "POKER", 9, C("#c6ffd8"))
	text(160, 44, "BLACKJACK", 9, C("#ffd27a"))
	glow(64, 40, 26, C("#5dff9a"), 0.25)
	glow(160, 40, 34, C("#ff3a3a"), 0.25)
	for ch in [64, 160]:
		R(ch, 0, 1, 6, C("#c8a040")); R(ch - 6, 6, 13, 2, C("#c8a040"))
		for k in 5:
			R(ch - 6 + k * 3, 8, 1, 2, C("#ffe9a8"))
		glow(ch, 8, 30, C("#ffdc96"), 0.3)
	R(2, 50, 22, 50, C("#1a0c06")); R(4, 52, 18, 48, C("#3a1e10")); R(6, 44, 14, 5, C("#05060c")); text(13, 48.5, "EXIT", 4, C("#ff4a4a"))
	R(194, 60, 60, 40, C("#5a0a14")); R(194, 60, 60, 1, C("#c8a040"))
	for sx in [108, 118]:
		R(sx, 78, 9, 22, C("#c8a040")); R(sx + 1, 79, 7, 20, C("#7a1a1a")); R(sx + 2, 82, 5, 5, C("#111"))
		for k in 3:
			Rf(sx + 2 + k * 1.67, 83.5, 1.33, 2, [C("#ff4a4a"), C("#ffd27a"), C("#5dff9a"), C("#4ff3ff")][int(tp * (6 + k) + sx) % 4])
		R(sx + 9, 82, 1, 6, C("#888")); R(sx + 9, 81, 1, 1, C("#ff3a3a"))
	var items = []
	items.append([118, func():
		draw_set_transform(Vector2(64, 116), 0, Vector2(36, 11)); draw_circle(Vector2.ZERO, 1, C("#3a1e10")); draw_set_transform(Vector2(64, 115), 0, Vector2(33, 9)); draw_circle(Vector2.ZERO, 1, C("#0e6a3a")); draw_set_transform(Vector2.ZERO)
		for k in 5:
			R(56 + k * 3, 113, 2, 3, C("#f4f1e8"))])
	items.append([121, func():
		R(124, 108, 72, 3, C("#3a1e10")); R(126, 111, 68, 10, C("#0e6a3a")); R(124, 121, 72, 2, C("#3a1e10")); text(160, 119, "PAYS 3 TO 2", 3, C("#e0c060"))])
	# round the poker table: the slick one, the boss, a goon and another boss type
	for m in [[38, 113, 12, 3], [90, 113, 9, 2], [52, 108, 11, 0], [76, 108, 9, 0]]:
		items.append([m[1], _mafia.bind(m[2], m[0], m[1], m[3])])
	items.append([106, _mafia.bind(13, 160, 106, 0)])
	items.append([101, func():
		_mafia(10, 224, 98, 0)
		R(206, 96, 36, 5, C("#2a1a10")); R(206, 96, 36, 1, C("#c8a040"))])
	items.append([116, _mafia.bind(11, 198, 116, 0)])
	items.append([116, _mafia.bind(11, 250, 116, 0)])
	if pl.walk_on:
		items.append([pl.pos.y, func(): hero(pl, pl.pos.x, pl.pos.y, pl.face if pl.moving else 0)])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call()
	draw_rect(Rect2(0, 0, 256, 144), Color(0.35, 0.15, 0.24, 0.1))
	screen_fx(0.5)


func lights() -> Array:
	return [[64, 10, 70, C("#ffdc96"), 0.7], [160, 10, 70, C("#ffdc96"), 0.7], [64, 40, 30, C("#5dff9a"), 0.5], [160, 40, 36, C("#ff3a3a"), 0.55],
		[13, 46, 14, C("#ff3a3a"), 0.6], [117, 86, 18, Color.from_hsv(fmod(tp * 0.5, 1.0), 0.8, 1.0), 0.6], [224, 80, 30, C("#ff8a3d"), 0.35]]


func ambient() -> Color:
	return Color(0.78, 0.72, 0.78)
