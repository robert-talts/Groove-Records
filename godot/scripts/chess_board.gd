extends Control
## Clickable chess board. Emits square(i) when a square is clicked.

signal square(i: int)
const Glyphs := preload("res://scripts/glyphs.gd")
var board: Array = []
var sel := -1
var targets: Array = []
var last: Array = []


func _init() -> void:
	custom_minimum_size = Vector2(336, 336)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var cs = minf(size.x, size.y) / 8.0
		var f = int(e.position.x / cs)
		var r = int(e.position.y / cs)
		if f >= 0 and f < 8 and r >= 0 and r < 8:
			square.emit(r * 8 + f)


func _draw() -> void:
	var cs = minf(size.x, size.y) / 8.0
	for i in 64:
		var r = i >> 3
		var f = i & 7
		var rect = Rect2(f * cs, r * cs, cs, cs)
		draw_rect(rect, Color("#8a6a44") if (r + f) % 2 else Color("#e8dcc0"))
		if last.has(i):
			draw_rect(rect, Color(1, 0.3, 0.85, 0.35))
		if i == sel:
			draw_rect(rect.grow(-2), Color("#c6ff4f"), false, 3)
		var c: String = board[i] if board.size() == 64 else ""
		if c != "":
			var w = c == c.to_upper()
			Glyphs.draw(self, c.to_lower(), rect.get_center(), 3.6, Color("#fbf7ee") if w else Color("#141418"), Color("#141418") if w else Color("#e8dcc0"))
		if targets.has(i):
			draw_circle(rect.get_center(), cs * 0.14, Color(0.15, 0.6, 0.3, 0.6))
	draw_rect(Rect2(0, 0, cs * 8, cs * 8), Color.BLACK, false, 3)
