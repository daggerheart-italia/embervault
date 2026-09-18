import 'package:embervault/shared/hotkeys/shortcut_codec.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('encode/decode roundtrips a SingleActivator', () {
    const activator = SingleActivator(
      LogicalKeyboardKey.keyK,
      control: true,
      shift: true,
    );

    final decoded = decodeActivator(encodeActivator(activator));

    // Not `expect(decoded, activator)`: SingleActivator has no `==`
    // override (only KeySet does, in the Flutter SDK), so two separately
    // constructed instances are never `==` even when identical in every
    // field — activatorsMatch is the real structural comparison.
    expect(decoded, isNotNull);
    expect(activatorsMatch(decoded!, activator), isTrue);
  });

  test('decodeActivator returns null for corrupt/foreign data', () {
    expect(decodeActivator(const {'keyId': 'not-an-int'}), isNull);
    expect(decodeActivator(const {'keyId': 999999999999}), isNull);
  });

  test('describeActivator renders modifiers and the trigger key', () {
    const activator = SingleActivator(LogicalKeyboardKey.keyK, control: true);
    expect(describeActivator(activator), 'Ctrl+K');

    expect(
      describeActivator(const SingleActivator(LogicalKeyboardKey.f11)),
      'F11',
    );
  });
}
