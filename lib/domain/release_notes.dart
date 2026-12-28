/// What is new in a version, in plain words. Notes are written in Markdown and
/// come from outside, so only words are taken from them. Links, pictures, tables
/// and HTML are left out, and nothing in here can lead anywhere.
library;

enum NoteKind { heading, point, text }

/// The first [lead] letters of the text are what it is about, or 0.
typedef NoteLine = ({NoteKind kind, String text, int lead});

final class ReleaseNotes {
  const ReleaseNotes._(this.lines, {required this.isCut});

  /// [markdown] as GitHub gives it. Where a part is about what is new, the rest,
  /// such as how to install it, is left out.
  factory ReleaseNotes.of(String markdown) {
    final all = _read(markdown);
    final chosen = _whatIsNew(all) ?? all;
    final lines = <NoteLine>[];
    var letters = 0;
    for (final (:kind, :text, :lead, level: _) in chosen) {
      letters += text.length;
      if (lines.length == _mostLines || letters > _mostLetters) {
        // Something has to be there, also of a single endless line.
        if (lines.isEmpty) {
          lines.add((kind: kind, text: _start(text), lead: 0));
        }
        // A heading says nothing without what is below it.
        while (lines.length > 1 && lines.last.kind == NoteKind.heading) {
          lines.removeLast();
        }
        return ReleaseNotes._(lines, isCut: true);
      }
      lines.add((kind: kind, text: text, lead: lead));
    }
    return ReleaseNotes._(lines, isCut: false);
  }

  static const _mostLines = 14;
  static const _mostLetters = 1100;

  final List<NoteLine> lines;

  /// There is more than [lines].
  final bool isCut;

  static String _start(String text) {
    final start = String.fromCharCodes(text.runes.take(_mostLetters));
    final space = start.lastIndexOf(' ');
    return '${space > 0 ? start.substring(0, space) : start}…';
  }
}

/// With the level of a heading, or 0.
typedef _Line = ({NoteKind kind, String text, int lead, int level});

/// "New", "New in 1.2.0" or "What's new".
final _new = RegExp(
  r"^(?:what(?:['’]s| is) )?new(?: in .*)?:?$",
  caseSensitive: false,
);

/// Null when no part is about what is new, or when that part is empty.
List<_Line>? _whatIsNew(List<_Line> lines) {
  final start = lines.indexWhere(
    (line) => line.level > 0 && _new.hasMatch(line.text),
  );
  if (start < 0) return null;
  final level = lines[start].level;
  final part = lines
      .skip(start + 1)
      .takeWhile((line) => line.level == 0 || line.level > level)
      .toList();
  return part.isEmpty ? null : part;
}

/// Whole parts that nobody should read as words. What GitHub folds away, such as
/// checksums, is among them.
final _leftOut = RegExp(
  r'<!--[\s\S]*?-->|<(details|script|style)\b[\s\S]*?</\1>',
  caseSensitive: false,
);
final _lineBreak = RegExp(r'<br\s*/?>', caseSensitive: false);
final _tag = RegExp(r'</?[a-zA-Z][^<>]*>');

/// Letters that show nothing, or turn the order of the others around.
final _unseen = RegExp(
  r'[\u0000-\u0008\u000B-\u001F\u007F-\u009F\u00AD\u200B\u200E\u200F'
  r'\u2028-\u202E\u2060-\u206F\uE000-\uF8FF\uFEFF]',
);

final _fence = RegExp(r'^(?:```|~~~)');
final _rule = RegExp(r'^(?:[-*_=] ?){3,}$');
final _heading = RegExp(r'^(#{1,6})\s+(.+)$');
final _point = RegExp(r'^(?:[-*+]|\d{1,3}[.)])\s+(?:\[[ xX]\]\s+)?(.+)$');
final _address = RegExp(r'^\[[^\]]+\]:');

