import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

@DataClassName('Note')
class Notes extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get contentMarkdown => text().withDefault(const Constant(''))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// Set when the note is in the trash; null means active (ADR-015).
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// Parent note for subpages. No foreign key: the repository enforces depth,
  /// cycles and re-parenting on delete.
  TextColumn get parentId => text().nullable()();

  /// Hidden from every publishable output: Markdown/HTML exports (ADR-016).
  BoolColumn get gmOnly => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
