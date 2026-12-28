import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/indian_letters.dart';
import '../domain/models.dart';
import '../domain/note_key.dart';
import 'lamp_colours.dart';
import 'svg_path.dart';

/// Which picture stands for a goal, in lists and on its own page.
enum GoalArt { trip, gift, rain, phone, home, yearly, general }

const _artWords = {
  'trip': GoalArt.trip,
  'holiday': GoalArt.trip,
  'holidays': GoalArt.trip,
  'vacation': GoalArt.trip,
  'travel': GoalArt.trip,
  'beach': GoalArt.trip,
  'goa': GoalArt.trip,
  'gift': GoalArt.gift,
  'gifts': GoalArt.gift,
  'present': GoalArt.gift,
  'birthday': GoalArt.gift,
  'phone': GoalArt.phone,
  'smartphone': GoalArt.phone,
  'iphone': GoalArt.phone,
  'mobile': GoalArt.phone,
  'tablet': GoalArt.phone,
  'ipad': GoalArt.phone,
  'home': GoalArt.home,
  'house': GoalArt.home,
  'flat': GoalArt.home,
  'apartment': GoalArt.home,
  'furniture': GoalArt.home,
  'sofa': GoalArt.home,
  'kitchen': GoalArt.home,
  'यात्रा': GoalArt.trip,
  'yatra': GoalArt.trip,
  'ट्रिप': GoalArt.trip,
  'घूमने': GoalArt.trip,
  'ghumne': GoalArt.trip,
  'छुट्टी': GoalArt.trip,
  'छुट्टियां': GoalArt.trip,
  'गोवा': GoalArt.trip,
  'तोहफा': GoalArt.gift,
  'tohfa': GoalArt.gift,
  'उपहार': GoalArt.gift,
  'गिफ्ट': GoalArt.gift,
  'जन्मदिन': GoalArt.gift,
  'janamdin': GoalArt.gift,
  'janmdin': GoalArt.gift,
  'फोन': GoalArt.phone,
  'मोबाइल': GoalArt.phone,
  'स्मार्टफोन': GoalArt.phone,
  'घर': GoalArt.home,
  'ghar': GoalArt.home,
  'मकान': GoalArt.home,
  'फ्लैट': GoalArt.home,
  'सोफा': GoalArt.home,
  'फर्नीचर': GoalArt.home,
  'रसोई': GoalArt.home,
  'इमरजेंसी': GoalArt.rain,
  'आपातकाल': GoalArt.rain,
  'मुश्किल': GoalArt.rain,
  'rainy': GoalArt.rain,
  'emergency': GoalArt.rain,
};

/// The picture for a goal. Its type decides where it says enough. A need or a
/// want can be anything, so there a clear word in its [name] helps.
GoalArt goalArt(GoalType type, String name) => switch (type) {
  GoalType.trip => GoalArt.trip,
  GoalType.gift => GoalArt.gift,
  GoalType.emergency => GoalArt.rain,
  GoalType.yearly => GoalArt.yearly,
  GoalType.need || GoalType.want =>
    plainLetters(noteKey(name))
            .split(' ')
            .map((word) => _artWords[word])
            .nonNulls
            .firstOrNull ??
        GoalArt.general,
};

/// The small drawings below are 44 wide and high, the size of the round
/// pictures in a list. The page of a goal shows some of them larger.
const artSize = 44.0;

/// Colours that only appear in these pictures.
abstract final class ArtColours {
  static const home = [Color(0xFF1D3B6A), Color(0xFF3D94A6)];
  static const yearly = [Color(0xFF2E2F7E), Color(0xFF7F7BE0)];
  static const general = [Color(0xFF26315F), Color(0xFF9A7FD6)];

  static const white = Color(0xFFF4F8FF);
  static const night = Color(0xFF0E1733);
  static const pink = Color(0xFFFFA6D0);
  static const deepPink = Color(0xFFF07FB8);
}

Paint _fill(Color color) => Paint()..color = color;

