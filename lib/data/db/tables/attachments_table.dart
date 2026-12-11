import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

/// One managed image per (owner, role). The bytes live in the attachment
/// store as `<id>.<extension>`; this row is the only reference to them.
/// [ownerType] is an `entity_types.dart` value (or `campaign`), so there is no
/// foreign key to the owner — orphans are swept by `AttachmentService`.
@DataClassName('AttachmentRow')
class Attachments extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get ownerType => text()();
  TextColumn get ownerId => text()();
  TextColumn get role => text()();
  TextColumn get extension => text()();
  IntColumn get byteSize => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {ownerType, ownerId, role},
  ];
}
