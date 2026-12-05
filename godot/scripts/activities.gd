extends Node
## Pop-up activities: casino games, the Don, chess, coffeeshop, vending machines,
## romance, the houseboat menu and smoking. Uses Main's popup helpers.

const Chess := preload("res://scripts/chess.gd")
const ChessBoard := preload("res://scripts/chess_board.gd")
const CardView := preload("res://scripts/card_view.gd")
const RaceView := preload("res://scripts/race_view.gd")

var m  # Main
var G


func _ready() -> void:
	G = Game


func K() -> float:
	return G.K()


func money(v) -> String:
	return G.money(v)


func hrow(v: VBoxContainer, items: Array) -> HBoxContainer:
	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	for it in items:
		h.add_child(it)
	v.add_child(h)
	return h


# ---------- blackjack ----------
var bj = null
const RANKS := ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"]


func card() -> Dictionary:
	return {"r": RANKS.pick_random(), "s": ["S", "H", "D", "C"].pick_random()}


func hv(h: Array) -> int:
	var v = 0
	var a = 0
	for c in h:
		if c.r == "A":
			a += 1
			v += 11
		elif c.r in ["J", "Q", "K"]:
			v += 10
		else:
			v += int(c.r)
	while v > 21 and a > 0:
		v -= 10
		a -= 1
	return v


func open_blackjack() -> void:
	if bj == null:
		bj = {"st": "bet", "bet": 0, "p": [], "d": [], "msg": "The robot dealer shuffles. \"Place your bet.\""}
	m.popup("Blackjack", func(v):
		v.add_child(m.label(Settings.T("Cash %s · dealer stands on 17 · blackjack pays 3 to 2") % money(G.s.cash), 15, Color("#93a8cc")))
		if bj.p.size() > 0:
			v.add_child(m.label("Dealer" + ("" if bj.st == "play" else " (%d)" % hv(bj.d)), 15, Color("#93a8cc")))
			var cs = []
			for i in bj.d.size():
				cs.append(CardView.new("card", "" if bj.st == "play" and i == 1 else bj.d[i].r, bj.d[i].s))
			hrow(v, cs)
			v.add_child(m.label(Settings.T("You (%d) · bet %s") % [hv(bj.p), money(bj.bet)], 15, Color("#93a8cc")))
			var ps = []
			for c in bj.p:
				ps.append(CardView.new("card", c.r, c.s))
			hrow(v, ps)
		v.add_child(m.label(bj.msg, 17))
		if bj.st == "play":
			hrow(v, [m.btn("Hit", bj_act.bind("hit")), m.btn("Stand", bj_act.bind("stand")), m.btn("Double", bj_act.bind("double"), bj.p.size() != 2 or G.s.cash < bj.bet)])
		else:
			var bs = []
			for b in [10, 50, 200, 1000]:
				var amt = roundf(b * K())
				bs.append(m.btn(Settings.T("Bet %s") % money(amt), bj_act.bind("bet" + str(amt)), G.s.cash < amt))
			bs.append(m.btn("Leave table", func(): bj = null; m.close_popup()))
			hrow(v, bs))


func bj_act(p: String) -> void:
	Sfx.play("card")
	if p.begins_with("bet"):
		var b = float(p.substr(3))
		G.s.cash -= b
		bj.merge({"bet": b, "p": [card(), card()], "d": [card(), card()], "st": "play", "msg": "Hit or stand?"}, true)
		var pb = hv(bj.p) == 21
		var db = hv(bj.d) == 21
		if pb or db:
			return bj_end("bj" if pb and not db else ("push" if pb and db else "lose"))
	elif p == "hit":
		bj.p.append(card())
		if hv(bj.p) > 21:
			return bj_end("bust")
		if hv(bj.p) == 21:
			return bj_dealer()
	elif p == "double":
		G.s.cash -= bj.bet
		bj.bet *= 2
		bj.p.append(card())
		if hv(bj.p) > 21:
			return bj_end("bust")
		return bj_dealer()
	elif p == "stand":
		return bj_dealer()
	open_blackjack()


func bj_dealer() -> void:
	while hv(bj.d) < 17:
		bj.d.append(card())
	var a = hv(bj.p)
	var d = hv(bj.d)
	bj_end("win" if d > 21 or a > d else ("push" if a == d else "lose"))


func bj_end(r: String) -> void:
	bj.st = "done"
	var w = {"bj": bj.bet * 2.5, "win": bj.bet * 2.0, "push": bj.bet}.get(r, 0.0)
	G.s.cash += w
	bj.msg = {"bj": Settings.T("Blackjack! You win %s.") % money(w - bj.bet), "win": Settings.T("You win %s.") % money(w - bj.bet), "push": "Push. You get your bet back.",
		"lose": Settings.T("Dealer wins. You lose %s.") % money(bj.bet), "bust": Settings.T("Bust! You lose %s.") % money(bj.bet)}[r]
	open_blackjack()


# ---------- slots ----------
var slot = null
const SYMS := [["cherry", 30], ["lemon", 25], ["bell", 20], ["BAR", 15], ["7", 10]]
const PAY := {"cherry": 5, "lemon": 8, "bell": 12, "BAR": 25, "7": 60}


func roll() -> String:
	var r = randf() * 100
	for s in SYMS:
		r -= s[1]
		if r <= 0:
			return s[0]
	return "cherry"


func open_slots() -> void:
	if slot == null:
		slot = {"r": ["7", "7", "7"], "msg": "Pull the lever!", "spin": false}
	m.popup("Huis van Geluk slots", func(v):
		v.add_child(m.label(Settings.T("Cash %s · three of a kind pays: cherry 5x, lemon 8x, bell 12x, BAR 25x, 7 60x · any two cherries 2x") % money(G.s.cash), 15, Color("#93a8cc")))
		var rs = []
		for x in slot.r:
			rs.append(CardView.new("slot", x))
		hrow(v, rs)
		v.add_child(m.label(slot.msg, 17))
		if not slot.spin:
			var bs = []
			for b in [5, 25, 100]:
				var amt = roundf(b * K())
				bs.append(m.btn(Settings.T("Spin %s") % money(amt), spin.bind(amt), G.s.cash < amt))
			bs.append(m.btn("Walk away", func(): slot = null; m.close_popup()))
			hrow(v, bs))


