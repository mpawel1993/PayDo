import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../time/calendar_date.dart';
import 'clock_state.dart';

/// Re-reads the clock at the next local midnight; the app shell also invalidates it on resume (timers stall while suspended).
final todayState = Provider<CalendarDate>((ref) {
  final now = ref.watch(clockState)();
  final timer = Timer(DateTime(now.year, now.month, now.day + 1).difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return CalendarDate.fromDateTime(now);
});
