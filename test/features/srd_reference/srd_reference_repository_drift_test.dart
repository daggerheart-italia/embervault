import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' hide SrdReferenceEntry;
import 'package:embervault/features/srd_reference/data/srd_reference_repository_drift.dart';
import 'package:embervault/features/srd_reference/domain/srd_reference_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SrdReferenceRepositoryDrift repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = SrdReferenceRepositoryDrift(db);
  });

  tearDown(() => db.close());

  SrdReferenceEntry entry({
    required String category,
    required String locale,
    required String name,
    Map<String, dynamic>? data,
  }) => SrdReferenceEntry(
    id: '',
    category: category,
    locale: locale,
    name: name,
    tier: null,
    data: data ?? {'name': name, 'description': 'A description.'},
  );

  test(
    'upsert then watchByCategory returns entries for that category only',
    () async {
      await repository.upsert(
        entry(category: 'weapon', locale: 'en', name: 'Broadsword'),
      );
      await repository.upsert(
        entry(category: 'armor', locale: 'en', name: 'Leather Armor'),
      );

      final weapons = await repository.watchByCategory('weapon', 'en').first;
      expect(weapons.map((e) => e.name), ['Broadsword']);
    },
  );

  test('upsert is idempotent for the same category/locale/name', () async {
    await repository.upsert(
      entry(
        category: 'weapon',
        locale: 'en',
        name: 'Broadsword',
        data: {'name': 'Broadsword', 'damage': 'd8 phy'},
      ),
    );
    await repository.upsert(
      entry(
        category: 'weapon',
        locale: 'en',
        name: 'Broadsword',
        data: {'name': 'Broadsword', 'damage': 'd10 phy'},
      ),
    );

    final weapons = await repository.watchByCategory('weapon', 'en').first;
    expect(weapons, hasLength(1));
    expect(weapons.single.data['damage'], 'd10 phy');
  });

  test(
    'watchByCategory falls back to English when the locale has no translation',
    () async {
      await repository.upsert(
        entry(category: 'item', locale: 'en', name: 'Premium Bedroll'),
      );

      final italian = await repository.watchByCategory('item', 'it').first;
      expect(italian.map((e) => e.name), ['Premium Bedroll']);
    },
  );

  test(
    'watchByCategory prefers the requested locale when both exist',
    () async {
      await repository.upsert(
        entry(category: 'weapon', locale: 'en', name: 'Broadsword'),
      );
      await repository.upsert(
        entry(category: 'weapon', locale: 'it', name: 'Spadone'),
      );

      final italian = await repository.watchByCategory('weapon', 'it').first;
      expect(italian.map((e) => e.name), ['Spadone']);
    },
  );

  test('watchSearch matches by name across categories', () async {
    await repository.upsert(
      entry(category: 'weapon', locale: 'en', name: 'Broadsword'),
    );
    await repository.upsert(
      entry(category: 'ancestry', locale: 'en', name: 'Clank'),
    );

    final results = await repository.watchSearch('broad', 'en').first;
    expect(results.map((e) => e.name), ['Broadsword']);
  });

  test('watchSearch matches original names and dedupes translations', () async {
    await repository.upsert(
      entry(
        category: 'adversary',
        locale: 'en',
        name: 'Acid Burrower',
        data: {'name': 'Acid Burrower'},
      ),
    );
    await repository.upsert(
      entry(
        category: 'adversary',
        locale: 'it',
        name: 'Sciogliterra',
        data: {'name': 'Sciogliterra', 'original': 'Acid Burrower'},
      ),
    );

    final byEnglish = await repository.watchSearch('acid', 'it').first;
    expect(byEnglish.map((e) => e.name), ['Sciogliterra']);

    final byItalian =
        await repository.watchSearch('sciogliterra', 'it').first;
    expect(byItalian.map((e) => e.name), ['Sciogliterra']);
  });
}
