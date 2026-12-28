"""Cuts the app's font down to the letters that Spendlight uses.

    pip install fonttools
    python tool/cut_font.py folder-with-the-originals

The originals are https://fonts.google.com/specimen/Poppins, under the SIL Open
Font License: `Poppins-Regular.ttf`, `-Medium`, `-SemiBold` and `-Bold`. The same
files have the letters for Hindi and Marathi, which become a font of their own.
`cut_indian.py` makes those for the other languages of India.
"""

import sys
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

FONTS = Path(__file__).resolve().parent.parent / "assets/fonts"
WEIGHTS = ["Regular", "Medium", "SemiBold", "Bold"]
# Dashes, quotes, dots, the minus sign and the signs of currencies.
SIGNS = [
    *range(0x2010, 0x2015), 0x2018, 0x2019, 0x201A, 0x201C, 0x201D, 0x201E,
    0x2022, 0x2026, 0x2030, 0x2032, 0x2033, 0x2039, 0x203A, 0x2212,
    *range(0x20A0, 0x20C1),
]
LATIN = [*range(0x20, 0x7F), *range(0xA0, 0x180), *SIGNS]
# With what joins letters or keeps them apart, and the circle for a lone sign.
DEVANAGARI = [
    *range(0x900, 0x980), 0x200C, 0x200D, 0x25CC, *range(0x30, 0x3A),
]


def cut(source: Path, target: Path, letters: list[int], features: list[str]) -> None:
    font = TTFont(source)
    options = subset.Options()
    options.layout_features = features
    options.hinting = False
    options.notdef_outline = True
    cutter = subset.Subsetter(options)
    cutter.populate(unicodes=letters)
    cutter.subset(font)
    font.save(target)
    print(f"{target.name}: {target.stat().st_size // 1024} KB")


def main(folder: str) -> None:
    for weight in WEIGHTS:
        source = Path(folder) / f"Poppins-{weight}.ttf"
        cut(
            source,
            FONTS / f"Poppins-{weight}.ttf",
            LATIN,
            ["kern", "liga", "ccmp", "locl", "mark", "mkmk", "tnum"],
        )
        cut(source, FONTS / f"PoppinsDevanagari-{weight}.ttf", DEVANAGARI, ["*"])


if __name__ == "__main__":
    main(sys.argv[1])
