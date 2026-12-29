"""Cuts the fonts for the scripts of India down to what Spendlight needs.

    pip install fonttools uharfbuzz
    python tool/cut_indian.py folder-with-the-originals
    python tool/cut_indian.py folder-with-the-originals --compare lib/l10n/app_*.arb

Hindi and Marathi are done by `cut_font.py`. The originals are such as
https://fonts.google.com/specimen/Anek+Tamil, under the SIL Open Font License:
`AnekTamil[wdth,wght].ttf` or just `AnekTamil.ttf`. Together they have ten
megabytes, with a shape for every way in which letters can join. Where those are
many, this keeps the ones that are in use, found by writing them all. Rarer ones
are still shown, as a half letter beside a whole one or with its sign below.

With --compare it writes every word of the files with the original and with the
cut font, and names those that differ. Do this when texts have changed. A file is
named after its language, such as `bn.txt` with words, or `app_bn.arb`.
"""

import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

import uharfbuzz as hb
from fontTools import subset
from fontTools.designspaceLib import (
    AxisDescriptor,
    DesignSpaceDocument,
    SourceDescriptor,
)
from fontTools.ttLib import TTFont
from fontTools.varLib import build, instancer

HERE = Path(__file__).resolve().parent
FONTS = HERE.parent / "assets/fonts"
# Without other figures and fractions.
FEATURES = (
    "abvm abvs akhn blwf blwm blws ccmp cjct dist half haln init kern locl mark "
    "mkmk nukt pref pres pstf psts rkrf rphf vatu"
).split()
# Letters that stand between a joined ra and a short i in words of today: k, g,
# ch, j, hard t, d and n, t, th, d, n, f, b, m, l, v, sh, s and h.
WITH_RA_AND_I = [
    0x15, 0x17, 0x1A, 0x1C, 0x1F, 0x21, 0x23, 0x24, 0x25, 0x26, 0x28, 0x2B,
    0x2C, 0x2E, 0x32, 0x35, 0x36, 0x38, 0x39,
]
# In every one: the space, the ends of a sentence, what joins letters or keeps
# them apart, and the circle for a sign that stands alone.
COMMON = [0x20, 0x964, 0x965, 0x200C, 0x200D, 0x25CC]


@dataclass
class Script:
    start: int
    tag: str
    languages: list[str]
    # Letters of other languages and signs of old scriptures, from the start.
    rare: set[int] = field(default_factory=set)
    # Whether only the joined letters of `joined_letters.txt` are kept.
    is_cut: bool = True
    # Behind the vowel signs, where a font has them drawn together.
    marks: str = ""
    # The short i, whose bow comes in up to thirty widths, each again with every
    # mark.
    wide_sign: str = ""
    # Shapes that are drawn like another one. The originals do this at the usual
    # width, with rules that two weights cannot be joined with.
    swapped: dict[str, str] = field(default_factory=dict)
    # Names of shapes that hardly any word needs.
    hardly_used: str = "$"


SCRIPTS = {
    "Devanagari": Script(
        0x900, "dev2", ["hi", "mr"], marks="ंँ", wide_sign="ि",
        hardly_used="uni09|.*RephChandrabindu",
        rare={0x00, 0x04, 0x0C, 0x0E, 0x12, 0x29, 0x34, 0x3A, 0x3B, 0x44, 0x46,
              0x4A, *range(0x4E, 0x50), *range(0x51, 0x58), *range(0x60, 0x64),
              0x71, *range(0x73, 0x80)},
    ),
    "Bangla": Script(
        0x980, "bng2", ["bn"], marks="ঁ", swapped={"Nine.bn": "Nine_Alt.bn"},
        rare={0x00, 0x0C, 0x44, *range(0x61, 0x64), 0x70, 0x71,
              *range(0x74, 0x80)},
    ),
    "Gurmukhi": Script(0xA00, "gur2", ["pa"], is_cut=False),
    "Gujarati": Script(
        0xA80, "gjr2", ["gu"], marks="ં", wide_sign="િ",
        rare={0x0C, *range(0x60, 0x64), *range(0x72, 0x80)},
    ),
    "Tamil": Script(
        0xB80, "tml2", ["ta"], is_cut=False,
        swapped={"MatraEe.tm": "MatraEe_Unfused.tm"},
    ),
    "Telugu": Script(
        0xC00, "tel2", ["te"],
        rare={0x00, 0x04, 0x0C, 0x34, 0x3C, 0x3D, *range(0x58, 0x64),
              *range(0x70, 0x80)},
    ),
    "Kannada": Script(
        0xC80, "knd2", ["kn"],
        rare={0x00, 0x01, 0x04, 0x0C, 0x3D, *range(0x58, 0x64),
              *range(0x70, 0x80)},
    ),
    "Malayalam": Script(
        0xD00, "mlm2", ["ml"], is_cut=False,
        swapped={"matraE.mlm": "matraE2_Alt.mlm"},
    ),
}


