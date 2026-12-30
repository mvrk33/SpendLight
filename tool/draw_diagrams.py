"""Draws the animated diagrams of the README and the docs, in light and dark.

    python tool/draw_diagrams.py           writes docs/images/diagrams/*.svg
    python tool/draw_diagrams.py --check   fails when one of them is not up to date

Needs nothing but Python. Each picture has to say everything while it stands still:
nothing moves for whoever asked their computer for less movement.
"""

import sys
from pathlib import Path
from xml.sax.saxutils import escape, quoteattr

OUT = Path(__file__).parent.parent / "docs" / "images" / "diagrams"

# The colours of the app, from lib/ui/palette.dart. Yellow only ever means money
# that is available.
LIGHT = dict(
    page="#F1F2FA", card="#FFFFFF", edge="#D5D9EA", ink="#15171C", soft="#474C5A",
    line="#7A8196", accent="#4455D6", tint="#E7EAFC", on="#FFFFFF", dot="#EA5A34",
    bills="#6A7086", goals="#17966B", spent="#C9431C", left="#FFCB45",
    green="#0F7A55", red="#B3263E",
)  # fmt: skip
DARK = dict(
    page="#101119", card="#1E2130", edge="#363B52", ink="#F3F4F8", soft="#B9BECD",
    line="#8A91A8", accent="#8C98F5", tint="#2A3052", on="#101119", dot="#FF8A66",
    bills="#5F667F", goals="#12805B", spent="#C2441F", left="#FFCB45",
    green="#4CC79B", red="#FF8597",
)  # fmt: skip

FONT = "system-ui,-apple-system,'Segoe UI',Roboto,'Helvetica Neue',Arial,sans-serif"


