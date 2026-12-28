import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/about.dart';
import '../../domain/updates.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device.dart';
import '../../state/updates.dart';
import '../../ui/buttons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/soft_edges.dart';
import '../../ui/surfaces.dart';
import '../../ui/theme.dart';
import 'update_parts.dart';

/// The large card about a new version. It stays from the offer through the
/// download to the install, and only its lower part changes. Closing it stops
/// nothing. With [isWelcome] it tells once what the version that is running now
/// has brought.
class UpdateCardScreen extends ConsumerStatefulWidget {
  const UpdateCardScreen({this.isWelcome = false, super.key});

  final bool isWelcome;

  @override
  ConsumerState<UpdateCardScreen> createState() => _UpdateCardScreenState();
}

class _UpdateCardScreenState extends ConsumerState<UpdateCardScreen> {
  /// Runs while the card is new. What is tapped then was meant for the page.
  late final Timer _isNew;

  final _foot = GlobalKey();
  Timer? _moving;

  /// What is new in this version. Kept, because a look for the next one can
  /// take its place in the memory while this is being read.
  String? _news;

  UpdatesNotifier get _updates => ref.read(updatesProvider.notifier);

  @override
  void initState() {
    super.initState();
    _isNew = Timer(const Duration(milliseconds: 600), () => setState(() {}));
    (widget.isWelcome ? _updates.welcomed() : _updates.offered()).ignore();
  }

  @override
  void dispose() {
    _isNew.cancel();
    _moving?.cancel();
    super.dispose();
  }

  /// Where the whole card scrolls, what has just changed would be below its
  /// end, such as a problem and what can be done about it.
  void _showFoot() {
    final foot = _foot.currentContext;
    if (foot == null || !foot.mounted) return;
    final room = Scrollable.of(foot).position.viewportDimension;
    Scrollable.ensureVisible(
      foot,
      // Its start when there is no room for all of it.
      alignment: foot.size!.height > room ? 0 : 1,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _close() => closeSheet(context);

  /// Nothing to say, such as when that version was taken back.
  Widget _leave() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _close();
    });
    return const SizedBox.shrink();
  }

  Future<void> _open(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    // Without a browser the address can at least be typed somewhere else. The
    // message stands on the page below.
    if (await ref.read(webPageProvider)(url)) return;
    if (mounted) _close();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(url)));
  }

  @override
  Widget build(BuildContext context) {
    final memory = ref.watch(updateMemoryProvider).value;
    ref.listen(updatesProvider, (before, next) {
      if (before.runtimeType == next.runtimeType ||
          before is UpdatesLooking ||
          next is UpdatesLooking) {
        return;
      }
      // Once it has its new height.
      _moving?.cancel();
      _moving = Timer(
        const Duration(milliseconds: 300),
        () => WidgetsBinding.instance.endOfFrame.then((_) => _showFoot()),
      );
    });
    if (!widget.isWelcome) {
      final release = ref.watch(updatesProvider).release;
      return release == null ? _leave() : _card(_offer(release));
    }
    final running = ref.watch(runningVersionProvider);
    final notes = _news ??= memory?.notesOf(running);
    // Still being read, right after the app was unlocked.
    if (notes == null && memory == null) return const SizedBox.shrink();
    return notes == null ? _leave() : _card(_welcome(running, notes));
  }

  _Content _offer(UpdateRelease release) {
    final texts = Texts.of(context);
    final isWaiting = switch (ref.watch(updatesProvider)) {
      UpdatesFound() || UpdatesFailed() => true,
      _ => false,
    };
    return (
      label: texts.updatesFound('${release.version}'),
      head: UpdateHead(
        sign: texts.updatesNewSign,
        version: release.version,
        text: texts.updatesHave(appVersion, megabytes(release.file.size)),
      ),
      notes: UpdateNotes(
        markdown: release.notes,
        onMore: () => _open(release.pageUrl),
      ),
      foot: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isWaiting && ref.watch(offersBackupFirstProvider))
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: _Tray(child: BackupFirstRow()),
            ),
          UpdateSteps(
            onLater: () {
              _close();
              _updates.notNow();
            },
            onSkip: () {
              _close();
              _updates.skip(isCard: true);
            },
            onOpen: _open,
          ),
        ],
      ),
    );
  }

  _Content _welcome(AppVersion running, String notes) {
    final texts = Texts.of(context);
    return (
      label: '${texts.updatesJustNow}, ${texts.aboutVersion('$running')}',
      head: UpdateHead(
        sign: texts.updatesJustNow,
        version: running,
        text: texts.updatesChanged,
      ),
      notes: UpdateNotes(
        markdown: notes,
        onMore: () => _open(releasePage(running)),
      ),
      foot: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: MainButton(texts.updatesContinue, onPressed: _close),
      ),
    );
  }

  Widget _card(_Content content) => AbsorbPointer(
    absorbing: _isNew.isActive,
    child: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: content.label,
              child: _Surface(content, foot: _foot),
            ),
          ),
        ),
      ),
    ),
  );
}

