"""Tells Android and iOS which languages the app speaks: those in lib/l10n.

    python tool/list_languages.py

Run it after adding or removing a language. A test compares both lists.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def fill(name: str, before: str, after: str, lines: list[str]) -> None:
    file = ROOT / name
    text = file.read_text("utf-8")
    result, count = re.subn(
        f"({before}\n).*?([ \t]*{after})",
        lambda found: found[1] + "".join(f"{line}\n" for line in lines) + found[2],
        text,
        count=1,
        flags=re.DOTALL,
    )
    assert count == 1, name
    file.write_text(result, "utf-8", newline="\n")


def main() -> None:
    languages = {file.stem[4:] for file in ROOT.glob("lib/l10n/app_*.arb")}
    # English first, because it is the one that is spoken until another is chosen.
    ordered = ["en", *sorted(languages - {"en"})]
    fill(
        "android/app/src/main/res/xml/locales_config.xml",
        '<locale-config xmlns:android="[^"]*">',
        "</locale-config>",
        [f'    <locale android:name="{language}"/>' for language in ordered],
    )
    fill(
        "ios/Runner/Info.plist",
        "<key>CFBundleLocalizations</key>\n\t<array>",
        "</array>",
        [f"\t\t<string>{language}</string>" for language in ordered],
    )
    print(" ".join(ordered))


if __name__ == "__main__":
    main()
