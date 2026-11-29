extends RefCounted
## Tiny pixel bitmaps for symbols the default font doesn't have:
## card suits, chess pieces and slot-machine symbols.

const BM := {
	"S": ["...#...", "..###..", ".#####.", "#######", "#######", "..#.#..", ".#####."],
	"H": [".##.##.", "#######", "#######", "#######", ".#####.", "..###..", "...#..."],
	"D": ["...#...", "..###..", ".#####.", "#######", ".#####.", "..###..", "...#..."],
	"C": ["..###..", "..###..", "##.#.##", "#######", "##.#.##", "...#...", ".#####."],
	"k": ["...#...", "..###..", "...#...", ".#####.", ".#####.", "..###..", "..###..", ".#####.", "#######"],
	"q": ["#.#.#.#", "#######", ".#####.", "..###..", "..###..", "..###..", ".#####.", "#######", "#######"],
	"r": ["#.#.#.#", "#######", ".#####.", ".#####.", ".#####.", ".#####.", ".#####.", "#######", "#######"],
	"b": ["...#...", "..#.#..", "..##...", ".####..", "..###..", "..###..", ".#####.", "#######", "#######"],
	"n": ["..##...", ".####..", "##.###.", "######.", "...###.", "..####.", ".#####.", "#######", "#######"],
	"p": ["..###..", "..###..", "...#...", "..###..", "..###..", ".#####.", "#######"],
	"cherry": ["....##.", "...#...", "..#.#..", ".#...#.", "##..##.", "##..##."],
	"lemon": ["..###..", ".#####.", "#######", "#######", ".#####.", "..###.."],
	"bell": ["...#...", "..###..", ".#####.", ".#####.", "#######", "...#..."],
}
const COL := {"cherry": Color("#e0203a"), "lemon": Color("#ffe24f"), "bell": Color("#ffb24f"), "H": Color("#c8102e"), "D": Color("#c8102e"), "S": Color("#111111"), "C": Color("#111111")}


## Draws a bitmap centred at `center`, each bitmap pixel `px` units wide.
static func draw(ci: CanvasItem, name: String, center: Vector2, px: float, color = null, outline = null) -> void:
	var rows: Array = BM[name]
	var h = rows.size()
	var w = rows[0].length()
	var o = center - Vector2(w, h) * px / 2.0
	var c: Color = color if color != null else COL.get(name, Color.WHITE)
	if outline != null:
		for y in h:
			for x in w:
				if rows[y][x] == "#":
					ci.draw_rect(Rect2(o + Vector2(x, y) * px - Vector2(px, px) * 0.35, Vector2(px, px) * 1.7), outline)
	for y in h:
		for x in w:
			if rows[y][x] == "#":
				ci.draw_rect(Rect2(o + Vector2(x, y) * px, Vector2(px, px)), c)
