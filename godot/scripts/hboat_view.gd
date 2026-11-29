extends Pix
## Inside your houseboat: bunk, record player, galley and the deck door.

var pl: Dictionary
var music := false


func click(p: Vector2) -> Dictionary:
	if p.x > 224 and p.y > 54 and p.y < 106:
		return {"to": Vector2(240, 118), "act": "hbexit"}
	if p.x >= 8 and p.x <= 64 and p.y >= 92 and p.y <= 126:
		return {"to": Vector2(54, 118), "act": "nap"}
	if p.x >= 74 and p.x <= 106 and p.y >= 78 and p.y <= 106:
		return {"to": Vector2(90, 110), "act": "rp"}
	if p.x >= 150 and p.x <= 206 and p.y >= 70 and p.y <= 106:
		return {"to": Vector2(178, 110), "act": "kit"}
	return {"to": Vector2(clampf(p.x, 10, 246), clampf(p.y, 104, 140)), "act": ""}


func _process(dt: float) -> void:
	tp += dt
	queue_redraw()


func _draw() -> void:
	var b = roundf(sin(tp * 1.4) * 0.6)
	draw_set_transform(Vector2(0, b))
	set_meta("tx", Vector2(0, b))
	R(0, -2, 256, 104, C("#4a2e1c"))
	for yy in range(0, 102, 6):
		R(0, yy, 256, 1, C("#3a2214"))
	R(0, 100, 256, 46, C("#6a4428"))
	for x in range(0, 256, 10):
		R(x, 100, 1, 46, C("#5a3820"))
	var f: float = Game.s.mt / Game.MONTH
	for px in [52, 128, 204]:
		draw_circle(Vector2(px, 42), 13, C("#78c8ff").lerp(C("#14103c"), clampf((f - 0.7) * 4, 0, 1)))
		R(px - 13, 46, 26, 8, Color(0.16, 0.29, 0.35, 0.8))
		draw_arc(Vector2(px, 42), 13, 0, TAU, 24, C("#c8a040"), 2)
	draw_set_transform(Vector2(128, 124 + b), 0, Vector2(46, 10)); draw_circle(Vector2.ZERO, 1, C("#7a1a3a")); draw_set_transform(Vector2(0, b))
	R(8, 104, 56, 14, C("#3a2214")); R(10, 98, 52, 10, C("#e8e4dc")); R(10, 98, 16, 6, C("#ffffff")); R(26, 100, 36, 8, C("#ff4fd8"))
	R(76, 94, 30, 12, C("#3a2214")); R(78, 92, 26, 3, C("#5a3820")); disc(91, 92, C("#4ff3ff"), 4)
	if music:
		for i in 2:
			text(86 + i * 8 + sin(tp * 2 + i) * 3, 80 - fmod(tp * 10 + i * 7, 14), "♪", 7, [C("#ff4fd8"), C("#4ff3ff")][i])
	R(150, 78, 22, 28, C("#c8d0dc")); R(151, 79, 20, 12, C("#e8eef4")); R(174, 90, 30, 16, C("#5a3820")); R(176, 88, 26, 3, C("#2a2a32"))
	R(110, 94, 8, 12, C("#3a8a4a")); R(109, 106, 10, 2, C("#7a4a22"))
	R(228, 54, 20, 52, C("#2a1a10")); R(230, 56, 16, 50, C("#7a4a22")); text(238, 52, "DECK", 4, C("#ffd27a"))
	R(120, 0, 1, 8, C("#888")); R(116, 8, 9, 4, C("#ffd27a"))
	glow(120, 14, 40, C("#ffd27a"), 0.25)
	if pl.walk_on:
		shopkeeper(pl.pos.x, pl.pos.y, pl.face if pl.moving else 0, pl.moving, pl.walk)
	draw_set_transform(Vector2.ZERO)
	set_meta("tx", Vector2.ZERO)
	screen_fx(0.35)


func lights() -> Array:
	var L = [[120, 16, 90, C("#ffd27a"), 0.75]]
	for px in [52, 128, 204]:
		L.append([px, 42, 24, C("#8cd2ff"), 0.35])
	if music:
		L.append([91, 92, 18, C("#4ff3ff"), 0.6])
	return L


func ambient() -> Color:
	return Color(0.82, 0.76, 0.72)