func spin(b: float) -> void:
	G.s.cash -= b
	slot.spin = true
	slot.msg = "Spinning..."
	var fin = [roll(), roll(), roll()]
	for n in range(1, 13):
		await get_tree().create_timer(0.09).timeout
		Sfx.play("tick", -8, 0.9 + n * 0.04)
		if slot == null:
			return
		for i in 3:
			slot.r[i] = fin[i] if n > 5 + i * 3 else roll()
		open_slots()
	slot.spin = false
	var mult = PAY[fin[0]] if fin[0] == fin[1] and fin[1] == fin[2] else (2 if fin.count("cherry") >= 2 else 0)
	var pay = mult * b
	G.s.cash += pay
	if mult >= 25:
		G.s.flags.jackpot = 1
		m.punch(0.07); m.shake_screen(0.3)
		Sfx.play("jackpot")
	elif mult > 0:
		Sfx.play("coin")
	slot.msg = (Settings.T("JACKPOT! ") if mult >= 25 else "") + (Settings.T("You win %s!") % money(pay) if pay > 0 else Settings.T("Nothing. The machine blinks smugly."))
	open_slots()


# ---------- Texas Hold'em ----------
var pk = null
const HNAME := ["high card", "a pair", "two pair", "three of a kind", "a straight", "a flush", "a full house", "four of a kind", "a straight flush"]


func deck() -> Array:
	var d = []
	for s in ["S", "H", "D", "C"]:
		for r in range(2, 15):
			d.append({"r": r, "s": s})
	d.shuffle()
	return d


func rtxt(r: int) -> String:
	return {14: "A", 13: "K", 12: "Q", 11: "J"}.get(r, str(r))


func eval7(cards: Array) -> Array:
	var cnt = {}
	var su = {}
	for c in cards:
		cnt[c.r] = cnt.get(c.r, 0) + 1
		if not su.has(c.s):
			su[c.s] = []
		su[c.s].append(c.r)
	var s_hi = func(rs: Array) -> int:
		var u = []
		for r in rs:
			if not u.has(r):
				u.append(r)
		u.sort()
		u.reverse()
		if u.has(14):
			u.append(1)
		var run = 1
		for i in range(1, u.size()):
			if u[i] == u[i - 1] - 1:
				run += 1
				if run >= 5:
					return u[i] + 4
			else:
				run = 1
		return 0
	var fl = null
	for k in su:
		if su[k].size() >= 5:
			fl = su[k]
	if fl != null:
		var h = s_hi.call(fl)
		if h:
			return [8, h]
	var g = []
	for r in cnt:
		g.append([cnt[r], r])
	g.sort_custom(func(a, b): return a[0] > b[0] or (a[0] == b[0] and a[1] > b[1]))
	var rd = []
	for c in cards:
		rd.append(c.r)
	rd.sort()
	rd.reverse()
	var notr = func(ex: Array) -> Array: return rd.filter(func(r): return not ex.has(r))
	if g[0][0] == 4:
		return [7, g[0][1], notr.call([g[0][1]])[0]]
	if g[0][0] == 3 and g.size() > 1 and g[1][0] >= 2:
		return [6, g[0][1], g[1][1]]
	if fl != null:
		var f2 = fl.duplicate()
		f2.sort()
		f2.reverse()
		return [5] + f2.slice(0, 5)
	var st = s_hi.call(rd)
	if st:
		return [4, st]
	if g[0][0] == 3:
		return [3, g[0][1]] + notr.call([g[0][1]]).slice(0, 2)
	if g[0][0] == 2 and g.size() > 1 and g[1][0] == 2:
		return [2, g[0][1], g[1][1], notr.call([g[0][1], g[1][1]])[0]]
	if g[0][0] == 2:
		return [1, g[0][1]] + notr.call([g[0][1]]).slice(0, 3)
	return [0] + rd.slice(0, 5)


func cmp(a: Array, b: Array) -> int:
	for i in maxi(a.size(), b.size()):
		var d = (a[i] if i < a.size() else 0) - (b[i] if i < b.size() else 0)
		if d != 0:
			return d
	return 0


func strength(n: Dictionary) -> float:
	var c = n.c
	if pk.board.is_empty():
		var a = maxi(c[0].r, c[1].r)
		var d = mini(c[0].r, c[1].r)
		return 0.5 + (a - 2) / 24.0 if a == d else (a + d - 4) / 48.0 + (0.06 if c[0].s == c[1].s else 0.0)
	var e = eval7(c + pk.board)
	return clampf([0.15, 0.45, 0.62, 0.72, 0.8, 0.84, 0.9, 0.96, 0.99][e[0]] + ((e[1] - 8) / 40.0 if e[0] <= 1 else 0.0), 0, 1)


func live() -> Array:
	return pk.npcs.filter(func(n): return n.inn)


func pk_size() -> float:
	return pk.B * (2 if pk.street >= 2 else 1)


func open_poker() -> void:
	if pk == null:
		pk = {"st": "stakes", "log": ["Three wiseguys look up from their cards. \"Sit down, shopkeeper.\""], "pot": 0, "B": 0}
	m.popup("Texas Hold'em", func(v):
		v.add_child(m.label(Settings.T("Cash %s%s") % [money(G.s.cash), Settings.T(" · pot %s · bets %s / %s") % [money(pk.pot), money(pk.B), money(pk.B * 2)] if pk.B else ""], 15, Color("#93a8cc")))
		if pk.st != "stakes":
			var row = []
			for n in pk.npcs:
				var box = VBoxContainer.new()
				box.add_child(m.label(n.n if n.inn else Settings.T("%s (folded)") % n.n, 13, Color("#93a8cc")))
				var hb = HBoxContainer.new()
				for c in n.c:
					var cv = CardView.new("card", rtxt(c.r) if pk.get("reveal", false) and n.inn else "", c.s)
					cv.custom_minimum_size = Vector2(38, 52)
					hb.add_child(cv)
				box.add_child(hb)
				row.append(box)
			hrow(v, row)
			var bd = []
			for i in 5:
				if i < pk.board.size():
					bd.append(CardView.new("card", rtxt(pk.board[i].r), pk.board[i].s))
				else:
					var e = Control.new()
					e.custom_minimum_size = Vector2(52, 72)
					bd.append(e)
			v.add_child(m.label("Board", 13, Color("#93a8cc")))
			hrow(v, bd)
			v.add_child(m.label("Your hand" + (" (%s)" % HNAME[eval7(pk.me + pk.board)[0]] if pk.board.size() > 0 else ""), 13, Color("#93a8cc")))
			hrow(v, [CardView.new("card", rtxt(pk.me[0].r), pk.me[0].s), CardView.new("card", rtxt(pk.me[1].r), pk.me[1].s)])
		v.add_child(m.label("\n".join(pk.log), 14))
		if pk.st == "stakes" or pk.st == "done":
			var bs = []
			for b in [10, 50, 200]:
				var amt = roundf(b * K())
				bs.append(m.btn(("Next hand" if pk.st == "done" else "Sit down") + Settings.T(": %s stakes") % money(amt), pk_deal.bind(amt), G.s.cash < amt * 7))
			bs.append(m.btn("Leave the table", func(): pk = null; m.close_popup()))
			hrow(v, bs)
		elif pk.st == "act":
			hrow(v, [m.btn("Check", pk_act.bind("check")), m.btn("Bet " + money(pk_size()), pk_act.bind("bet"), G.s.cash < pk_size()), m.btn("Fold", pk_act.bind("fold"))])
		else:
			hrow(v, [m.btn(Settings.T("Call %s") % money(pk.to_call), pk_act.bind("call"), G.s.cash < pk.to_call), m.btn("Fold", pk_act.bind("fold"))]))


