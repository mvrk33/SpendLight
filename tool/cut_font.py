"""Cuts the app's font down to the letters and weights that Spendlight uses.

    pip install fonttools
    python tool/cut_font.py "AnekLatin[wdth,wght].ttf"

The original is https://fonts.google.com/specimen/Anek+Latin, under the SIL Open
Font License. `cut_devanagari.py` makes the one for Hindi. Notes in other scripts
are shown in the font of the phone.
"""

import sys
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

TARGET = Path(__file__).resolve().parent.parent / "assets/fonts/AnekLatin.ttf"
LETTERS = [*range(0x20, 0x7F), *range(0xA0, 0x180)]
# Dashes, quotes, dots, the minus sign and the signs of currencies.
SIGNS = [
    *range(0x2010, 0x2015), 0x2018, 0x2019, 0x201A, 0x201C, 0x201D, 0x201E,
    0x2022, 0x2026, 0x2030, 0x2032, 0x2033, 0x2039, 0x203A, 0x2212,
    *range(0x20A0, 0x20C1),
]


def main(source: str) -> None:
    font = TTFont(source)
    options = subset.Options()
    options.layout_features = ["kern", "liga", "tnum", "ccmp", "locl", "mark", "mkmk"]
    options.hinting = False
    options.notdef_outline = True
    cutter = subset.Subsetter(options)
    cutter.populate(unicodes=LETTERS + SIGNS)
    cutter.subset(font)
    font = instancer.instantiateVariableFont(
        font, {"wdth": (100, 125), "wght": (400, 700)}
    )
    font.save(TARGET)
    print(f"{TARGET.name}: {TARGET.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main(sys.argv[1])
