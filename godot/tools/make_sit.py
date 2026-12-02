# Seated frames, drawn by hand as a template and applied to every character so each keeps their
# own trousers, shoes, shirt and skin:
#   art/characters/people_sit.png      two frames per townsperson (32 px each, sheet order)
#   art/characters/shopkeeper_sit.png  the same two frames for the shopkeeper
# Frame 0: sitting, thighs towards you, hands resting on the knees.
# Frame 1: taking a drag: right arm raised, hand at the mouth with a lit cigarette.
# Head and torso are the character's own front-facing frame, lowered 2 px; the lap is redrawn.
#   python3 tools/make_sit.py
from PIL import Image

A = (26, 22, 32, 255)

# The body sinks 2 px into the seat; below the torso come the knees (thighs pointing at you,
# hands resting on them) and the shoes tucked just underneath.
#   A outline  P trousers  Q trouser shade  K knee highlight  H hand  S shoe  s shoe shine
DROP = 2
LAP = [
    "..AKHKPQQPKHKA..",
    "...ASsA..AsSA...",
]


def shade(c, f):
    return tuple(max(0, min(255, int(v * f))) for v in c[:3]) + (255,)


def seated(frame, drag):
    px = frame.load()
    skin = px[3, 11] if px[3, 11][3] else (241, 194, 125, 255)
    shirt = px[4, 11] if px[4, 11][3] else (58, 70, 96, 255)
    sleeve = px[4, 10] if px[4, 10][3] else shirt
    pants = px[4, 12] if px[4, 12][3] else (58, 70, 96, 255)
    shoes = px[4, 15] if px[4, 15][3] else (30, 30, 36, 255)
    pal = {"A": A, "P": pants, "Q": shade(pants, 0.72), "K": shade(pants, 1.25), "H": skin,
           "S": shoes, "s": shade(shoes, 1.5) if sum(shoes[:3]) < 600 else shade(shoes, 0.8)}
    out = Image.new("RGBA", frame.size, (0, 0, 0, 0))
    out.paste(frame.crop((0, 0, 16, 12)), (0, DROP))
    o = out.load()
    bot = 11 + DROP  # the torso's last row
    # the hands leave the hips: sleeves run down towards the knees instead
    for x in (3, 12):
        if o[x, bot][3] and o[x, bot] != A:
            o[x, bot] = sleeve
    for y, row in enumerate(LAP):
        for x, ch in enumerate(row):
            if ch != ".":
                o[x, bot + 1 + y] = pal[ch]
    if drag:
        # right arm up: sleeve along the side of the body, hand at the mouth, cigarette out
        mouth = 7 + DROP
        for y in range(mouth + 1, bot):
            o[13, y] = A
            o[12, y] = sleeve
        o[12, bot] = shirt
        o[11, bot + 1] = pal["K"]
        o[12, mouth - 1] = skin; o[12, mouth] = skin; o[13, mouth] = skin
        o[13, mouth - 1] = A
        o[14, mouth - 1] = (244, 241, 232, 255)
        o[15, mouth - 1] = (255, 138, 61, 255)
        o[14, mouth] = A
    return out


def main():
    sheet = Image.open("art/characters/people.png").convert("RGBA")
    n = sheet.width // 64
    fh = sheet.height // 4
    ppl = Image.new("RGBA", (n * 32, fh), (0, 0, 0, 0))
    for i in range(n):
        f = sheet.crop((i * 64, 0, i * 64 + 16, fh))
        ppl.paste(seated(f, False), (i * 32, 0))
        ppl.paste(seated(f, True), (i * 32 + 16, 0))
    ppl.save("art/characters/people_sit.png")
    sk = Image.open("art/characters/shopkeeper.png").convert("RGBA")
    f = sk.crop((0, 0, 16, 16))
    skp = Image.new("RGBA", (32, 16), (0, 0, 0, 0))
    skp.paste(seated(f, False), (0, 0))
    skp.paste(seated(f, True), (16, 0))
    skp.save("art/characters/shopkeeper_sit.png")
    print("seated frames:", n, "townsfolk + the shopkeeper")


main()
