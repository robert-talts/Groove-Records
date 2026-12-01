extends Node
## Player settings (display, sound, effects), saved to user://settings.json. Autoloaded as "Settings".

const PATH := "user://settings.json"
var d := {"fullscreen": false, "window": 1, "music_vol": 0.8, "sfx_vol": 0.8, "bloom": true, "palette": false, "lights": true, "scanlines": true, "shake": true, "reflections": false, "canal_cine": true}
const WINDOWS := [[960, 810], [1280, 1080], [1600, 1350]]


func _ready() -> void:
	if FileAccess.file_exists(PATH):
		var x = JSON.parse_string(FileAccess.open(PATH, FileAccess.READ).get_as_text())
		if typeof(x) == TYPE_DICTIONARY:
			for k in x:
				d[k] = x[k]
	# settings saved before v2 had dithering and canal reflections on; both looked glitchy
	if int(d.get("ver", 1)) < 2:
		d.palette = false
		d.reflections = false
		d.ver = 2
		var f = FileAccess.open(PATH, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(d))
	apply.call_deferred()


func get_v(k: String):
	return d.get(k)


func set_v(k: String, v) -> void:
	d[k] = v
	apply()
	var f = FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))


func apply() -> void:
	if DisplayServer.get_name() == "headless":
		return
	# when the editor runs the game inside its own Game tab, it controls the size;
	# resizing the window there cuts off the right side of the screen
	if Engine.has_method("is_embedded_in_editor") and Engine.call("is_embedded_in_editor"):
		_apply_volume()
		return
	if d.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var w = WINDOWS[clampi(int(d.window), 0, WINDOWS.size() - 1)]
		var scr = DisplayServer.screen_get_usable_rect()
		var size = Vector2i(w[0], w[1])
		if scr.size.y > 0 and size.y > scr.size.y - 40:
			var k = float(scr.size.y - 40) / size.y
			size = Vector2i(int(size.x * k), int(size.y * k))
		DisplayServer.window_set_size(size)
	_apply_volume()


func _apply_volume() -> void:
	var music = get_node_or_null("/root/Music")
	if music and music.player:
		music.player.volume_db = linear_to_db(maxf(0.001, float(d.music_vol))) - 4.0
