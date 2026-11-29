extends Control
## A playing card, slot reel or chess board square group drawn with pixel glyphs.
## mode "card": rank + suit ("" rank = face down). mode "slot": a slot symbol.

const Glyphs := preload("res://scripts/glyphs.gd")
var mode := "card"
var rank := ""
var suit := "S"
var sym := "7"


func _init(m := "card", a := "", b := "S") -> void:
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	mode = m
	if m == "card":
		rank = a
		suit = b
		custom_minimum_size = Vector2(52, 72)
	else:
		sym = a
		custom_minimum_size = Vector2(70, 80)


func _draw() -> void:
	var r = Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(4, 4, size.x - 4, size.y - 4), Color.BLACK)
	if mode == "card" and rank == "":
		draw_rect(Rect2(0, 0, size.x - 4, size.y - 4), Color("#8a1a2a"))
		for yy in range(4, int(size.y) - 8, 6):
			for xx in range(4, int(size.x) - 8, 6):
				if (xx + yy) % 12 == 4:
					draw_rect(Rect2(xx, yy, 3, 3), Color("#5a0a14"))
		draw_rect(Rect2(0, 0, size.x - 4, size.y - 4), Color.BLACK, false, 2)
		return
	draw_rect(Rect2(0, 0, size.x - 4, size.y - 4), Color("#f4f1e8"))
	draw_rect(Rect2(0, 0, size.x - 4, size.y - 4), Color.BLACK, false, 2)
	var font = ThemeDB.fallback_font
	if mode == "card":
		var c = Color("#c8102e") if suit == "H" or suit == "D" else Color("#111111")
		draw_string(font, Vector2(6, 22), rank, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, c)
		Glyphs.draw(self, suit, Vector2((size.x - 4) / 2.0, size.y * 0.62), 3.4)
	else:
		if Glyphs.BM.has(sym):
			Glyphs.draw(self, sym, Vector2((size.x - 4) / 2.0, (size.y - 4) / 2.0), 6.0)
		else:
			var w = font.get_string_size(sym, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
			draw_string(font, Vector2((size.x - 4 - w) / 2.0, size.y / 2.0 + 10), sym, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#c8102e") if sym == "7" else Color("#111111"))
