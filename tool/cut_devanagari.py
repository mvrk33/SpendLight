"""Cuts the font for Hindi down to what Spendlight needs.

    pip install fonttools uharfbuzz
    python tool/cut_devanagari.py "AnekDevanagari[wdth,wght].ttf"

The original is https://fonts.google.com/specimen/Anek+Devanagari, the sister of
the Latin one, under the SIL Open Font License. Its two thousand kilobytes hold a
shape for every way in which letters can join. This keeps those of Hindi and
Marathi, found by writing them all. Rarer ones are still shown, as a half letter
beside a whole one.
"""

import re
import sys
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

FONTS = Path(__file__).resolve().parent.parent / "assets/fonts"
TARGET = FONTS / "AnekDevanagari.ttf"

# Without the letters of other languages and the signs of old scriptures. The
# digits are for notes: the app itself writes 0 to 9.
RARE = {0x904, 0x90C, 0x90E, 0x912, 0x929, 0x931, 0x934, 0x93A, 0x93B, 0x944, 0x946, 0x94A}
LETTERS = [
    code
    for code in (
        0x20, *range(0x901, 0x94E), 0x950, *range(0x958, 0x960),
        *range(0x964, 0x971), 0x972, 0x200C, 0x200D, 0x25CC,
    )
    if code not in RARE
]
CONSONANTS = (
    "क ख ग घ ङ च छ ज झ ञ ट ठ ड ढ ण त थ द ध न प फ ब भ म य र ल व श ष स ह ळ "
    "क़ ख़ ग़ ज़ ड़ ढ़ फ़"
).split()
JOINED = """
क्क क्ख क्त क्ट क्य क्र क्ल क्व क्ष क्स क्श क्ष्म क्ष्य ख्य ग्ग ग्द ग्ध ग्न ग्य ग्र ग्ल
ग्व घ्न घ्र ङ्क ङ्ग च्च च्छ च्य ज्ज ज्ञ ज्य ज्र ज्व ञ्च ञ्ज ट्ट ट्ठ ट्य ट्र ठ्य ड्ड ड्ढ
ड्य ड्र ढ्य ण्ट ण्ठ ण्ड ण्ण ण्य त्क त्त त्थ त्न त्प त्म त्य त्र त्र्य त्व त्स थ्य द्ग द्घ
द्द द्ध द्न द्भ द्म द्य द्र द्व ध्य ध्र ध्व न्त न्त्र न्थ न्द न्द्र न्ध न्न न्म न्य न्र न्व
न्स न्ह प्त प्न प्प प्म प्य प्र प्ल प्स फ्र फ्ल ब्ज ब्त ब्द ब्ध ब्ब ब्य ब्र ब्ल भ्य भ्र म्न
म्प म्ब म्भ म्म म्य म्र म्ल म्ह य्य ल्क ल्ट ल्ड ल्द ल्प ल्म ल्य ल्ल ल्व ल्ह व्य व्र श्क
श्च श्न श्य श्र श्ल श्व ष्क ष्ट ष्ट्र ष्ठ ष्ण ष्प ष्म ष्य स्क स्ट स्ट्र स्त स्त्र स्थ स्न
स्प स्फ स्म स्य स्र स्व स्स ह्न ह्म ह्य ह्र ह्ल ह्व ख़्त ख़्य ज़्य ज़्द ज़्म ज़्ज़ फ़्त
फ़्ट फ़्र फ़्ल न्क न्क्र न्ट न्ड न्फ न्श प्ट प्श फ्ट ब्स म्स ल्फ ल्स श्त स्क्र स्प्र स्ल
""".split()
VOWELS = "अआइईउऊऋएऐऑओऔॲ"
VOWEL_SIGNS = ["", *"ािीुूृेैॉोौॅ"]
FEATURES = (
    "abvm abvs akhn blwf blwm blws ccmp cjct dist half haln kern locl mark mkmk "
    "nukt pref pres psts rkrf rphf vatu"
).split()
# Letters of other languages, and marks that hardly any word has together.
HARDLY_USED = re.compile("uni09|.*RephChandrabindu")


def shapes_of_words(source: str) -> set[str]:
    names = TTFont(source).getGlyphOrder()
    font = hb.Font(hb.Face(hb.Blob.from_file_path(source)))
    found = {".notdef"}

    def write(text: str) -> None:
        buffer = hb.Buffer()
        buffer.add_str(text)
        buffer.guess_segment_properties()
        hb.shape(font, buffer)
        found.update(names[info.codepoint] for info in buffer.glyph_infos)

    for code in LETTERS:
        write(chr(code))
    for vowel in VOWELS:
        for mark in "ंँ":
            write(vowel + mark)
    for letter in CONSONANTS + JOINED:
        write(letter + "्")
        write(letter + "्\u200d")
        for sign in VOWEL_SIGNS:
            # This one comes in thirty widths, each again with every mark. Joined
            # letters need the widest, and hardly ever a mark with it.
            is_plain = sign == "ि" and letter in JOINED
            for mark in ("",) if is_plain else ("", "ं", "ँ"):
                write(letter + sign + mark)
                # As in पार्किंग.
                if not is_plain and (sign != "ि" or letter in "कगजटतथमवशस"):
                    write("र्" + letter + sign + mark)
    return {name for name in found if not HARDLY_USED.match(name)}


def cut(source: str) -> TTFont:
    font = TTFont(source)
    options = subset.Options()
    options.layout_features = FEATURES
    options.layout_closure = False
    options.layout_scripts = ["dev2", "DFLT"]
    options.hinting = False
    options.notdef_outline = True
    cutter = subset.Subsetter(options)
    cutter.populate(glyphs=shapes_of_words(source), unicodes=LETTERS)
    cutter.subset(font)
    return font


def only_two_weights(font: TTFont) -> TTFont:
    """What is between 400 and 700 is worked out from these two."""
    plan = DesignSpaceDocument()
    axis = AxisDescriptor()
    axis.name, axis.tag = "Weight", "wght"
    axis.minimum = axis.default = 400
    axis.maximum = 700
    plan.addAxis(axis)
    FONTS.mkdir(parents=True, exist_ok=True)
    part = TARGET.with_suffix(".part")
    font.save(part)
    for weight in (400, 700):
        source = SourceDescriptor()
        source.font = instancer.instantiateVariableFont(
            TTFont(part), {"wght": weight, "wdth": 100}
        )
        if "STAT" in source.font:
            del source.font["STAT"]
        source.location = {"Weight": weight}
        source.familyName, source.styleName = "Anek Devanagari", str(weight)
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


def main(source: str) -> None:
    font = only_two_weights(cut(source))
    as_high_as_latin(font)
    font.save(TARGET)
    print(f"{TARGET.name}: {TARGET.stat().st_size // 1024} KB")


if __name__ == "__main__":
    main(sys.argv[1])
