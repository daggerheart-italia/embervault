import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feature and shared widgets obtain colors from semantic tokens', () {
    final violations = <String>[];
    final rawColor = RegExp(r'\bColor\(\s*0x|\bColors\.');
    for (final root in ['lib/features', 'lib/shared']) {
      for (final file in Directory(
        root,
      ).listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart') || file.path.endsWith('.g.dart')) {
          continue;
        }
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          if (rawColor.hasMatch(lines[i])) {
            violations.add('${file.path}:${i + 1}');
          }
        }
      }
    }
    expect(
      violations,
      isEmpty,
      reason: 'Define colors in AppPalette: $violations',
    );
  });
}