def letters_of(script: Script, font: TTFont) -> list[int]:
    known = font.getBestCmap()
    return [
        code
        for code in (*COMMON, *range(script.start, script.start + 0x80))
        if code in known and code - script.start not in script.rare
    ]


def joined_letters() -> dict[str, list[str]]:
    found: dict[str, list[str]] = {}
    for line in (HERE / "joined_letters.txt").read_text("utf-8").splitlines():
        if line.startswith("["):
            found[line.strip("[]")] = joined = []
        elif line and not line.startswith("#"):
            joined += line.split()
    return found


class Writer:
    """Joins letters as a phone does."""

    def __init__(self, path: Path, weight: int | None = None):
        self.names = TTFont(path).getGlyphOrder()
        self.font = hb.Font(hb.Face(hb.Blob.from_file_path(str(path))))
        if weight is not None:
            self.font.set_variations({"wght": weight, "wdth": 100})

    def write(self, text: str, language: str, seen=None) -> hb.Buffer:
        buffer = hb.Buffer()
        buffer.add_str(text)
        buffer.guess_segment_properties()
        buffer.language = language
        if seen is not None:
            # Also the shapes that are only on the way to another one. Without
            # them the last one is never reached.
            def look(message: str) -> bool:
                if message.startswith("end lookup"):
                    seen.update(i.codepoint for i in buffer.glyph_infos)
                return True

            buffer.set_message_func(look)
        hb.shape(self.font, buffer)
        if seen is not None:
            seen.update(i.codepoint for i in buffer.glyph_infos)
        return buffer


def texts_of(script: Script, letters: list[int], joined: list[str]) -> list[str]:
    """Every letter with every sign, as far as people write them."""

    def between(first: int, last: int) -> list[str]:
        return [chr(c) for c in letters if first <= c - script.start <= last]

    virama, ra = chr(script.start + 0x4D), chr(script.start + 0x30)
    # As in पार्किंग.
    after_ra = [chr(script.start + place) for place in WITH_RA_AND_I]
    single = between(0x15, 0x39) + between(0x58, 0x5F)
    signs = ["", *between(0x3E, 0x4C)]
    texts = [chr(code) for code in letters]
    texts += [vowel + mark for vowel in between(0x05, 0x14) for mark in script.marks]
    for letter in single + joined:
        texts += [letter + virama + joiner for joiner in ("", "\u200c", "\u200d")]
        for sign in signs:
            is_wide = sign != "" and sign == script.wide_sign
            # Joined letters need the widest, and hardly ever a mark with it.
            marks = "" if is_wide and letter in joined else script.marks
            for end in (sign, *(sign + mark for mark in marks)):
                texts.append(letter + end)
                if not is_wide or letter in after_ra:
                    texts.append(ra + virama + letter + end)
    return texts


def cut(path: Path, script: Script, joined: list[str]) -> TTFont:
    font = TTFont(path)
    for name, other in script.swapped.items():
        for table in (font["glyf"], font["gvar"].variations, font["hmtx"].metrics):
            table[name] = table[other]
    letters = letters_of(script, font)
    options = subset.Options()
    options.layout_features = FEATURES
    options.layout_scripts = [script.tag, "DFLT"]
    options.layout_closure = not script.is_cut
    options.hinting = False
    options.notdef_outline = True
    glyphs = set()
    if script.is_cut:
        writer = Writer(path)
        shapes: set[int] = set()
        for text in texts_of(script, letters, joined):
            for language in script.languages:
                writer.write(text, language, shapes)
        names = {writer.names[shape] for shape in shapes}
        glyphs = {name for name in names if not re.match(script.hardly_used, name)}
    cutter = subset.Subsetter(options)
    cutter.populate(glyphs=glyphs, unicodes=letters)
    cutter.subset(font)
    return font