class Diagram:
    """One picture that repeats every [seconds]."""

    def __init__(self, name, width, height, seconds, title, says, begin=0):
        """It begins [begin] seconds into the first round."""
        self.begin = begin
        self.name, self.width, self.height = name, width, height
        self.seconds, self.title, self.says = seconds, title, says
        self.parts, self.over, self.tops = [], [], []
        self.css, self.count = [], 0

    # What stands still

    def add(self, text):
        self.parts.append(text)

    def rect(self, x, y, w, h, fill="card", stroke="edge", r=16, dash=False, width=1.5):
        self.add(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" '
            f'fill="{{{fill}}}" stroke="{{{stroke}}}" stroke-width="{width}"'
            + (' stroke-dasharray="6 6"' if dash else "")
            + "/>"
        )

    def text(self, x, y, text, size=17, color="ink", bold=False, at="start"):
        weight = ' font-weight="650"' if bold else ""
        self.add(
            f'<text x="{x}" y="{y}" font-size="{size}" fill="{{{color}}}"'
            f'{weight} text-anchor="{at}">{escape(text)}</text>'
        )

    def box(self, x, y, w, h, title, *lines, fill="card", at="start", size=20):
        """A box with a title and lines below it, all in the middle of its height."""
        self.rect(x, y, w, h, fill=fill)
        left = x + (w / 2 if at == "middle" else 20)
        top = y + h / 2 - (len(lines) * 23) / 2 + 7
        self.text(left, top, title, size=size, bold=True, at=at)
        for index, line in enumerate(lines):
            self.text(left, top + 24 + index * 22, line, 16, "soft", at=at)

    def arrow(self, *points, color="line", dash=False):
        path = "M" + " L".join(f"{x} {y}" for x, y in points)
        self.add(
            f'<path d="{path}" fill="none" stroke="{{{color}}}" stroke-width="2"'
            + (' stroke-dasharray="5 5"' if dash else "")
            + f' stroke-linejoin="round" marker-end="url(#{color})"/>'
        )

    def step(self, x, y, number, text="", on=()):
        """A numbered circle with words beside it. It is filled during [on]."""
        circle = f'<circle cx="{x}" cy="{y}" r="13" '
        words = f'<text x="{x}" y="{y + 5.5}" font-size="15" font-weight="650" '
        shown = f'class="show" style="{self._shown(on)}"'
        self.tops += [
            circle + 'fill="{page}" stroke="{accent}" stroke-width="2"/>',
            words + f'fill="{{accent}}" text-anchor="middle">{number}</text>',
            circle + f'fill="{{accent}}" {shown}/>',
            words + f'fill="{{on}}" text-anchor="middle" {shown}>{number}</text>',
        ]
        if text:
            self.text(x + 22, y + 5.5, text, 16)

    # What moves

    def _named(self, frames, easing="linear"):
        self.count += 1
        name = f"a{self.count}"
        body = "".join(
            f"{min(100, max(0, at / self.seconds * 100)):.2f}%{{{{{what}}}}}"
            for at, what in frames
        )
        self.css.append(f"@keyframes {name}{{{{{body}}}}}")
        late = f" -{self.begin}s" if self.begin else ""
        return f"animation:{name} {self.seconds}s {easing}{late} infinite"

    def _shown(self, *spans, most=1):
        """Visible only in these times, each a start and an end."""
        frames = [(0, "opacity:0")]
        for start, end in spans:
            frames += [
                (start, "opacity:0"), (start + 0.25, f"opacity:{most}"),
                (end - 0.25, f"opacity:{most}"), (end, "opacity:0"),
            ]  # fmt: skip
        return self._named([*frames, (self.seconds, "opacity:0")])

    def glow(self, x, y, w, h, *spans, color="accent", r=16):
        self.over.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="none" '
            f'stroke="{{{color}}}" stroke-width="3.5" class="show" '
            f'style="{self._shown(*spans)}"/>'
        )

    def hop(self, start, end, *points, shape=None):
        """Something that travels along an arrow, and never over words."""
        lengths = [
            abs(a[0] - b[0]) + abs(a[1] - b[1]) for a, b in zip(points, points[1:])
        ]
        at, stops = start, [(start, points[0])]
        for length, point in zip(lengths, points[1:]):
            at += (end - start) * length / sum(lengths)
            stops.append((at, point))
        way = self._named(
            [
                (when, f"transform:translate({x}px,{y}px)")
                for when, (x, y) in [(0, points[0]), *stops, (self.seconds, points[-1])]
            ]
        )
        shape = shape or (
            '<circle r="9" fill="{dot}" stroke="{page}" stroke-width="2.5"/>'
        )
        shown = self._shown((start - 0.15, end + 0.15))
        self.over.append(
            f'<g class="show" style="{shown}"><g style="{way}">{shape}</g></g>'
        )

    def grow(self, start, end, x, content):
        """[content] is drawn out from [x] to the right, and stays until the end."""
        rest = self.seconds
        way = self._named(
            [(0, "transform:scaleX(0)"), (start, "transform:scaleX(0)"),
             (end, "transform:scaleX(1)"), (rest, "transform:scaleX(1)")],
            "ease-in-out",
        )  # fmt: skip
        self.add(f'<g style="transform-origin:{x}px 0;{way}">{content}</g>')

    def appear(self, start, content):
        way = self._named(
            [(0, "opacity:0"), (start, "opacity:0"), (start + 0.5, "opacity:1"),
             (self.seconds, "opacity:1")],
        )  # fmt: skip
        self.add(f'<g style="{way}">{content}</g>')

    def collected(self, draw):
        """What [draw] adds, to be put into something that moves."""
        before, self.parts = self.parts, []
        draw()
        made, self.parts = "".join(self.parts), before
        return made

    # The file

    def svg(self, colours):
        heads = "".join(
            f'<marker id="{c}" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" '
            f'markerHeight="7" orient="auto-start-reverse">'
            f'<path d="M0 0L10 5L0 10z" fill="{{{c}}}"/></marker>'
            for c in ("line", "accent", "green", "red")
        )
        body = (
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.width} '
            f'{self.height}" role="img" aria-labelledby="t d" '
            f"font-family={quoteattr(FONT)}>\n"
            f'<title id="t">{escape(self.title)}</title>\n'
            f'<desc id="d">{escape(self.says)}</desc>\n'
            "<style>.show{{opacity:0}}"
            + "".join(self.css)
            + "@media (prefers-reduced-motion:reduce)"
            "{{*{{animation:none!important}}}}</style>\n"
            f"<defs>{heads}</defs>\n"
            f'<rect width="{self.width}" height="{self.height}" rx="22" '
            'fill="{page}"/>\n' + "\n".join(self.parts + self.over + self.tops) + "\n</svg>\n"
        )
        return body.format(**colours)


