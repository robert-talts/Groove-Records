extends RefCounted
## "Keep the Music Playing": the main story, 2070-2089.
## Neuro Tune, the megacorp that beams music into implants, wants the canal. You fight back by
## uniting the canal's shopkeepers into a traders' union (like your grandfather, who led the Lithographers Union in New York City),
## piece together Mom's lost album from four tapes, and decide whether to take Don Vinnie's help.
## Three endings in December 2089, or a fourth if you sell out to Neuro Tune.
##
## State lives in Game.s.story. Main calls month() at the start of every month; at most one beat
## plays per month, as a dialogue scene (sometimes ending in a choice). Effects on the economy
## are read by Game: rent_mult (rent), rival (fewer shoppers), hype (album buzz), don (his cut).

const UNION_TARGET := 6


static func st() -> Dictionary:
	if not Game.s.has("story"):
		Game.s.story = {"done": {}, "tape": 0, "union": [], "rent_mult": 1.0, "rival": 0, "hype": 0, "don": false,
			"vote": "", "pressed": false, "sold": false, "ending": ""}
	return Game.s.story


static func done(id: String) -> bool:
	return st().done.has(id)


static func mark(id: String) -> void:
	st().done[id] = Game.s.m


## Who can join the union, and what wins them over. Quest regulars join once you've helped them.
const MEMBERS := [
	["cat", "Oma Griet", "quest"], ["record", "Bas the busker", "quest"], ["flyers", "Yara", "quest"],
	["coffee", "Noor", "quest"], ["dog", "Timo", "quest"],
	["kaas", "Femke from the Kaashuis", "rep"], ["avond", "Mo from the avondwinkel", "vend"], ["doug", "Doug Hefferman", "club"],
]


static func union_size() -> int:
	return st().union.size()


## Rent goes up when Neuro Tune buys your building; every union member pushes it back down.
static func rent_mult() -> float:
	var S = st()
	return maxf(1.0, float(S.rent_mult) - 0.04 * union_size())


## The current chapter goal, for the Goals tab.
static func goal() -> String:
	var S = st()
	if S.sold:
		return "You sold Groove Records to Neuro Tune."
	if not done("landlord"):
		return "Run the shop. Mom's old basement might hold a surprise."
	if int(S.rival) > 0:
		return "Vinyl-O-Matic is stealing your shoppers. Get your rep to 80 to drive it off the canal."
	if done("vote") or Game.s.m >= 144:
		if not S.pressed and int(S.tape) >= 4:
			return "All four tapes found. Press Mom's album in the Goals tab."
		return "Keep the music playing until the end of 2089."
	return Settings.T("Grow the Canal Traders Union to %d members before the city hall vote in 2082 (%d now). Help the canal regulars with their favours.") % [UNION_TARGET, union_size()]


# ---------- the beats ----------

