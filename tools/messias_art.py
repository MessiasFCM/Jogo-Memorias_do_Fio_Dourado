"""Messias' pixel-art frames (24x36): short dark hair with volume, beard,
cream patterned long-sleeve shirt, black pants and white sneakers.

Front and back are symmetric, drawn as left halves and mirrored. Right is the
mirrored left view. Same layout as marcela_art (30 body rows + 6 leg rows).
"""

W, H = 24, 36

PALETTE = {
    "O": (38, 26, 22),      # outline
    "H": (40, 28, 22),      # hair dark
    "h": (66, 44, 32),      # hair mid
    "L": (98, 68, 48),      # hair light
    "S": (236, 186, 152),   # skin
    "s": (204, 150, 118),   # skin shade
    "E": (48, 30, 22),      # eyes / brows
    "W": (255, 255, 255),   # eye highlight
    "M": (168, 88, 78),     # mouth
    "D": (78, 54, 40),      # beard
    "C": (232, 224, 204),   # shirt
    "c": (196, 186, 164),   # shirt shade
    "P": (170, 160, 138),   # shirt pattern
    "K": (36, 34, 44),      # pants
    "k": (62, 60, 76),      # pants highlight
    "F": (240, 240, 240),   # sneakers
}

FRONT_HALF = [
    "........OOOO",
    "......OOHHhh",
    ".....OHhhhLL",
    ".....OHhhLhh",
    ".....OHhhhhh",
    ".....OHHhhhh",
    ".....OHSSSSS",
    ".....OHSEESS",
    "....OSOSWESS",
    "....OsOSSSSs",
    ".....ODSSSDD",
    ".....ODDSSSM",
    "......ODDDDD",
    ".......ODDDD",
    "........OOsS",
    "......OOCCsS",
    "....OOCCCCCS",
    "...OCCOCCCCc",
    "...OCcOCPCCc",
    "...OCcOCCCPc",
    "...OCcOCPCCc",
    "...OCcOCCCCc",
    "...OCcOCCPCc",
    "...OSSOCCCCc",
    "...OSsOKKKKK",
    "....OOOKKKKK",
    "......OKKKKk",
    "......OKKKKO",
    "......OKKKkO",
    "......OKKKkO",
]

BACK_HALF = [
    "........OOOO",
    "......OOHHhh",
    ".....OHhhhLL",
    ".....OHhhLhh",
    ".....OHhhhhh",
    ".....OHhhhhh",
    ".....OHhhhhh",
    ".....OHhhhhh",
    "....OSOHhhhh",
    "....OsOHhhhh",
    ".....OHHhhhh",
    "......OHHHHH",
    "......OsSSSS",
    ".......OSSSS",
    "........OOsS",
    "......OOCCCC",
    "....OOCCCCCC",
    "...OCCOCCCCC",
    "...OCcOCCPCC",
    "...OCcOCCCCC",
    "...OCcOCPCCC",
    "...OCcOCCCCC",
    "...OCcOCCCPC",
    "...OSSOCCCCC",
    "...OSsOKKKKK",
    "....OOOKKKKK",
    "......OKKKKk",
    "......OKKKKO",
    "......OKKKkO",
    "......OKKKkO",
]

LEFT = [
    "........OOOOOOO.........",
    "......OOHHhhhhHO........",
    ".....OHhhhLLhhhHO.......",
    ".....OHhhLhhLhhhHO......",
    ".....OhhhhhhhhhhHO......",
    "....OHhhhhhhhhhhHO......",
    "....OSSShhhhhhhhHO......",
    "....OSEEShhhhhhhHO......",
    "...OSSWESSSOsOhhHO......",
    "..OSSSSSSSSOSsOhHO......",
    "...OSSSSSSSSOOhhO.......",
    "...ODDDSSSSSSDhHO.......",
    "...OMDDSSSSSDDHO........",
    "....ODDDDDDDDDO.........",
    ".....ODDDDDsSO..........",
    "......OOOsSSO...........",
    ".....OCCCCCCCO..........",
    "....OCCCCCCCCO..........",
    "....OCCcCCCCPO..........",
    "....OCCcCPCCCO..........",
    "....OCCcCCCCPO..........",
    "....OCPcCCCCCO..........",
    "....OCCcCCPCCO..........",
    "....OCCSSCCCCO..........",
    "....OKKSsKKKKO..........",
    "....OKKKKKKKKO..........",
    ".....OKKKKKKO...........",
    ".....OKKKKKKO...........",
    ".....OKKkKKKO...........",
    "......OKKKKO............",
]

_LEGS_DOWN = [
    [
        "......OKKKkOOkKKKO......",
        "......OKKKkOOkKKKO......",
        "......OKKKkOOkKKKO......",
        "......OKKKkOOkKKKO......",
        ".....OFFFFO..OFFFFO.....",
        ".....OOOOOO..OOOOOO.....",
    ],
    [
        "......OKKKkOOkKKKO......",
        "......OKKKkOOkKKKO......",
        "......OKKKkOOkKKKO......",
        ".....OFFFFO.OkKKKO......",
        ".....OOOOOO.OFFFFO......",
        "............OOOOOO......",
    ],
]
_LEGS_DOWN.append([row[::-1] for row in _LEGS_DOWN[1]])

LEGS = {
    "down": _LEGS_DOWN,
    "up": _LEGS_DOWN,
    "left": [
        [
            "......OKKkO.............",
            "......OKKkO.............",
            "......OKKkO.............",
            "......OKKkO.............",
            ".....OFFFFO.............",
            ".....OOOOOO.............",
        ],
        [
            ".....OKKOOKKO...........",
            ".....OKKO.OKKO..........",
            "....OKKO...OKKO.........",
            "...OFFFO...OKKO.........",
            "...OOOO...OFFFFO........",
            "..........OOOOOO........",
        ],
        [
            "......OKKOKKO...........",
            "......OKKOKKO...........",
            ".....OKKO.OKKO..........",
            ".....OKKO.OFFFO.........",
            "....OFFFFO.OOOO.........",
            "....OOOOOO..............",
        ],
    ],
}


def _mirror(rows):
    return [row[::-1] for row in rows]


def _symmetric(half):
    return [row + row[::-1] for row in half]


def blink(rows):
    result = []
    for row in rows:
        if "W" in row:
            row = row.replace("W", "S").replace("E", "S")
        result.append(row)
    return result


def views():
    result = {
        "down": (_symmetric(FRONT_HALF), LEGS["down"]),
        "up": (_symmetric(BACK_HALF), LEGS["up"]),
        "left": (LEFT, LEGS["left"]),
        "right": (_mirror(LEFT), [_mirror(l) for l in LEGS["left"]]),
    }
    for name, (body, legs) in result.items():
        assert len(body) == 30, (name, len(body))
        for i, row in enumerate(body):
            assert len(row) == W, (name, i, len(row), row)
        for pose in legs:
            assert len(pose) == 6, (name, len(pose))
            for i, row in enumerate(pose):
                assert len(row) == W, (name, "legs", i, len(row), row)
    return result
