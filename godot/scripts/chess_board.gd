extends Control
## Clickable chess board. Emits square(i) when a square is clicked.
## A wooden frame with file and rank labels, soft move highlights and a red glow on a king in check.

signal square(i: int)
const Glyphs := preload("res://scripts/glyphs.gd")
const PIXFONT := preload("res://art/fonts/press_start_2p.woff2")
const FRAME := 22.0
var board: Array = []
var sel := -1
var targets: Array = []
var last: Array = []
var check := -1  # square of a king in check, or -1
var hover := -1


func _init() -> void:
	custom_minimum_size = Vector2(400, 400)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL


## With a controller plugged in, the board takes the focus so the d-pad moves a cursor.
func _ready() -> void:
	if Input.get_connected_joypads().is_empty():
		return
	for i in 4:
		await get_tree().process_frame
	if is_inside_tree():
		if hover < 0:
			hover = 52  # e2: your king's pawn
		grab_focus()
		queue_redraw()


func _cell() -> float:
	return (minf(size.x, size.y) - FRAME * 2.0) / 8.0


func _sq_at(p: Vector2) -> int:
	var cs = _cell()
	var f = int(floor((p.x - FRAME) / cs))
	var r = int(floor((p.y - FRAME) / cs))
	return r * 8 + f if f >= 0 and f < 8 and r >= 0 and r < 8 else -1


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var h = _sq_at(e.position)
		if h != hover:
			hover = h
			queue_redraw()
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var q = _sq_at(e.position)
		if q >= 0:
			square.emit(q)
	# keyboard / controller: arrows or d-pad move the cursor, Enter / A picks the square
	var mv = Vector2i.ZERO
	if e.is_action_pressed("ui_left"): mv = Vector2i(-1, 0)
	elif e.is_action_pressed("ui_right"): mv = Vector2i(1, 0)
	elif e.is_action_pressed("ui_up"): mv = Vector2i(0, -1)
	elif e.is_action_pressed("ui_down"): mv = Vector2i(0, 1)
	if mv != Vector2i.ZERO:
		var h = hover if hover >= 0 else 52
		var f = clampi((h & 7) + mv.x, 0, 7)
		var r = clampi((h >> 3) + mv.y, 0, 7)
		if (h >> 3) + mv.y > 7:
			return  # off the bottom edge: let the focus move on to the buttons
		hover = r * 8 + f
		queue_redraw()
		accept_event()
	elif e.is_action_pressed("ui_accept") and hover >= 0:
		square.emit(hover)
		accept_event()


func _draw() -> void:
	var cs = _cell()
	var full = cs * 8.0 + FRAME * 2.0
	# wooden frame with an inlay line
	draw_rect(Rect2(0, 4, full, full), Color(0, 0, 0, 0.35))
	draw_rect(Rect2(0, 0, full, full), Color("#4a2e1a"))
	draw_rect(Rect2(3, 3, full - 6, full - 6), Color("#6a4226"))
	draw_rect(Rect2(FRAME - 4, FRAME - 4, cs * 8 + 8, cs * 8 + 8), Color("#2a1a10"))
	draw_rect(Rect2(FRAME - 2, FRAME - 2, cs * 8 + 4, cs * 8 + 4), Color("#c8a040"))
	for i in 8:
		var fl = "abcdefgh"[i]
		draw_string(PIXFONT, Vector2(FRAME + i * cs + cs / 2.0 - 4, full - 6), fl, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e8d4a8"))
		draw_string(PIXFONT, Vector2(6, FRAME + i * cs + cs / 2.0 + 4), str(8 - i), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#e8d4a8"))
	for i in 64:
		var r = i >> 3
		var f = i & 7
		var rect = Rect2(FRAME + f * cs, FRAME + r * cs, cs, cs)
		var dark = (r + f) % 2 == 1
		draw_rect(rect, Color("#8a6040") if dark else Color("#ead8b4"))
		# a little grain on each square
		draw_rect(Rect2(rect.position + Vector2(0, cs * 0.3), Vector2(cs, 1)), Color(0, 0, 0, 0.05))
		draw_rect(Rect2(rect.position + Vector2(0, cs * 0.72), Vector2(cs, 1)), Color(0, 0, 0, 0.05))
		if last.has(i):
			draw_rect(rect, Color(1.0, 0.82, 0.3, 0.38))
		if i == check:
			for g in 3:
				draw_rect(rect.grow(-g * 4), Color(1, 0.15, 0.2, 0.25))
		if i == hover and (targets.has(i) or (board.size() == 64 and board[i] != "" and board[i] == board[i].to_upper())):
			draw_rect(rect, Color(1, 1, 1, 0.12))
		if i == hover and has_focus():
			draw_rect(rect.grow(-1), Color("#4ff3ff"), false, 3)
		if i == sel:
			draw_rect(rect, Color(0.78, 1.0, 0.31, 0.3))
			draw_rect(rect.grow(-2), Color("#c6ff4f"), false, 3)
		var c: String = board[i] if board.size() == 64 else ""
		if c != "":
			var w = c == c.to_upper()
			var ctr = rect.get_center() + Vector2(0, 2)
			# soft shadow under the piece
			draw_circle(ctr + Vector2(0, cs * 0.3), cs * 0.22, Color(0, 0, 0, 0.18))
			Glyphs.draw(self, c.to_lower(), ctr, cs / 13.0, Color("#fbf7ee") if w else Color("#1a1620"), Color("#1a1620") if w else Color("#d8c8a8"))
		if targets.has(i):
			if c != "":
				draw_arc(rect.get_center(), cs * 0.44, 0, TAU, 24, Color(0.15, 0.6, 0.3, 0.75), 4)
			else:
				draw_circle(rect.get_center(), cs * 0.13, Color(0.15, 0.55, 0.3, 0.6))