static func month(m) -> void:
	var S = st()
	if S.sold or S.ending != "":
		return
	var mo = int(Game.s.m)
	# album buzz and the rival tick down
	if int(S.hype) > 0:
		S.hype = int(S.hype) - 1
	if int(S.rival) > 0:
		if Game.s.rep >= 80 or S.don:
			S.rival = 0
			m.talk([["", "The lights go out at Vinyl-O-Matic across the canal. A robot is taking down the sign."],
				["Doug Hefferman", "Ha! Turns out people want a human behind the counter. Who knew?"],
				["You", "Mom would've loved this."]])
			return
		S.rival = int(S.rival) - 1
	_check_union(m)
	if m.convo != null:
		return
	if mo >= 2 and not done("offer"):
		mark("offer")
		m.talk([["", "A woman in a silver suit steps in, shaking rain off a holographic umbrella."],
			["Celeste Vane", "Celeste Vane, Neuro Tune acquisitions. What a charming little... museum."],
			["Celeste Vane", "Neuro Tune would like to buy this building. The whole canal, actually. Generous terms. You'd never have to dust a crate again."],
			["You", "My mom kept this place open when everyone said vinyl was dead."],
			["Celeste Vane", "And look how that worked out for her. Keep my card. Everyone calls eventually."]],
			func(): _choice(m, "Celeste's card", "Her card glows faintly on the counter.", [
				["Tear it up", func(): Game.say("You tear the card in half. It keeps glowing in the bin, which is somehow worse.", false)],
				["Keep it in a drawer", func(): S.card = true; Game.say("You drop the card in a drawer. Just in case.", false)]]))
		return
	if mo >= 6 and not done("tape1"):
		mark("tape1"); S.tape = 1
		m.talk([["", "Clearing out the basement, you find a dusty reel-to-reel tape behind the boiler. The label says M. - SIDE A, PART 1, in Mom's handwriting."],
			["", "You thread it on the old deck. A guitar, a drum machine, and then her voice, young and bright."],
			["Mom (on tape)", "If anyone finds this... this is the album we never put out. I hid the other parts where they'd be safe."],
			["You", "Mom made an album?"],
			["", "Mom's lost album: 1 of 4 tapes found."]])
		return
	if mo >= 12 and not done("landlord"):
		mark("landlord"); S.rent_mult = 1.3
		m.talk([["", "An envelope with the Neuro Tune logo. Your building has a new owner."],
			["Letter", "Dear tenant. Following the acquisition of this property by Neuro Tune Holdings, your rent will rise by 30%, effective immediately."],
			["You", "They can't just..."],
			["Oma Griet", "They bought half the canal this winter, dear. The cheese shop got the same letter. So did the night shop."],
			["You", "Grandpa used to say: one shop alone is a target. A street together is a union."],
			["Oma Griet", "Then start one. Help people out, and they'll stand with you."],
			["", Settings.T("New goal: the Canal Traders Union. Every member pushes your rent back down. Get %d members before the city hall vote.") % UNION_TARGET]])
		return
	if mo >= 30 and not done("buyout2"):
		mark("buyout2")
		var price = roundf(60000.0 * Game.K() * Game.PRICE / 1000.0) * 1000.0
		m.talk([["Celeste Vane", "Still here! Admirable. Neuro Tune has raised its offer."],
			["Celeste Vane", Settings.T("%s. For the shop, the stock, the name. You'd be set for life.") % Game.money(price)]],
			func(): _choice(m, "Neuro Tune's offer", Settings.T("%s for Groove Records. Selling ends the story.") % Game.money(price), [
				["No deal", func(): Game.say("\"Your loss,\" Celeste says, and her umbrella unfolds on its own on the way out.", false)],
				["Sell Groove Records", func(): _sell(m, price)]]))
		return
	if mo >= 36 and not done("rival"):
		mark("rival"); S.rival = 24
		m.talk([["", "Across the canal, a shopfront lights up overnight: VINYL-O-MATIC. Robots, cheap records, no conversation."],
			["Yara", "It's Neuro Tune. They're undercutting you on purpose. Look at their prices!"],
			["You", "Then we beat them on what robots can't do. Knowing the music. Knowing people."],
			["", "Vinyl-O-Matic is taking some of your shoppers. Get your rep to 80 to drive it off the canal."]])
		return
	if mo >= 48 and int(S.tape) == 1 and not done("tape2"):
		mark("tape2"); S.tape = 2
		m.talk([["Henk", "Kid! You won't believe what I found in my attic, in a box marked DO NOT GIVE TO HENK."],
			["Henk", "Your mother's handwriting. Side A, part two. She must've hidden it there when we toured together."],
			["You", "You toured with Mom?"],
			["Henk", "Bass guitar. Badly. She was the real thing."],
			["", "Mom's lost album: 2 of 4 tapes found."]])
		return
	if int(S.tape) == 2 and not Game.s.br.is_empty() and not done("tape3"):
		mark("tape3"); S.tape = 3
		var city = Game.s.br.keys()[0]
		var cname = city
		for c in Game.CITIES:
			if c.id == city:
				cname = c.n
		m.talk([["", Settings.T("A package arrives from your new branch in %s.") % cname],
			["Branch manager", "Boss, a customer traded this in. Said it was 'for the kid in Amsterdam'. It has your shop's old logo on it."],
			["", "Inside: a reel labelled SIDE B, PART 1."],
			["", "Mom's lost album: 3 of 4 tapes found."]])
		return
	if mo >= 96 and not done("don"):
		mark("don")
		m.talk([["Don Vinnie", "Kid. Sit. I hear Neuro Tune's been leaning on you. Rent, robots, the whole circus."],
			["Don Vinnie", "I can make that go away. The rent, the robot shop, the lady in the silver suit. Permanently. Well, legally permanently."],
			["Don Vinnie", "All I ask is a little piece of the action. Eight percent of what the shop makes, every month. Between friends."]],
			func(): _choice(m, "The Don's offer", "Neuro Tune backs off and your rent drops, but the Don takes 8% of your profit every month, for good.", [
				["Take the deal", func():
					S.don = true; S.rent_mult = 1.0; S.rival = 0
					Game.say("You shake the Don's hand. It's warm, and it doesn't let go for a while.", false)],
				["No thanks, Don", func(): Game.say("\"Your funeral, kid,\" says the Don, smiling. \"Figure of speech.\"", false)]]))
		return
	if mo >= 108 and int(S.tape) == 3 and not done("tape4"):
		mark("tape4"); S.tape = 4
		var who = "Don Vinnie" if S.don else "Oma Griet"
		m.talk([[who, "Your mother left this with me years ago. She said: give it to the kid when the shop's standing on its own."],
			["", "The last reel. SIDE B, PART 2."],
			["", "Mom's lost album: 4 of 4 tapes found! Press it from the Goals tab."]])
		return
	if mo >= 144 and not done("vote"):
		mark("vote")
		var win = (union_size() >= UNION_TARGET and Game.s.rep >= 70) or S.don
		S.vote = "won" if win else "lost"
		if win:
			var how = "The Don's people had a quiet word with a few councillors. Nobody asks which word." if S.don and union_size() < UNION_TARGET else Settings.T("%d canal shopkeepers stand up one after another and speak for the street.") % union_size()
			m.talk([["", "City hall. Neuro Tune wants the canal rezoned for a data tower."],
				["", how],
				["Mayor van Dijk", "The motion to rezone the canal... is rejected. The canal stays as it is."],
				["You", "Grandpa would've been proud of this."]])
		else:
			S.rent_mult = float(S.rent_mult) + 0.25
			m.talk([["", "City hall. Neuro Tune wants the canal rezoned for a data tower."],
				["", "Too few voices speak for the canal. The motion passes."],
				["", "A data tower goes up at the end of the street, and rents climb again (+25%)."],
				["You", "We should have stood together sooner."]])
		return
	if mo >= 239 and not done("finale"):
		mark("finale")
		_finale(m)
		return


