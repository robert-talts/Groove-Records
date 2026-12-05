extends PanelContainer
## On-screen keyboard for typing with a controller (the shop and club names, the chess wager).
## On Steam Deck, Steam's own floating keyboard is used instead (see Achievements.steam_keyboard);
## this one is the fallback everywhere else a gamepad is in use, and works with the mouse too.
## D-pad or stick to move, A types, B (or X) deletes, Y switches case, Start finishes.

signal closed

const ROWS := ["1234567890", "qwertyuiop", "asdfghjkl'", "zxcvbnm-&."]

var target: LineEdit
var upper := true
var preview: Label
var keys: Array = []


static func open(parent: Node, le: LineEdit, theme_res: Theme) -> PanelContainer:
	var k = load("res://scripts/osk.gd").new()
	k.target = le
	k.theme = theme_res
	parent.add_child(k)
	return k


func _ready() -> void:
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color("#0b0f1e")
	sb.border_color = Color("#ff4fd8")
	sb.set_border_width_all(3)
	sb.set_content_margin_all(14)
	add_theme_stylebox_override("panel", sb)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	add_child(v)
	preview = Label.new()
	preview.add_theme_font_size_override("font_size", 24)
	preview.add_theme_color_override("font_color", Color("#c6ff4f"))
	v.add_child(preview)
	for r in ROWS:
		var h = HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", 4)
		for ch in r:
			var b = _key(ch, func(): _type(ch))
			h.add_child(b)
			keys.append(b)
		v.add_child(h)
	var last = HBoxContainer.new()
	last.alignment = BoxContainer.ALIGNMENT_CENTER
	last.add_theme_constant_override("separation", 6)
	last.add_child(_key(Settings.T("Aa"), _case, 80))
	last.add_child(_key(Settings.T("Space"), func(): _type(" "), 220))
	last.add_child(_key(Settings.T("Delete"), _back, 120))
	last.add_child(_key(Settings.T("Done"), _done, 120))
	v.add_child(last)
	var help = Label.new()
	help.text = Settings.T("A type · B delete · Y capitals · Start done")
	help.add_theme_font_size_override("font_size", 14)
	help.add_theme_color_override("font_color", Color("#93a8cc"))
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(help)
	upper = target.text.is_empty() or target.text.ends_with(" ")
	_refresh()
	await get_tree().process_frame
	size = Vector2.ZERO
	position = Vector2((1280 - size.x) / 2.0, 720 - size.y - 20)
	if not keys.is_empty():
		keys[10].grab_focus()


func _key(t: String, cb: Callable, w := 44) -> Button:
	var b = Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(w, 44)
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(func(): Sfx.play("click", -10))
	b.pressed.connect(cb)
	return b


func _refresh() -> void:
	var i = 0
	for r in ROWS:
		for ch in r:
			keys[i].text = ch.to_upper() if upper else ch
			i += 1
	preview.text = (target.text if is_instance_valid(target) else "") + "_"


func _type(ch: String, raw := false) -> void:
	if not is_instance_valid(target):
		return
	if target.max_length > 0 and target.text.length() >= target.max_length:
		Sfx.play("error", -10)
		return
	target.text += ch if raw else (ch.to_upper() if upper else ch)
	target.caret_column = target.text.length()
	target.text_changed.emit(target.text)
	# like a phone keyboard: capitals after a space or at the start, then lower case
	upper = ch == " "
	_refresh()


func _back() -> void:
	if is_instance_valid(target) and target.text.length() > 0:
		target.text = target.text.left(target.text.length() - 1)
		target.text_changed.emit(target.text)
	_refresh()


func _case() -> void:
	upper = not upper
	_refresh()


func _done() -> void:
	closed.emit()
	queue_free()


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_B, JOY_BUTTON_X: _back()
			JOY_BUTTON_Y: _case()
			JOY_BUTTON_START: _done()
			_: return
		get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and not e.echo:
		# a real keyboard still works while this is open
		if e.keycode == KEY_ESCAPE or e.keycode == KEY_ENTER or e.keycode == KEY_KP_ENTER:
			_done()
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_BACKSPACE:
			_back()
			get_viewport().set_input_as_handled()
		elif e.unicode >= 32:
			_type(char(e.unicode), true)
			get_viewport().set_input_as_handled()