def only_two_weights(font: TTFont, target: Path) -> TTFont:
    """What is between 400 and 700 is worked out from these two."""
    plan = DesignSpaceDocument()
    axis = AxisDescriptor()
    axis.name, axis.tag = "Weight", "wght"
    axis.minimum = axis.default = 400
    axis.maximum = 700
    plan.addAxis(axis)
    part = target.with_suffix(".part")
    font.save(part)
    for weight in (400, 700):
        source = SourceDescriptor()
        source.font = instancer.instantiateVariableFont(
            TTFont(part), {"wght": weight, "wdth": 100}
        )
        if "STAT" in source.font:
            del source.font["STAT"]
        source.location = {"Weight": weight}
        source.familyName, source.styleName = target.stem, str(weight)
        plan.addSource(source)
    result = build(plan)[0]
    part.unlink()
    return result


def as_high_as_latin(font: TTFont) -> None:
    """Or a line would jump as soon as it holds both."""
    latin = TTFont(FONTS / "AnekLatin.ttf")
    assert latin["head"].unitsPerEm == font["head"].unitsPerEm
    for name in ("ascent", "descent", "lineGap"):
        setattr(font["hhea"], name, getattr(latin["hhea"], name))
    for name in ("sTypoAscender", "sTypoDescender", "sTypoLineGap", "usWinAscent", "usWinDescent"):
        setattr(font["OS/2"], name, getattr(latin["OS/2"], name))


def compare(original: Path, script: Script, target: Path, words: list[Path]) -> None:
    """Names the words that are drawn in another way than with the original."""

    class Drawing:
        def __init__(self, path: Path, weight: int):
            self.writer = Writer(path, weight)
            self.shapes: dict[int, tuple] = {}

        def shape(self, glyph: int) -> tuple:
            if glyph not in self.shapes:
                box = self.writer.font.get_glyph_extents(glyph)
                self.shapes[glyph] = (
                    (box.x_bearing, box.y_bearing, box.width, box.height)
                    if box
                    else (0, 0, 0, 0)
                )
            return self.shapes[glyph]

        def draw(self, word: str, language: str) -> list[tuple[int, ...]]:
            """Each shape: how far from the last one, how high, how large."""
            buffer = self.writer.write(word, language)
            result, x, last = [], 0, 0
            for info, place in zip(buffer.glyph_infos, buffer.glyph_positions):
                left, top, width, height = self.shape(info.codepoint)
                if width and height:
                    start = x + place.x_offset + left
                    result.append((start - last, place.y_offset + top, width, height))
                    last = start
                x += place.x_advance
            return result

    def is_same(one: list, other: list) -> bool:
        # A hundredth of the size, for what rounding moves.
        return len(one) == len(other) and all(
            abs(p - q) <= 20 for a, b in zip(one, other) for p, q in zip(a, b)
        )

    for file in words:
        language = file.stem.removeprefix("app_")
        if language not in script.languages:
            continue
        for weight in (400, 700):
            whole, small = Drawing(original, weight), Drawing(target, weight)
            own = f"[{chr(script.start)}-{chr(script.start + 0x7F)}\u200c\u200d]+"
            all_words = sorted(set(re.findall(own, file.read_text("utf-8"))))
            other = [
                word
                for word in all_words
                if not is_same(whole.draw(word, language), small.draw(word, language))
            ]
            print(f"  {language} {weight}: {len(all_words)} words, {len(other)} differ:"
                  f" {' '.join(other[:40])}")


def main(folder: str, *more: str) -> None:
    sys.stdout.reconfigure(encoding="utf-8")
    joined = joined_letters()
    words = [Path(name) for name in more if name != "--compare"]
    for name, script in SCRIPTS.items():
        original = next(Path(folder).glob(f"Anek{name}*.ttf"))
        target = FONTS / f"Anek{name}.ttf"
        # Hindi is cut by cut_font.py.
        if words and not target.exists():
            continue
        if not words:
            font = only_two_weights(cut(original, script, joined.get(name, [])), target)
            as_high_as_latin(font)
            font.save(target)
        print(f"{target.name}: {target.stat().st_size / 1024:.0f} KB")
        compare(original, script, target, words)


if __name__ == "__main__":
    main(*sys.argv[1:])
