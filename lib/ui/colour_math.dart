/// Colours by how light they look, which is what decides whether they can be
/// read. OKLCH, by Björn Ottosson: https://bottosson.github.io/posts/oklab/
library;

import 'dart:math' as math;
import 'dart:ui' show Color;

typedef Oklch = ({double l, double c, double h});

double _toLinear(double v) =>
    v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();

double _fromLinear(double v) =>
    v <= 0.0031308 ? v * 12.92 : 1.055 * math.pow(v, 1 / 2.4) - 0.055;

double _luminance(Color c) =>
    0.2126 * _toLinear(c.r) + 0.7152 * _toLinear(c.g) + 0.0722 * _toLinear(c.b);

/// How well one colour stands out from another, from 1 to 21, as WCAG defines
/// it.
double contrast(Color a, Color b) {
  final (x, y) = (_luminance(a), _luminance(b));
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

({double l, double a, double b}) _toOklab(Color color) {
  final r = _toLinear(color.r);
  final g = _toLinear(color.g);
  final b = _toLinear(color.b);
  double root(double v) => math.pow(math.max(v, 0), 1 / 3).toDouble();
  final l = root(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = root(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = root(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

Oklch toOklch(Color color) {
  final lab = _toOklab(color);
  final h = math.atan2(lab.b, lab.a) * 180 / math.pi;
  return (
    l: lab.l,
    c: math.sqrt(lab.a * lab.a + lab.b * lab.b),
    h: h < 0 ? h + 360 : h,
  );
}

/// How different two colours look. Below about 0.1 they are easily mixed up.
double colourDistance(Color a, Color b) {
  final (x, y) = (_toOklab(a), _toOklab(b));
  return math.sqrt(
    math.pow(x.l - y.l, 2) + math.pow(x.a - y.a, 2) + math.pow(x.b - y.b, 2),
  );
}

(double, double, double) _toLinearRgb(double lightness, double c, double h) {
  final angle = h * math.pi / 180;
  final a = c * math.cos(angle);
  final b = c * math.sin(angle);
  double cube(double v) => v * v * v;
  final l = cube(lightness + 0.3963377774 * a + 0.2158037573 * b);
  final m = cube(lightness - 0.1055613458 * a - 0.0638541728 * b);
  final s = cube(lightness - 0.0894841775 * a - 1.2914855480 * b);
  return (
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
  );
}

bool _isOnScreen(double l, double c, double h) {
  final (r, g, b) = _toLinearRgb(l, c, h);
  const near = 1e-4;
  return [r, g, b].every((v) => v >= -near && v <= 1 + near);
}

/// The most colour a screen can show at a lightness, but never a neon one.
double maxChroma(double l, double h) {
  const most = 0.20;
  if (_isOnScreen(l, most, h)) return most;
  var (low, high) = (0.0, most);
  for (var i = 0; i < 12; i++) {
    final middle = (low + high) / 2;
    _isOnScreen(l, middle, h) ? low = middle : high = middle;
  }
  return low;
}

Color fromOklch(double l, double c, double h) {
  final lightness = l.clamp(0.0, 1.0);
  final (r, g, b) = _toLinearRgb(
    lightness,
    math.min(c, maxChroma(lightness, h)),
    h,
  );
  int channel(double v) =>
      (_fromLinear(v.clamp(0.0, 1.0)) * 255 + 0.5).floor().clamp(0, 255);
  return Color.fromARGB(255, channel(r), channel(g), channel(b));
}

/// A colour that must stand out this much from another.
typedef Floor = ({Color against, double least});

bool meets(Color color, List<Floor> floors) =>
    floors.every((f) => contrast(color, f.against) >= f.least);

/// The colour of this hue nearest to lightness [l] that meets all [floors].
/// Null when there is none.
Color? readable(
  double l,
  double Function(double l) chroma,
  double h,
  List<Floor> floors, {
  required bool isDark,
}) {
  for (var i = 0; i < 200; i++) {
    final lightness = isDark ? l + i * 0.005 : l - i * 0.005;
    if (lightness < 0 || lightness > 1) return null;
    final color = fromOklch(lightness, chroma(lightness), h);
    if (meets(color, floors)) return color;
  }
  return null;
}

String hexOf(Color color) => (color.toARGB32() & 0xFFFFFF)
    .toRadixString(16)
    .padLeft(6, '0')
    .toUpperCase();

/// Null unless [text] is a whole colour code such as `2F6B5E`.
Color? colourFromCode(String text) {
  final match = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(text.trim());
  return match == null
      ? null
      : Color(0xFF000000 | int.parse(match.group(1)!, radix: 16));
}
