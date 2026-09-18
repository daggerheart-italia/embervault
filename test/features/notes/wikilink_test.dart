import 'package:embervault/features/notes/domain/wikilink.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('extractWikilinkTitles', () {
    test('extracts a single wikilink', () {
      expect(extractWikilinkTitles('See [[Taverna del Corvo]] for details.'), [
        'Taverna del Corvo',
      ]);
    });

    test('extracts multiple wikilinks in order', () {
      expect(
        extractWikilinkTitles(
          '[[Marcus]] met [[Silas]] at [[Taverna del Corvo]]',
        ),
        ['Marcus', 'Silas', 'Taverna del Corvo'],
      );
    });

    test('de-duplicates case-insensitively, keeping first-seen casing', () {
      expect(extractWikilinkTitles('[[Marcus]] again: [[marcus]]'), ['Marcus']);
    });

    test('trims whitespace inside brackets', () {
      expect(extractWikilinkTitles('[[  Marcus  ]]'), ['Marcus']);
    });

    test('ignores empty brackets', () {
      expect(extractWikilinkTitles('[[]] and [[   ]]'), isEmpty);
    });

    test('returns nothing when there are no wikilinks', () {
      expect(extractWikilinkTitles('Just plain text.'), isEmpty);
    });
  });

  group('openWikilinkQueryBefore', () {
    test('returns the partial title while typing inside an open wikilink', () {
      const text = 'See [[Tav';
      expect(openWikilinkQueryBefore(text, text.length), 'Tav');
    });

    test('returns an empty string right after typing [[', () {
      const text = 'See [[';
      expect(openWikilinkQueryBefore(text, text.length), '');
    });

    test('returns null once the wikilink is closed', () {
      const text = 'See [[Taverna]] and more';
      expect(openWikilinkQueryBefore(text, text.length), isNull);
    });

    test('returns null when there is no open bracket before the cursor', () {
      const text = 'Just plain text';
      expect(openWikilinkQueryBefore(text, text.length), isNull);
    });

    test('returns null if a newline interrupts the open bracket', () {
      const text = '[[Broken\nline';
      expect(openWikilinkQueryBefore(text, text.length), isNull);
    });
  });
}
