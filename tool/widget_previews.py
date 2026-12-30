"""Puts the pictures of tool/widget_previews_test.dart where Android finds them, as
small WebP files. Needs Pillow.

Run with: python tool/widget_previews.py
"""

import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"

for file in sorted((ROOT / "build/widget_previews").glob("*/*.png")):
    language = file.parent.name
    folder = RES / ("drawable-nodpi" if language == "en" else f"drawable-{language}-nodpi")
    folder.mkdir(exist_ok=True)
    name = re.sub("([A-Z])", lambda letter: "_" + letter[1].lower(), file.stem)
    Image.open(file).save(folder / f"preview_{name}.webp", quality=55, method=6)