func pk_log(s: String) -> void:
	pk.log.append(s)
	if pk.log.size() > 5:
		pk.log.pop_front()


func pk_deal(b: float) -> void:
	var d = deck()
	G.s.cash -= b
	pk.merge({"B": b, "deck": d, "me": [d.pop_back(), d.pop_back()], "board": [], "pot": b * 4, "street": 0, "to_call": 0, "st": "act", "log": [], "reveal": false}, true)
	pk.npcs = []
	for n in ["Sal \"Two Cards\"", "Big Tony", "Lucky Lou"]:
		pk.npcs.append({"n": n, "c": [d.pop_back(), d.pop_back()], "inn": true})
	pk_log(Settings.T("Everyone antes %s. You're first to act.") % money(b))
	open_poker()


func pk_respond(S: float, skip = null) -> void:
	for n in live():
		if n == skip:
			continue
		if strength(n) + randf_range(-0.12, 0.12) > 0.4:
			pk.pot += S
			pk_log(Settings.T("%s calls.") % n.n)
		else:
			n.inn = false
			pk_log(Settings.T("%s folds.") % n.n)


func pk_next() -> void:
	if live().is_empty():
		return pk_win("Everyone folds to you.")
	pk.street += 1
	pk.to_call = 0
	if pk.street == 1:
		for i in 3:
			pk.board.append(pk.deck.pop_back())
		pk_log("The flop.")
	elif pk.street <= 3:
		pk.board.append(pk.deck.pop_back())
		pk_log("The turn." if pk.street == 2 else "The river.")
	else:
		return pk_show()
	pk.st = "act"
	open_poker()


func pk_win(why: String) -> void:
	G.s.cash += pk.pot
	pk_log(Settings.T("%s You win %s!") % [why, money(pk.pot)])
	pk.st = "done"
	open_poker()


func pk_show() -> void:
	var all = [{"n": "You", "c": pk.me, "me": true}]
	for n in live():
		all.append(n)
	for o in all:
		o.e = eval7(o.c + pk.board)
	var best = all[0]
	for o in all:
		if cmp(o.e, best.e) > 0:
			best = o
	var win = all.filter(func(o): return cmp(o.e, best.e) == 0)
	var share = pk.pot / win.size()
	pk.st = "done"
	pk.reveal = true
	for o in all:
		if not o.get("me", false):
			pk_log(Settings.T("%s shows %s.") % [o.n, HNAME[o.e[0]]])
	if win.any(func(o): return o.get("me", false)):
		G.s.cash += share
		pk_log(Settings.T("You win %s with %s!") % [money(share), HNAME[best.e[0]]])
	else:
		pk_log(Settings.T("%s takes the pot with %s.") % [best.n, HNAME[best.e[0]]])
	open_poker()


func pk_act(p: String) -> void:
	if p == "fold":
		pk.st = "done"
		pk_log("You fold. The wiseguys smirk.")
		return open_poker()
	var S = pk_size()
	if p == "check":
		for n in live():
			if strength(n) + randf_range(-0.12, 0.12) > 0.62:
				pk.pot += S
				pk_log(Settings.T("%s bets %s.") % [n.n, money(S)])
				pk_respond(S, n)
				pk.to_call = S
				pk.st = "call"
				return open_poker()
		pk_log("Everyone checks.")
		return pk_next()
	if p == "bet":
		G.s.cash -= S
		pk.pot += S
		pk_log(Settings.T("You bet %s.") % money(S))
		pk_respond(S)
		if live().is_empty():
			return pk_win("Everyone folds.")
		return pk_next()
	if p == "call":
		G.s.cash -= pk.to_call
		pk.pot += pk.to_call
		pk_log("You call.")
		return pk_next()


# ---------- Don Vinnie ----------
func open_boss() -> void:
	if not G.s.flags.has("met_don"):
		G.s.flags.met_don = 1
		m.talk([["Don Vinnie", "So you're the kid with the record shop. Sit. Nobody stands in my booth."],
			["You", "Thanks, Mr. Vinnie. Nice place."],
			["Don Vinnie", "If you ever need cash, I lend to friends. One percent a month. Better than those damn credit card companies, right buddy?"]], open_boss)
		return
	# every visit opens with a word from the Don in the dialogue box, then his loan book
	var owed0 = G.s.loan
	var chats = [
		[["Don Vinnie", "You run that little record shop on the canal? Nice place. Be a shame if somebody... scratched the records."], ["You", "Ha. Ha. Good one, Mr. Vinnie."]],
		[["Don Vinnie", "Sit. Relax. Nobody leaves the Huis van Geluk unhappy. Broke, sometimes. But happy."]],
		[["Don Vinnie", "My mother loved Chrome Funk. You got any Lady Hydraulic? On vinyl?"], ["You", "I'll keep an eye out."], ["Don Vinnie", "You do that. We should talk."]],
		[["Don Vinnie", "The kid's back. Sal, get my friend a drink. The good stuff, not the robot stuff."]],
		[["Don Vinnie", "You know what I like about vinyl? You can't download it. You gotta come see a guy. Respect."]],
	]
	var chat = chats.pick_random().duplicate()
	if owed0 > 0:
		chat.append(["Don Vinnie", ["Now. About that little balance of yours.", "Sal tells me you still owe. I'm sure it slipped your mind.", "We're friends. Friends pay their friends. Capisce?"].pick_random()])
	m.talk(chat, _boss_book)


