import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/ui/off_screen.dart';
import 'package:spendlight/ui/palette.dart';

import 'show.dart';

class _Told extends StatefulWidget {
  const _Told(this.onGone);

  final VoidCallback onGone;

  @override
  State<_Told> createState() => _ToldState();
}

class _ToldState extends State<_Told> {
  @override
  void dispose() {
    widget.onGone();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  testWidgets('draws in light colours and the usual size, and says it all', (
    tester,
  ) async {
    late OffScreen paper;
    await show(
      tester,
      Builder(
        builder: (context) {
          paper = OffScreen(context);
          return const SizedBox();
        },
      ),
      isDark: true,
      textScale: 2,
    );
    var gone = 0;
    final page = await tester.runAsync(
      () => paper.draw(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Builder(
              builder: (context) {
                expect(Palette.of(context).isDark, isFalse);
                expect(MediaQuery.textScalerOf(context).scale(10), 10);
                return const SizedBox(
                  width: 10,
                  height: 10,
                  child: ColoredBox(color: Color(0xFF102030)),
                );
              },
            ),
            const Text('First'),
            const Row(children: [Text('left'), Text('right')]),
            const ExcludeSemantics(child: Text('Only seen')),
            _Told(() => gone++),
          ],
        ),
        size: const Size(400, 240),
        sharpness: 2.5,
      ),
    );
    final (:rgba, :width, :height, :words) = page!;
    expect((width, height), (1000, 600));
    expect(rgba, hasLength(1000 * 600 * 4));
    expect(rgba.take(4), [0x10, 0x20, 0x30, 0xFF]);
    // White, and nothing can be seen through.
    expect(rgba.skip(rgba.length - 4), [255, 255, 255, 255]);
    expect(words, 'First\nleft\nright');
    expect(gone, 1);
    // Nothing of it is on the screen.
    expect(find.text('First'), findsNothing);
  });

  testWidgets('measures without a limit to the height', (tester) async {
    late OffScreen paper;
    await show(
      tester,
      Builder(
        builder: (context) {
          paper = OffScreen(context);
          return const SizedBox();
        },
      ),
    );
    expect(paper.heightOf(const SizedBox(height: 5000), 300), 5000);
  });
}