def architecture():
    d = Diagram(
        "architecture", 760, 700, 16.5, "How Spendlight is built",
        "An expense goes from the screens through state and stores into the encrypted "
        "database. The stores read the month again, the money rules add it up, and "
        "the new amount goes back up to the screens. The internet is only used for "
        "a backup and for updates, and only after a yes.",
    )  # fmt: skip
    x, w, h = 28, 424, 86
    rows = [122, 262, 402, 542]
    d.box(x, 24, w, 60, "App: start, lock and pages", size=18, fill="tint")
    d.text(x + w + 24, 60, "lib/app stands in front of it all", 16, "soft")
    d.arrow((x + w / 2, 84), (x + w / 2, 118))
    names = [
        ("Screens", "lib/features, drawn with lib/ui"),
        ("State", "lib/state, what each screen watches"),
        ("Stores", "lib/data, the only way to the data"),
        ("Encrypted database", "SQLite, its key guarded by the phone"),
    ]
    for y, (title, line) in zip(rows, names):
        d.box(x, y, w, h, title, line)
    down, up = 70, 262
    ways = [
        (0, "Save an expense", "What is left", 1, 7),
        (1, "Write it", "The new month", 2, 6),
        (2, "Keep it", "Something changed", 3, 4),
    ]
    # Box by box, one second each, with one second on the way.
    whens = {n: (n * 1.8 - 0.8, n * 1.8 + 0.3) for n in range(1, 8)}
    whens[5] = (8.2, 11.1)
    whens[6], whens[7] = (12, 13.1), (13.8, 14.9)
    for row, go, back, n, m in ways:
        top, end = rows[row] + h, rows[row + 1]
        d.arrow((down, top + 2), (down, end - 4))
        d.arrow((up, end - 2), (up, top + 4))
        middle = (top + end) / 2
        d.step(down + 24, middle, n, go, whens[n])
        d.step(up + 24, middle, m, back, whens[m])
    rx, rw = 520, 212
    d.box(rx, 376, rw, 138, "Money rules", "lib/domain", "Plain Dart, no phone", "and no internet", fill="tint")
    d.arrow((x + w + 2, 430), (rx - 4, 430))
    d.arrow((rx - 2, 462), (x + w + 4, 462))
    d.step(486, 488, 5, on=whens[5])
    d.text(rx + rw / 2, 540, "Every total is worked out here", 14.5, "soft", at="middle")
    # Only after a yes.
    d.rect(rx, 122, rw, 226, fill="page", stroke="line", dash=True)
    d.text(rx + rw / 2, 148, "Only if you say yes", 16, bold=True, at="middle")
    d.box(rx + 14, 164, rw - 28, 76, "Google backup", "Encrypted first", size=17)
    d.box(rx + 14, 256, rw - 28, 76, "Updates", "From GitHub", size=17)
    d.arrow((x + w + 2, 414), (486, 414), (486, 235), (rx - 4, 235), dash=True)
    d.text(28, 668, "Each layer knows only the ones it needs, and a test makes sure of it.", 16, "soft")

    def lit(row, *spans):
        d.glow(x, rows[row], w, h, *spans)

    lit(0, (0.1, 1.1), (14.7, 16.3))
    lit(1, (1.9, 2.9), (12.9, 13.9))
    lit(2, (3.7, 4.7), (7.3, 8.4), (11, 12.1))
    lit(3, (5.5, 6.6))
    d.glow(rx, 376, rw, 138, (9, 10.4))
    for row, start in ((0, 1.1), (1, 2.9), (2, 4.7)):
        d.hop(start, start + 0.8, (down, rows[row] + h + 8), (down, rows[row + 1] - 10))
    for row, start in ((2, 6.5), (1, 12.1), (0, 13.9)):
        d.hop(start, start + 0.8, (up, rows[row + 1] - 10), (up, rows[row] + h + 10))
    d.hop(8.3, 9.1, (x + w + 10, 430), (rx - 12, 430))
    d.hop(10.3, 11.1, (rx - 10, 462), (x + w + 12, 462))
    return d