## The Don's loan book: borrow or repay.
func _boss_book() -> void:
	m.popup("Don Vinnie \"The Needle\"", func(v):
		var owed = G.s.loan
		v.add_child(m.label(Settings.T("You owe the Don %s. The vig is %s a month (1%%, about 12%% a year), and Sal collects it at the end of every month. Miss it and the Don gets... creative.") % [money(owed), money(G.vig_due())] if owed > 0 else "\"Need cash? I lend to friends. One percent a month. Better than those damn credit card companies, right buddy? Sal comes by to collect.\"", 15, Color("#93a8cc")))
		var bs = []
		var cap = 60000 * K()
		for amt in [1000, 5000, 20000]:
			var a = roundf(amt * K() / 100) * 100
			bs.append(m.btn(Settings.T("Borrow %s") % money(a), func():
				G.s.cash += a
				G.s.loan += a
				G.s.loan_base = float(G.s.get("loan_base", 0.0)) + a
				G.say(Settings.T("Don Vinnie slides you %s. \"Pay me back when you can.\"") % money(a), false)
				_boss_book(), owed + a > cap))
		if owed > 0:
			var rp = minf(owed, maxf(0, G.s.cash))
			bs.append(m.btn(Settings.T("Repay %s") % money(rp), func():
				G.s.cash -= rp
				G.s.loan -= rp
				if G.s.loan <= 0:
					G.s.loan = 0.0
					G.s.loan_strikes = 0
					G.s.flags.debt_free = 1
				G.say("Paid in full. \"Pleasure doing business.\"" if G.s.loan <= 0 else Settings.T("You repay %s. The Don nods.") % money(rp), false)
				_boss_book(), rp <= 0))
		bs.append(m.btn("Back away slowly", m.close_popup))
		hrow(v, bs))


# ---------- chess ----------
const BOTS := [{}, {"n": "Pawnbot 3000", "d": 1, "st": [10, 40]}, {"n": "Rook-9", "d": 2, "st": [25, 100]}, {"n": "Grandmaster Gearhart", "d": 3, "st": [60, 250]}]
var ch = null


func open_chess(i: int) -> void:
	if i == 0:
		m.talk([["Chess bot", ["QUIET PLEASE. MOVE 4,812 IS CRITICAL.", "DO NOT TOUCH THE BOARD. I AM WINNING. PROBABLY.", "I HAVE BEEN THINKING ABOUT THIS MOVE SINCE 2061."].pick_random()]])
		return
	if ch == null or ch.i != i:
		ch = {"i": i, "bot": BOTS[i], "st": "stake", "b": [], "sel": -1, "ply": 0, "last": [], "msg": Settings.T("%s gestures at the empty stool.") % BOTS[i].n}
		m.talk([[BOTS[i].n, ["CARE FOR A GAME, HUMAN?", "SIT. LOSE GRACEFULLY. IT IS GOOD FOR YOU.", "MY LAST OPPONENT WAS A TOASTER. YOU WILL DO."].pick_random()]], open_chess.bind(i))
		return
	# mid-game, update the board in place instead of rebuilding (and re-animating) the whole popup
	if ch.st == "play" and ch.get("ui_st", "") == "play" and m.overlay != null and is_instance_valid(ch.get("bd")) and ch.bd.is_inside_tree():
		_chess_fill(ch.bd)
		ch.msg_l.text = ch.msg
		ch.bd.queue_redraw()
		return
	ch.ui_st = ch.st
	m.popup("Chess · " + ch.bot.n, func(v):
		v.add_child(m.label(Settings.T("Cash %s%s · %s") % [money(G.s.cash), Settings.T(" · stake %s, winner takes double") % money(ch.stake) if ch.has("stake") else "", ["", "easy", "medium", "hard"][ch.bot.d]], 15, Color("#93a8cc")))
		if ch.b.size() == 64:
			var top = HBoxContainer.new()
			top.alignment = BoxContainer.ALIGNMENT_CENTER
			top.add_theme_constant_override("separation", 18)
			var face = Control.new()
			face.custom_minimum_size = Vector2(120, 400)
			face.draw.connect(_chess_bot_face.bind(face))
			top.add_child(face)
			var bd = ChessBoard.new()
			_chess_fill(bd)
			bd.square.connect(chess_sq)
			top.add_child(bd)
			v.add_child(top)
			ch.bd = bd
		var ml = m.label(ch.msg, 17)
		ch.msg_l = ml
		v.add_child(ml)
		if ch.st == "play":
			hrow(v, [m.btn("Resign", chess_end.bind("resign"))])
		else:
			var bs = []
			for st in ch.bot.st:
				var a = roundf(st * K())
				bs.append(m.btn(Settings.T("Rematch for %s" if ch.st == "done" else "Play for %s") % money(a), chess_start.bind(a), G.s.cash < a))
			bs.append(m.btn("Stand up", func(): ch = null; m.close_popup()))
			hrow(v, bs)
			# or name your own stake: any amount you can cover
			var row = HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 10)
			row.add_child(m.label("Your own wager: €", 16))
			var le = LineEdit.new()
			le.placeholder_text = "any amount"
			le.custom_minimum_size = Vector2(220, 0)
			m.pad_text(le)
			row.add_child(le)
			var go = func():
				var a = roundf(float(le.text.replace(",", "").replace("€", "").strip_edges()))
				if a <= 0:
					ch.msg = "THE STAKE MUST BE MORE THAN NOTHING, HUMAN."
					ch.msg_l.text = ch.msg
				elif a > G.s.cash:
					ch.msg = Settings.T("YOU DO NOT HAVE %s. I CHECKED.") % money(a)
					ch.msg_l.text = ch.msg
				else:
					chess_start(a)
			le.text_submitted.connect(func(_t): go.call())
			row.add_child(m.btn("Play for this", go))
			v.add_child(row))


func _chess_fill(bd) -> void:
	bd.board = ch.b
	bd.sel = ch.sel
	bd.last = ch.last
	bd.targets = []
	if ch.sel >= 0:
		for mv in Chess.legal(ch.b, true):
			if mv[0] == ch.sel:
				bd.targets.append(mv[1])
	bd.check = -1
	if ch.b.size() == 64 and ch.st == "play" and Chess.in_check(ch.b, true):
		bd.check = ch.b.find("K")


