import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

/// A saved earlier state (title + text) of a note or world entry (ADR-015).
/// [ownerType] is an `EntityTypes` value; like attachments there is no foreign
/// key to the owner, so purging an entity deletes its revisions explicitly and
/// the campaign cascade covers the rest.
@DataClassName('RevisionRow')
@TableIndex(name: 'revisions_owner', columns: {#ownerType, #ownerId})
class Revisions extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get ownerType => text()();
  TextColumn get ownerId => text()();
  TextColumn get title => text()();
  TextColumn get contentMarkdown => text().withDefault(const Constant(''))();

  /// Start of the 5-minute window this revision coalesces edits into.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
