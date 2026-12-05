extends Node
## Achievements: unlocked once per player (saved in user://achievements.json, not per save slot)
## and mirrored to Steam when the GodotSteam extension is installed. Autoloaded as "Achievements".
##
## Steam setup: install the GodotSteam GDExtension from the Asset Library, put your app ID in
## STEAM_APP_ID below, and create achievements in Steamworks with the same API names as the ids here.

signal unlocked(id: String)

const STEAM_APP_ID := 0  # set this to your Steam app ID once you have one
const PATH := "user://achievements.json"
const LIST := [
	{"id": "first_sale", "n": "First Spin", "d": "Sell your first record."},
	{"id": "six_crates", "n": "Crate Digger", "d": "Stock six crates at once."},
	{"id": "party", "n": "Block Rocker", "d": "Throw your first party."},
	{"id": "dj", "n": "Fox on the Decks", "d": "Hire DJ Fox."},
	{"id": "walkman", "n": "Music on the Go", "d": "Buy the Radio Walkman."},
	{"id": "skate", "n": "Kickflips Not Included", "d": "Buy a skateboard."},
	{"id": "houseboat", "n": "Canal Life", "d": "Buy a houseboat."},
	{"id": "koi", "n": "Golden Catch", "d": "Catch the golden koi."},
	{"id": "jackpot", "n": "Lucky Sevens", "d": "Hit a jackpot on the slots."},
	{"id": "longshot", "n": "Longshot", "d": "Win a bet at Tulip Turf at 8/1 or longer."},
	{"id": "chess", "n": "Checkmate, Robot", "d": "Beat a chess bot in the park."},
	{"id": "date", "n": "Canal Romance", "d": "Go on a date."},
	{"id": "club", "n": "Night Owner", "d": "Buy the club."},
	{"id": "packed", "n": "Packed House", "d": "Get 500 guests into your club in one night."},
	{"id": "branch", "n": "Going Global", "d": "Open your first branch."},
	{"id": "debt_free", "n": "Square with the Don", "d": "Pay off a loan from Don Vinnie."},
	{"id": "rich", "n": "Vinyl Millionaire", "d": "Have €1,000,000 in cash."},
	{"id": "finish", "n": "Twenty Years of Groove", "d": "Make it to January 2090."},
]

var got := {}
var steam = null
var t := 0.0


func _ready() -> void:
	if FileAccess.file_exists(PATH):
		var d = JSON.parse_string(FileAccess.open(PATH, FileAccess.READ).get_as_text())
		if typeof(d) == TYPE_DICTIONARY:
			got = d
	if Engine.has_singleton("Steam") and STEAM_APP_ID > 0:
		steam = Engine.get_singleton("Steam")
		var ok = steam.call("steamInitEx", false, STEAM_APP_ID)
		if typeof(ok) == TYPE_DICTIONARY and int(ok.get("status", 1)) != 0:
			steam = null


## Running on a Steam Deck (only known when Steam is up)?
func on_deck() -> bool:
	return steam != null and bool(steam.call("isSteamRunningOnSteamDeck"))


## Steam's floating keyboard (Steam Deck, Big Picture): it types straight into whatever text
## field has focus. r is the field's rectangle in window pixels, so the keyboard can avoid it.
## Returns false when Steam can't show it (then the game's own keyboard is used).
func steam_keyboard(r: Rect2) -> bool:
	if steam == null or not steam.has_method("showFloatingGamepadTextInput"):
		return false
	return bool(steam.call("showFloatingGamepadTextInput", 0, int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)))


func _process(dt: float) -> void:
	if steam:
		steam.call("run_callbacks")
	t += dt
	if t < 1.0:
		return
	t = 0.0
	check()


## Check every condition against the current game (cheap; runs once a second).
func check() -> void:
	var s: Dictionary = Game.s
	if s.is_empty() or not s.has("flags"):
		return
	var f: Dictionary = s.flags
	var conds = {
		"first_sale": int(s.get("total_sold", 0)) > 0,
		"six_crates": s.slots.filter(func(x): return x != null).size() >= 6,
		"party": f.has("party"),
		"dj": Game.staff("dj") > 0,
		"walkman": Game.up("walkman") > 0,
		"skate": Game.up("skate") > 0,
		"houseboat": Game.up("hboat") > 0,
		"koi": f.has("koi"),
		"jackpot": f.has("jackpot"),
		"longshot": f.has("longshot"),
		"chess": f.has("chess_win"),
		"date": f.has("date"),
		"club": bool(s.club.owned),
		"packed": f.has("packed"),
		"branch": s.br.values().any(func(v): return int(v) > 0),
		"debt_free": f.has("debt_free"),
		"rich": float(s.cash) >= 1000000.0,
		"finish": f.has("finished"),
	}
	for id in conds:
		if conds[id] and not got.has(id):
			unlock(id)


func unlock(id: String) -> void:
	got[id] = int(Time.get_unix_time_from_system())
	var f = FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(got))
	if steam:
		steam.call("setAchievement", id)
		steam.call("storeStats")
	for a in LIST:
		if a.id == id:
			Game.say(Settings.T("Achievement unlocked: %s. %s") % [a.n, a.d], false)
			Sfx.play("achievement")
	unlocked.emit(id)