/// "**Faster entry.** What you often buy": the only way of writing that is kept.
final _lead = RegExp(r'^\*\*([^*]+\.)\*\*(?=\s)');

List<_Line> _read(String markdown) {
  final text = markdown
      .replaceAll('\r\n', '\n')
      .replaceAll('\t', ' ')
      .replaceAll(_unseen, '')
      .replaceAll(_leftOut, '')
      .replaceAll(_lineBreak, ' ')
      .replaceAll(_tag, '');
  final lines = <_Line>[];
  // What a line without a sign of its own goes on with.
  (NoteKind, StringBuffer)? open;

  void add(NoteKind kind, String words, {int level = 0}) {
    final plain = _plain(words);
    if (plain.isEmpty) return;
    final lead = kind == NoteKind.heading
        ? null
        : _lead.firstMatch(words.trimLeft())?[1];
    final start = lead == null ? '' : _plain(lead);
    lines.add((
      kind: kind,
      text: plain,
      lead: plain.startsWith(start) ? start.length : 0,
      level: level,
    ));
  }

  void close() {
    if (open case (final kind, final words)) add(kind, '$words');
    open = null;
  }

  var isCode = false;
  for (final raw in text.split('\n')) {
    var line = raw.trim();
    while (line.startsWith('>')) {
      line = line.substring(1).trimLeft();
    }
    if (_fence.hasMatch(line)) {
      close();
      isCode = !isCode;
    } else if (isCode) {
      continue;
    } else if (line.isEmpty ||
        line.startsWith('|') ||
        _rule.hasMatch(line) ||
        _address.hasMatch(line)) {
      close();
    } else if (_heading.firstMatch(line) case final heading?) {
      close();
      var words = heading[2]!;
      while (words.endsWith('#')) {
        words = words.substring(0, words.length - 1);
      }
      add(NoteKind.heading, words, level: heading[1]!.length);
    } else if (_point.firstMatch(line) case final point?) {
      close();
      open = (NoteKind.point, StringBuffer(point[1]!));
    } else if (open case (_, final words)) {
      words.write(' $line');
    } else {
      open = (NoteKind.text, StringBuffer(line));
    }
  }
  close();
  return lines;
}

final _escaped = RegExp(r'\\([!-/:-@\[-`{-~])');
final _kept = RegExp(r'[\uE000-\uE07F]');
final _picture = RegExp(r'!\[[^\[\]]*\](?:\([^()]*\)|\[[^\[\]]*\])');
final _link = RegExp(r'\[([^\[\]]*)\](?:\([^()]*\)|\[[^\[\]]*\])');
final _bareLink = RegExp(
  r'\b(?:[a-z]{2,12}://|www\.)[^\s)]+',
  caseSensitive: false,
);
final _strong = RegExp(r'\*\*|__|~~|`');
final _starred = RegExp(r'\*([^*\s][^*]*)\*');
final _underlined = RegExp(r'(?<![A-Za-z0-9])_([^_\s][^_]*)_(?![A-Za-z0-9])');
final _nothing = RegExp(r'\(\s*\)|\[\s*\]');
final _spaces = RegExp(r'\s+');

/// The words of a line without the signs for how they look.
String _plain(String words) => words
    // A sign that was meant as one, such as \*, has to come through.
    .replaceAllMapped(
      _escaped,
      (sign) => String.fromCharCode(0xE000 + sign[1]!.codeUnitAt(0)),
    )
    .replaceAll(_picture, '')
    .replaceAllMapped(_link, (link) => link[1]!)
    .replaceAll(_bareLink, '')
    .replaceAll(_strong, '')
    .replaceAllMapped(_starred, (part) => part[1]!)
    .replaceAllMapped(_underlined, (part) => part[1]!)
    .replaceAll(_nothing, '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&')
    .replaceAllMapped(
      _kept,
      (sign) => String.fromCharCode(sign[0]!.codeUnitAt(0) - 0xE000),
    )
    .replaceAll(_spaces, ' ')
    .trim();