## Neighbours join the union as you win them over (one per month, with a line).
static func _check_union(m) -> void:
	var S = st()
	if not done("landlord"):
		return
	for mem in MEMBERS:
		if S.union.has(mem[0]):
			continue
		var ok = false
		match mem[2]:
			"quest": ok = int(Game.s.get("quests", {}).get(mem[0], 0)) >= 3
			"rep": ok = Game.s.rep >= 60
			"vend": ok = Game.s.vends.size() >= 2
			"club": ok = Game.s.club.owned
		if ok:
			S.union.append(mem[0])
			Game.say(Settings.T("%s joins the Canal Traders Union (%d/%d). Your rent comes down a little.") % [mem[1], union_size(), UNION_TARGET])
			return


static func _choice(m, title: String, text: String, opts: Array) -> void:
	m.popup(title, func(v):
		v.add_child(m.label(text, 17))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		for o in opts:
			row.add_child(m.btn(o[0], func():
				m.close_popup()
				o[1].call()))
		v.add_child(row))


## Press Mom's album: costs money, then months of buzz bring in crowds.
static func press_cost() -> float:
	return roundf(8000.0 * Game.K() / 100.0) * 100.0


static func press(m) -> void:
	var S = st()
	var c = press_cost()
	if int(S.tape) < 4 or S.pressed or Game.s.cash < c:
		return
	Game.s.cash -= c
	S.pressed = true
	S.hype = 6
	Game.s.rep = minf(100.0, Game.s.rep + 10)
	m.talk([["", "The first copies come off the press: MOM - KEEP THE MUSIC PLAYING. Her face on the sleeve, laughing."],
		["", "You throw a release party. The queue runs past the cheese shop and round the corner."],
		["Henk", "She'd say the bass is too loud. It's not loud enough."],
		["", "The album buzz brings crowds for six months (+10 rep)."]])


static func _sell(m, price: float) -> void:
	var S = st()
	S.sold = true
	S.ending = "sold"
	Game.s.cash += price
	m.talk([["", "You sign. Celeste's pen is very cold."],
		["", "By spring the crates are gone. Groove Records becomes a Neuro Tune Experience Hub, where people pay to stand in a room and remember records."],
		["", "You're rich. On quiet nights you put on one of Mom's tapes and wonder."],
		["", "ENDING: SOLD OUT. You can keep playing in free play."]])


static func _finale(m) -> void:
	var S = st()
	var lines = [["", "December 2089. Twenty years since you flipped the sign."]]
	if S.don:
		S.ending = "don"
		lines += [["", "The canal is quiet and safe. Everyone knows why, and nobody says it."],
			["Don Vinnie", "Twenty years, kid. Look at us. Business partners."],
			["", "Groove Records thrived under the Don's protection, and the music never stopped. But it was never quite yours again."],
			["", "ENDING: THE DON'S CANAL."]]
	elif S.vote == "won" and union_size() >= UNION_TARGET and S.pressed:
		S.ending = "coop"
		lines += [["", "The Canal Traders Union votes to turn Groove Records into a co-op: owned by the street, run by you."],
			["Oma Griet", "Your grandfather started something in New York. You finished it here."],
			["", "Mom's album plays from every shop on the canal. On the old Neuro Tune lot, the kids built a skate park."],
			["", "ENDING: THE CANAL CO-OP. The best ending."]]
	else:
		S.ending = "indie"
		lines += [["", "Groove Records is still yours, still independent, still a little dusty in the corners."],
			["You", "Okay, Mom. We kept the music playing."],
			["", "ENDING: INDEPENDENT. (For the best ending, unite the union, win the vote and press Mom's album.)"]]
	lines.append(["", "You can keep playing in free play."])
	m.talk(lines)
