extends Node
## Player settings (display, sound, effects), saved to user://settings.json. Autoloaded as "Settings".

const PATH := "user://settings.json"
var d := {"fullscreen": false, "window": 1, "music_vol": 0.8, "sfx_vol": 0.8, "bloom": true, "palette": false, "lights": true, "scanlines": true, "shake": true, "reflections": false, "canal_cine": true, "vangogh": true, "brightness": 1.0, "lang": "en", "streamer": false}
## Window sizes. The game stretches to any shape, so these are plain 16:9 sizes; one that is
## bigger than the screen is shrunk to fit, which is why only sizes that fit are offered.
const WINDOWS := [[1280, 720], [1600, 900], [1920, 1080], [2560, 1440]]


func _ready() -> void:
	if FileAccess.file_exists(PATH):
		var x = JSON.parse_string(FileAccess.open(PATH, FileAccess.READ).get_as_text())
		if typeof(x) == TYPE_DICTIONARY:
			for k in x:
				d[k] = x[k]
	# Portuguese became Brazilian Portuguese (pt_BR)
	if str(d.get("lang", "en")) == "pt":
		d.lang = "pt_BR"
	# settings saved before v2 had dithering and canal reflections on; both looked glitchy
	if int(d.get("ver", 1)) < 2:
		d.palette = false
		d.reflections = false
		d.ver = 2
	# v3: new 16:9 window sizes (the old tall ones all ended up the same size on a 1080p screen)
	if int(d.get("ver", 1)) < 3:
		d.window = 1
		d.ver = 3
		var f = FileAccess.open(PATH, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(d))
	apply.call_deferred()


# brightness: a full-screen pass over everything (game and UI) that scales the colours
var _bright_layer: CanvasLayer
var _bright_rect: ColorRect
const BRIGHT_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float brightness = 1.0;
void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	// above 1 lifts the darks more than the lights, so bright scenes don't just clip to white
	c = brightness >= 1.0 ? mix(c * brightness, 1.0 - (1.0 - c) / brightness, 0.5) : c * brightness;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
"""


func _apply_brightness() -> void:
	var b = clampf(float(d.get("brightness", 1.0)), 0.4, 1.8)
	if absf(b - 1.0) < 0.01:
		if _bright_layer:
			_bright_layer.visible = false
		return
	if _bright_layer == null:
		_bright_layer = CanvasLayer.new()
		_bright_layer.layer = 120
		add_child(_bright_layer)
		_bright_rect = ColorRect.new()
		_bright_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bright_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		var sh = Shader.new()
		sh.code = BRIGHT_SHADER
		var mat = ShaderMaterial.new()
		mat.shader = sh
		_bright_rect.material = mat
		_bright_layer.add_child(_bright_rect)
	_bright_layer.visible = true
	_bright_rect.material.set_shader_parameter("brightness", b)


## Languages: data/i18n/<code>.json maps each English UI string to its translation. Labels and
## buttons whose text matches a key translate on their own; formatted strings go through T().
const LANGS := [["en", "English"], ["de", "Deutsch"], ["fr", "Français"], ["es", "Español"], ["pt_BR", "Português (Brasil)"], ["it", "Italiano"],
	["nl", "Nederlands"], ["id", "Bahasa Indonesia"], ["pl", "Polski"], ["tr", "Türkçe"], ["ru", "Русский"], ["ja", "日本語"], ["zh", "简体中文"], ["ko", "한국어"]]
## The pixel fonts cover basic Latin. Fallbacks fill in the rest, all open-licence pixel fonts:
## the same fonts' Latin Extended and Cyrillic sets (Polish, Turkish, Russian), Fusion Pixel and
## DotGothic16 for Chinese and Japanese, and Galmuri for Korean.
const BASE_FONTS := {"res://art/fonts/press_start_2p.woff2": ["res://art/fonts/press_start_2p_latin_ext.woff2", "res://art/fonts/press_start_2p_cyrillic.woff2"],
	"res://art/fonts/vt323.woff2": ["res://art/fonts/vt323_latin_ext.woff2"]}
const CJK_JA := "res://art/fonts/dotgothic16.ttf"
const CJK_ZH := "res://art/fonts/fusion_pixel_12_sc.ttf"
const HANGUL := "res://art/fonts/galmuri11.ttf"


func _apply_fonts() -> void:
	if not ResourceLoader.exists(CJK_JA) or not ResourceLoader.exists(CJK_ZH):
		return
	var lang = str(d.get("lang", "en"))
	var ja = load(CJK_JA)
	var zh = load(CJK_ZH)
	var ko = load(HANGUL) if ResourceLoader.exists(HANGUL) else null
	var cjk = [ja, zh] if lang == "ja" else [zh, ja]
	if ko != null:
		# Galmuri also has kana and hanja in a Korean style, so it only goes first for Korean
		cjk = ([ko] + cjk) if lang == "ko" else (cjk + [ko])
	# a font file FreeType can't open would log an error for every piece of text drawn (the game
	# slows to a crawl), so only fonts that actually load go into the fallback chain
	cjk = cjk.filter(func(x): return _font_ok(x))
	for p in BASE_FONTS:
		if ResourceLoader.exists(p):
			var order = []
			for x in BASE_FONTS[p]:
				if ResourceLoader.exists(x) and _font_ok(load(x)):
					order.append(load(x))
			var f = load(p)
			f.fallbacks = order + cjk


static var _font_checked := {}


func _font_ok(f) -> bool:
	if f == null:
		return false
	var key = str(f.resource_path)
	if not _font_checked.has(key):
		_font_checked[key] = f.get_ascent(16) > 0.0
	return _font_checked[key]
var _tr_loaded := false


func _load_translations() -> void:
	if _tr_loaded:
		return
	_tr_loaded = true
	for l in LANGS:
		if l[0] == "en":
			continue
		var path = "res://data/i18n/%s.json" % l[0]
		if not FileAccess.file_exists(path):
			continue
		var d = JSON.parse_string(FileAccess.open(path, FileAccess.READ).get_as_text())
		if typeof(d) != TYPE_DICTIONARY:
			continue
		var t = Translation.new()
		t.locale = l[0]
		for k in d:
			if str(d[k]) != "":
				t.add_message(k, str(d[k]))
		TranslationServer.add_translation(t)


## Translate an English UI string into the chosen language (unchanged if there's no entry).
func T(s: String) -> String:
	return TranslationServer.translate(s)


func get_v(k: String):
	return d.get(k)


func set_v(k: String, v) -> void:
	d[k] = v
	apply()
	var f = FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))


func apply() -> void:
	_load_translations()
	_apply_fonts()
	TranslationServer.set_locale(str(d.get("lang", "en")))
	_apply_brightness()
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
		# fit the window inside the usable screen area (both width and height), then centre it,
		# so no part of the game ends up off the edge of the screen
		var screen = DisplayServer.window_get_current_screen()
		var scr = DisplayServer.screen_get_usable_rect(screen)
		var size = Vector2(w[0], w[1])
		if scr.size.x > 0 and scr.size.y > 0:
			var k = minf(1.0, minf((scr.size.x - 40) / size.x, (scr.size.y - 60) / size.y))
			size = (size * k).floor()
		DisplayServer.window_set_size(Vector2i(size))
		if scr.size.x > 0:
			DisplayServer.window_set_position(scr.position + (scr.size - Vector2i(size)) / 2)
	_apply_volume()


func _apply_volume() -> void:
	var music = get_node_or_null("/root/Music")
	if music and music.player:
		music.set_gain(linear_to_db(maxf(0.001, float(d.music_vol))) - 4.0)
