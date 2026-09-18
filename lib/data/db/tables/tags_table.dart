import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

@DataClassName('Tag')
class Tags extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 100)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {campaignId, name},
  ];
}

/// Join table linking a [Tag] to any entity, identified by its polymorphic
/// `entityType` (see `EntityTypes`) and `entityId`.
@DataClassName('EntityTag')
class EntityTags extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get tagId =>
      text().references(Tags, #id, onDelete: KeyAction.cascade)();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {tagId, entityType, entityId},
  ];
}
