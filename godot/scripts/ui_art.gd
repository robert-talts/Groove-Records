extends RefCounted
## Pixel-art interface pieces generated at runtime: 9-slice frames, tab icons and the cursor.

const ICONS := {
	"stock": ["........", ".######.", ".#....#.", "########", "#.#..#.#", "#.####.#", "#......#", "########"],
	"shop": ["..####..", ".#....#.", ".#....#.", "########", "#......#", "#.####.#", "#......#", "########"],
	"staff": ["..###...", ".#####..", ".#####..", "..###...", ".#####..", "#######.", "#######.", "#######."],
	"pets": [".#...#..", "###.###.", ".#...#..", "...#....", "..###...", ".#####..", ".#####..", "..#.#..."],
	"party": ["...#....", "..###...", ".#.#.#..", "#######.", ".#.#.#..", "..###...", "...#....", "#.....#."],
	"chain": ["..####..", ".#.##.#.", "#..##..#", "########", "#..##..#", ".#.##.#.", "..####..", "........"],
	"goals": ["...#....", "...#....", "..###...", "#######.", ".#####..", "..###...", ".##.##..", "#.....#."],
	"research": ["..###...", "...#....", "...#....", "..###...", ".#####..", "#######.", "#######.", ".#####.."],
	"netcafe": ["########", "#......#", "#.####.#", "#.####.#", "#......#", "########", "...##...", ".######."],
	"label": ["..####..", ".#....#.", "#..##..#", "#.#..#.#", "#.#..#.#", "#..##..#", ".#....#.", "..####.."],
	"charts": ["......#.", "......#.", "....#.#.", "....#.#.", "..#.#.#.", "..#.#.#.", "#.#.#.#.", "########"],
	"club": ["..####..", ".#....#.", "#..##..#", "#.#..#.#", "#.#..#.#", "#..##..#", ".#....#.", "..####.."],
	"houseboat": ["........", "..####..", "..#..#..", ".######.", "########", ".######.", "#.#.#.#.", "........"],
}
const CURSOR := ["#.........", "##........", "#o#.......", "#oo#......", "#ooo#.....", "#oooo#....", "#ooooo#...", "#oooooo#..", "#ooo####..", "#o##o#....", "##..#o#...", "....#o#...", ".....#...."]


static func frame(fill: Color, border: Color, hi: Color, scale := 3) -> StyleBoxTexture:
	var n = 10
	var img = Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in n:
		for x in n:
			var edge = x == 0 or y == 0 or x == n - 1 or y == n - 1
			var corner = (x == 0 or x == n - 1) and (y == 0 or y == n - 1)
			if corner:
				continue
			if edge:
				img.set_pixel(x, y, Color.BLACK)
			elif x == 1 or y == 1 or x == n - 2 or y == n - 2:
				img.set_pixel(x, y, border)
			else:
				img.set_pixel(x, y, fill)
	for i in range(2, n - 2):
		img.set_pixel(i, 2, fill.lerp(hi, 0.35))
		img.set_pixel(2, i, fill.lerp(hi, 0.2))
		img.set_pixel(i, n - 3, fill.darkened(0.3))
	img.resize(n * scale, n * scale, Image.INTERPOLATE_NEAREST)
	var sb = StyleBoxTexture.new()
	sb.texture = ImageTexture.create_from_image(img)
	sb.set_texture_margin_all(3 * scale)
	sb.content_margin_left = 10; sb.content_margin_right = 10; sb.content_margin_top = 4; sb.content_margin_bottom = 4
	return sb


static func icon(name: String, col: Color, scale := 3) -> ImageTexture:
	var rows: Array = ICONS[name]
	var img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in 8:
		for x in 8:
			if rows[y][x] == "#":
				img.set_pixel(x, y, col)
	img.resize(8 * scale, 8 * scale, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)


static func cursor(scale := 3) -> ImageTexture:
	var h = CURSOR.size()
	var img = Image.create(10, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in h:
		for x in 10:
			var ch = CURSOR[y][x]
			if ch == "#":
				img.set_pixel(x, y, Color("#070912"))
			elif ch == "o":
				img.set_pixel(x, y, Color("#4ff3ff") if y < 5 else Color("#e8f4ff"))
	img.resize(10 * scale, h * scale, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)
