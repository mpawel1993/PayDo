import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'random_data.dart';

/// Steps per monkey run; `--dart-define=MONKEY_STEPS=2000` for a long soak.
const monkeySteps = int.fromEnvironment('MONKEY_STEPS', defaultValue: 150);

/// Random user: taps test-ID widgets and random spots, types junk, swipes, scrolls, long-presses and goes back.
/// Stops at the first exception (layout overflow included) and fails with the seed and the step log, so the run can be replayed.
final class Monkey {
  Monkey(this.tester, this.seed) : _random = Random(seed);

  final WidgetTester tester;
  final int seed;
  final Random _random;
  final log = <String>[];

  static const _texts = [
    '',
    ' ',
    'Mleko',
    'Zażółć gęślą jaźń',
    '🛒🥛🚗',
    'a very long name that goes on and on and on and on and on and on and on and on and on and on and on and on',
    "O'Reilly \"quote\" <b>tag</b> %s \$1",
    '1234567890',
    '\n\n',
  ];

  Future<void> run([int steps = monkeySteps]) async {
    // Keeps the full report (with the error-causing widget) of framework errors such as overflows.
    FlutterErrorDetails? details;
    final original = FlutterError.onError;
    FlutterError.onError = (d) {
      details ??= d;
      original?.call(d);
    };
    try {
      for (var step = 0; step < steps; step++) {
        await _act(step);
        await _settle();
        if (tester.takeException() case final error?) {
          final report = details?.toString().split('\n').take(25).join('\n') ?? '';
          _fail('exception after step $step: $error\n$report');
        }
      }
    } finally {
      FlutterError.onError = original;
    }
  }

  Never _fail(String message) =>
      fail('Monkey (seed $seed) $message\nreplay: --dart-define=SEED=$seed\nsteps:\n${log.reversed.take(40).toList().reversed.join('\n')}');

  Future<void> _settle() async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 350));
  }

  Size get _screen => tester.view.physicalSize / tester.view.devicePixelRatio;

  Offset _randomPoint() => Offset(_random.nextDouble() * _screen.width, _random.nextDouble() * _screen.height);

  /// Visible, hit-testable widgets with a test ID.
  List<(String, Offset)> _targets() => [
    for (final e in find.byWidgetPredicate((w) => w.key is ValueKey<String>).hitTestable().evaluate())
      if (e.renderObject case final RenderBox box when box.hasSize && box.attached)
        ((e.widget.key! as ValueKey<String>).value, box.localToGlobal(box.size.center(Offset.zero))),
  ];

  Future<void> _act(int step) async {
    final roll = _random.nextInt(100);
    if (roll < 55) {
      final targets = _targets();
      if (targets.isEmpty) return _back(step);
      final (id, at) = _random.pick(targets);
      log.add('$step tap $id');
      await tester.tapAt(at);
    } else if (roll < 65) {
      final at = _randomPoint();
      log.add('$step tapAt $at');
      await tester.tapAt(at);
    } else if (roll < 77) {
      final fields = find.byType(EditableText).hitTestable();
      if (fields.evaluate().isEmpty) return _back(step);
      final index = _random.nextInt(fields.evaluate().length);
      final text = _random.pick(_texts);
      log.add('$step type ${jsonQuote(text)} into field $index');
      await tester.enterText(fields.at(index), text);
      if (_random.chance(0.3)) await tester.testTextInput.receiveAction(TextInputAction.done);
    } else if (roll < 85) {
      final dx = _random.chance(0.5) ? -300.0 : 300.0;
      log.add('$step swipe ${dx > 0 ? 'right' : 'left'}');
      await tester.dragFrom(Offset(_screen.width / 2, _screen.height / 2), Offset(dx, 0));
    } else if (roll < 93) {
      final dy = _random.chance(0.5) ? -400.0 : 400.0;
      log.add('$step scroll ${dy < 0 ? 'down' : 'up'}');
      await tester.dragFrom(Offset(_screen.width / 2, _screen.height / 2), Offset(0, dy));
    } else if (roll < 96) {
      final at = _randomPoint();
      log.add('$step longPressAt $at');
      await tester.longPressAt(at);
    } else {
      await _back(step);
    }
  }

  Future<void> _back(int step) async {
    log.add('$step back');
    await tester.binding.handlePopRoute();
  }

  /// Closes every dialog and pushed page.
  Future<void> backToRoot() async {
    for (var i = 0; i < 10; i++) {
      await tester.binding.handlePopRoute();
      await _settle();
    }
  }
}

String jsonQuote(String s) => '"${s.replaceAll('\n', r'\n')}"';