def money():
    d = Diagram(
        "money", 760, 400, 12, "How left to spend is worked out",
        "Money in of 60,000 rupees, less 32,000 for bills, 10,000 for goals and 9,500 "
        "already spent, leaves 8,500. With 19 days to go that is 447 a day.",
        begin=8,  # Complete at first, as an empty picture says nothing.
    )  # fmt: skip
    x, w = 28, 704
    d.text(x, 48, "Money in", 20, bold=True)
    d.text(x + w, 48, "Salary, other income, and what last month left", 16, "soft", at="end")
    d.rect(x, 62, w, 58, fill="accent", stroke="accent", r=14)
    d.text(x + w / 2, 98, "₹60,000", 22, "on", True, "middle")
    parts = [
        ("Bills", 32000, "bills", "₹32,000", "white"),
        ("Goals", 10000, "goals", "₹10,000", "white"),
        ("Spent", 9500, "spent", "₹9,500", "white"),
        ("Left", 8500, "left", "₹8,500", "black"),
    ]
    at, top = x, 160
    begin = 1.0
    for name, amount, color, money_text, ink in parts:
        wide = w * amount / 60000
        fill = "#FFFFFF" if ink == "white" else "#15171C"
        middle = at + wide / 2
        shape = (
            f'<rect x="{at + 2:.1f}" y="{top}" width="{wide - 4:.1f}" height="76" '
            f'rx="12" fill="{{{color}}}"/>'
        )
        words = "".join(
            f'<text x="{middle:.1f}" y="{y}" font-size="{size}" font-weight="650" '
            f'fill="{fill}" text-anchor="middle">{text}</text>'
            for y, size, text in ((top + 32, 17, name), (top + 57, 19, money_text))
        )
        d.grow(begin, begin + 0.9, f"{at:.1f}", shape)
        d.appear(begin + 0.6, words)
        begin += 1.3
        at += wide
    end = x + w - w * 8500 / 60000 / 2

    def day():
        d.arrow((end, top + 80), (end, 286))
        d.rect(x + 300, 290, w - 300, 78, r=14)
        d.text(x + 320, 322, "₹8,500 for the 19 days until payday", 17)
        d.text(x + 320, 350, "₹447 a day", 21, bold=True)

    d.appear(begin + 0.2, d.collected(day))
    d.text(x, 312, "Limits only warn.", 16, "soft")
    d.text(x, 335, "They never change", 16, "soft")
    d.text(x, 358, "what is left.", 16, "soft")
    return d


def month():
    d = Diagram(
        "month", 760, 430, 13, "A month in Spendlight",
        "Copy the bills, log what you spend, check your balance when you like, and "
        "when the month ends decide what happens to what is left. Then the next "
        "month starts.",
    )  # fmt: skip
    w, h = 208, 112
    tops = [(28, 40), (276, 40), (524, 40)]
    lows = [(400, 260), (152, 260)]
    texts = [
        ("Start the month", "Copy last month's", "bills in one go"),
        ("Day by day", "Add what you spend,", "tick what you paid"),
        ("Check, if you like", "Say what you have and", "see what was forgotten"),
        ("The month ends", "Something is left,", "or it was too much"),
        ("You decide", "Bring it over, give it to", "a goal, or start fresh"),
    ]
    whens = [(0.3, 2.4), (2.8, 4.9), (5.3, 7.4), (7.8, 9.9), (10.3, 12.4)]
    for index, ((x, y), text, when) in enumerate(zip(tops + lows, texts, whens)):
        d.box(x, y, w, h, *text, size=19)
        d.step(x + 18, y, index + 1, on=when)
        d.glow(x, y, w, h, when)
    d.arrow((238, 96), (272, 96))
    d.arrow((486, 96), (520, 96))
    d.arrow((628, 154), (628, 316), (612, 316))
    d.arrow((398, 316), (364, 316))
    d.arrow((150, 316), (132, 316), (132, 156))
    d.text(380, 212, "Every month again", 18, "accent", True, "middle")
    d.hop(2.2, 2.9, (244, 96), (264, 96))
    d.hop(4.7, 5.4, (492, 96), (512, 96))
    d.hop(7.2, 7.9, (628, 162), (628, 316), (620, 316))
    d.hop(9.7, 10.4, (392, 316), (372, 316))
    d.hop(12.2, 12.9, (144, 316), (132, 316), (132, 164))
    return d