Paint _line(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// The whole picture for a list. The caller makes it round.
void paintArt(Canvas canvas, GoalArt art) {
  const box = Rect.fromLTWH(0, 0, artSize, artSize);
  final sky = switch (art) {
    GoalArt.trip => SceneColours.goa,
    GoalArt.gift => SceneColours.gift,
    GoalArt.rain => SceneColours.rain,
    GoalArt.phone => SceneColours.phone,
    GoalArt.home => ArtColours.home,
    GoalArt.yearly => ArtColours.yearly,
    GoalArt.general => ArtColours.general,
  };
  canvas.drawRect(
    box,
    Paint()..shader = ui.Gradient.linear(box.topLeft, box.bottomLeft, sky),
  );
  switch (art) {
    case GoalArt.trip:
      _paintBeach(canvas);
    case GoalArt.gift:
      for (final (x, y, radius) in const [
        (9.0, 12.0, 1.4),
        (36.0, 10.0, 1.8),
        (38.0, 22.0, 1.2),
        (6.0, 24.0, 1.2),
      ]) {
        canvas.drawCircle(Offset(x, y), radius, _fill(const Color(0xFFF4C9FF)));
      }
      paintGift(canvas);
    case GoalArt.rain:
      canvas.drawPath(_cloud, _fill(const Color(0x8CCFE6FA)));
      final drop = _line(const Color(0xCCD8EEFF), 1.6);
      for (final (x, y) in const [
        (8.0, 21.0),
        (36.0, 14.0),
        (39.0, 24.0),
        (6.0, 32.0),
      ]) {
        canvas.drawLine(Offset(x, y), Offset(x - 1.5, y + 4), drop);
      }
      paintUmbrella(canvas);
    case GoalArt.phone:
      canvas.drawCircle(box.center, 17, _fill(const Color(0x3866D3F5)));
      paintPhone(canvas);
    case GoalArt.home:
      canvas
        ..drawCircle(const Offset(33, 12), 4, _fill(const Color(0xB3E3FBF6)))
        ..drawPath(_lawn, _fill(const Color(0xFF1C5567)));
      paintHouse(canvas);
    case GoalArt.yearly:
      paintCalendar(canvas);
    case GoalArt.general:
      canvas.drawCircle(
        const Offset(11, 14),
        4,
        _fill(const Color(0xB3F1E9FF)),
      );
      paintPeak(canvas);
      canvas.drawPath(_foothills, _fill(const Color(0xFF232A57)));
  }
}

final _palmTrunk = svgPath('M31 44c-1-9 0-17 3-24');
final _palmLeaves = svgPath(
  'M34 20c-5-4-10-3-13 2 5-2 9-2 13-2zM34 20c-5 0-9 4-9 9 3-5 5-7 9-9z'
  'M34 20c-2-6-6-8-11-6 5 1 8 3 11 6zM34 20c0-5 3-8 8-9-3 3-5 5-8 9z'
  'M34 20c4-2 8-1 10 4-4-3-6-4-10-4z',
);

void _paintBeach(Canvas canvas) {
  const sun = Color(0xFFFFC2D3);
  final light = _line(const Color(0xCCFFC2D3), 1.8);
  canvas
    ..drawCircle(const Offset(17, 27), 8, _fill(sun))
    ..drawRect(
      const Rect.fromLTWH(0, 31, artSize, 13),
      _fill(const Color(0xFF2B2A66)),
    )
    ..drawLine(const Offset(11, 34), const Offset(24, 34), light)
    ..drawLine(const Offset(14, 37.5), const Offset(22, 37.5), light)
    ..drawPath(
      _palmTrunk,
      _line(SceneColours.palm, 2.4)..strokeCap = StrokeCap.butt,
    )
    ..drawPath(_palmLeaves, _fill(SceneColours.palm));
}

final _cloud = svgPath('M6 16a5 5 0 0 1 4-8 7 7 0 0 1 13-1 5 5 0 0 1 4 9z');
final _bow = svgPath(
  'M22 18c-6 0-8-3-7-6 1.5-3 6-1 7 6zM22 18c6 0 8-3 7-6-1.5-3-6-1-7 6z',
);

void paintGift(Canvas canvas) => canvas
  ..drawRect(const Rect.fromLTRB(12, 23, 32, 36), _fill(ArtColours.deepPink))
  ..drawRect(const Rect.fromLTRB(10, 18, 34, 24), _fill(ArtColours.pink))
  ..drawRect(const Rect.fromLTRB(20, 18, 24, 36), _fill(Colors.white))
  ..drawPath(_bow, _line(Colors.white, 2));

final _canopy = svgPath(
  'M10 28a13 13 0 0 1 26 0c-2-2-4.5-2-6.5 0-2-2-4.5-2-6.5 0-2-2-4.5-2-6.5 0'
  '-2-2-4.5-2-6.5 0z',
);
final _canopyMiddle = svgPath(
  'M23 15a13 13 0 0 1 6.5 13c-2-2-4.5-2-6.5 0-2-2-4.5-2-6.5 0A13 13 0 0 1 23 15z',
);
final _handle = svgPath('M23 28v9a2.5 2.5 0 0 0 5 0');

void paintUmbrella(Canvas canvas) => canvas
  ..drawPath(_canopy, _fill(ArtColours.white))
  ..drawPath(_canopyMiddle, _fill(const Color(0xFF8FC2F0)))
  ..drawPath(_handle, _line(ArtColours.white, 2));

final _onScreen = svgPath(
  'M16 27l5-6 3 3 4-5v12.7a1.8 1.8 0 0 1-1.8 1.8h-8.4a1.8 1.8 0 0 1-1.8-1.8z',
);

void paintPhone(Canvas canvas) => canvas
  ..drawRRect(
    RRect.fromLTRBR(14, 8, 30, 36, const Radius.circular(3.5)),
    _fill(ArtColours.night),
  )
  ..drawRRect(
    RRect.fromLTRBR(16, 10.5, 28, 33.5, const Radius.circular(1.8)),
    _fill(const Color(0xFF7EDBF7)),
  )
  ..drawPath(_onScreen, _fill(const Color(0xFF2E8FC4)));

final _lawn = svgPath('M0 34c8-4 16-5 24-4 8-1 14 1 20 3v11H0z');
final _chimney = svgPath('M28 13h3.5v7H28z');
final _roof = svgPath('M9.500 25L22 13.500 34.500 25z');

void paintHouse(Canvas canvas) => canvas
  ..drawPath(_chimney, _fill(ArtColours.white))
  ..drawRect(const Rect.fromLTRB(13, 24, 31, 36), _fill(ArtColours.white))
  ..drawPath(_roof, _fill(const Color(0xFF7C93F5)))
  ..drawPath(_roof, _line(const Color(0xFF7C93F5), 2))
  ..drawRRect(
    RRect.fromLTRBAndCorners(
      16,
      28,
      20.5,
      36,
      topLeft: const Radius.circular(1),
      topRight: const Radius.circular(1),
    ),
    _fill(const Color(0xFF1D3B6A)),
  )
  ..drawRRect(
    RRect.fromLTRBR(23.5, 27.5, 28.5, 32, const Radius.circular(0.8)),
    _fill(const Color(0xFF6BE3C4)),
  );

void paintCalendar(Canvas canvas) {
  const corner = Radius.circular(3.5);
  final ring = _line(ArtColours.white, 2);
  final day = _fill(const Color(0xFFA9A6E8));
  canvas
    ..drawRRect(
      RRect.fromLTRBR(10.5, 11.5, 33.5, 34, corner),
      _fill(ArtColours.white),
    )
    ..drawRRect(
      RRect.fromLTRBAndCorners(
        10.5,
        11.5,
        33.5,
        18.5,
        topLeft: corner,
        topRight: corner,
      ),
      _fill(ArtColours.deepPink),
    )
    ..drawLine(const Offset(16.5, 9), const Offset(16.5, 13.5), ring)
    ..drawLine(const Offset(27.5, 9), const Offset(27.5, 13.5), ring);
  for (var row = 0; row < 3; row++) {
    for (var column = 0; column < 4; column++) {
      final centre = Offset(14.8 + column * 4.8, 22.3 + row * 4);
      // The day that comes back every year.
      final isTheDay = row == 1 && column == 2;
      canvas.drawCircle(
        centre,
        isTheDay ? 2.2 : 1.1,
        isTheDay ? _fill(ArtColours.deepPink) : day,
      );
    }
  }
}

final _peak = svgPath('M4 44L23 15.500 42 44z');
final _snow = svgPath(
  'M23 15.500L16.300 25.500l3.700-1.500 3 3 3-3 3.700 1.500z',
);
final _flag = svgPath('M23 6.500l9 3-9 3z');
final _foothills = svgPath('M0 38c6-5 12-5 18-1 7-5 17-5 26 1v6H0z');

void paintPeak(Canvas canvas) => canvas
  ..drawPath(_peak, _fill(const Color(0xFF3D4386)))
  ..drawPath(_snow, _fill(ArtColours.white))
  ..drawLine(
    const Offset(23, 7),
    const Offset(23, 16),
    _line(ArtColours.white, 1.6),
  )
  ..drawPath(_flag, _fill(const Color(0xFFFF86A9)));
