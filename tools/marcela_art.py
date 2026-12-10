"""Marcela's pixel-art frames (24x36), drawn as character grids.

Front/back/left are drawn here; right is the mirrored left without the braid
(it is on her left side, hidden when she faces right).
"""

W, H = 24, 36

PALETTE = {
    "O": (43, 23, 18),      # outline
    "H": (61, 35, 22),      # hair dark
    "h": (92, 55, 33),      # hair mid
    "L": (140, 90, 54),     # hair light (wavy tips)
    "S": (232, 168, 130),   # skin
    "s": (201, 132, 102),   # skin shade
    "E": (58, 29, 18),      # eyes / brows
    "W": (255, 255, 255),   # eye highlight
    "M": (181, 82, 76),     # mouth
    "B": (240, 140, 124),   # blush
    "T": (246, 241, 234),   # white top
    "t": (207, 198, 198),   # top shade
    "K": (42, 36, 51),      # skirt
    "k": (70, 60, 82),      # skirt highlight
    "F": (74, 46, 38),      # shoes
    "n": (92, 55, 33),      # braid base (same as hair mid)
    "r": (224, 74, 60),     # braid threads
    "y": (245, 197, 66),
    "g": (91, 181, 94),
    "b": (75, 128, 216),
    "p": (234, 123, 180),
}
BRAID = set("nrygbp")

FRONT = [
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHhhhhhhhhHHO.....",
    "....OHhhhLLLLLLhhhHO....",
    "....OHhhLhhhhhhLhhHO....",
    "...OHhhhhhhHHhhhhhhHO...",
    "...OHhHhhhHSSHhhhHhHO...",
    "...OHhHhhHSSSSHhhHhHO...",
    "...OHhHhHSSSSSSHhnnHO...",
    "...OHhHHSHHSSHHSHrnHO...",
    "...OHhHSSWESSWESSnyHO...",
    "...OHhHSSEESSEESSgnHO...",
    "...OHhHSBSSSSSSBSnbHO...",
    "...OHhHsSSSSSSSSspnHO...",
    "...OHhHHsSSMMSSsHnrHO...",
    "...OHhHhHOsSSsOHhynHO...",
    "...OHhHhhHOSSOHhhngHO...",
    "...OHhHsSSTSSTSSsbnHO...",
    "..OHhHSSSTSSSSTSSnpHO...",
    "..OHhHSSTTTTTTTTSrnHO...",
    "..OHhHSSTTtTTtTTSnyHO...",
    "..OHhHSSTTTTTTTTSgnHO...",
    "..OHLHSsTtTTtTTtsnbLO...",
    "..OLhHsSTTTTTTTTSpnLO...",
    "...OLhSSKKKKKKKKSnrhO...",
    "...OLLsOKKKKKKKKOynO....",
    "....OLOKKKKKKKKKKngO....",
    ".....OKKKKKKKKKKKbnO....",
    ".....OKkkkkkkkkkknpO....",
    "......OOOOOOOOOOOOyO....",
]

BACK = [
    "........OOOOOOOO........",
    "......OOHHHHHHHHOO......",
    ".....OHHhhhhhhhhHHO.....",
    "....OHhhhLLLLLLhhhHO....",
    "....OHhhLhhhhhhLhhHO....",
    "...OHhhhhhhhhhhhhhhHO...",
    "...OHhhhhhhhhhhhhhhHO...",
    "...OHhhhhhhhhhhhhhhHO...",
    "...OHnnHhhhhhhhhhhhHO...",
    "...OHrnHhhhhhhhhhhhHO...",
    "...OHnyHhhhhhhhhhhHHO...",
    "...OHgnHhhhhhhhhhhhHO...",
    "...OHnbHhhhhhhhhhhhHO...",
    "...OHpnHhhhhhhhhhhHHO...",
    "...OHnrHhhhhhhhhhhhHO...",
    "...OHynHhhhhhhhhhhhHO...",
    "...OHngHhhhhhhhhhhHHO...",
    "...OHbnHhhhhhhhhhhhHO...",
    "..OOHnpHhhhhhhhhhhHHOO..",
    "..OSHrnHhhhhhhhhhhhHSO..",
    "..OSHnyHhhhhhhhhhhhHSO..",
    "..OSHgnHhhhhhhhhhhHHSO..",
    "..OSHnbHhhhhhhhhhhhHSO..",
    "..OsLpnhLhhhhhhhhLhLsO..",
    "...OLnrLhLhhLLhhLhLLO...",
    "...OOynOLLhLLOOLLhLLOO..",
    "....OngOKKOOKKKKOOKKO...",
    "....ObnKKKkKKKKkKKKKO...",
    "....OnpKkkkkkkkkkkKKO...",
    ".....nnOOOOOOOOOOOOO....",
]

