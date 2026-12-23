import 'package:flutter/widgets.dart';

/// Pulling an opened cloth down. It reads the finger itself, so the cloth
/// stays under the finger for as long as it is held: down moves it away,
/// back up brings it home. Let go far enough, or with a flick, and it
/// closes; otherwise it settles back.
class PullAway {
  PullAway({required TickerProvider vsync, required this.onClose}) {
    _back = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 280),
    )..addListener(() => px.value = _from * (1 - _ease.transform(_back.value)));
    sheet.addListener(_holdSheet);
  }

  /// Where the sheet rests under the photo.
  static const rest = 0.45;
  static const _ease = Curves.easeOutCubic;

  /// A finger must travel this far before the cloth starts to move.
  static const _slop = 8.0;

  final VoidCallback onClose;
  final sheet = DraggableScrollableController();

  /// How far down the finger has pulled the cloth, in points.
  final px = ValueNotifier(0.0);

  late final AnimationController _back;
  final _clock = Stopwatch()..start();
  double _raw = 0;
  double _from = 0;
  double _speed = 0;
  int _lastMove = 0;
  bool _closing = false;

  /// 0 when open, rising to 1 as the cloth is pulled away.
  double get away => (px.value / 420).clamp(0.0, 1.0);

  bool get _atRest => !sheet.isAttached || sheet.size <= rest + 0.004;

  void close() {
    if (_closing) return;
    _closing = true;
    onClose();
  }

  void down(PointerDownEvent _) {
    _back.stop();
    _raw = px.value == 0 ? 0 : px.value + _slop;
    _speed = 0;
  }

  void move(PointerMoveEvent event) {
    if (_closing || (!_atRest && px.value == 0)) return;
    final dy = event.delta.dy;
    final now = _clock.elapsedMilliseconds;
    _speed = _speed * 0.4 + dy / (now - _lastMove).clamp(1, 100) * 0.6;
    _lastMove = now;
    _raw = (_raw + dy).clamp(0.0, 3000.0);
    px.value = (_raw - _slop).clamp(0.0, 3000.0);
  }

  void up(PointerEvent _) {
    if (_closing || px.value == 0) return;
    final fresh = _clock.elapsedMilliseconds - _lastMove < 90;
    final flick = fresh && _speed > 0.8 && px.value > 40;
    if (px.value > 140 || flick) {
      close();
    } else {
      _from = px.value;
      _back.forward(from: 0);
    }
  }

  /// While the cloth is being pulled, the sheet stays at its resting size.
  void _holdSheet() {
    if (px.value > 0 && !_atRest) sheet.jumpTo(rest);
  }

  void dispose() {
    _back.dispose();
    sheet.dispose();
    px.dispose();
  }
}