def phone():
    d = Diagram(
        "phone", 760, 440, 12, "How your data is protected on the phone",
        "The app lock checks who you are. The database stays encrypted all the time, "
        "and its key is protected by Android Keystore or the iOS Keychain. When the "
        "app locks, the database closes.",
    )  # fmt: skip
    d.box(28, 40, 200, 104, "You", "PIN, fingerprint", "or face", at="middle")
    d.box(280, 40, 200, 104, "App lock", "Optional. Wrong tries", "make you wait longer", at="middle")
    d.box(532, 40, 200, 104, "Your pages", "Hidden when you", "switch apps", at="middle")
    d.arrow((230, 92), (276, 92))
    d.rect(28, 226, 704, 142, fill="page", stroke="line", dash=True)
    d.box(48, 246, 280, 80, "Key guarded by the phone", "Android Keystore, iOS Keychain", at="middle", size=17)
    d.box(432, 246, 280, 80, "Encrypted database", "Unreadable without the key", at="middle", size=17)
    d.text(380, 352, "Always encrypted, with or without an app lock", 16, "soft", at="middle")
    d.arrow((330, 286), (428, 286))
    d.arrow((380, 146), (380, 186), (188, 186), (188, 242))
    d.arrow((632, 244), (632, 148))
    d.text(380, 408, "When the app locks, the pages go and the database closes.", 17, bold=True, at="middle")
    d.step(253, 64, 1, on=(1.2, 2.2))
    d.step(284, 186, 2, on=(3.2, 4.6))
    d.step(379, 258, 3, on=(5.6, 6.8))
    d.step(660, 196, 4, on=(7.8, 9))
    d.glow(28, 40, 200, 104, (0.1, 1.3))
    d.glow(280, 40, 200, 104, (2.1, 3.3))
    d.glow(48, 246, 280, 80, (4.5, 5.7))
    d.glow(432, 246, 280, 80, (6.7, 7.9))
    d.glow(532, 40, 200, 104, (8.9, 11.5))
    d.hop(1.3, 2.1, (238, 92), (266, 92))
    d.hop(3.3, 4.5, (380, 154), (380, 186), (188, 186), (188, 232))
    d.hop(5.7, 6.7, (338, 286), (418, 286))
    d.hop(7.9, 8.9, (632, 236), (632, 158))
    return d


def backup():
    d = Diagram(
        "backup", 760, 540, 13, "How the Google backup works",
        "With a password: your data is packed and encrypted on the phone with a random "
        "key. Your backup password locks that key. Only the encrypted copies and the "
        "locked key go to Google. The password never leaves the phone.",
    )  # fmt: skip
    d.rect(24, 24, 440, 446, fill="page", stroke="line", r=20)
    d.text(44, 56, "On your phone", 18, bold=True)
    d.rect(512, 24, 224, 446, fill="page", stroke="line", dash=True, r=20)
    d.text(532, 56, "At Google", 18, bold=True)
    d.box(44, 76, 184, 78, "Your data", "Everything you enter", size=18)
    d.box(260, 76, 184, 78, "Packed", "Hides how much it is", size=18)
    d.box(260, 202, 184, 78, "Encrypted", "XChaCha20-Poly1305", size=18, fill="tint")
    d.box(44, 202, 184, 78, "Random key", "Made on the phone", size=18)
    d.box(44, 360, 184, 84, "Your password", "Never leaves", "the phone", size=18)
    d.box(260, 360, 184, 84, "The key, locked", "Argon2id slows", "down guessing", size=18, fill="tint")
    d.arrow((230, 115), (256, 115))
    d.arrow((352, 156), (352, 198))
    d.arrow((230, 241), (256, 241))
    d.arrow((230, 402), (256, 402))
    d.arrow((136, 282), (136, 322), (352, 322), (352, 356))
    d.arrow((446, 241), (534, 241))
    d.arrow((446, 402), (534, 402))
    for index in range(4):
        y = 104 + index * 56
        d.rect(538, y, 172, 46, r=12)
        lock(d, 560, y + 23)
        d.text(584, y + 29, ("Latest", "One before", "Older", "Oldest")[index], 16)
    d.rect(538, 360, 172, 84, r=12)
    lock(d, 560, 402)
    d.text(584, 408, "Locked key", 16)
    d.text(380, 508, "With a password, nobody at Google can read what is in it.", 17, bold=True, at="middle")
    d.step(380, 177, 1, on=(2.2, 3.4))
    d.step(490, 241, 2, on=(3.6, 5.8))
    d.step(244, 322, 3, on=(6.4, 8.4))
    d.step(490, 402, 4, on=(8.8, 11))
    d.glow(44, 76, 184, 78, (0.2, 1.4))
    d.glow(260, 202, 184, 78, (2.6, 4))
    d.glow(538, 104, 172, 46, (5, 6.6), color="green", r=12)
    d.glow(44, 360, 184, 84, (6.6, 8.4))
    d.glow(260, 360, 184, 84, (7.6, 9.4))
    d.glow(538, 360, 172, 84, (10.2, 12.4), color="green", r=12)
    d.hop(1.2, 1.8, (238, 115), (248, 115))
    d.hop(2.4, 3, (352, 162), (352, 190))
    sealed = (
        '<rect x="-13" y="-11" width="26" height="24" rx="6" fill="{green}"/>'
        '<path d="M-6 -11v-4a6 6 0 0 1 12 0v4" fill="none" stroke="{green}" '
        'stroke-width="3"/>'
    )
    d.hop(4, 5.2, (462, 241), (520, 241), (520, 127), shape=sealed)
    d.hop(6.6, 7.8, (136, 290), (136, 322), (352, 322), (352, 346))
    d.hop(7.4, 8, (238, 402), (248, 402))
    d.hop(9.2, 10.4, (462, 402), (522, 402), shape=sealed)
    return d


