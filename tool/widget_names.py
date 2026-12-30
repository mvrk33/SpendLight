"""Writes the names of the widgets that Android shows in its own list of widgets.

The phone reads them itself, in its own language, so they have to be in files of
Android. They are the same words as on the page "Widgets" of the app: change them
in lib/l10n and run this again. A test compares the two.

Run with: python tool/widget_names.py
"""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"

# The part of the name on Android's side, and the keys of its name and of what it
# is for.
WIDGETS = {
    "today": ("today", "widgetTodayAbout"),
    "bill": ("widgetBill", "widgetBillAbout"),
    "quick_add": ("widgetQuick", "widgetQuickAbout"),
    "goals": ("goalsTitle", "widgetGoalsAbout"),
    "occasion": ("widgetOccasion", "widgetOccasionAbout"),
    "week": ("widgetWeek", "widgetWeekAbout"),
    "festivals": ("widgetFestivals", "widgetFestivalsAbout"),
    "where_it_went": ("widgetWhere", "widgetWhereAbout"),
    "split": ("widgetSplit", "widgetSplitAbout"),
    "loan": ("widgetLoan", "widgetLoanAbout"),
    "slim": ("widgetSlim", "widgetSlimAbout"),
}


def quoted(text):
    text = text.replace("&", "&amp;").replace("<", "&lt;")
    return text.replace("\\", "\\\\").replace("'", "\\'").replace('"', '\\"')


for arb in sorted((ROOT / "lib/l10n").glob("app_*.arb")):
    language = arb.stem.removeprefix("app_")
    texts = json.loads(arb.read_text(encoding="utf-8"))
    lines = [
        '<?xml version="1.0" encoding="utf-8"?>',
        "<!-- Written by tool/widget_names.py. -->",
        "<resources>",
    ]
    for name, keys in WIDGETS.items():
        for ending, key in zip(("", "_about"), keys):
            lines.append(f'    <string name="card_{name}{ending}">{quoted(texts[key])}</string>')
    lines.append("</resources>")
    folder = RES / ("values" if language == "en" else f"values-{language}")
    folder.mkdir(exist_ok=True)
    (folder / "widget_names.xml").write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