## The robot opponent, drawn big beside the board: a chess bot in its own colours with blinking eyes.
func _chess_bot_face(c: Control) -> void:
	var shells = ["#7fa8c9", "#c8a040", "#c86a6a", "#9a8ac8"]
	var glows = ["#4ff3ff", "#c6ff4f", "#ffb24f", "#ff4fd8"]
	var sh = Color(shells[ch.i])
	var gl = Color(glows[ch.i])
	var dk = sh.darkened(0.4)
	var px = 6.0
	var o = Vector2(c.size.x / 2.0 - 7 * px, 90)
	var R2 = func(x, y, w, h, col): c.draw_rect(Rect2(o + Vector2(x, y) * px, Vector2(w, h) * px), col)
	var thinking = ch.st == "play" and ch.ply % 2 == 1
	R2.call(6.5, -3, 1, 3, Color("#9aa6b8")); R2.call(6, -4, 2, 1, gl)
	R2.call(1, 0, 12, 10, sh); R2.call(1, 9, 12, 1, dk)
	R2.call(2, 3, 10, 4, Color("#0a0a14"))
	var blink = fmod(Time.get_ticks_msec() / 1000.0, 3.2) < 0.12
	if not blink:
		var eo = (int(Time.get_ticks_msec() / 250) % 3) - 1 if thinking else 0
		R2.call(3 + eo, 4, 3, 2, gl); R2.call(8 + eo, 4, 3, 2, gl)
	R2.call(0, 4, 1, 3, dk); R2.call(13, 4, 1, 3, dk)
	R2.call(4, 10, 6, 1, dk)
	R2.call(0, 11, 14, 9, sh); R2.call(0, 19, 14, 1, dk); R2.call(5, 13, 4, 3, Color("#0a0a14")); R2.call(6, 14, 2, 1, gl)
	R2.call(-2, 11, 2, 7, dk); R2.call(14, 11, 2, 7, dk)
	c.draw_string(m.PIX_FONT, Vector2(0, 250), ch.bot.n, HORIZONTAL_ALIGNMENT_CENTER, c.size.x, 9, Color("#e8dcc0"))
	c.draw_string(m.PIX_FONT, Vector2(0, 268), ["", "EASY", "MEDIUM", "HARD"][ch.bot.d], HORIZONTAL_ALIGNMENT_CENTER, c.size.x, 8, gl)
	if thinking:
		c.draw_string(m.PIX_FONT, Vector2(0, 76), "...", HORIZONTAL_ALIGNMENT_CENTER, c.size.x, 12, gl)
	c.queue_redraw()


func chess_start(a: float) -> void:
	G.s.cash -= a
	ch.merge({"b": Chess.start(), "st": "play", "stake": a, "sel": -1, "ply": 0, "last": [], "msg": "You play white. Your move."}, true)
	open_chess(ch.i)


func chess_end(r: String) -> void:
	ch.st = "done"
	if r == "win":
		G.s.flags.chess_win = 1
		G.s.cash += ch.stake * 2
		G.s.rep = minf(100, G.s.rep + 2)
		ch.msg = Settings.T("CHECKMATE! You win %s. %s: \"RECALCULATING... GOOD GAME.\"") % [money(ch.stake), ch.bot.n]
	elif r == "draw":
		G.s.cash += ch.stake
		ch.msg = "Draw. You get your stake back."
	elif r == "resign":
		ch.msg = Settings.T("You resign. %s pockets %s.") % [ch.bot.n, money(ch.stake)]
	else:
		ch.msg = Settings.T("Checkmate. %s pockets %s. \"PREDICTABLE.\"") % [ch.bot.n, money(ch.stake)]
	open_chess(ch.i)


func chess_over() -> bool:
	var w = ch.ply % 2 == 0
	if Chess.legal(ch.b, w).is_empty():
		chess_end(("lose" if w else "win") if Chess.in_check(ch.b, w) else "draw")
		return true
	if ch.ply >= 160:
		chess_end("draw")
		return true
	return false


func chess_sq(q: int) -> void:
	if ch == null or ch.st != "play" or ch.ply % 2 != 0:
		return
	if ch.sel >= 0:
		for mv in Chess.legal(ch.b, true):
			if mv[0] == ch.sel and mv[1] == q:
				ch.b = Chess.apply(ch.b, mv)
				ch.sel = -1
				ch.ply += 1
				ch.last = mv
				if chess_over():
					return
				ch.msg = Settings.T("%s is thinking...") % ch.bot.n
				open_chess(ch.i)
				await get_tree().create_timer(0.35).timeout
				if ch == null or ch.st != "play":
					return
				var bm = Chess.bot_move(ch.b, ch.bot.d)
				ch.b = Chess.apply(ch.b, bm)
				ch.last = bm
				ch.ply += 1
				if chess_over():
					return
				ch.msg = "Check! Your move." if Chess.in_check(ch.b, true) else "Your move."
				open_chess(ch.i)
				return
	ch.sel = q if Chess.own(ch.b[q], true) else -1
	open_chess(ch.i)


# ---------- coffeeshop, vending, smoking ----------
func open_coffee() -> void:
	var dk = "cofhi%d_%d" % [G.s.m, G.day_i()]
	if not G.s.done.has(dk):
		G.s.done[dk] = 1
		m.talk([["Barista", ["Welcome to the Green Canal. The usual? Or something... greener?", "Hey, record person! Your playlist made it in here, you know. People ask about it.", "Rainy day, slow Lunar Dub, strong coffee. Sit, stay a while."].pick_random()]], open_coffee)
		return
	var c = 8 * K()
	m.popup("The Green Canal", func(v):
		v.add_child(m.label(Settings.T("A cosy coffeeshop: lava lamps, slow Lunar Dub, and a menu longer than your record catalogue. You have %d joint(s).") % int(G.s.joints), 17))
		var cc = roundf(3 * K())
		hrow(v, [m.btn(Settings.T("Buy a coffee (%s)") % money(cc), func():
			G.s.cash -= cc
			m.close_popup()
			Sfx.play("clink", -6, 0.8)
			G.say("A strong canal coffee in a chunky mug. Perfect.", false)
			m.give("mug"), G.s.cash < cc)])
		hrow(v, [m.btn(Settings.T("Buy one and smoke it (%s)") % money(c), func(): buy_joint(true), G.s.cash < c),
			m.btn(Settings.T("Buy one for later (%s)") % money(c), func(): buy_joint(false), G.s.cash < c), m.btn("Leave", m.close_popup)]))