def lock(d, x, y):
    d.add(
        f'<rect x="{x - 8}" y="{y - 4}" width="16" height="13" rx="3" fill="{{green}}"/>'
        f'<path d="M{x - 5} {y - 4}v-3a5 5 0 0 1 10 0v3" fill="none" '
        f'stroke="{{green}}" stroke-width="2.4"/>'
    )


def updates():
    d = Diagram(
        "updates", 760, 470, 14, "How the app updates itself",
        "After your yes the app reads the list of versions at GitHub once a day. It "
        "downloads only when you tap, checks size and SHA-256, then the name, version "
        "and signing key, and Android asks you before anything is installed. A file "
        "that fails a check is thrown away.",
    )  # fmt: skip
    w, h = 208, 108
    top, low = 40, 214
    boxes = [
        (28, top, "You say yes", "Before that, nobody", "is asked"),
        (276, top, "Look at GitHub", "Once a day. Nothing", "about you is sent"),
        (524, top, "Download", "Only when you", "tap Update now"),
        (524, low, "Right file?", "Its size and SHA-256", "must be right"),
        (276, low, "Really Spendlight?", "Newer, and signed", "with the same key"),
        (28, low, "Android asks you", "Then it is installed,", "and your data stays"),
    ]
    whens = [(0.3 + i * 2.2, 2.3 + i * 2.2) for i in range(6)]
    for index, ((x, y, *text), when) in enumerate(zip(boxes, whens)):
        d.box(x, y, w, h, *text, size=18)
        d.step(x + 18, y, index + 1, on=when)
        d.glow(x, y, w, h, when, color="green" if index == 5 else "accent")
    d.arrow((238, 94), (272, 94))
    d.arrow((486, 94), (520, 94))
    d.arrow((628, 150), (628, 210))
    d.arrow((522, 268), (488, 268))
    d.arrow((274, 268), (240, 268))
    d.rect(276, 382, 456, 56, fill="page", stroke="red", dash=True)
    d.text(504, 416, "Anything wrong? The file is thrown away.", 17, "red", True, "middle")
    d.arrow((380, 324), (380, 378), color="red", dash=True)
    d.arrow((628, 324), (628, 378), color="red", dash=True)
    ways = [
        [(244, 94), (264, 94)], [(492, 94), (512, 94)], [(628, 156), (628, 202)],
        [(516, 268), (496, 268)], [(268, 268), (248, 268)],
    ]  # fmt: skip
    for index, way in enumerate(ways):
        d.hop(2 + index * 2.2, 2.6 + index * 2.2, *way)
    return d


