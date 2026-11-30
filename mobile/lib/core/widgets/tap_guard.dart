import 'package:flutter/widgets.dart';

extension TapGuardX on Widget {
  /// For a disabled button inside a tappable row: swallows the tap, so it does not reach the row.
  /// Hidden from semantics: screen readers see the disabled button, not an unlabelled tap target.
  Widget swallowTapsWhen(bool disabled) => disabled ? GestureDetector(onTap: () {}, excludeFromSemantics: true, child: this) : this;
}
