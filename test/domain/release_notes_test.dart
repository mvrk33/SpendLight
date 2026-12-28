import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/release_notes.dart';

void main() {
  List<String> read(String markdown) => [
    for (final (:kind, :text, lead: _) in ReleaseNotes.of(markdown).lines)
      switch (kind) {
        NoteKind.heading => '# $text',
        NoteKind.point => '- $text',
        NoteKind.text => text,
      },
  ];

  test('only the part about what is new, as in a real release', () {
    expect(
      read('''
A completely new look. **It is still a pre-release:** keep a backup.

## New

- **Every screen is redesigned**, in light and dark.
- **It notices things and asks:** a payment that looks
  counted twice.

### Search

All of this is worked out on your phone.

## Install it (Android 7 or later)

1. Download **`spendlight-1.1.0-arm64.apk`**.
'''),
      [
        '- Every screen is redesigned, in light and dark.',
        '- It notices things and asks: a payment that looks counted twice.',
        '# Search',
        'All of this is worked out on your phone.',
      ],
    );
  });

  test('of how words look, only what a line is about is kept', () {
    String? leadOf(String markdown) {
      final (kind: _, :text, :lead) = ReleaseNotes.of(markdown).lines.single;
      return lead == 0 ? null : text.substring(0, lead);
    }

    expect(leadOf('- **Faster entry.** What you buy'), 'Faster entry.');
    expect(leadOf('**A [link](https://a.b) here.** More'), 'A link here.');
    // Not without a full stop, not further on, not alone, not in a heading.
    for (final other in [
      '- **Search** through everything',
      '- Now **faster.** And more',
      '- **Faster entry.**',
      '## **Faster.** Entry',
      '- *Faster.* Entry',
    ]) {
      expect(leadOf(other), isNull, reason: other);
    }
  });

  test('other names of that part', () {
    for (final name in ['New in 1.2.0', "What's new", 'What is new:', 'NEW']) {
      expect(read('Hello\n## $name ##\nWords\n## Other\nMore'), ['Words']);
    }
    for (final name in ['Newest phones', 'Not new', 'Fixed']) {
      expect(read('## $name\nWords'), ['# $name', 'Words']);
    }
  });

  test('everything when that part is empty', () {
    expect(read('Hello\n\n## New\n\n## Fixed\n\n* One'), [
      'Hello',
      '# New',
      '# Fixed',
      '- One',
    ]);
  });

  test('no links, pictures, tables, code or HTML', () {
    expect(
      read('''
See [the policy](https://example.com/a) and [this][1] or <https://example.com>.
![A cat](https://example.com/cat.png)

[1]: https://example.com
Go to https://example.com/x?y=1 or www.example.com now (http://example.com)

| a | b |
|---|---|

```
rm -rf
```

<b onclick="x()">Bold</b><br>words <!-- hidden --> &amp; &lt;more&gt;
<script>alert(1)</script><details><summary>Check</summary>
22:87
</details>

---
'''),
      ['See the policy and this or .', 'Go to or now', 'Bold words & <more>'],
    );
  });

  test('signs for how words look', () {
    expect(read(r'*a* _b_ __c__ ~~d~~ `e` snake_case_name 2 * 3 * 4 \*f\*'), [
      'a b c d e snake_case_name 2 * 3 * 4 *f*',
    ]);
    expect(read('- [x] Done\n+ Next\n> Quoted'), ['- Done', '- Next Quoted']);
  });

  test('letters that would hide or turn others are dropped', () {
    expect(read('a\u202Eb\u200Bc\u0007d\uE001'), ['abcd']);
    // Emoji and Indian scripts need this one.
    expect(read('क्\u200Dष'), ['क्\u200Dष']);
  });

  test('long notes are cut between lines', () {
    final many = ReleaseNotes.of(
      [for (var i = 0; i < 40; i++) '- $i'].join('\n'),
    );
    expect(many.isCut, isTrue);
    expect(many.lines, hasLength(14));
    final short = ReleaseNotes.of('- One');
    expect(short.isCut, isFalse);

    // No heading is left alone at the end.
    final part = ReleaseNotes.of('One\n## Two\n${'word ' * 400}');
    expect(part.isCut, isTrue);
    expect(part.lines.map((line) => line.text), ['One']);

    final endless = ReleaseNotes.of('word ' * 2000).lines.single.text;
    expect(endless, endsWith('word…'));
    expect(endless.length, lessThan(1110));
  });

  test('odd notes do no harm and take no time', () {
    expect(read(''), isEmpty);
    expect(read('<!-- never closed'), ['<!-- never closed']);
    final watch = Stopwatch()..start();
    for (final part in [
      '[',
      '<',
      '*',
      '_a',
      '#',
      '> ',
      '<!--',
      '![](',
      r'\',
      '- ',
    ]) {
      ReleaseNotes.of(part * (10000 ~/ part.length));
      ReleaseNotes.of('<details>$part' * (10000 ~/ (part.length + 9)));
    }
    expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
  });
}
