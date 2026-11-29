import 'package:flutter/widgets.dart';

extension TapGuardX on Widget {
  /// For a disabled button inside a tappable row: swallows the tap, so it does not reach the row.
  Widget swallowTapsWhen(bool disabled) => disabled ? GestureDetector(onTap: () {}, child: this) : this;
}
