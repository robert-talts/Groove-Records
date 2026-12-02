# Builds art/characters/people_sit.png from people.png: two seated frames per townsperson, in the
# same order as the sheet (32 px per character, 16 px tall).
#   frame 0: sitting back, hands resting on the armrests
#   frame 1: taking a drag: right hand raised to the mouth with a lit cigarette
# The seated pose is the front-facing standing frame with the upper body lowered 3 px and the legs
# replaced by thighs seen end-on (knees towards you); the chair front hides the rest in game.
#   python3 tools/make_sit.py art/characters/people.png art/characters/people_sit.png
import sys
from PIL import Image

SRC, OUT = sys.argv[1], sys.argv[2]
sheet = Image.open(SRC).convert('RGBA')
n = sheet.width // 64
fh = sheet.height // 4
out = Image.new('RGBA', (n * 32, fh), (0, 0, 0, 0))
A = (26, 22, 32, 255)
DROP = 3

for i in range(n):
    f = sheet.crop((i * 64, 0, i * 64 + 16, fh))  # facing down, standing still
    px = f.load()
    hand = px[3, 11] if px[3, 11][3] else (241, 194, 125, 255)
    pants = px[4, 12] if px[4, 12][3] else (58, 70, 96, 255)
    pants_s = tuple(int(v * 0.75) for v in pants[:3]) + (255,)
    sit = Image.new('RGBA', (16, fh), (0, 0, 0, 0))
    # head and torso (rows 0-11), lowered
    sit.paste(f.crop((0, 0, 16, 12)), (0, DROP))
    s = sit.load()
    # thighs end-on: one wide band of trousers with a crease down the middle and knees at the bottom
    for y in range(12 + DROP, fh):
        for x in range(3, 13):
            edge = x in (3, 12) or y == fh - 1
            s[x, y] = A if edge else (pants_s if x in (7, 8) else pants)
    out.paste(sit, (i * 32, 0))
    # frame 1: the drag. Right hand up beside the mouth, cigarette pointing out, ember lit.
    smk = sit.copy()
    m = smk.load()
    hy = 11 + DROP
    if m[12, hy][3]:
        m[12, hy] = m[11, hy] if m[11, hy][3] else A  # the resting hand leaves the armrest
    mouth = 6 + DROP
    for (x, y) in ((11, mouth), (12, mouth), (11, mouth + 1), (12, mouth + 1)):
        m[x, y] = hand
    m[13, mouth] = A
    m[13, mouth - 1] = (244, 241, 232, 255)
    m[14, mouth - 1] = (255, 138, 61, 255)
    m[12, mouth + 2] = A
    out.paste(smk, (i * 32 + 16, 0))

out.save(OUT)
print('sit frames for', n, 'characters ->', OUT)
