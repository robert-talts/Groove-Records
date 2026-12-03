extends RefCounted
## Street side quests: a handful of canal regulars, each with one small favour to ask.
## State lives in Game.s.quests: {id: 0 not asked, 1 active, 2 ready to hand in, 3 done}.
## StreetView draws the NPCs and quest props; Main calls talk() when you walk up to one.

const NPCS := [
	{"id": "cat", "n": "Oma Griet", "pp": 1, "x": 18.0, "y": 108.0,
		"ask": ["Oh, dear! My cat Mochi slipped her collar and bolted toward the robot park.", "She's ginger with a white chest. Could you look for her?"],
		"wait": "Any sign of Mochi? She likes hiding in the hedges by the pond.",
		"thanks": "Mochi! You naughty thing. Thank you, dear. Here, for your trouble.", "cash": 120, "rep": 3},
	{"id": "record", "n": "Bas the busker", "pp": 0, "x": 520.0, "y": 114.0,
		"ask": ["Bro. BRO. My only copy of my demo LP just went in the canal.", "If you've got a rod, fish it out for me? I'll make it worth it."],
		"wait": "Still down there somewhere. Try fishing off the canal edge.",
		"thanks": "My demo! Soggy, but alive. Take this, and put it in your shop if you want.", "cash": 150, "rep": 4},
	{"id": "flyers", "n": "Yara", "pp": 2, "x": 760.0, "y": 106.0,
		"ask": ["Warehouse rave Saturday! I need these flyers on the lamp posts by the park, your shop and De Wallen.", "Stick one on each of the three posts for me?"],
		"wait": "Three posts: by the park, outside your shop, and near De Wallen. Click a post to stick a flyer.",
		"thanks": "The whole canal's talking about it. You're on the guest list forever.", "cash": 100, "rep": 5},
	{"id": "coffee", "n": "Noor", "pp": 3, "x": 1110.0, "y": 106.0,
		"ask": ["I've been on calls with Neo Tokyo since five a.m. I would kill for a coffee.", "Bring me anything hot or fizzy, please. I can't leave this call."],
		"wait": "Coffee... a can... anything. The vending machines are right there.",
		"thanks": "You beautiful human. Here, take this, and my card. Call me when you franchise.", "cash": 80, "rep": 3},
	{"id": "dog", "n": "Timo", "pp": 4, "x": 150.0, "y": 113.0,
		"ask": ["Is that your shop? Do you have a dog? My mom won't let me have one.", "Could you bring him out for a walk so I can pet him? Pleeease?"],
		"wait": "Bring your dog out on a walk! You can take him from the shop.",
		"thanks": "He's SO soft! He licked my hand! Best day ever. Here, you can have my pocket money.", "cash": 40, "rep": 4},
]
const CAT_SPOT := Vector2(-236.0, 93.0)
const FLYER_POSTS := [-40, 236, 580]


static func st(id: String) -> int:
	return int(Game.s.get("quests", {}).get(id, 0))


static func set_st(id: String, v: int) -> void:
	if not Game.s.has("quests"):
		Game.s.quests = {}
	Game.s.quests[id] = v


static func npc(id: String) -> Dictionary:
	for n in NPCS:
		if n.id == id:
			return n
	return {}


## Walk up to a regular: start their quest, remind you, or take the hand-in.
static func talk(m, id: String) -> void:
	var n = npc(id)
	var s = st(id)
	# some quests finish the moment you show up with the right thing
	if s == 1:
		if id == "coffee" and str(m.pl.get("hold", "")) in ["mug", "can", "volt"]:
			m.pl.hold = ""
			s = 2
		elif id == "dog" and m.pl.get("dog", false):
			s = 2
	match s:
		0:
			var lines = []
			for l in n.ask:
				lines.append([n.n, l])
			m.talk(lines, func():
				set_st(id, 1)
				Game.say(Settings.T("New side quest from %s.") % n.n, false))
		1:
			m.talk([[n.n, n.wait]])
		2:
			m.talk([[n.n, n.thanks]], func():
				set_st(id, 3)
				var cash = roundf(n.cash * Game.K())
				Game.s.cash += cash
				Game.s.rep = minf(100.0, Game.s.rep + n.rep)
				Sfx.play("coin")
				Game.say(Settings.T("Side quest done: %s. +%s, +%d rep.") % [n.n, Game.money(cash), n.rep])
				Game.changed.emit())
		_:
			m.talk([[n.n, _chatter(id)]])


static func _chatter(id: String) -> String:
	var hot = Game.hot(Game.year())
	var tip = (Settings.T("Everyone on the canal is into %s lately.") % hot[0].n) if hot.size() > 0 else "Quiet week on the canal."
	return {
		"cat": "Mochi says hello. Well, she glared at me, which is the same thing. " + tip,
		"record": "I play your shop's name in every set now. " + tip,
		"flyers": "Biggest rave of the year, thanks to you. " + tip,
		"coffee": "Neo Tokyo signed! I owe you a coffee now. " + tip,
		"dog": "Can I pet him again next time? " + tip,
	}.get(id, tip)


## Marker over a regular's head: "!" for a new favour, "?" when you can hand it in.
static func marker(id: String, m) -> String:
	var s = st(id)
	if s == 0:
		return "!"
	if s == 2 or (s == 1 and ((id == "coffee" and str(m.pl.get("hold", "")) in ["mug", "can", "volt"]) or (id == "dog" and m.pl.get("dog", false)))):
		return "?"
	return ""


static func flyers_done() -> Array:
	return Game.s.get("flyers", [])


## A click on a lamp post with the flyer quest active sticks a flyer on it.
static func post_flyer(x: int) -> bool:
	if st("flyers") != 1:
		return false
	var done: Array = Game.s.get("flyers", [])
	if done.has(x):
		return false
	done.append(x)
	Game.s.flyers = done
	Sfx.play("card")
	if done.size() >= FLYER_POSTS.size():
		set_st("flyers", 2)
		Game.say("All three flyers are up. Tell Yara!", false)
	else:
		Game.say(Settings.T("Flyer up (%d of 3).") % done.size(), false)
	return true
