import 'package:flutter/animation.dart';

/// Motion tokens. One place for every curve and duration the app uses.
abstract final class Springs {
  /// iOS-like spring: a small overshoot, then it settles.
  static const soft = Cubic(0.34, 1.32, 0.64, 1);

  /// Plain ease for fades and page changes.
  static const ease = Curves.easeOutCubic;
}
