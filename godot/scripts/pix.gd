class_name Pix
extends Node2D
## Shared pixel-art drawing helpers. The world is drawn on a 256x144 grid
## (the Main node scales it up), using rectangles plus the character sprites.

const T := 1.0 / 3.0
const ATLAS := preload("res://art/sprites.png")
## Top-left of each 4x4 character sheet (16x16 frames) inside sprites.png.
const CHAR := [Vector2(0, 0), Vector2(65, 0), Vector2(130, 0), Vector2(0, 65), Vector2(65, 65)]
## Which frames sit one pixel lower (head bob), per facing row.
const HEADT := [[0, 1, 0, 1], [1, 0, 1, 0], [1, 0, 1, 0], [1, 0, 1, 0]]

var tp = 0.0  # animation clock


func C(hex: String) -> Color:
	return Game.col(hex)


func R(x: float, y: float, w: float, h: float, c) -> void:
	draw_rect(Rect2(floorf(x), floorf(y), w, h), c if c is Color else C(c))


func Rf(x: float, y: float, w: float, h: float, c) -> void:
	draw_rect(Rect2(x, y, w, h), c if c is Color else C(c))


func text(x: float, y: float, s: String, size: int, c, center := true) -> void:
	var font = ThemeDB.fallback_font
	var w = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, Vector2(x - (w / 2.0 if center else 0.0), y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c if c is Color else C(c))


func disc(x: float, y: float, c: Color, r := 2.5) -> void:
	draw_circle(Vector2(x, y), r, C("#0c0c10"))
	draw_arc(Vector2(x, y), r * 0.7, 0, TAU, 12, Color(1, 1, 1, 0.22), T)
	draw_circle(Vector2(x, y), r * 0.4, c)


## A character from the sprite sheet. row: 0 down, 1 up, 2 left, 3 right.
func sprite_char(i: int, row: int, fr: int, x: float, y: float) -> void:
	var o: Vector2 = CHAR[i]
	draw_texture_rect_region(ATLAS, Rect2(roundf(x) - 8, roundf(y) - 16, 16, 16), Rect2(o.x + fr * 16, o.y + row * 16, 16, 16))


## The shopkeeper: sprite 0 plus black cap, sunglasses and a thin gold chain.
func shopkeeper(x: float, y: float, row: int, moving: bool, walk: float) -> void:
	var fr = int(walk * 8.0) % 4 if moving else 0
	Rf(x - 4, y - T, 8, 1 + T, Color(0, 0, 0, 0.32))
	sprite_char(0, row, fr, x, y)
	var ox = roundf(x) - 8
	var t = roundf(y) - 16 + HEADT[row][fr]
	var cap = C("#141414")
	var gold = C("#ffd24f")
	var shade = C("#0a0a12")
	var glint = C("#8fd8ff")
	if Game.up("walkman") > 0 and Music.on:
		var hp = C("#ff4fd8")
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


## Robots, cyborgs and aliens are drawn from rectangles; humans use sprites.
func person(o: Dictionary, x: float, y: float) -> void:
	var row = int(o.get("face", 0))
	var moving: bool = o.get("moving", false)
	var walk: float = o.get("walk", 0.0)
	if o.kind == "human":
		Rf(x - 4, y - T, 8, 1 + T, Color(0, 0, 0, 0.32))
		sprite_char(int(o.spr), row, int(walk * 8.0) % 4 if moving else 0, x, y)
		return
	var s = (int(walk * 7.0) % 2) if moving else 0
	x = roundf(x); y = roundf(y)
	Rf(x - 3 - T, y - T, 7, 1 + T, Color(0, 0, 0, 0.32))
	if o.kind == "alien":
		var sk = C("#a8ff9a")
		R(x - 1, y - 3, 1, 3 - s, sk); R(x + 1, y - 3, 1, 2 + s, sk); R(x - 2, y - 7, 4, 4, C("#2a3a4a")); R(x - 3, y - 7, 1, 3, sk); R(x + 2, y - 7, 1, 3, sk)
		R(x - 3, y - 12, 6, 4, sk); R(x - 2, y - 13, 4, 1, sk); R(x - 1, y - 8, 2, 1, sk)
		R(x - 2, y - 11, 2, 1, C("#05060c")); R(x + 1, y - 11, 2, 1, C("#05060c")); R(x - 2, y - 14, 1, 1, C("#6ac85a")); R(x + 1, y - 14, 1, 1, C("#6ac85a"))
		return
	var shell: Color = C(o.get("shell", "#c8d0dc"))
	var glow: Color = C(o.get("glow", "#4ff3ff"))
	var dk = C("#4a5468")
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