LEFT = [
    "........OOOOOOO.........",
    "......OOHHHHHHHOO.......",
    ".....OHHhhhhhhhhHO......",
    "....OHhhLLLLLLhhhHO.....",
    "....OHhLhhhhhhLhhhHO....",
    "...OHhhhhhhhhhhhhhhO....",
    "...OHhhhhhhhhhhhhhhHO...",
    "...OHSShhhhhhhhhhhhHO...",
    "...OSSSShhhhhhhhhhhHO...",
    "..OSHHSShhhhhhhhhhhHO...",
    "..OSWESSSnnhhhhhhhhHO...",
    ".OSSEESSSrnhhhhhhhhHO...",
    "..OSSBSSSnyHhhhhhhhHO...",
    "...OSSSSSgnHhhhhhhhHO...",
    "...OMSSSSnbHhhhhhhhHO...",
    "....OSSsOpnHhhhhhhhHO...",
    ".....OSSOnrHhhhhhhhHO...",
    ".....OSSTynHhhhhhhhHO...",
    "....OSSTTngHhhhhhhhHO...",
    "....OSTTTbnHhhhhhhLHO...",
    "....OSTTtnpHhhhhhhhHO...",
    "....OSTTTrnHhLhhhhhHO...",
    "....OsTtTnyHhhhhhhhHO...",
    "....OSTTTgnHhhhhLhhLO...",
    "....OSKKKnbHhLhhhhhLO...",
    "....OKKKKpnhLhhhLLLO....",
    "....OKKkKnrOLLhLLOO.....",
    "....OKKKKKyOOOOOO.......",
    "....OkkkkkkO............",
    ".....OOOOOOO............",
]

# Legs and shoes (rows 30..35) per view and pose: stand, step A, step B.
LEGS = {
    "down": [
        [
            "........OSsO.OsSO.......",
            "........OSsO.OsSO.......",
            "........OSsO.OsSO.......",
            "........OSsO.OsSO.......",
            ".......OFFFO.OFFFO......",
            ".......OOOO...OOOO......",
        ],
        [
            "........OSsO.OsSO.......",
            "........OSsO.OsSO.......",
            "........OSsO.OsSO.......",
            ".......OFFFO.OsSO.......",
            ".......OOOO.OFFFO.......",
            "............OOOO........",
        ],
        [
            "........OSsO.OsSO.......",
            "........OSsO.OsSO.......",
            "........OSsO.OsSO.......",
            "........OSsO.OFFFO......",
            "........OFFFO.OOOO......",
            "........OOOO............",
        ],
    ],
    "up": [
        [
            "........OsSO.OSsO.......",
            "........OsSO.OSsO.......",
            "........OsSO.OSsO.......",
            "........OsSO.OSsO.......",
            "........OFFFOOFFFO......",
            "........OOOO.OOOO.......",
        ],
        [
            "........OsSO.OSsO.......",
            "........OsSO.OSsO.......",
            "........OsSO.OSsO.......",
            "........OFFFOOSsO.......",
            "........OOOOOFFFO.......",
            ".............OOOO.......",
        ],
        [
            "........OsSO.OSsO.......",
            "........OsSO.OSsO.......",
            "........OsSO.OSsO.......",
            "........OsSOOFFFO.......",
            "........OFFFOOOOO.......",
            "........OOOO............",
        ],
    ],
    "left": [
        [
            ".......OSsO.............",
            ".......OSsO.............",
            ".......OSsO.............",
            ".......OSsO.............",
            "......OFFFO.............",
            "......OOOOO.............",
        ],
        [
            "......OSsOOSsO..........",
            ".....OSsO.OSsO..........",
            ".....OSsO..OSsO.........",
            "....OFFFO..OSsO.........",
            "....OOOO..OFFFO.........",
            "..........OOOO..........",
        ],
        [
            ".......OSsSsO...........",
            ".......OSsSsO...........",
            "......OSsOOSsO..........",
            "......OSsO.OFFFO........",
            ".....OFFFO.OOOO.........",
            ".....OOOO...............",
        ],
    ],
}


def _mirror(rows):
    return [row[::-1] for row in rows]


def _hide_braid(rows):
    """Braid becomes hair, and so does the dark edge next to it (no seam)."""
    result = []
    for row in rows:
        chars = list(row)
        for x, c in enumerate(row):
            if c in BRAID:
                chars[x] = "h"
            elif c == "H" and any(0 <= x + d < W and row[x + d] in BRAID for d in (-1, 1)):
                chars[x] = "h"
        result.append("".join(chars))
    return result


def blink(rows):
    """Closed eyes: the eye row with the highlight turns to skin."""
    result = []
    for row in rows:
        if "W" in row:
            row = row.replace("W", "S").replace("E", "S")
        result.append(row)
    return result


def views():
    """Returns {view: (body_rows, [legs_stand, legs_a, legs_b])} for the 4 views."""
    result = {
        "down": (FRONT, LEGS["down"]),
        "up": (BACK, LEGS["up"]),
        "left": (LEFT, LEGS["left"]),
        "right": (_hide_braid(_mirror(LEFT)), [_mirror(l) for l in LEGS["left"]]),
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


def compose(body, legs, bob=0):
    """Full 24x36 frame: body shifted up by `bob` px over the legs."""
    grid = [["."] * W for _ in range(H)]
    # Raised body: stretch the top leg row up so no gap opens under the skirt.
    for y in range(30 - bob, 30):
        for x, c in enumerate(legs[0]):
            if c != ".":
                grid[y][x] = c
    for y, row in enumerate(legs):
        for x, c in enumerate(row):
            if c != ".":
                grid[30 + y][x] = c
    for y, row in enumerate(body):
        ty = y - bob
        for x, c in enumerate(row):
            if c != "." and 0 <= ty < H:
                grid[ty][x] = c
    return ["".join(r) for r in grid]