typedef _Content = ({String label, Widget head, Widget notes, Widget foot});

/// The card itself: dark in both themes, like the start of every page.
class _Surface extends StatelessWidget {
  const _Surface(this.content, {required this.foot});

  final _Content content;
  final Key foot;

  static const _side = 22.0;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final hero = palette.hero;
    final isLarge = hasLargeText(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        gradient: hero.dialogGradient,
        shadows: hero.cardShadow,
        shape: hero.cardShape(radius: Radii.sheet),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.sheet),
        child: Material(
          type: MaterialType.transparency,
          child: HeroColours(
            child: LayoutBuilder(
              builder: (context, size) => SoftEdges(
                child: SingleChildScrollView(
                  child: _Stacked(
                    room: size.maxHeight,
                    // Large text needs all of the room, so everything scrolls.
                    leastNotes: isLarge ? double.infinity : 110,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          _side,
                          30,
                          _side,
                          18,
                        ),
                        child: content.head,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.symmetric(
                            horizontal: BorderSide(color: hero.line),
                          ),
                        ),
                        child: SoftEdges(
                          child: SingleChildScrollView(
                            primary: false,
                            padding: const EdgeInsets.fromLTRB(
                              _side,
                              16,
                              _side,
                              6,
                            ),
                            child: content.notes,
                          ),
                        ),
                      ),
                      Padding(
                        key: foot,
                        padding: const EdgeInsets.fromLTRB(
                          _side,
                          16,
                          _side,
                          10,
                        ),
                        child: content.foot,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A softer ground for a row on the card.
class _Tray extends StatelessWidget {
  const _Tray({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Palette.of(context).field,
    borderRadius: BorderRadius.circular(Radii.tile),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

/// Head, notes and foot below each other. The notes take what the others leave
/// of [room] and scroll in it. Where that is less than [leastNotes], they get
/// all they need, and whatever is around this has to scroll.
class _Stacked extends MultiChildRenderObjectWidget {
  const _Stacked({
    required this.room,
    required this.leastNotes,
    required super.children,
  });

  final double room;
  final double leastNotes;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStacked(room, leastNotes);

  @override
  void updateRenderObject(BuildContext context, _RenderStacked renderObject) =>
      renderObject.fit(room, leastNotes);
}

class _Place extends ContainerBoxParentData<RenderBox> {}

class _RenderStacked extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Place>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Place> {
  _RenderStacked(this._room, this._leastNotes);

  double _room;
  double _leastNotes;

  void fit(double room, double leastNotes) {
    if (room == _room && leastNotes == _leastNotes) return;
    _room = room;
    _leastNotes = leastNotes;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) child.parentData = _Place();
  }

  @override
  void performLayout() {
    final width = BoxConstraints.tightFor(width: constraints.maxWidth);
    final head = firstChild!;
    final notes = childAfter(head)!;
    final foot = lastChild!;
    for (final part in [head, notes, foot]) {
      part.layout(width, parentUsesSize: true);
    }
    final free = _room - head.size.height - foot.size.height;
    if (notes.size.height > free && free >= _leastNotes) {
      notes.layout(width.copyWith(maxHeight: free), parentUsesSize: true);
    }
    var top = 0.0;
    for (final part in [head, notes, foot]) {
      (part.parentData! as _Place).offset = Offset(0, top);
      top += part.size.height;
    }
    size = constraints.constrain(Size(constraints.maxWidth, top));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