func buy_joint(now: bool) -> void:
	G.s.cash -= 8 * K()
	G.s.joints += 1
	m.close_popup()
	if now:
		smoke("joint")
	else:
		G.say("One joint, to go. Tap Smoke whenever you like.", false)


const VITEMS := [["cigs", "Pack of cigarettes", "10 cigarettes", 9], ["soda", "Neon Fizz soda", "Glows in the dark. Tastes like blue.", 2],
	["volt", "VOLT energy drink", "Walk 60% faster for 40 seconds", 4], ["snack", "Kelp crisps", "Crunchy. Salty. Probably vegan.", 3]]


func open_vend(i: int) -> void:
	var own = G.s.vends.has(str(i))
	var pr = G.vend_price(i)
	var info = G.VENDS[i]
	m.popup(("Your" if own else "Vending") + " machine · " + info[1], func(v):
		var per_day = int(G.vend_daily(i))
		if own:
			var st = G.vend_stock(i)
			v.add_child(m.label(Settings.T("It's yours! %d of %d items left inside. It sells about %d a day at %s each, and snacks are free for you.") % [st, G.VEND_CAP, per_day, money(G.VEND_PRICE * K())], 16))
			if st <= 0:
				v.add_child(m.label("It's EMPTY and earning nothing.", 16, Color("#ff8a8a")))
		else:
			v.add_child(m.label(Settings.T("It hums. For sale: %s. Sells about %d items a day at %s each; you restock it from the avondwinkel at %s an item.") % [money(pr), per_day, money(G.VEND_PRICE * K()), money(G.VEND_COST * K())], 16))
		var col = VBoxContainer.new()
		if own:
			var sup = int(G.s.get("vsupply", 0))
			var room = G.VEND_CAP - G.vend_stock(i)
			col.add_child(m.btn(Settings.T("Refill it from your stock (%d items on hand)") % sup if sup > 0 else "No stock on hand: buy cases at the avondwinkel", func():
				var n = G.refill_vend(i)
				Sfx.play("vend")
				G.say(Settings.T("You load %d items into the machine. It's %s.") % [n, "full" if G.vend_stock(i) >= G.VEND_CAP else "%d/%d" % [G.vend_stock(i), G.VEND_CAP]], false)
				open_vend(i), sup <= 0 or room <= 0))
		if not own:
			col.add_child(m.btn(Settings.T("Buy this machine (%s)") % money(pr), func():
				G.s.cash -= pr
				G.s.vends[str(i)] = 1
				G.vend_stock(i)
				G.s.vstock[str(i)] = G.VEND_CAP  # it comes fully stocked
				G.say(Settings.T("You bought the vending machine %s. It'll pay out every month.") % info[1].to_lower())
				open_vend(i), G.s.cash < pr))
		# the machine up close: click a row (or a button) and watch it drop into the tray
		var vv = VendView.new()
		vv.machine = i
		vv.prices = VITEMS.map(func(it): return "FREE" if own else money(it[3] * K()))
		vv.custom_minimum_size = Vector2(880, 495)
		var try_buy = func(row: int):
			var c = 0.0 if own else VITEMS[row][3] * K()
			if vv.busy:
				return
			if G.s.cash < c:
				vv.display = "NO $"
				return
			G.s.cash -= c
			vv.vend(row)
		vv.pick.connect(try_buy)
		vv.dropped.connect(func(row): vend_got(VITEMS[row][0]))
		v.add_child(vv)
		var grid = GridContainer.new()
		grid.columns = 2
		for k in VITEMS.size():
			var it = VITEMS[k]
			var c = 0.0 if own else it[3] * K()
			grid.add_child(m.btn("%s (%s): %s" % [it[1], "free" if own else money(c), it[2]], try_buy.bind(k), G.s.cash < c))
		col.add_child(grid)
		col.add_child(m.btn("Walk away", m.close_popup))
		v.add_child(col))
	if m.overlay:
		m.overlay.custom_minimum_size = Vector2(940, 0)


const VendView := preload("res://scripts/vend_view.gd")


## The avondwinkel: the corner night shop where you buy cases of snacks and drinks for your
## vending machines, and can refill all of them on the spot (the owner's nephew runs them round).
func open_avond() -> void:
	m.popup("Avondwinkel Nachtwacht", func(v):
		var mine = []
		for i in G.VENDS.size():
			if G.s.vends.has(str(i)):
				mine.append(i)
		v.add_child(m.label("\"Goedenavond! Crisps, fizz, smokes, VOLT. For your machines? I do cases.\"", 17))
		var sup = int(G.s.get("vsupply", 0))
		var cc = G.vend_case_cost()
		v.add_child(m.label(Settings.T("A case of %d items costs %s (%s each); your machines sell them for %s each. You have %d items on hand.") % [G.VEND_CASE, money(cc), money(G.VEND_COST * K()), money(G.VEND_PRICE * K()), sup], 15, Color("#93a8cc")))
		if mine.is_empty():
			v.add_child(m.label("You don't own any vending machines yet. Buy one on the street first.", 15, Color("#ffd27a")))
		else:
			var lines = []
			var need = 0
			for i in mine:
				var st = G.vend_stock(i)
				need += G.VEND_CAP - st
				lines.append("%s: %d/%d%s" % [G.VENDS[i][1], st, G.VEND_CAP, "  EMPTY" if st <= 0 else ("  low" if st < G.VEND_CAP / 4 else "")])
			v.add_child(m.label("\n".join(lines), 15))
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			for n in [2, 6, 12]:
				row.add_child(m.btn(Settings.T("Buy %d cases (%s)") % [n, money(cc * n)], func():
					G.buy_vend_cases(n)
					open_avond(), G.s.cash < cc * n))
			v.add_child(row)
			# the nephew will run the stock round to every machine for a small fee
			var fee = roundf(5.0 * K() * mine.size())
			v.add_child(m.btn(Settings.T("Have the nephew refill all my machines from my stock (%s)") % money(fee), func():
				G.s.cash -= fee
				var total = 0
				for i in mine:
					total += G.refill_vend(i)
				Sfx.play("vend")
				G.say(Settings.T("The nephew pedals off with a crate on his bike. %d items loaded into your machines.") % total, false)
				open_avond(), sup <= 0 or need <= 0 or G.s.cash < fee))
		v.add_child(m.btn("Leave", m.close_popup)))


