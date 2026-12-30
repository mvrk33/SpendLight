/// Something that was asked for from outside the app, until it is unlocked.
///
/// The app can be out of sight meanwhile, because the phone shows a page of its
/// own to unlock with. A wish that is still there after [lasts] was left behind,
/// and whoever opens the app later wants something else.
class WaitingWish<T extends Object> {
  WaitingWish(this._now);

  static const lasts = Duration(seconds: 60);

  /// By the clock of the day. Others stand still while the phone sleeps.
  final DateTime Function() _now;
  T? _wish;
  DateTime? _since;

  /// It is being answered, however long that takes.
  void hold() => _since = null;

  T? get value => _wish;

  set value(T? wish) {
    _wish = wish;
    _since = wish == null ? null : _now();
  }

  /// Called when the app comes back into sight. Whether it still waits.
  bool comeBack() {
    final since = _since;
    if (since == null) return false;
    final age = _now().difference(since);
    // The clock was set back.
    if (age.isNegative || age >= lasts) value = null;
    return _wish != null;
  }
}
