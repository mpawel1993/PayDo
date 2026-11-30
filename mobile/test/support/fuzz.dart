import 'package:flutter_test/flutter_test.dart';

/// Runs [action]; an exception passes only when it is one of the feature's domain errors ([isDomainError]).
/// Anything else (a database constraint, a cast, a range error) fails with the operation log.
Future<void> expectOnlyDomainErrors(Future<void> Function() action, bool Function(Object) isDomainError, List<String> log) async {
  try {
    await action();
  } on Object catch (e, stack) {
    if (!isDomainError(e)) fail('Unexpected ${e.runtimeType}: $e\nafter:\n${log.join('\n')}\n$stack');
    log.add('  -> ${e.runtimeType}');
  }
}