## Kept for old callers: pay and get the item straight away.
func vend_buy(id: String, c: float) -> void:
	G.s.cash -= c
	vend_got(id)
	m.close_popup()


## The item is in the tray: take it. The popup stays open so you can buy another.
func vend_got(id: String) -> void:
	Sfx.play("vend")
	match id:
		"cigs":
			G.s.cigs += 10
			G.say("Clunk. A pack of 10 cigarettes. Tap Smoke to light one.", false)
		"soda":
			G.say("Neon Fizz. Your tongue is blue now.", false)
			m.give("can")
		"volt":
			G.volt = 40.0
			G.say("VOLT! Your legs feel like they have turbo mode.", false)
			m.give("volt")
		_:
			G.say("Kelp crisps. Crunchy. Weirdly good.", false)
			m.give("snack", 20.0)


func smoke(kind := "") -> void:
	var j = int(G.s.joints)
	var c = int(G.s.cigs)
	if kind == "":
		if j > 0 and c > 0:
			m.popup("Smoke something?", func(v):
				v.add_child(m.label(Settings.T("You have %d joint(s) and %d cigarette(s).") % [j, c], 17))
				hrow(v, [m.btn("Joint", func(): m.close_popup(); smoke("joint")), m.btn("Cigarette", func(): m.close_popup(); smoke("cig")), m.btn("Never mind", m.close_popup)]))
			return
		kind = "joint" if j > 0 else "cig"
	if kind == "joint" and j > 0:
		G.s.joints -= 1
		G.high = minf(90, G.high + 45)
		G.say(["You spark up. The neon starts to hum.", "Deep breath. The canal looks very, very blue.", "Okay. Okay. That is strong."].pick_random(), false)
	elif kind == "cig" and c > 0:
		G.s.cigs -= 1
		G.say("You light a cigarette and watch the street.", false)
	m.smoke_t = 4.0


# ---------- houseboat ----------
func open_hb() -> void:
	m.popup("Your houseboat", func(v):
		v.add_child(m.label("The Groove II bobs gently at its mooring.", 17))
		hrow(v, [m.btn("Go aboard", func(): m.close_popup(); m.enter_hboat()), m.btn("Take the wheel", func(): m.close_popup(); m.start_drive()), m.btn("Not now", m.close_popup)]))


# ---------- romance ----------
func rom(id: String) -> Dictionary:
	if not G.s.rom.has(id):
		G.s.rom[id] = {"a": 0.0, "chat": -1, "gift": -1, "date": -1}
	return G.s.rom[id]


func stage(r: Dictionary) -> int:
	return 5 if r.get("partner", false) else 4 if r.get("dating", false) else 3 if r.a >= 55 else 2 if r.a >= 35 else 1 if r.a >= 15 else 0


func char_data(id: String) -> Dictionary:
	for c in G.dialogue.characters:
		if c.id == id:
			return c
	return {}


func hearts(a: float) -> String:
	var h = ""
	for i in 10:
		h += "♥" if i < a / 10.0 else "·"
	return h


const FIRST_MEET := {
	"mira": [["Mira", "Hey, you're the record shop! I've walked past it a hundred times. Do you actually have Holowave on vinyl?"], ["You", "Come by and see. I'll pull something special."]],
	"nova": [["Nova-9", "GREETINGS. I AM NOVA-9. I AM CALCULATING THE EMOTIONAL VALUE OF ANALOG AUDIO."], ["You", "And? What did you get?"], ["Nova-9", "RESULT: UNEXPECTEDLY HIGH."]],
	"zara": [["Zara", "On my planet music is a smell. Here it is... wiggly air. I like the wiggly air."], ["You", "Wait till you hear Lunar Dub."]],
}


func open_rom(id: String) -> void:
	if FIRST_MEET.has(id) and not G.s.flags.has("met_" + id):
		G.s.flags["met_" + id] = 1
		m.talk(FIRST_MEET[id], open_rom.bind(id))
		return
	var c = char_data(id)
	var r = rom(id)
	var sg = stage(r)
	var k = K()
	var has_gift = G.s.slots.has(c.likes) and int(G.s.stock.get(c.likes, 0)) > 0
	var line = c.lines[sg].pick_random()
	if not r.get("_said", false):
		r["_said"] = true
		m.talk([[c.name, line]], open_rom.bind(id))
		return
	r.erase("_said")
	m.popup(c.name, func(v):
		v.add_child(m.label("%s · %s · %s" % [c.role, G.dialogue.stages[sg], hearts(r.a)], 14, Color("#ff4fd8")))
		var col = VBoxContainer.new()
		col.add_child(m.btn("Chat" + (" (you talked this month)" if r.chat == G.s.m else ""), rom_chat.bind(id), r.chat == G.s.m))
		col.add_child(m.btn(Settings.T("Give a record: %s%s") % [G.genre(c.likes).n, "" if has_gift else " (stock it first)"], rom_gift.bind(id, "rec"), r.gift == G.s.m or not has_gift))
		col.add_child(m.btn(Settings.T("Give flowers (%s)") % money(20 * k), rom_gift.bind(id, "flowers"), r.gift == G.s.m or G.s.cash < 20 * k))
		if sg >= 3:
			col.add_child(m.btn("Ask on a date" + (" (already this month)" if r.date == G.s.m else ""), rom_date.bind(id), r.date == G.s.m))
		if r.get("dating", false) and not r.get("partner", false) and r.a >= 95:
			col.add_child(m.btn("Ask to be partners", func():
				r.partner = true
				m.close_popup()
				G.say(Settings.T("%s says YES. You're partners now!") % c.name)))
		col.add_child(m.btn("Say goodbye", m.close_popup))
		v.add_child(col))


func bump(r: Dictionary, v: float) -> void:
	r.a = clampf(r.a + v, 0, 100)


func rom_chat(id: String) -> void:
	var c = char_data(id)
	var q = c.chats.pick_random()
	m.popup(c.name, func(v):
		v.add_child(m.label(q.q, 17))
		var col = VBoxContainer.new()
		for a in q.a:
			col.add_child(m.btn(a[0], func():
				var r = rom(id)
				r.chat = G.s.m
				var before = stage(r)
				bump(r, a[1])
				m.close_popup()
				G.say("%s: %s %s" % [c.name, a[2], "(♥+)" if a[1] > 0 else "(♥-)" if a[1] < 0 else ""], false)
				if stage(r) > before:
					G.say(Settings.T("You and %s are now: %s.") % [c.name, G.dialogue.stages[stage(r)]])))
		v.add_child(col))