def link():
    d = Diagram(
        "link", 760, 560, 19, "How Spendlight and Event Counter work together",
        "A tap on Plan the money for a trip in Event Counter hands over its name and "
        "day through one door that checks who "
        "is asking. Spendlight asks for its PIN and opens a form that is filled in, "
        "and nothing is saved until you tap Save. The other way, Event Counter sees "
        "the dates of bills, loans and goals only if you switch that on, such as the "
        "rent in 3 days, and amounts only with a second switch. Both apps are on your phone, without a server.",
    )  # fmt: skip
    # The two ways lie below each other, with Event Counter beside both.
    d.rect(28, 72, 180, 316, fill="tint")
    d.text(118, 101, "Event Counter", 18, bold=True, at="middle")
    d.rect(40, 114, 156, 104, r=12)
    d.text(54, 140, "Goa trip", 17, bold=True)
    d.text(54, 160, "12 May", 15, "soft")
    d.rect(50, 172, 136, 34, fill="accent", stroke="accent", r=17)
    d.text(118, 194, "Plan the money", 15, "on", bold=True, at="middle")
    d.text(42, 252, "It can show", 15, "soft")

    # What only comes with the switches.
    def rent():
        d.rect(40, 264, 156, 44, r=12)
        d.text(54, 292, "Rent, in 3 days", 15, bold=True)

    def spent():
        d.rect(40, 316, 156, 60, r=12)
        d.text(54, 341, "Goa trip", 15, bold=True)
        d.text(54, 362, "₹18,000 of ₹50,000", 14, "soft")

    d.appear(13, d.collected(rent))
    d.appear(15.5, d.collected(spent))
    d.text(28, 48, "Plan something for an event", 18, bold=True)
    d.box(276, 72, 208, 92, "One door", "Checks which app asks", "Name and day only", size=18)
    d.box(524, 72, 208, 92, "Your PIN first", "If you use the", "app lock", size=18)
    d.box(524, 208, 208, 76, "A form, filled in", "You add the amount", size=18)
    d.box(276, 208, 208, 76, "You tap Save", "Not before that", size=18)
    d.arrow((210, 118), (272, 118))
    d.arrow((486, 118), (520, 118))
    d.arrow((628, 166), (628, 204))
    d.arrow((522, 246), (488, 246))
    d.rect(276, 312, 456, 164, fill="page", stroke="line", dash=True)
    d.text(504, 338, "Only if you switch it on in Spendlight", 16, bold=True, at="middle")
    d.box(292, 352, 424, 50, "Dates of bills, loans and goals", size=17)
    d.box(292, 412, 424, 50, "Amounts, with a second switch", size=17)
    d.arrow((290, 377), (212, 377))
    d.arrow((290, 437), (118, 437), (118, 392), dash=True)
    d.text(380, 518, "Both apps are on your phone. There is no server in between.", 17, bold=True, at="middle")
    whens = [(0.3, 1.9), (2.7, 4.3), (5.1, 6.7), (7.5, 9.3)]
    places = [(276, 72, 92), (524, 72, 92), (524, 208, 76), (276, 208, 76)]
    d.glow(50, 172, 136, 34, (0.1, 1.2), r=17, color="dot")
    d.glow(40, 264, 156, 44, (13.1, 14.6), r=12)
    d.glow(40, 316, 156, 60, (15.6, 17.6), r=12)
    for index, ((x, y, h), (start, end)) in enumerate(zip(places, whens)):
        lit = (start + 1.1, end + 0.5)
        d.step(x + 18, y, index + 1, on=lit)
        d.glow(x, y, 208, h, lit, color="green" if index == 3 else "accent")
    d.glow(292, 352, 424, 50, (10.6, 12.6))
    d.glow(292, 412, 424, 50, (12.8, 14.8))
    d.hop(0.8, 1.5, (218, 118), (262, 118))
    d.hop(3.2, 3.8, (492, 118), (510, 118))
    d.hop(5.6, 6.2, (628, 172), (628, 194))
    d.hop(8, 8.6, (516, 246), (498, 246))
    d.hop(12.2, 13, (282, 377), (222, 377))
    d.hop(14.4, 15.6, (282, 437), (118, 437), (118, 402))
    return d


DIAGRAMS = [architecture, money, month, phone, backup, updates, link]


def main(check):
    OUT.mkdir(parents=True, exist_ok=True)
    old = []
    for make in DIAGRAMS:
        diagram = make()
        for look, colours in (("light", LIGHT), ("dark", DARK)):
            path = OUT / f"{diagram.name}-{look}.svg"
            made = diagram.svg(colours)
            if not check:
                path.write_text(made, encoding="utf-8", newline="\n")
            elif not path.exists() or path.read_text(encoding="utf-8") != made:
                old.append(path.name)
    if old:
        sys.exit(f"Not up to date, run python tool/draw_diagrams.py: {', '.join(old)}")
    print("up to date" if check else f"{len(DIAGRAMS) * 2} files in {OUT}")


if __name__ == "__main__":
    main("--check" in sys.argv)