func rom_gift(id: String, what: String) -> void:
	var c = char_data(id)
	var r = rom(id)
	r.gift = G.s.m
	if what == "rec":
		G.s.stock[c.likes] = int(G.s.stock[c.likes]) - 1
		bump(r, 12)
		G.say(Settings.T("%s hugs the %s record. \"How did you KNOW?\" (♥+)") % [c.name, G.genre(c.likes).n], false)
	else:
		G.s.cash -= 20 * K()
		bump(r, 6)
		G.say(Settings.T("%s smiles at the flowers. (♥+)") % c.name, false)
	m.close_popup()


func rom_date(id: String) -> void:
	G.s.flags.date = 1
	var c = char_data(id)
	var opts = [["cafe", "Coffee at the Green Canal", 30], ["casino", "A night at the Huis van Geluk", 100]]
	if G.up("hboat") > 0:
		opts.append(["boat", "A sunset cruise on your houseboat", 0])
	m.popup("A date with " + c.name, func(v):
		var col = VBoxContainer.new()
		for o in opts:
			var cost = o[2] * K()
			col.add_child(m.btn(o[1] + (" (%s)" % money(cost) if cost > 0 else ""), func():
				var r = rom(id)
				G.s.cash -= cost
				r.date = G.s.m
				bump(r, 15)
				m.close_popup()
				G.say("%s: %s (♥+)" % [c.name, c.dates[o[0]]], false)
				if not r.get("dating", false) and r.a >= 75:
					r.dating = true
					G.say(Settings.T("%s takes your hand. You're officially dating!") % c.name), G.s.cash < cost))
		col.add_child(m.btn("Maybe later", m.close_popup))
		v.add_child(col))


# ---------- Tulip Turf robo-horse racing ----------
const HORSES := ["Neon Mare", "Chrome Stallion", "Canal Comet", "Lucky Volt", "Sir Glitch", "Turbo Tulip", "Stroopwafel", "Mars Express",
	"Rusty Spur", "Quantum Hoof", "Dutch Courage", "Bit Galloper", "Midnight Diesel", "Holo Hooves", "Velvet Piston", "Kroket Kid"]
const SILKS := ["#ff4fd8", "#4ff3ff", "#c6ff4f", "#ffb24f", "#b48cff", "#ff4a4a"]
var race = null


func _new_field() -> Dictionary:
	var names = HORSES.duplicate()
	names.shuffle()
	var field = []
	var tot = 0.0
	for i in 6:
		var f = randf_range(0.2, 1.0)
		field.append({"n": names[i], "c": SILKS[i], "form": f})
		tot += pow(2.6, f * 3.0)
	for h in field:
		# odds from each horse's chance, with the track's cut
		var p = pow(2.6, h.form * 3.0) / tot
		h.odds = maxi(1, int(roundf(0.8 / p - 1.0)))
	return {"field": field, "pick": -1, "bet": 0.0, "st": "bet", "msg": "Pick a horse, then place your bet.", "races": 0}


func open_races() -> void:
	if race == null:
		race = _new_field()
	m.popup("Tulip Turf robo-racing", func(v):
		v.add_child(m.label(Settings.T("Cash %s · six robo-horses, one winner. Better form, shorter odds. A winning bet pays its odds plus your stake back.") % money(G.s.cash), 15, Color("#93a8cc")))
		var view = RaceView.new(race.field)
		view.clip_contents = true
		if race.has("x"):
			view.set_final(race.x)
		if race.has("win"):
			view.order = [race.win]
		v.add_child(view)
		var msg = m.label(race.msg, 18, Color("#ffd27a"))
		v.add_child(msg)
		if race.st == "bet":
			var grid = GridContainer.new()
			grid.columns = 3
			grid.add_theme_constant_override("h_separation", 8)
			for i in race.field.size():
				var h = race.field[i]
				var b = m.btn("%d %s  %d/1" % [i + 1, h.n, h.odds], func(): race.pick = i; race.msg = Settings.T("You like %s at %d/1.") % [h.n, h.odds]; open_races())
				b.toggle_mode = true
				b.button_pressed = race.pick == i
				b.add_theme_color_override("font_color", Color(h.c))
				grid.add_child(b)
			v.add_child(grid)
			var bs = []
			for amt0 in [10, 50, 200]:
				var amt = roundf(amt0 * K())
				bs.append(m.btn(Settings.T("Bet %s") % money(amt), _race_go.bind(amt, view, msg), race.pick < 0 or G.s.cash < amt))
			bs.append(m.btn("Leave the track", func(): race = null; m.close_popup()))
			hrow(v, bs)
		elif race.st == "done":
			hrow(v, [m.btn("Next race", func(): race = _new_field(); open_races()), m.btn("Leave the track", func(): race = null; m.close_popup())]))


func _race_go(amt: float, view, msg: Label) -> void:
	G.s.cash -= amt
	race.bet = amt
	race.st = "run"
	var h = race.field[race.pick]
	msg.text = Settings.T("And they're off! You've got %s on %s.") % [money(amt), h.n]
	# hide the betting buttons while the race runs
	for c in view.get_parent().get_children():
		if c is GridContainer or c is HBoxContainer:
			c.visible = false
	view.call_out.connect(func(tx): if is_instance_valid(msg): msg.text = tx)
	view.done.connect(func(w): _race_end(w, view))
	view.go()
	Sfx.play("bell")


func _race_end(w: int, view) -> void:
	await get_tree().create_timer(1.6).timeout
	if race == null:
		return
	if is_instance_valid(view):
		race.x = view.x.duplicate()
	race.win = w
	var h = race.field[w]
	Sfx.play("cheer", -4)
	if w == race.pick:
		var pay = race.bet * (h.odds + 1)
		G.s.cash += pay
		m.punch(0.05)
		race.msg = Settings.T("%s WINS! You collect %s at %d/1.") % [h.n, money(pay), h.odds]
		if h.odds >= 8:
			G.s.flags.longshot = 1
			G.s.rep = minf(100, G.s.rep + 1)
			race.msg += " The whole canal heard about that longshot. +1 rep."
	else:
		race.msg = Settings.T("%s wins. Your %s fades in the stretch. Better luck next race.") % [h.n, race.field[race.pick].n]
	race.st = "done"
	open_races()
