// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CampaignsTable extends Campaigns
    with TableInfo<$CampaignsTable, Campaign> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CampaignsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bannerImagePathMeta = const VerificationMeta(
    'bannerImagePath',
  );
  @override
  late final GeneratedColumn<String> bannerImagePath = GeneratedColumn<String>(
    'banner_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fearMeta = const VerificationMeta('fear');
  @override
  late final GeneratedColumn<int> fear = GeneratedColumn<int>(
    'fear',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    bannerImagePath,
    fear,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'campaigns';
  @override
  VerificationContext validateIntegrity(
    Insertable<Campaign> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('banner_image_path')) {
      context.handle(
        _bannerImagePathMeta,
        bannerImagePath.isAcceptableOrUnknown(
          data['banner_image_path']!,
          _bannerImagePathMeta,
        ),
      );
    }
    if (data.containsKey('fear')) {
      context.handle(
        _fearMeta,
        fear.isAcceptableOrUnknown(data['fear']!, _fearMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Campaign map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Campaign(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      bannerImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}banner_image_path'],
      ),
      fear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fear'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CampaignsTable createAlias(String alias) {
    return $CampaignsTable(attachedDatabase, alias);
  }
}

class Campaign extends DataClass implements Insertable<Campaign> {
  final String id;
  final String name;
  final String description;
  final String? bannerImagePath;
  final int fear;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Campaign({
    required this.id,
    required this.name,
    required this.description,
    this.bannerImagePath,
    required this.fear,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || bannerImagePath != null) {
      map['banner_image_path'] = Variable<String>(bannerImagePath);
    }
    map['fear'] = Variable<int>(fear);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CampaignsCompanion toCompanion(bool nullToAbsent) {
    return CampaignsCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      bannerImagePath: bannerImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(bannerImagePath),
      fear: Value(fear),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Campaign.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Campaign(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      bannerImagePath: serializer.fromJson<String?>(json['bannerImagePath']),
      fear: serializer.fromJson<int>(json['fear']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'bannerImagePath': serializer.toJson<String?>(bannerImagePath),
      'fear': serializer.toJson<int>(fear),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Campaign copyWith({
    String? id,
    String? name,
    String? description,
    Value<String?> bannerImagePath = const Value.absent(),
    int? fear,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Campaign(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    bannerImagePath: bannerImagePath.present
        ? bannerImagePath.value
        : this.bannerImagePath,
    fear: fear ?? this.fear,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Campaign copyWithCompanion(CampaignsCompanion data) {
    return Campaign(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      bannerImagePath: data.bannerImagePath.present
          ? data.bannerImagePath.value
          : this.bannerImagePath,
      fear: data.fear.present ? data.fear.value : this.fear,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Campaign(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('bannerImagePath: $bannerImagePath, ')
          ..write('fear: $fear, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    bannerImagePath,
    fear,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Campaign &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.bannerImagePath == this.bannerImagePath &&
          other.fear == this.fear &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CampaignsCompanion extends UpdateCompanion<Campaign> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> bannerImagePath;
  final Value<int> fear;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CampaignsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.bannerImagePath = const Value.absent(),
    this.fear = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CampaignsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.bannerImagePath = const Value.absent(),
    this.fear = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Campaign> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? bannerImagePath,
    Expression<int>? fear,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (bannerImagePath != null) 'banner_image_path': bannerImagePath,
      if (fear != null) 'fear': fear,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CampaignsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? bannerImagePath,
    Value<int>? fear,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CampaignsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      bannerImagePath: bannerImagePath ?? this.bannerImagePath,
      fear: fear ?? this.fear,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (bannerImagePath.present) {
      map['banner_image_path'] = Variable<String>(bannerImagePath.value);
    }
    if (fear.present) {
      map['fear'] = Variable<int>(fear.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CampaignsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('bannerImagePath: $bannerImagePath, ')
          ..write('fear: $fear, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMarkdownMeta = const VerificationMeta(
    'contentMarkdown',
  );
  @override
  late final GeneratedColumn<String> contentMarkdown = GeneratedColumn<String>(
    'content_markdown',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gmOnlyMeta = const VerificationMeta('gmOnly');
  @override
  late final GeneratedColumn<bool> gmOnly = GeneratedColumn<bool>(
    'gm_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("gm_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    title,
    contentMarkdown,
    isPinned,
    isFavorite,
    deletedAt,
    parentId,
    gmOnly,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Note> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content_markdown')) {
      context.handle(
        _contentMarkdownMeta,
        contentMarkdown.isAcceptableOrUnknown(
          data['content_markdown']!,
          _contentMarkdownMeta,
        ),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('gm_only')) {
      context.handle(
        _gmOnlyMeta,
        gmOnly.isAcceptableOrUnknown(data['gm_only']!, _gmOnlyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      contentMarkdown: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_markdown'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      gmOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}gm_only'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Note extends DataClass implements Insertable<Note> {
  final String id;
  final String campaignId;
  final String title;
  final String contentMarkdown;
  final bool isPinned;
  final bool isFavorite;

  /// Set when the note is in the trash; null means active (ADR-015).
  final DateTime? deletedAt;

  /// Parent note for subpages. No foreign key: the repository enforces depth,
  /// cycles and re-parenting on delete.
  final String? parentId;

  /// Hidden from every publishable output: Markdown/HTML exports (ADR-016).
  final bool gmOnly;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Note({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.contentMarkdown,
    required this.isPinned,
    required this.isFavorite,
    this.deletedAt,
    this.parentId,
    required this.gmOnly,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['title'] = Variable<String>(title);
    map['content_markdown'] = Variable<String>(contentMarkdown);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_favorite'] = Variable<bool>(isFavorite);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['gm_only'] = Variable<bool>(gmOnly);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      title: Value(title),
      contentMarkdown: Value(contentMarkdown),
      isPinned: Value(isPinned),
      isFavorite: Value(isFavorite),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      gmOnly: Value(gmOnly),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Note.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      title: serializer.fromJson<String>(json['title']),
      contentMarkdown: serializer.fromJson<String>(json['contentMarkdown']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      gmOnly: serializer.fromJson<bool>(json['gmOnly']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'title': serializer.toJson<String>(title),
      'contentMarkdown': serializer.toJson<String>(contentMarkdown),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'parentId': serializer.toJson<String?>(parentId),
      'gmOnly': serializer.toJson<bool>(gmOnly),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Note copyWith({
    String? id,
    String? campaignId,
    String? title,
    String? contentMarkdown,
    bool? isPinned,
    bool? isFavorite,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> parentId = const Value.absent(),
    bool? gmOnly,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Note(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    title: title ?? this.title,
    contentMarkdown: contentMarkdown ?? this.contentMarkdown,
    isPinned: isPinned ?? this.isPinned,
    isFavorite: isFavorite ?? this.isFavorite,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    parentId: parentId.present ? parentId.value : this.parentId,
    gmOnly: gmOnly ?? this.gmOnly,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      title: data.title.present ? data.title.value : this.title,
      contentMarkdown: data.contentMarkdown.present
          ? data.contentMarkdown.value
          : this.contentMarkdown,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      gmOnly: data.gmOnly.present ? data.gmOnly.value : this.gmOnly,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('title: $title, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('isPinned: $isPinned, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('parentId: $parentId, ')
          ..write('gmOnly: $gmOnly, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    title,
    contentMarkdown,
    isPinned,
    isFavorite,
    deletedAt,
    parentId,
    gmOnly,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.title == this.title &&
          other.contentMarkdown == this.contentMarkdown &&
          other.isPinned == this.isPinned &&
          other.isFavorite == this.isFavorite &&
          other.deletedAt == this.deletedAt &&
          other.parentId == this.parentId &&
          other.gmOnly == this.gmOnly &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> title;
  final Value<String> contentMarkdown;
  final Value<bool> isPinned;
  final Value<bool> isFavorite;
  final Value<DateTime?> deletedAt;
  final Value<String?> parentId;
  final Value<bool> gmOnly;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.title = const Value.absent(),
    this.contentMarkdown = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.parentId = const Value.absent(),
    this.gmOnly = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required String title,
    this.contentMarkdown = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.parentId = const Value.absent(),
    this.gmOnly = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       title = Value(title);
  static Insertable<Note> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? title,
    Expression<String>? contentMarkdown,
    Expression<bool>? isPinned,
    Expression<bool>? isFavorite,
    Expression<DateTime>? deletedAt,
    Expression<String>? parentId,
    Expression<bool>? gmOnly,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (title != null) 'title': title,
      if (contentMarkdown != null) 'content_markdown': contentMarkdown,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (parentId != null) 'parent_id': parentId,
      if (gmOnly != null) 'gm_only': gmOnly,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? title,
    Value<String>? contentMarkdown,
    Value<bool>? isPinned,
    Value<bool>? isFavorite,
    Value<DateTime?>? deletedAt,
    Value<String?>? parentId,
    Value<bool>? gmOnly,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      title: title ?? this.title,
      contentMarkdown: contentMarkdown ?? this.contentMarkdown,
      isPinned: isPinned ?? this.isPinned,
      isFavorite: isFavorite ?? this.isFavorite,
      deletedAt: deletedAt ?? this.deletedAt,
      parentId: parentId ?? this.parentId,
      gmOnly: gmOnly ?? this.gmOnly,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (contentMarkdown.present) {
      map['content_markdown'] = Variable<String>(contentMarkdown.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (gmOnly.present) {
      map['gm_only'] = Variable<bool>(gmOnly.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('title: $title, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('isPinned: $isPinned, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('parentId: $parentId, ')
          ..write('gmOnly: $gmOnly, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SessionStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SessionStatus.planned.name),
      ).withConverter<SessionStatus>($SessionsTable.$converterstatus);
  static const VerificationMeta _recapNoteIdMeta = const VerificationMeta(
    'recapNoteId',
  );
  @override
  late final GeneratedColumn<String> recapNoteId = GeneratedColumn<String>(
    'recap_note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notes (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _scratchpadContentMeta = const VerificationMeta(
    'scratchpadContent',
  );
  @override
  late final GeneratedColumn<String> scratchpadContent =
      GeneratedColumn<String>(
        'scratchpad_content',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    number,
    title,
    date,
    status,
    recapNoteId,
    scratchpadContent,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('recap_note_id')) {
      context.handle(
        _recapNoteIdMeta,
        recapNoteId.isAcceptableOrUnknown(
          data['recap_note_id']!,
          _recapNoteIdMeta,
        ),
      );
    }
    if (data.containsKey('scratchpad_content')) {
      context.handle(
        _scratchpadContentMeta,
        scratchpadContent.isAcceptableOrUnknown(
          data['scratchpad_content']!,
          _scratchpadContentMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      status: $SessionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      recapNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recap_note_id'],
      ),
      scratchpadContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scratchpad_content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SessionStatus, String, String> $converterstatus =
      const EnumNameConverter<SessionStatus>(SessionStatus.values);
}

class Session extends DataClass implements Insertable<Session> {
  final String id;
  final String campaignId;
  final int number;
  final String title;
  final DateTime date;
  final SessionStatus status;
  final String? recapNoteId;
  final String scratchpadContent;
  final DateTime createdAt;
  const Session({
    required this.id,
    required this.campaignId,
    required this.number,
    required this.title,
    required this.date,
    required this.status,
    this.recapNoteId,
    required this.scratchpadContent,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['number'] = Variable<int>(number);
    map['title'] = Variable<String>(title);
    map['date'] = Variable<DateTime>(date);
    {
      map['status'] = Variable<String>(
        $SessionsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || recapNoteId != null) {
      map['recap_note_id'] = Variable<String>(recapNoteId);
    }
    map['scratchpad_content'] = Variable<String>(scratchpadContent);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      number: Value(number),
      title: Value(title),
      date: Value(date),
      status: Value(status),
      recapNoteId: recapNoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(recapNoteId),
      scratchpadContent: Value(scratchpadContent),
      createdAt: Value(createdAt),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      number: serializer.fromJson<int>(json['number']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<DateTime>(json['date']),
      status: $SessionsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      recapNoteId: serializer.fromJson<String?>(json['recapNoteId']),
      scratchpadContent: serializer.fromJson<String>(json['scratchpadContent']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'number': serializer.toJson<int>(number),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<DateTime>(date),
      'status': serializer.toJson<String>(
        $SessionsTable.$converterstatus.toJson(status),
      ),
      'recapNoteId': serializer.toJson<String?>(recapNoteId),
      'scratchpadContent': serializer.toJson<String>(scratchpadContent),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Session copyWith({
    String? id,
    String? campaignId,
    int? number,
    String? title,
    DateTime? date,
    SessionStatus? status,
    Value<String?> recapNoteId = const Value.absent(),
    String? scratchpadContent,
    DateTime? createdAt,
  }) => Session(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    number: number ?? this.number,
    title: title ?? this.title,
    date: date ?? this.date,
    status: status ?? this.status,
    recapNoteId: recapNoteId.present ? recapNoteId.value : this.recapNoteId,
    scratchpadContent: scratchpadContent ?? this.scratchpadContent,
    createdAt: createdAt ?? this.createdAt,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      number: data.number.present ? data.number.value : this.number,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      status: data.status.present ? data.status.value : this.status,
      recapNoteId: data.recapNoteId.present
          ? data.recapNoteId.value
          : this.recapNoteId,
      scratchpadContent: data.scratchpadContent.present
          ? data.scratchpadContent.value
          : this.scratchpadContent,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('recapNoteId: $recapNoteId, ')
          ..write('scratchpadContent: $scratchpadContent, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    number,
    title,
    date,
    status,
    recapNoteId,
    scratchpadContent,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.number == this.number &&
          other.title == this.title &&
          other.date == this.date &&
          other.status == this.status &&
          other.recapNoteId == this.recapNoteId &&
          other.scratchpadContent == this.scratchpadContent &&
          other.createdAt == this.createdAt);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<int> number;
  final Value<String> title;
  final Value<DateTime> date;
  final Value<SessionStatus> status;
  final Value<String?> recapNoteId;
  final Value<String> scratchpadContent;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.status = const Value.absent(),
    this.recapNoteId = const Value.absent(),
    this.scratchpadContent = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required int number,
    this.title = const Value.absent(),
    required DateTime date,
    this.status = const Value.absent(),
    this.recapNoteId = const Value.absent(),
    this.scratchpadContent = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       number = Value(number),
       date = Value(date);
  static Insertable<Session> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<int>? number,
    Expression<String>? title,
    Expression<DateTime>? date,
    Expression<String>? status,
    Expression<String>? recapNoteId,
    Expression<String>? scratchpadContent,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (number != null) 'number': number,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (status != null) 'status': status,
      if (recapNoteId != null) 'recap_note_id': recapNoteId,
      if (scratchpadContent != null) 'scratchpad_content': scratchpadContent,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<int>? number,
    Value<String>? title,
    Value<DateTime>? date,
    Value<SessionStatus>? status,
    Value<String?>? recapNoteId,
    Value<String>? scratchpadContent,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      number: number ?? this.number,
      title: title ?? this.title,
      date: date ?? this.date,
      status: status ?? this.status,
      recapNoteId: recapNoteId ?? this.recapNoteId,
      scratchpadContent: scratchpadContent ?? this.scratchpadContent,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $SessionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (recapNoteId.present) {
      map['recap_note_id'] = Variable<String>(recapNoteId.value);
    }
    if (scratchpadContent.present) {
      map['scratchpad_content'] = Variable<String>(scratchpadContent.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('recapNoteId: $recapNoteId, ')
          ..write('scratchpadContent: $scratchpadContent, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, campaignId, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {campaignId, name},
  ];
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;
  final String campaignId;
  final String name;
  const Tag({required this.id, required this.campaignId, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['name'] = Variable<String>(name);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      name: Value(name),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'name': serializer.toJson<String>(name),
    };
  }

  Tag copyWith({String? id, String? campaignId, String? name}) => Tag(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    name: name ?? this.name,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, campaignId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.name == this.name);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> name;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required String name,
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       name = Value(name);
  static Insertable<Tag> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntityTagsTable extends EntityTags
    with TableInfo<$EntityTagsTable, EntityTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntityTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, tagId, entityType, entityId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entity_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntityTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {tagId, entityType, entityId},
  ];
  @override
  EntityTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntityTag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
    );
  }

  @override
  $EntityTagsTable createAlias(String alias) {
    return $EntityTagsTable(attachedDatabase, alias);
  }
}

class EntityTag extends DataClass implements Insertable<EntityTag> {
  final String id;
  final String tagId;
  final String entityType;
  final String entityId;
  const EntityTag({
    required this.id,
    required this.tagId,
    required this.entityType,
    required this.entityId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tag_id'] = Variable<String>(tagId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    return map;
  }

  EntityTagsCompanion toCompanion(bool nullToAbsent) {
    return EntityTagsCompanion(
      id: Value(id),
      tagId: Value(tagId),
      entityType: Value(entityType),
      entityId: Value(entityId),
    );
  }

  factory EntityTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntityTag(
      id: serializer.fromJson<String>(json['id']),
      tagId: serializer.fromJson<String>(json['tagId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tagId': serializer.toJson<String>(tagId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
    };
  }

  EntityTag copyWith({
    String? id,
    String? tagId,
    String? entityType,
    String? entityId,
  }) => EntityTag(
    id: id ?? this.id,
    tagId: tagId ?? this.tagId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
  );
  EntityTag copyWithCompanion(EntityTagsCompanion data) {
    return EntityTag(
      id: data.id.present ? data.id.value : this.id,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntityTag(')
          ..write('id: $id, ')
          ..write('tagId: $tagId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tagId, entityType, entityId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntityTag &&
          other.id == this.id &&
          other.tagId == this.tagId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId);
}

class EntityTagsCompanion extends UpdateCompanion<EntityTag> {
  final Value<String> id;
  final Value<String> tagId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<int> rowid;
  const EntityTagsCompanion({
    this.id = const Value.absent(),
    this.tagId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntityTagsCompanion.insert({
    this.id = const Value.absent(),
    required String tagId,
    required String entityType,
    required String entityId,
    this.rowid = const Value.absent(),
  }) : tagId = Value(tagId),
       entityType = Value(entityType),
       entityId = Value(entityId);
  static Insertable<EntityTag> custom({
    Expression<String>? id,
    Expression<String>? tagId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tagId != null) 'tag_id': tagId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntityTagsCompanion copyWith({
    Value<String>? id,
    Value<String>? tagId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<int>? rowid,
  }) {
    return EntityTagsCompanion(
      id: id ?? this.id,
      tagId: tagId ?? this.tagId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntityTagsCompanion(')
          ..write('id: $id, ')
          ..write('tagId: $tagId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntityLinksTable extends EntityLinks
    with TableInfo<$EntityLinksTable, EntityLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntityLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetTypeMeta = const VerificationMeta(
    'targetType',
  );
  @override
  late final GeneratedColumn<String> targetType = GeneratedColumn<String>(
    'target_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relationLabelMeta = const VerificationMeta(
    'relationLabel',
  );
  @override
  late final GeneratedColumn<String> relationLabel = GeneratedColumn<String>(
    'relation_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    sourceType,
    sourceId,
    targetType,
    targetId,
    relationLabel,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entity_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntityLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('target_type')) {
      context.handle(
        _targetTypeMeta,
        targetType.isAcceptableOrUnknown(data['target_type']!, _targetTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_targetTypeMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('relation_label')) {
      context.handle(
        _relationLabelMeta,
        relationLabel.isAcceptableOrUnknown(
          data['relation_label']!,
          _relationLabelMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceType, sourceId, targetType, targetId},
  ];
  @override
  EntityLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntityLink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      targetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_type'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      relationLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relation_label'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EntityLinksTable createAlias(String alias) {
    return $EntityLinksTable(attachedDatabase, alias);
  }
}

class EntityLink extends DataClass implements Insertable<EntityLink> {
  final String id;
  final String campaignId;
  final String sourceType;
  final String sourceId;
  final String targetType;
  final String targetId;
  final String? relationLabel;
  final DateTime createdAt;
  const EntityLink({
    required this.id,
    required this.campaignId,
    required this.sourceType,
    required this.sourceId,
    required this.targetType,
    required this.targetId,
    this.relationLabel,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['source_type'] = Variable<String>(sourceType);
    map['source_id'] = Variable<String>(sourceId);
    map['target_type'] = Variable<String>(targetType);
    map['target_id'] = Variable<String>(targetId);
    if (!nullToAbsent || relationLabel != null) {
      map['relation_label'] = Variable<String>(relationLabel);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EntityLinksCompanion toCompanion(bool nullToAbsent) {
    return EntityLinksCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      sourceType: Value(sourceType),
      sourceId: Value(sourceId),
      targetType: Value(targetType),
      targetId: Value(targetId),
      relationLabel: relationLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(relationLabel),
      createdAt: Value(createdAt),
    );
  }

  factory EntityLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntityLink(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      targetType: serializer.fromJson<String>(json['targetType']),
      targetId: serializer.fromJson<String>(json['targetId']),
      relationLabel: serializer.fromJson<String?>(json['relationLabel']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'sourceType': serializer.toJson<String>(sourceType),
      'sourceId': serializer.toJson<String>(sourceId),
      'targetType': serializer.toJson<String>(targetType),
      'targetId': serializer.toJson<String>(targetId),
      'relationLabel': serializer.toJson<String?>(relationLabel),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  EntityLink copyWith({
    String? id,
    String? campaignId,
    String? sourceType,
    String? sourceId,
    String? targetType,
    String? targetId,
    Value<String?> relationLabel = const Value.absent(),
    DateTime? createdAt,
  }) => EntityLink(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    sourceType: sourceType ?? this.sourceType,
    sourceId: sourceId ?? this.sourceId,
    targetType: targetType ?? this.targetType,
    targetId: targetId ?? this.targetId,
    relationLabel: relationLabel.present
        ? relationLabel.value
        : this.relationLabel,
    createdAt: createdAt ?? this.createdAt,
  );
  EntityLink copyWithCompanion(EntityLinksCompanion data) {
    return EntityLink(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      targetType: data.targetType.present
          ? data.targetType.value
          : this.targetType,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      relationLabel: data.relationLabel.present
          ? data.relationLabel.value
          : this.relationLabel,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntityLink(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('relationLabel: $relationLabel, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    sourceType,
    sourceId,
    targetType,
    targetId,
    relationLabel,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntityLink &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.targetType == this.targetType &&
          other.targetId == this.targetId &&
          other.relationLabel == this.relationLabel &&
          other.createdAt == this.createdAt);
}

class EntityLinksCompanion extends UpdateCompanion<EntityLink> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> sourceType;
  final Value<String> sourceId;
  final Value<String> targetType;
  final Value<String> targetId;
  final Value<String?> relationLabel;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const EntityLinksCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.relationLabel = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntityLinksCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required String sourceType,
    required String sourceId,
    required String targetType,
    required String targetId,
    this.relationLabel = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       sourceType = Value(sourceType),
       sourceId = Value(sourceId),
       targetType = Value(targetType),
       targetId = Value(targetId);
  static Insertable<EntityLink> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? sourceType,
    Expression<String>? sourceId,
    Expression<String>? targetType,
    Expression<String>? targetId,
    Expression<String>? relationLabel,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (targetType != null) 'target_type': targetType,
      if (targetId != null) 'target_id': targetId,
      if (relationLabel != null) 'relation_label': relationLabel,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntityLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? sourceType,
    Value<String>? sourceId,
    Value<String>? targetType,
    Value<String>? targetId,
    Value<String?>? relationLabel,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return EntityLinksCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      relationLabel: relationLabel ?? this.relationLabel,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (targetType.present) {
      map['target_type'] = Variable<String>(targetType.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (relationLabel.present) {
      map['relation_label'] = Variable<String>(relationLabel.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntityLinksCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('relationLabel: $relationLabel, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CharactersTable extends Characters
    with TableInfo<$CharactersTable, Character> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CharactersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _classNameMeta = const VerificationMeta(
    'className',
  );
  @override
  late final GeneratedColumn<String> className = GeneratedColumn<String>(
    'class_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _hpMeta = const VerificationMeta('hp');
  @override
  late final GeneratedColumn<int> hp = GeneratedColumn<int>(
    'hp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hpMaxMeta = const VerificationMeta('hpMax');
  @override
  late final GeneratedColumn<int> hpMax = GeneratedColumn<int>(
    'hp_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stressMeta = const VerificationMeta('stress');
  @override
  late final GeneratedColumn<int> stress = GeneratedColumn<int>(
    'stress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stressMaxMeta = const VerificationMeta(
    'stressMax',
  );
  @override
  late final GeneratedColumn<int> stressMax = GeneratedColumn<int>(
    'stress_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _armorMeta = const VerificationMeta('armor');
  @override
  late final GeneratedColumn<int> armor = GeneratedColumn<int>(
    'armor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _armorMaxMeta = const VerificationMeta(
    'armorMax',
  );
  @override
  late final GeneratedColumn<int> armorMax = GeneratedColumn<int>(
    'armor_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hopeMeta = const VerificationMeta('hope');
  @override
  late final GeneratedColumn<int> hope = GeneratedColumn<int>(
    'hope',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _portraitPathMeta = const VerificationMeta(
    'portraitPath',
  );
  @override
  late final GeneratedColumn<String> portraitPath = GeneratedColumn<String>(
    'portrait_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    name,
    className,
    level,
    hp,
    hpMax,
    stress,
    stressMax,
    armor,
    armorMax,
    hope,
    portraitPath,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'characters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Character> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('class_name')) {
      context.handle(
        _classNameMeta,
        className.isAcceptableOrUnknown(data['class_name']!, _classNameMeta),
      );
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    }
    if (data.containsKey('hp')) {
      context.handle(_hpMeta, hp.isAcceptableOrUnknown(data['hp']!, _hpMeta));
    }
    if (data.containsKey('hp_max')) {
      context.handle(
        _hpMaxMeta,
        hpMax.isAcceptableOrUnknown(data['hp_max']!, _hpMaxMeta),
      );
    }
    if (data.containsKey('stress')) {
      context.handle(
        _stressMeta,
        stress.isAcceptableOrUnknown(data['stress']!, _stressMeta),
      );
    }
    if (data.containsKey('stress_max')) {
      context.handle(
        _stressMaxMeta,
        stressMax.isAcceptableOrUnknown(data['stress_max']!, _stressMaxMeta),
      );
    }
    if (data.containsKey('armor')) {
      context.handle(
        _armorMeta,
        armor.isAcceptableOrUnknown(data['armor']!, _armorMeta),
      );
    }
    if (data.containsKey('armor_max')) {
      context.handle(
        _armorMaxMeta,
        armorMax.isAcceptableOrUnknown(data['armor_max']!, _armorMaxMeta),
      );
    }
    if (data.containsKey('hope')) {
      context.handle(
        _hopeMeta,
        hope.isAcceptableOrUnknown(data['hope']!, _hopeMeta),
      );
    }
    if (data.containsKey('portrait_path')) {
      context.handle(
        _portraitPathMeta,
        portraitPath.isAcceptableOrUnknown(
          data['portrait_path']!,
          _portraitPathMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Character map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Character(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      className: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}class_name'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      hp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hp'],
      )!,
      hpMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hp_max'],
      )!,
      stress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stress'],
      )!,
      stressMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stress_max'],
      )!,
      armor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}armor'],
      )!,
      armorMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}armor_max'],
      )!,
      hope: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hope'],
      )!,
      portraitPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}portrait_path'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CharactersTable createAlias(String alias) {
    return $CharactersTable(attachedDatabase, alias);
  }
}

class Character extends DataClass implements Insertable<Character> {
  final String id;
  final String campaignId;
  final String name;
  final String className;
  final int level;
  final int hp;
  final int hpMax;
  final int stress;
  final int stressMax;
  final int armor;
  final int armorMax;
  final int hope;
  final String? portraitPath;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Character({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.className,
    required this.level,
    required this.hp,
    required this.hpMax,
    required this.stress,
    required this.stressMax,
    required this.armor,
    required this.armorMax,
    required this.hope,
    this.portraitPath,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['name'] = Variable<String>(name);
    map['class_name'] = Variable<String>(className);
    map['level'] = Variable<int>(level);
    map['hp'] = Variable<int>(hp);
    map['hp_max'] = Variable<int>(hpMax);
    map['stress'] = Variable<int>(stress);
    map['stress_max'] = Variable<int>(stressMax);
    map['armor'] = Variable<int>(armor);
    map['armor_max'] = Variable<int>(armorMax);
    map['hope'] = Variable<int>(hope);
    if (!nullToAbsent || portraitPath != null) {
      map['portrait_path'] = Variable<String>(portraitPath);
    }
    map['notes'] = Variable<String>(notes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CharactersCompanion toCompanion(bool nullToAbsent) {
    return CharactersCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      name: Value(name),
      className: Value(className),
      level: Value(level),
      hp: Value(hp),
      hpMax: Value(hpMax),
      stress: Value(stress),
      stressMax: Value(stressMax),
      armor: Value(armor),
      armorMax: Value(armorMax),
      hope: Value(hope),
      portraitPath: portraitPath == null && nullToAbsent
          ? const Value.absent()
          : Value(portraitPath),
      notes: Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Character.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Character(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      name: serializer.fromJson<String>(json['name']),
      className: serializer.fromJson<String>(json['className']),
      level: serializer.fromJson<int>(json['level']),
      hp: serializer.fromJson<int>(json['hp']),
      hpMax: serializer.fromJson<int>(json['hpMax']),
      stress: serializer.fromJson<int>(json['stress']),
      stressMax: serializer.fromJson<int>(json['stressMax']),
      armor: serializer.fromJson<int>(json['armor']),
      armorMax: serializer.fromJson<int>(json['armorMax']),
      hope: serializer.fromJson<int>(json['hope']),
      portraitPath: serializer.fromJson<String?>(json['portraitPath']),
      notes: serializer.fromJson<String>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'name': serializer.toJson<String>(name),
      'className': serializer.toJson<String>(className),
      'level': serializer.toJson<int>(level),
      'hp': serializer.toJson<int>(hp),
      'hpMax': serializer.toJson<int>(hpMax),
      'stress': serializer.toJson<int>(stress),
      'stressMax': serializer.toJson<int>(stressMax),
      'armor': serializer.toJson<int>(armor),
      'armorMax': serializer.toJson<int>(armorMax),
      'hope': serializer.toJson<int>(hope),
      'portraitPath': serializer.toJson<String?>(portraitPath),
      'notes': serializer.toJson<String>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Character copyWith({
    String? id,
    String? campaignId,
    String? name,
    String? className,
    int? level,
    int? hp,
    int? hpMax,
    int? stress,
    int? stressMax,
    int? armor,
    int? armorMax,
    int? hope,
    Value<String?> portraitPath = const Value.absent(),
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Character(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    name: name ?? this.name,
    className: className ?? this.className,
    level: level ?? this.level,
    hp: hp ?? this.hp,
    hpMax: hpMax ?? this.hpMax,
    stress: stress ?? this.stress,
    stressMax: stressMax ?? this.stressMax,
    armor: armor ?? this.armor,
    armorMax: armorMax ?? this.armorMax,
    hope: hope ?? this.hope,
    portraitPath: portraitPath.present ? portraitPath.value : this.portraitPath,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Character copyWithCompanion(CharactersCompanion data) {
    return Character(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      name: data.name.present ? data.name.value : this.name,
      className: data.className.present ? data.className.value : this.className,
      level: data.level.present ? data.level.value : this.level,
      hp: data.hp.present ? data.hp.value : this.hp,
      hpMax: data.hpMax.present ? data.hpMax.value : this.hpMax,
      stress: data.stress.present ? data.stress.value : this.stress,
      stressMax: data.stressMax.present ? data.stressMax.value : this.stressMax,
      armor: data.armor.present ? data.armor.value : this.armor,
      armorMax: data.armorMax.present ? data.armorMax.value : this.armorMax,
      hope: data.hope.present ? data.hope.value : this.hope,
      portraitPath: data.portraitPath.present
          ? data.portraitPath.value
          : this.portraitPath,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Character(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('className: $className, ')
          ..write('level: $level, ')
          ..write('hp: $hp, ')
          ..write('hpMax: $hpMax, ')
          ..write('stress: $stress, ')
          ..write('stressMax: $stressMax, ')
          ..write('armor: $armor, ')
          ..write('armorMax: $armorMax, ')
          ..write('hope: $hope, ')
          ..write('portraitPath: $portraitPath, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    name,
    className,
    level,
    hp,
    hpMax,
    stress,
    stressMax,
    armor,
    armorMax,
    hope,
    portraitPath,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Character &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.name == this.name &&
          other.className == this.className &&
          other.level == this.level &&
          other.hp == this.hp &&
          other.hpMax == this.hpMax &&
          other.stress == this.stress &&
          other.stressMax == this.stressMax &&
          other.armor == this.armor &&
          other.armorMax == this.armorMax &&
          other.hope == this.hope &&
          other.portraitPath == this.portraitPath &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CharactersCompanion extends UpdateCompanion<Character> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> name;
  final Value<String> className;
  final Value<int> level;
  final Value<int> hp;
  final Value<int> hpMax;
  final Value<int> stress;
  final Value<int> stressMax;
  final Value<int> armor;
  final Value<int> armorMax;
  final Value<int> hope;
  final Value<String?> portraitPath;
  final Value<String> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CharactersCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.name = const Value.absent(),
    this.className = const Value.absent(),
    this.level = const Value.absent(),
    this.hp = const Value.absent(),
    this.hpMax = const Value.absent(),
    this.stress = const Value.absent(),
    this.stressMax = const Value.absent(),
    this.armor = const Value.absent(),
    this.armorMax = const Value.absent(),
    this.hope = const Value.absent(),
    this.portraitPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CharactersCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required String name,
    this.className = const Value.absent(),
    this.level = const Value.absent(),
    this.hp = const Value.absent(),
    this.hpMax = const Value.absent(),
    this.stress = const Value.absent(),
    this.stressMax = const Value.absent(),
    this.armor = const Value.absent(),
    this.armorMax = const Value.absent(),
    this.hope = const Value.absent(),
    this.portraitPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       name = Value(name);
  static Insertable<Character> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? name,
    Expression<String>? className,
    Expression<int>? level,
    Expression<int>? hp,
    Expression<int>? hpMax,
    Expression<int>? stress,
    Expression<int>? stressMax,
    Expression<int>? armor,
    Expression<int>? armorMax,
    Expression<int>? hope,
    Expression<String>? portraitPath,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (name != null) 'name': name,
      if (className != null) 'class_name': className,
      if (level != null) 'level': level,
      if (hp != null) 'hp': hp,
      if (hpMax != null) 'hp_max': hpMax,
      if (stress != null) 'stress': stress,
      if (stressMax != null) 'stress_max': stressMax,
      if (armor != null) 'armor': armor,
      if (armorMax != null) 'armor_max': armorMax,
      if (hope != null) 'hope': hope,
      if (portraitPath != null) 'portrait_path': portraitPath,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CharactersCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? name,
    Value<String>? className,
    Value<int>? level,
    Value<int>? hp,
    Value<int>? hpMax,
    Value<int>? stress,
    Value<int>? stressMax,
    Value<int>? armor,
    Value<int>? armorMax,
    Value<int>? hope,
    Value<String?>? portraitPath,
    Value<String>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CharactersCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      name: name ?? this.name,
      className: className ?? this.className,
      level: level ?? this.level,
      hp: hp ?? this.hp,
      hpMax: hpMax ?? this.hpMax,
      stress: stress ?? this.stress,
      stressMax: stressMax ?? this.stressMax,
      armor: armor ?? this.armor,
      armorMax: armorMax ?? this.armorMax,
      hope: hope ?? this.hope,
      portraitPath: portraitPath ?? this.portraitPath,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (className.present) {
      map['class_name'] = Variable<String>(className.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (hp.present) {
      map['hp'] = Variable<int>(hp.value);
    }
    if (hpMax.present) {
      map['hp_max'] = Variable<int>(hpMax.value);
    }
    if (stress.present) {
      map['stress'] = Variable<int>(stress.value);
    }
    if (stressMax.present) {
      map['stress_max'] = Variable<int>(stressMax.value);
    }
    if (armor.present) {
      map['armor'] = Variable<int>(armor.value);
    }
    if (armorMax.present) {
      map['armor_max'] = Variable<int>(armorMax.value);
    }
    if (hope.present) {
      map['hope'] = Variable<int>(hope.value);
    }
    if (portraitPath.present) {
      map['portrait_path'] = Variable<String>(portraitPath.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CharactersCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('className: $className, ')
          ..write('level: $level, ')
          ..write('hp: $hp, ')
          ..write('hpMax: $hpMax, ')
          ..write('stress: $stress, ')
          ..write('stressMax: $stressMax, ')
          ..write('armor: $armor, ')
          ..write('armorMax: $armorMax, ')
          ..write('hope: $hope, ')
          ..write('portraitPath: $portraitPath, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CountdownsTable extends Countdowns
    with TableInfo<$CountdownsTable, Countdown> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CountdownsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CountdownType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(CountdownType.numeric.name),
      ).withConverter<CountdownType>($CountdownsTable.$convertertype);
  static const VerificationMeta _currentValueMeta = const VerificationMeta(
    'currentValue',
  );
  @override
  late final GeneratedColumn<int> currentValue = GeneratedColumn<int>(
    'current_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _maxValueMeta = const VerificationMeta(
    'maxValue',
  );
  @override
  late final GeneratedColumn<int> maxValue = GeneratedColumn<int>(
    'max_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    sessionId,
    name,
    type,
    currentValue,
    maxValue,
    isPinned,
    isCompleted,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'countdowns';
  @override
  VerificationContext validateIntegrity(
    Insertable<Countdown> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('current_value')) {
      context.handle(
        _currentValueMeta,
        currentValue.isAcceptableOrUnknown(
          data['current_value']!,
          _currentValueMeta,
        ),
      );
    }
    if (data.containsKey('max_value')) {
      context.handle(
        _maxValueMeta,
        maxValue.isAcceptableOrUnknown(data['max_value']!, _maxValueMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Countdown map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Countdown(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $CountdownsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      currentValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_value'],
      )!,
      maxValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_value'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CountdownsTable createAlias(String alias) {
    return $CountdownsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CountdownType, String, String> $convertertype =
      const EnumNameConverter<CountdownType>(CountdownType.values);
}

class Countdown extends DataClass implements Insertable<Countdown> {
  final String id;
  final String campaignId;
  final String? sessionId;
  final String name;
  final CountdownType type;
  final int currentValue;
  final int maxValue;
  final bool isPinned;
  final bool isCompleted;
  final DateTime createdAt;
  const Countdown({
    required this.id,
    required this.campaignId,
    this.sessionId,
    required this.name,
    required this.type,
    required this.currentValue,
    required this.maxValue,
    required this.isPinned,
    required this.isCompleted,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<String>(
        $CountdownsTable.$convertertype.toSql(type),
      );
    }
    map['current_value'] = Variable<int>(currentValue);
    map['max_value'] = Variable<int>(maxValue);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CountdownsCompanion toCompanion(bool nullToAbsent) {
    return CountdownsCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      name: Value(name),
      type: Value(type),
      currentValue: Value(currentValue),
      maxValue: Value(maxValue),
      isPinned: Value(isPinned),
      isCompleted: Value(isCompleted),
      createdAt: Value(createdAt),
    );
  }

  factory Countdown.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Countdown(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      name: serializer.fromJson<String>(json['name']),
      type: $CountdownsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      currentValue: serializer.fromJson<int>(json['currentValue']),
      maxValue: serializer.fromJson<int>(json['maxValue']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'sessionId': serializer.toJson<String?>(sessionId),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(
        $CountdownsTable.$convertertype.toJson(type),
      ),
      'currentValue': serializer.toJson<int>(currentValue),
      'maxValue': serializer.toJson<int>(maxValue),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Countdown copyWith({
    String? id,
    String? campaignId,
    Value<String?> sessionId = const Value.absent(),
    String? name,
    CountdownType? type,
    int? currentValue,
    int? maxValue,
    bool? isPinned,
    bool? isCompleted,
    DateTime? createdAt,
  }) => Countdown(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    name: name ?? this.name,
    type: type ?? this.type,
    currentValue: currentValue ?? this.currentValue,
    maxValue: maxValue ?? this.maxValue,
    isPinned: isPinned ?? this.isPinned,
    isCompleted: isCompleted ?? this.isCompleted,
    createdAt: createdAt ?? this.createdAt,
  );
  Countdown copyWithCompanion(CountdownsCompanion data) {
    return Countdown(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      currentValue: data.currentValue.present
          ? data.currentValue.value
          : this.currentValue,
      maxValue: data.maxValue.present ? data.maxValue.value : this.maxValue,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Countdown(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('currentValue: $currentValue, ')
          ..write('maxValue: $maxValue, ')
          ..write('isPinned: $isPinned, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    sessionId,
    name,
    type,
    currentValue,
    maxValue,
    isPinned,
    isCompleted,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Countdown &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.sessionId == this.sessionId &&
          other.name == this.name &&
          other.type == this.type &&
          other.currentValue == this.currentValue &&
          other.maxValue == this.maxValue &&
          other.isPinned == this.isPinned &&
          other.isCompleted == this.isCompleted &&
          other.createdAt == this.createdAt);
}

class CountdownsCompanion extends UpdateCompanion<Countdown> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String?> sessionId;
  final Value<String> name;
  final Value<CountdownType> type;
  final Value<int> currentValue;
  final Value<int> maxValue;
  final Value<bool> isPinned;
  final Value<bool> isCompleted;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CountdownsCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.currentValue = const Value.absent(),
    this.maxValue = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CountdownsCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    this.sessionId = const Value.absent(),
    required String name,
    this.type = const Value.absent(),
    this.currentValue = const Value.absent(),
    this.maxValue = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       name = Value(name);
  static Insertable<Countdown> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? sessionId,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? currentValue,
    Expression<int>? maxValue,
    Expression<bool>? isPinned,
    Expression<bool>? isCompleted,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (sessionId != null) 'session_id': sessionId,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (currentValue != null) 'current_value': currentValue,
      if (maxValue != null) 'max_value': maxValue,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CountdownsCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String?>? sessionId,
    Value<String>? name,
    Value<CountdownType>? type,
    Value<int>? currentValue,
    Value<int>? maxValue,
    Value<bool>? isPinned,
    Value<bool>? isCompleted,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CountdownsCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      sessionId: sessionId ?? this.sessionId,
      name: name ?? this.name,
      type: type ?? this.type,
      currentValue: currentValue ?? this.currentValue,
      maxValue: maxValue ?? this.maxValue,
      isPinned: isPinned ?? this.isPinned,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $CountdownsTable.$convertertype.toSql(type.value),
      );
    }
    if (currentValue.present) {
      map['current_value'] = Variable<int>(currentValue.value);
    }
    if (maxValue.present) {
      map['max_value'] = Variable<int>(maxValue.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CountdownsCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('currentValue: $currentValue, ')
          ..write('maxValue: $maxValue, ')
          ..write('isPinned: $isPinned, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FearHistoryTable extends FearHistory
    with TableInfo<$FearHistoryTable, FearHistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FearHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _deltaMeta = const VerificationMeta('delta');
  @override
  late final GeneratedColumn<int> delta = GeneratedColumn<int>(
    'delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newValueMeta = const VerificationMeta(
    'newValue',
  );
  @override
  late final GeneratedColumn<int> newValue = GeneratedColumn<int>(
    'new_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    sessionId,
    delta,
    newValue,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fear_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<FearHistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('delta')) {
      context.handle(
        _deltaMeta,
        delta.isAcceptableOrUnknown(data['delta']!, _deltaMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaMeta);
    }
    if (data.containsKey('new_value')) {
      context.handle(
        _newValueMeta,
        newValue.isAcceptableOrUnknown(data['new_value']!, _newValueMeta),
      );
    } else if (isInserting) {
      context.missing(_newValueMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FearHistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FearHistoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      delta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta'],
      )!,
      newValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_value'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FearHistoryTable createAlias(String alias) {
    return $FearHistoryTable(attachedDatabase, alias);
  }
}

class FearHistoryEntry extends DataClass
    implements Insertable<FearHistoryEntry> {
  final String id;
  final String campaignId;
  final String? sessionId;
  final int delta;
  final int newValue;
  final DateTime createdAt;
  const FearHistoryEntry({
    required this.id,
    required this.campaignId,
    this.sessionId,
    required this.delta,
    required this.newValue,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    map['delta'] = Variable<int>(delta);
    map['new_value'] = Variable<int>(newValue);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FearHistoryCompanion toCompanion(bool nullToAbsent) {
    return FearHistoryCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      delta: Value(delta),
      newValue: Value(newValue),
      createdAt: Value(createdAt),
    );
  }

  factory FearHistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FearHistoryEntry(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      delta: serializer.fromJson<int>(json['delta']),
      newValue: serializer.fromJson<int>(json['newValue']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'sessionId': serializer.toJson<String?>(sessionId),
      'delta': serializer.toJson<int>(delta),
      'newValue': serializer.toJson<int>(newValue),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FearHistoryEntry copyWith({
    String? id,
    String? campaignId,
    Value<String?> sessionId = const Value.absent(),
    int? delta,
    int? newValue,
    DateTime? createdAt,
  }) => FearHistoryEntry(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    delta: delta ?? this.delta,
    newValue: newValue ?? this.newValue,
    createdAt: createdAt ?? this.createdAt,
  );
  FearHistoryEntry copyWithCompanion(FearHistoryCompanion data) {
    return FearHistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      delta: data.delta.present ? data.delta.value : this.delta,
      newValue: data.newValue.present ? data.newValue.value : this.newValue,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FearHistoryEntry(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('sessionId: $sessionId, ')
          ..write('delta: $delta, ')
          ..write('newValue: $newValue, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, campaignId, sessionId, delta, newValue, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FearHistoryEntry &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.sessionId == this.sessionId &&
          other.delta == this.delta &&
          other.newValue == this.newValue &&
          other.createdAt == this.createdAt);
}

class FearHistoryCompanion extends UpdateCompanion<FearHistoryEntry> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String?> sessionId;
  final Value<int> delta;
  final Value<int> newValue;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FearHistoryCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.delta = const Value.absent(),
    this.newValue = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FearHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    this.sessionId = const Value.absent(),
    required int delta,
    required int newValue,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       delta = Value(delta),
       newValue = Value(newValue);
  static Insertable<FearHistoryEntry> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? sessionId,
    Expression<int>? delta,
    Expression<int>? newValue,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (sessionId != null) 'session_id': sessionId,
      if (delta != null) 'delta': delta,
      if (newValue != null) 'new_value': newValue,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FearHistoryCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String?>? sessionId,
    Value<int>? delta,
    Value<int>? newValue,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FearHistoryCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      sessionId: sessionId ?? this.sessionId,
      delta: delta ?? this.delta,
      newValue: newValue ?? this.newValue,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (delta.present) {
      map['delta'] = Variable<int>(delta.value);
    }
    if (newValue.present) {
      map['new_value'] = Variable<int>(newValue.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FearHistoryCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('sessionId: $sessionId, ')
          ..write('delta: $delta, ')
          ..write('newValue: $newValue, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdversariesTable extends Adversaries
    with TableInfo<$AdversariesTable, Adversary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdversariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<int> tier = GeneratedColumn<int>(
    'tier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _motivesAndTacticsMeta = const VerificationMeta(
    'motivesAndTactics',
  );
  @override
  late final GeneratedColumn<String> motivesAndTactics =
      GeneratedColumn<String>(
        'motives_and_tactics',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _thresholdsMeta = const VerificationMeta(
    'thresholds',
  );
  @override
  late final GeneratedColumn<String> thresholds = GeneratedColumn<String>(
    'thresholds',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _hpMaxMeta = const VerificationMeta('hpMax');
  @override
  late final GeneratedColumn<int> hpMax = GeneratedColumn<int>(
    'hp_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stressMaxMeta = const VerificationMeta(
    'stressMax',
  );
  @override
  late final GeneratedColumn<int> stressMax = GeneratedColumn<int>(
    'stress_max',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attackModifierMeta = const VerificationMeta(
    'attackModifier',
  );
  @override
  late final GeneratedColumn<String> attackModifier = GeneratedColumn<String>(
    'attack_modifier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _attackNameMeta = const VerificationMeta(
    'attackName',
  );
  @override
  late final GeneratedColumn<String> attackName = GeneratedColumn<String>(
    'attack_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _attackRangeMeta = const VerificationMeta(
    'attackRange',
  );
  @override
  late final GeneratedColumn<String> attackRange = GeneratedColumn<String>(
    'attack_range',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _damageMeta = const VerificationMeta('damage');
  @override
  late final GeneratedColumn<String> damage = GeneratedColumn<String>(
    'damage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _experienceMeta = const VerificationMeta(
    'experience',
  );
  @override
  late final GeneratedColumn<String> experience = GeneratedColumn<String>(
    'experience',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _featsJsonMeta = const VerificationMeta(
    'featsJson',
  );
  @override
  late final GeneratedColumn<String> featsJson = GeneratedColumn<String>(
    'feats_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AdversarySource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(AdversarySource.homebrew.name),
      ).withConverter<AdversarySource>($AdversariesTable.$convertersource);
  static const VerificationMeta _sourceBookMeta = const VerificationMeta(
    'sourceBook',
  );
  @override
  late final GeneratedColumn<String> sourceBook = GeneratedColumn<String>(
    'source_book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('core'),
  );
  static const VerificationMeta _defaultLocaleMeta = const VerificationMeta(
    'defaultLocale',
  );
  @override
  late final GeneratedColumn<String> defaultLocale = GeneratedColumn<String>(
    'default_locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    name,
    tier,
    role,
    description,
    motivesAndTactics,
    difficulty,
    thresholds,
    hpMax,
    stressMax,
    attackModifier,
    attackName,
    attackRange,
    damage,
    experience,
    featsJson,
    source,
    sourceBook,
    defaultLocale,
    isFavorite,
    isArchived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adversaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<Adversary> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('motives_and_tactics')) {
      context.handle(
        _motivesAndTacticsMeta,
        motivesAndTactics.isAcceptableOrUnknown(
          data['motives_and_tactics']!,
          _motivesAndTacticsMeta,
        ),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('thresholds')) {
      context.handle(
        _thresholdsMeta,
        thresholds.isAcceptableOrUnknown(data['thresholds']!, _thresholdsMeta),
      );
    }
    if (data.containsKey('hp_max')) {
      context.handle(
        _hpMaxMeta,
        hpMax.isAcceptableOrUnknown(data['hp_max']!, _hpMaxMeta),
      );
    }
    if (data.containsKey('stress_max')) {
      context.handle(
        _stressMaxMeta,
        stressMax.isAcceptableOrUnknown(data['stress_max']!, _stressMaxMeta),
      );
    }
    if (data.containsKey('attack_modifier')) {
      context.handle(
        _attackModifierMeta,
        attackModifier.isAcceptableOrUnknown(
          data['attack_modifier']!,
          _attackModifierMeta,
        ),
      );
    }
    if (data.containsKey('attack_name')) {
      context.handle(
        _attackNameMeta,
        attackName.isAcceptableOrUnknown(data['attack_name']!, _attackNameMeta),
      );
    }
    if (data.containsKey('attack_range')) {
      context.handle(
        _attackRangeMeta,
        attackRange.isAcceptableOrUnknown(
          data['attack_range']!,
          _attackRangeMeta,
        ),
      );
    }
    if (data.containsKey('damage')) {
      context.handle(
        _damageMeta,
        damage.isAcceptableOrUnknown(data['damage']!, _damageMeta),
      );
    }
    if (data.containsKey('experience')) {
      context.handle(
        _experienceMeta,
        experience.isAcceptableOrUnknown(data['experience']!, _experienceMeta),
      );
    }
    if (data.containsKey('feats_json')) {
      context.handle(
        _featsJsonMeta,
        featsJson.isAcceptableOrUnknown(data['feats_json']!, _featsJsonMeta),
      );
    }
    if (data.containsKey('source_book')) {
      context.handle(
        _sourceBookMeta,
        sourceBook.isAcceptableOrUnknown(data['source_book']!, _sourceBookMeta),
      );
    }
    if (data.containsKey('default_locale')) {
      context.handle(
        _defaultLocaleMeta,
        defaultLocale.isAcceptableOrUnknown(
          data['default_locale']!,
          _defaultLocaleMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Adversary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Adversary(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tier'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      motivesAndTactics: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motives_and_tactics'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difficulty'],
      )!,
      thresholds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thresholds'],
      )!,
      hpMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hp_max'],
      )!,
      stressMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stress_max'],
      )!,
      attackModifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attack_modifier'],
      )!,
      attackName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attack_name'],
      )!,
      attackRange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attack_range'],
      )!,
      damage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}damage'],
      )!,
      experience: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}experience'],
      )!,
      featsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feats_json'],
      )!,
      source: $AdversariesTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      sourceBook: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_book'],
      )!,
      defaultLocale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_locale'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
    );
  }

  @override
  $AdversariesTable createAlias(String alias) {
    return $AdversariesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AdversarySource, String, String> $convertersource =
      const EnumNameConverter<AdversarySource>(AdversarySource.values);
}

class Adversary extends DataClass implements Insertable<Adversary> {
  final String id;

  /// Null = global library entry, visible from every campaign. Non-null =
  /// homebrew created for that specific campaign.
  final String? campaignId;
  final String name;
  final int tier;

  /// SRD "type" (Solo, Bruiser, Skulk, ...) — free text, not an enum: the
  /// SRD's own role list isn't something Embervault should hardcode.
  final String role;
  final String description;
  final String motivesAndTactics;
  final int difficulty;
  final String thresholds;
  final int hpMax;
  final int stressMax;
  final String attackModifier;
  final String attackName;
  final String attackRange;
  final String damage;
  final String experience;

  /// Raw `[{name, text}]` feats array, stored as-is for display — see
  /// ARCHITECTURE.md on generic reference content.
  final String featsJson;
  final AdversarySource source;
  final String sourceBook;
  final String defaultLocale;
  final bool isFavorite;

  /// Soft-retirement flag (ADR-008 §4): a builtin row that is no longer part
  /// of the bundled SRD but is still referenced by a saved encounter or other
  /// entity. It is hidden from the library but preserved so existing
  /// encounters keep resolving.
  final bool isArchived;
  const Adversary({
    required this.id,
    this.campaignId,
    required this.name,
    required this.tier,
    required this.role,
    required this.description,
    required this.motivesAndTactics,
    required this.difficulty,
    required this.thresholds,
    required this.hpMax,
    required this.stressMax,
    required this.attackModifier,
    required this.attackName,
    required this.attackRange,
    required this.damage,
    required this.experience,
    required this.featsJson,
    required this.source,
    required this.sourceBook,
    required this.defaultLocale,
    required this.isFavorite,
    required this.isArchived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || campaignId != null) {
      map['campaign_id'] = Variable<String>(campaignId);
    }
    map['name'] = Variable<String>(name);
    map['tier'] = Variable<int>(tier);
    map['role'] = Variable<String>(role);
    map['description'] = Variable<String>(description);
    map['motives_and_tactics'] = Variable<String>(motivesAndTactics);
    map['difficulty'] = Variable<int>(difficulty);
    map['thresholds'] = Variable<String>(thresholds);
    map['hp_max'] = Variable<int>(hpMax);
    map['stress_max'] = Variable<int>(stressMax);
    map['attack_modifier'] = Variable<String>(attackModifier);
    map['attack_name'] = Variable<String>(attackName);
    map['attack_range'] = Variable<String>(attackRange);
    map['damage'] = Variable<String>(damage);
    map['experience'] = Variable<String>(experience);
    map['feats_json'] = Variable<String>(featsJson);
    {
      map['source'] = Variable<String>(
        $AdversariesTable.$convertersource.toSql(source),
      );
    }
    map['source_book'] = Variable<String>(sourceBook);
    map['default_locale'] = Variable<String>(defaultLocale);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['is_archived'] = Variable<bool>(isArchived);
    return map;
  }

  AdversariesCompanion toCompanion(bool nullToAbsent) {
    return AdversariesCompanion(
      id: Value(id),
      campaignId: campaignId == null && nullToAbsent
          ? const Value.absent()
          : Value(campaignId),
      name: Value(name),
      tier: Value(tier),
      role: Value(role),
      description: Value(description),
      motivesAndTactics: Value(motivesAndTactics),
      difficulty: Value(difficulty),
      thresholds: Value(thresholds),
      hpMax: Value(hpMax),
      stressMax: Value(stressMax),
      attackModifier: Value(attackModifier),
      attackName: Value(attackName),
      attackRange: Value(attackRange),
      damage: Value(damage),
      experience: Value(experience),
      featsJson: Value(featsJson),
      source: Value(source),
      sourceBook: Value(sourceBook),
      defaultLocale: Value(defaultLocale),
      isFavorite: Value(isFavorite),
      isArchived: Value(isArchived),
    );
  }

  factory Adversary.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Adversary(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String?>(json['campaignId']),
      name: serializer.fromJson<String>(json['name']),
      tier: serializer.fromJson<int>(json['tier']),
      role: serializer.fromJson<String>(json['role']),
      description: serializer.fromJson<String>(json['description']),
      motivesAndTactics: serializer.fromJson<String>(json['motivesAndTactics']),
      difficulty: serializer.fromJson<int>(json['difficulty']),
      thresholds: serializer.fromJson<String>(json['thresholds']),
      hpMax: serializer.fromJson<int>(json['hpMax']),
      stressMax: serializer.fromJson<int>(json['stressMax']),
      attackModifier: serializer.fromJson<String>(json['attackModifier']),
      attackName: serializer.fromJson<String>(json['attackName']),
      attackRange: serializer.fromJson<String>(json['attackRange']),
      damage: serializer.fromJson<String>(json['damage']),
      experience: serializer.fromJson<String>(json['experience']),
      featsJson: serializer.fromJson<String>(json['featsJson']),
      source: $AdversariesTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      sourceBook: serializer.fromJson<String>(json['sourceBook']),
      defaultLocale: serializer.fromJson<String>(json['defaultLocale']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String?>(campaignId),
      'name': serializer.toJson<String>(name),
      'tier': serializer.toJson<int>(tier),
      'role': serializer.toJson<String>(role),
      'description': serializer.toJson<String>(description),
      'motivesAndTactics': serializer.toJson<String>(motivesAndTactics),
      'difficulty': serializer.toJson<int>(difficulty),
      'thresholds': serializer.toJson<String>(thresholds),
      'hpMax': serializer.toJson<int>(hpMax),
      'stressMax': serializer.toJson<int>(stressMax),
      'attackModifier': serializer.toJson<String>(attackModifier),
      'attackName': serializer.toJson<String>(attackName),
      'attackRange': serializer.toJson<String>(attackRange),
      'damage': serializer.toJson<String>(damage),
      'experience': serializer.toJson<String>(experience),
      'featsJson': serializer.toJson<String>(featsJson),
      'source': serializer.toJson<String>(
        $AdversariesTable.$convertersource.toJson(source),
      ),
      'sourceBook': serializer.toJson<String>(sourceBook),
      'defaultLocale': serializer.toJson<String>(defaultLocale),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'isArchived': serializer.toJson<bool>(isArchived),
    };
  }

  Adversary copyWith({
    String? id,
    Value<String?> campaignId = const Value.absent(),
    String? name,
    int? tier,
    String? role,
    String? description,
    String? motivesAndTactics,
    int? difficulty,
    String? thresholds,
    int? hpMax,
    int? stressMax,
    String? attackModifier,
    String? attackName,
    String? attackRange,
    String? damage,
    String? experience,
    String? featsJson,
    AdversarySource? source,
    String? sourceBook,
    String? defaultLocale,
    bool? isFavorite,
    bool? isArchived,
  }) => Adversary(
    id: id ?? this.id,
    campaignId: campaignId.present ? campaignId.value : this.campaignId,
    name: name ?? this.name,
    tier: tier ?? this.tier,
    role: role ?? this.role,
    description: description ?? this.description,
    motivesAndTactics: motivesAndTactics ?? this.motivesAndTactics,
    difficulty: difficulty ?? this.difficulty,
    thresholds: thresholds ?? this.thresholds,
    hpMax: hpMax ?? this.hpMax,
    stressMax: stressMax ?? this.stressMax,
    attackModifier: attackModifier ?? this.attackModifier,
    attackName: attackName ?? this.attackName,
    attackRange: attackRange ?? this.attackRange,
    damage: damage ?? this.damage,
    experience: experience ?? this.experience,
    featsJson: featsJson ?? this.featsJson,
    source: source ?? this.source,
    sourceBook: sourceBook ?? this.sourceBook,
    defaultLocale: defaultLocale ?? this.defaultLocale,
    isFavorite: isFavorite ?? this.isFavorite,
    isArchived: isArchived ?? this.isArchived,
  );
  Adversary copyWithCompanion(AdversariesCompanion data) {
    return Adversary(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      name: data.name.present ? data.name.value : this.name,
      tier: data.tier.present ? data.tier.value : this.tier,
      role: data.role.present ? data.role.value : this.role,
      description: data.description.present
          ? data.description.value
          : this.description,
      motivesAndTactics: data.motivesAndTactics.present
          ? data.motivesAndTactics.value
          : this.motivesAndTactics,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      thresholds: data.thresholds.present
          ? data.thresholds.value
          : this.thresholds,
      hpMax: data.hpMax.present ? data.hpMax.value : this.hpMax,
      stressMax: data.stressMax.present ? data.stressMax.value : this.stressMax,
      attackModifier: data.attackModifier.present
          ? data.attackModifier.value
          : this.attackModifier,
      attackName: data.attackName.present
          ? data.attackName.value
          : this.attackName,
      attackRange: data.attackRange.present
          ? data.attackRange.value
          : this.attackRange,
      damage: data.damage.present ? data.damage.value : this.damage,
      experience: data.experience.present
          ? data.experience.value
          : this.experience,
      featsJson: data.featsJson.present ? data.featsJson.value : this.featsJson,
      source: data.source.present ? data.source.value : this.source,
      sourceBook: data.sourceBook.present
          ? data.sourceBook.value
          : this.sourceBook,
      defaultLocale: data.defaultLocale.present
          ? data.defaultLocale.value
          : this.defaultLocale,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Adversary(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('tier: $tier, ')
          ..write('role: $role, ')
          ..write('description: $description, ')
          ..write('motivesAndTactics: $motivesAndTactics, ')
          ..write('difficulty: $difficulty, ')
          ..write('thresholds: $thresholds, ')
          ..write('hpMax: $hpMax, ')
          ..write('stressMax: $stressMax, ')
          ..write('attackModifier: $attackModifier, ')
          ..write('attackName: $attackName, ')
          ..write('attackRange: $attackRange, ')
          ..write('damage: $damage, ')
          ..write('experience: $experience, ')
          ..write('featsJson: $featsJson, ')
          ..write('source: $source, ')
          ..write('sourceBook: $sourceBook, ')
          ..write('defaultLocale: $defaultLocale, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    campaignId,
    name,
    tier,
    role,
    description,
    motivesAndTactics,
    difficulty,
    thresholds,
    hpMax,
    stressMax,
    attackModifier,
    attackName,
    attackRange,
    damage,
    experience,
    featsJson,
    source,
    sourceBook,
    defaultLocale,
    isFavorite,
    isArchived,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Adversary &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.name == this.name &&
          other.tier == this.tier &&
          other.role == this.role &&
          other.description == this.description &&
          other.motivesAndTactics == this.motivesAndTactics &&
          other.difficulty == this.difficulty &&
          other.thresholds == this.thresholds &&
          other.hpMax == this.hpMax &&
          other.stressMax == this.stressMax &&
          other.attackModifier == this.attackModifier &&
          other.attackName == this.attackName &&
          other.attackRange == this.attackRange &&
          other.damage == this.damage &&
          other.experience == this.experience &&
          other.featsJson == this.featsJson &&
          other.source == this.source &&
          other.sourceBook == this.sourceBook &&
          other.defaultLocale == this.defaultLocale &&
          other.isFavorite == this.isFavorite &&
          other.isArchived == this.isArchived);
}

class AdversariesCompanion extends UpdateCompanion<Adversary> {
  final Value<String> id;
  final Value<String?> campaignId;
  final Value<String> name;
  final Value<int> tier;
  final Value<String> role;
  final Value<String> description;
  final Value<String> motivesAndTactics;
  final Value<int> difficulty;
  final Value<String> thresholds;
  final Value<int> hpMax;
  final Value<int> stressMax;
  final Value<String> attackModifier;
  final Value<String> attackName;
  final Value<String> attackRange;
  final Value<String> damage;
  final Value<String> experience;
  final Value<String> featsJson;
  final Value<AdversarySource> source;
  final Value<String> sourceBook;
  final Value<String> defaultLocale;
  final Value<bool> isFavorite;
  final Value<bool> isArchived;
  final Value<int> rowid;
  const AdversariesCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.name = const Value.absent(),
    this.tier = const Value.absent(),
    this.role = const Value.absent(),
    this.description = const Value.absent(),
    this.motivesAndTactics = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.thresholds = const Value.absent(),
    this.hpMax = const Value.absent(),
    this.stressMax = const Value.absent(),
    this.attackModifier = const Value.absent(),
    this.attackName = const Value.absent(),
    this.attackRange = const Value.absent(),
    this.damage = const Value.absent(),
    this.experience = const Value.absent(),
    this.featsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceBook = const Value.absent(),
    this.defaultLocale = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdversariesCompanion.insert({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    required String name,
    this.tier = const Value.absent(),
    this.role = const Value.absent(),
    this.description = const Value.absent(),
    this.motivesAndTactics = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.thresholds = const Value.absent(),
    this.hpMax = const Value.absent(),
    this.stressMax = const Value.absent(),
    this.attackModifier = const Value.absent(),
    this.attackName = const Value.absent(),
    this.attackRange = const Value.absent(),
    this.damage = const Value.absent(),
    this.experience = const Value.absent(),
    this.featsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceBook = const Value.absent(),
    this.defaultLocale = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Adversary> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? name,
    Expression<int>? tier,
    Expression<String>? role,
    Expression<String>? description,
    Expression<String>? motivesAndTactics,
    Expression<int>? difficulty,
    Expression<String>? thresholds,
    Expression<int>? hpMax,
    Expression<int>? stressMax,
    Expression<String>? attackModifier,
    Expression<String>? attackName,
    Expression<String>? attackRange,
    Expression<String>? damage,
    Expression<String>? experience,
    Expression<String>? featsJson,
    Expression<String>? source,
    Expression<String>? sourceBook,
    Expression<String>? defaultLocale,
    Expression<bool>? isFavorite,
    Expression<bool>? isArchived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (name != null) 'name': name,
      if (tier != null) 'tier': tier,
      if (role != null) 'role': role,
      if (description != null) 'description': description,
      if (motivesAndTactics != null) 'motives_and_tactics': motivesAndTactics,
      if (difficulty != null) 'difficulty': difficulty,
      if (thresholds != null) 'thresholds': thresholds,
      if (hpMax != null) 'hp_max': hpMax,
      if (stressMax != null) 'stress_max': stressMax,
      if (attackModifier != null) 'attack_modifier': attackModifier,
      if (attackName != null) 'attack_name': attackName,
      if (attackRange != null) 'attack_range': attackRange,
      if (damage != null) 'damage': damage,
      if (experience != null) 'experience': experience,
      if (featsJson != null) 'feats_json': featsJson,
      if (source != null) 'source': source,
      if (sourceBook != null) 'source_book': sourceBook,
      if (defaultLocale != null) 'default_locale': defaultLocale,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (isArchived != null) 'is_archived': isArchived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdversariesCompanion copyWith({
    Value<String>? id,
    Value<String?>? campaignId,
    Value<String>? name,
    Value<int>? tier,
    Value<String>? role,
    Value<String>? description,
    Value<String>? motivesAndTactics,
    Value<int>? difficulty,
    Value<String>? thresholds,
    Value<int>? hpMax,
    Value<int>? stressMax,
    Value<String>? attackModifier,
    Value<String>? attackName,
    Value<String>? attackRange,
    Value<String>? damage,
    Value<String>? experience,
    Value<String>? featsJson,
    Value<AdversarySource>? source,
    Value<String>? sourceBook,
    Value<String>? defaultLocale,
    Value<bool>? isFavorite,
    Value<bool>? isArchived,
    Value<int>? rowid,
  }) {
    return AdversariesCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      name: name ?? this.name,
      tier: tier ?? this.tier,
      role: role ?? this.role,
      description: description ?? this.description,
      motivesAndTactics: motivesAndTactics ?? this.motivesAndTactics,
      difficulty: difficulty ?? this.difficulty,
      thresholds: thresholds ?? this.thresholds,
      hpMax: hpMax ?? this.hpMax,
      stressMax: stressMax ?? this.stressMax,
      attackModifier: attackModifier ?? this.attackModifier,
      attackName: attackName ?? this.attackName,
      attackRange: attackRange ?? this.attackRange,
      damage: damage ?? this.damage,
      experience: experience ?? this.experience,
      featsJson: featsJson ?? this.featsJson,
      source: source ?? this.source,
      sourceBook: sourceBook ?? this.sourceBook,
      defaultLocale: defaultLocale ?? this.defaultLocale,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (tier.present) {
      map['tier'] = Variable<int>(tier.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (motivesAndTactics.present) {
      map['motives_and_tactics'] = Variable<String>(motivesAndTactics.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (thresholds.present) {
      map['thresholds'] = Variable<String>(thresholds.value);
    }
    if (hpMax.present) {
      map['hp_max'] = Variable<int>(hpMax.value);
    }
    if (stressMax.present) {
      map['stress_max'] = Variable<int>(stressMax.value);
    }
    if (attackModifier.present) {
      map['attack_modifier'] = Variable<String>(attackModifier.value);
    }
    if (attackName.present) {
      map['attack_name'] = Variable<String>(attackName.value);
    }
    if (attackRange.present) {
      map['attack_range'] = Variable<String>(attackRange.value);
    }
    if (damage.present) {
      map['damage'] = Variable<String>(damage.value);
    }
    if (experience.present) {
      map['experience'] = Variable<String>(experience.value);
    }
    if (featsJson.present) {
      map['feats_json'] = Variable<String>(featsJson.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $AdversariesTable.$convertersource.toSql(source.value),
      );
    }
    if (sourceBook.present) {
      map['source_book'] = Variable<String>(sourceBook.value);
    }
    if (defaultLocale.present) {
      map['default_locale'] = Variable<String>(defaultLocale.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdversariesCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('tier: $tier, ')
          ..write('role: $role, ')
          ..write('description: $description, ')
          ..write('motivesAndTactics: $motivesAndTactics, ')
          ..write('difficulty: $difficulty, ')
          ..write('thresholds: $thresholds, ')
          ..write('hpMax: $hpMax, ')
          ..write('stressMax: $stressMax, ')
          ..write('attackModifier: $attackModifier, ')
          ..write('attackName: $attackName, ')
          ..write('attackRange: $attackRange, ')
          ..write('damage: $damage, ')
          ..write('experience: $experience, ')
          ..write('featsJson: $featsJson, ')
          ..write('source: $source, ')
          ..write('sourceBook: $sourceBook, ')
          ..write('defaultLocale: $defaultLocale, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isArchived: $isArchived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdversaryTranslationsTable extends AdversaryTranslations
    with TableInfo<$AdversaryTranslationsTable, AdversaryTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdversaryTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _adversaryIdMeta = const VerificationMeta(
    'adversaryId',
  );
  @override
  late final GeneratedColumn<String> adversaryId = GeneratedColumn<String>(
    'adversary_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES adversaries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalNameMeta = const VerificationMeta(
    'originalName',
  );
  @override
  late final GeneratedColumn<String> originalName = GeneratedColumn<String>(
    'original_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _motivesAndTacticsMeta = const VerificationMeta(
    'motivesAndTactics',
  );
  @override
  late final GeneratedColumn<String> motivesAndTactics =
      GeneratedColumn<String>(
        'motives_and_tactics',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _attackNameMeta = const VerificationMeta(
    'attackName',
  );
  @override
  late final GeneratedColumn<String> attackName = GeneratedColumn<String>(
    'attack_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _attackRangeMeta = const VerificationMeta(
    'attackRange',
  );
  @override
  late final GeneratedColumn<String> attackRange = GeneratedColumn<String>(
    'attack_range',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _experienceMeta = const VerificationMeta(
    'experience',
  );
  @override
  late final GeneratedColumn<String> experience = GeneratedColumn<String>(
    'experience',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _featsJsonMeta = const VerificationMeta(
    'featsJson',
  );
  @override
  late final GeneratedColumn<String> featsJson = GeneratedColumn<String>(
    'feats_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    adversaryId,
    locale,
    name,
    originalName,
    role,
    description,
    motivesAndTactics,
    attackName,
    attackRange,
    experience,
    featsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adversary_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdversaryTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('adversary_id')) {
      context.handle(
        _adversaryIdMeta,
        adversaryId.isAcceptableOrUnknown(
          data['adversary_id']!,
          _adversaryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_adversaryIdMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('original_name')) {
      context.handle(
        _originalNameMeta,
        originalName.isAcceptableOrUnknown(
          data['original_name']!,
          _originalNameMeta,
        ),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('motives_and_tactics')) {
      context.handle(
        _motivesAndTacticsMeta,
        motivesAndTactics.isAcceptableOrUnknown(
          data['motives_and_tactics']!,
          _motivesAndTacticsMeta,
        ),
      );
    }
    if (data.containsKey('attack_name')) {
      context.handle(
        _attackNameMeta,
        attackName.isAcceptableOrUnknown(data['attack_name']!, _attackNameMeta),
      );
    }
    if (data.containsKey('attack_range')) {
      context.handle(
        _attackRangeMeta,
        attackRange.isAcceptableOrUnknown(
          data['attack_range']!,
          _attackRangeMeta,
        ),
      );
    }
    if (data.containsKey('experience')) {
      context.handle(
        _experienceMeta,
        experience.isAcceptableOrUnknown(data['experience']!, _experienceMeta),
      );
    }
    if (data.containsKey('feats_json')) {
      context.handle(
        _featsJsonMeta,
        featsJson.isAcceptableOrUnknown(data['feats_json']!, _featsJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {adversaryId, locale};
  @override
  AdversaryTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdversaryTranslation(
      adversaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adversary_id'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      originalName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      motivesAndTactics: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motives_and_tactics'],
      )!,
      attackName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attack_name'],
      )!,
      attackRange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attack_range'],
      )!,
      experience: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}experience'],
      )!,
      featsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feats_json'],
      )!,
    );
  }

  @override
  $AdversaryTranslationsTable createAlias(String alias) {
    return $AdversaryTranslationsTable(attachedDatabase, alias);
  }
}

class AdversaryTranslation extends DataClass
    implements Insertable<AdversaryTranslation> {
  final String adversaryId;
  final String locale;
  final String name;
  final String originalName;
  final String role;
  final String description;
  final String motivesAndTactics;
  final String attackName;
  final String attackRange;
  final String experience;
  final String featsJson;
  const AdversaryTranslation({
    required this.adversaryId,
    required this.locale,
    required this.name,
    required this.originalName,
    required this.role,
    required this.description,
    required this.motivesAndTactics,
    required this.attackName,
    required this.attackRange,
    required this.experience,
    required this.featsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['adversary_id'] = Variable<String>(adversaryId);
    map['locale'] = Variable<String>(locale);
    map['name'] = Variable<String>(name);
    map['original_name'] = Variable<String>(originalName);
    map['role'] = Variable<String>(role);
    map['description'] = Variable<String>(description);
    map['motives_and_tactics'] = Variable<String>(motivesAndTactics);
    map['attack_name'] = Variable<String>(attackName);
    map['attack_range'] = Variable<String>(attackRange);
    map['experience'] = Variable<String>(experience);
    map['feats_json'] = Variable<String>(featsJson);
    return map;
  }

  AdversaryTranslationsCompanion toCompanion(bool nullToAbsent) {
    return AdversaryTranslationsCompanion(
      adversaryId: Value(adversaryId),
      locale: Value(locale),
      name: Value(name),
      originalName: Value(originalName),
      role: Value(role),
      description: Value(description),
      motivesAndTactics: Value(motivesAndTactics),
      attackName: Value(attackName),
      attackRange: Value(attackRange),
      experience: Value(experience),
      featsJson: Value(featsJson),
    );
  }

  factory AdversaryTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdversaryTranslation(
      adversaryId: serializer.fromJson<String>(json['adversaryId']),
      locale: serializer.fromJson<String>(json['locale']),
      name: serializer.fromJson<String>(json['name']),
      originalName: serializer.fromJson<String>(json['originalName']),
      role: serializer.fromJson<String>(json['role']),
      description: serializer.fromJson<String>(json['description']),
      motivesAndTactics: serializer.fromJson<String>(json['motivesAndTactics']),
      attackName: serializer.fromJson<String>(json['attackName']),
      attackRange: serializer.fromJson<String>(json['attackRange']),
      experience: serializer.fromJson<String>(json['experience']),
      featsJson: serializer.fromJson<String>(json['featsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'adversaryId': serializer.toJson<String>(adversaryId),
      'locale': serializer.toJson<String>(locale),
      'name': serializer.toJson<String>(name),
      'originalName': serializer.toJson<String>(originalName),
      'role': serializer.toJson<String>(role),
      'description': serializer.toJson<String>(description),
      'motivesAndTactics': serializer.toJson<String>(motivesAndTactics),
      'attackName': serializer.toJson<String>(attackName),
      'attackRange': serializer.toJson<String>(attackRange),
      'experience': serializer.toJson<String>(experience),
      'featsJson': serializer.toJson<String>(featsJson),
    };
  }

  AdversaryTranslation copyWith({
    String? adversaryId,
    String? locale,
    String? name,
    String? originalName,
    String? role,
    String? description,
    String? motivesAndTactics,
    String? attackName,
    String? attackRange,
    String? experience,
    String? featsJson,
  }) => AdversaryTranslation(
    adversaryId: adversaryId ?? this.adversaryId,
    locale: locale ?? this.locale,
    name: name ?? this.name,
    originalName: originalName ?? this.originalName,
    role: role ?? this.role,
    description: description ?? this.description,
    motivesAndTactics: motivesAndTactics ?? this.motivesAndTactics,
    attackName: attackName ?? this.attackName,
    attackRange: attackRange ?? this.attackRange,
    experience: experience ?? this.experience,
    featsJson: featsJson ?? this.featsJson,
  );
  AdversaryTranslation copyWithCompanion(AdversaryTranslationsCompanion data) {
    return AdversaryTranslation(
      adversaryId: data.adversaryId.present
          ? data.adversaryId.value
          : this.adversaryId,
      locale: data.locale.present ? data.locale.value : this.locale,
      name: data.name.present ? data.name.value : this.name,
      originalName: data.originalName.present
          ? data.originalName.value
          : this.originalName,
      role: data.role.present ? data.role.value : this.role,
      description: data.description.present
          ? data.description.value
          : this.description,
      motivesAndTactics: data.motivesAndTactics.present
          ? data.motivesAndTactics.value
          : this.motivesAndTactics,
      attackName: data.attackName.present
          ? data.attackName.value
          : this.attackName,
      attackRange: data.attackRange.present
          ? data.attackRange.value
          : this.attackRange,
      experience: data.experience.present
          ? data.experience.value
          : this.experience,
      featsJson: data.featsJson.present ? data.featsJson.value : this.featsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdversaryTranslation(')
          ..write('adversaryId: $adversaryId, ')
          ..write('locale: $locale, ')
          ..write('name: $name, ')
          ..write('originalName: $originalName, ')
          ..write('role: $role, ')
          ..write('description: $description, ')
          ..write('motivesAndTactics: $motivesAndTactics, ')
          ..write('attackName: $attackName, ')
          ..write('attackRange: $attackRange, ')
          ..write('experience: $experience, ')
          ..write('featsJson: $featsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    adversaryId,
    locale,
    name,
    originalName,
    role,
    description,
    motivesAndTactics,
    attackName,
    attackRange,
    experience,
    featsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdversaryTranslation &&
          other.adversaryId == this.adversaryId &&
          other.locale == this.locale &&
          other.name == this.name &&
          other.originalName == this.originalName &&
          other.role == this.role &&
          other.description == this.description &&
          other.motivesAndTactics == this.motivesAndTactics &&
          other.attackName == this.attackName &&
          other.attackRange == this.attackRange &&
          other.experience == this.experience &&
          other.featsJson == this.featsJson);
}

class AdversaryTranslationsCompanion
    extends UpdateCompanion<AdversaryTranslation> {
  final Value<String> adversaryId;
  final Value<String> locale;
  final Value<String> name;
  final Value<String> originalName;
  final Value<String> role;
  final Value<String> description;
  final Value<String> motivesAndTactics;
  final Value<String> attackName;
  final Value<String> attackRange;
  final Value<String> experience;
  final Value<String> featsJson;
  final Value<int> rowid;
  const AdversaryTranslationsCompanion({
    this.adversaryId = const Value.absent(),
    this.locale = const Value.absent(),
    this.name = const Value.absent(),
    this.originalName = const Value.absent(),
    this.role = const Value.absent(),
    this.description = const Value.absent(),
    this.motivesAndTactics = const Value.absent(),
    this.attackName = const Value.absent(),
    this.attackRange = const Value.absent(),
    this.experience = const Value.absent(),
    this.featsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdversaryTranslationsCompanion.insert({
    required String adversaryId,
    required String locale,
    required String name,
    this.originalName = const Value.absent(),
    this.role = const Value.absent(),
    this.description = const Value.absent(),
    this.motivesAndTactics = const Value.absent(),
    this.attackName = const Value.absent(),
    this.attackRange = const Value.absent(),
    this.experience = const Value.absent(),
    this.featsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : adversaryId = Value(adversaryId),
       locale = Value(locale),
       name = Value(name);
  static Insertable<AdversaryTranslation> custom({
    Expression<String>? adversaryId,
    Expression<String>? locale,
    Expression<String>? name,
    Expression<String>? originalName,
    Expression<String>? role,
    Expression<String>? description,
    Expression<String>? motivesAndTactics,
    Expression<String>? attackName,
    Expression<String>? attackRange,
    Expression<String>? experience,
    Expression<String>? featsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (adversaryId != null) 'adversary_id': adversaryId,
      if (locale != null) 'locale': locale,
      if (name != null) 'name': name,
      if (originalName != null) 'original_name': originalName,
      if (role != null) 'role': role,
      if (description != null) 'description': description,
      if (motivesAndTactics != null) 'motives_and_tactics': motivesAndTactics,
      if (attackName != null) 'attack_name': attackName,
      if (attackRange != null) 'attack_range': attackRange,
      if (experience != null) 'experience': experience,
      if (featsJson != null) 'feats_json': featsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdversaryTranslationsCompanion copyWith({
    Value<String>? adversaryId,
    Value<String>? locale,
    Value<String>? name,
    Value<String>? originalName,
    Value<String>? role,
    Value<String>? description,
    Value<String>? motivesAndTactics,
    Value<String>? attackName,
    Value<String>? attackRange,
    Value<String>? experience,
    Value<String>? featsJson,
    Value<int>? rowid,
  }) {
    return AdversaryTranslationsCompanion(
      adversaryId: adversaryId ?? this.adversaryId,
      locale: locale ?? this.locale,
      name: name ?? this.name,
      originalName: originalName ?? this.originalName,
      role: role ?? this.role,
      description: description ?? this.description,
      motivesAndTactics: motivesAndTactics ?? this.motivesAndTactics,
      attackName: attackName ?? this.attackName,
      attackRange: attackRange ?? this.attackRange,
      experience: experience ?? this.experience,
      featsJson: featsJson ?? this.featsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (adversaryId.present) {
      map['adversary_id'] = Variable<String>(adversaryId.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (originalName.present) {
      map['original_name'] = Variable<String>(originalName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (motivesAndTactics.present) {
      map['motives_and_tactics'] = Variable<String>(motivesAndTactics.value);
    }
    if (attackName.present) {
      map['attack_name'] = Variable<String>(attackName.value);
    }
    if (attackRange.present) {
      map['attack_range'] = Variable<String>(attackRange.value);
    }
    if (experience.present) {
      map['experience'] = Variable<String>(experience.value);
    }
    if (featsJson.present) {
      map['feats_json'] = Variable<String>(featsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdversaryTranslationsCompanion(')
          ..write('adversaryId: $adversaryId, ')
          ..write('locale: $locale, ')
          ..write('name: $name, ')
          ..write('originalName: $originalName, ')
          ..write('role: $role, ')
          ..write('description: $description, ')
          ..write('motivesAndTactics: $motivesAndTactics, ')
          ..write('attackName: $attackName, ')
          ..write('attackRange: $attackRange, ')
          ..write('experience: $experience, ')
          ..write('featsJson: $featsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EnvironmentsTable extends Environments
    with TableInfo<$EnvironmentsTable, Environment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnvironmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<int> tier = GeneratedColumn<int>(
    'tier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _impulsesMeta = const VerificationMeta(
    'impulses',
  );
  @override
  late final GeneratedColumn<String> impulses = GeneratedColumn<String>(
    'impulses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _potentialAdversariesMeta =
      const VerificationMeta('potentialAdversaries');
  @override
  late final GeneratedColumn<String> potentialAdversaries =
      GeneratedColumn<String>(
        'potential_adversaries',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _featsJsonMeta = const VerificationMeta(
    'featsJson',
  );
  @override
  late final GeneratedColumn<String> featsJson = GeneratedColumn<String>(
    'feats_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AdversarySource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(AdversarySource.homebrew.name),
      ).withConverter<AdversarySource>($EnvironmentsTable.$convertersource);
  static const VerificationMeta _sourceBookMeta = const VerificationMeta(
    'sourceBook',
  );
  @override
  late final GeneratedColumn<String> sourceBook = GeneratedColumn<String>(
    'source_book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('core'),
  );
  static const VerificationMeta _defaultLocaleMeta = const VerificationMeta(
    'defaultLocale',
  );
  @override
  late final GeneratedColumn<String> defaultLocale = GeneratedColumn<String>(
    'default_locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    name,
    tier,
    type,
    description,
    impulses,
    difficulty,
    potentialAdversaries,
    featsJson,
    source,
    sourceBook,
    defaultLocale,
    isFavorite,
    isArchived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'environments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Environment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('impulses')) {
      context.handle(
        _impulsesMeta,
        impulses.isAcceptableOrUnknown(data['impulses']!, _impulsesMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('potential_adversaries')) {
      context.handle(
        _potentialAdversariesMeta,
        potentialAdversaries.isAcceptableOrUnknown(
          data['potential_adversaries']!,
          _potentialAdversariesMeta,
        ),
      );
    }
    if (data.containsKey('feats_json')) {
      context.handle(
        _featsJsonMeta,
        featsJson.isAcceptableOrUnknown(data['feats_json']!, _featsJsonMeta),
      );
    }
    if (data.containsKey('source_book')) {
      context.handle(
        _sourceBookMeta,
        sourceBook.isAcceptableOrUnknown(data['source_book']!, _sourceBookMeta),
      );
    }
    if (data.containsKey('default_locale')) {
      context.handle(
        _defaultLocaleMeta,
        defaultLocale.isAcceptableOrUnknown(
          data['default_locale']!,
          _defaultLocaleMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Environment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Environment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tier'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      impulses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}impulses'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      potentialAdversaries: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}potential_adversaries'],
      )!,
      featsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feats_json'],
      )!,
      source: $EnvironmentsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      sourceBook: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_book'],
      )!,
      defaultLocale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_locale'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
    );
  }

  @override
  $EnvironmentsTable createAlias(String alias) {
    return $EnvironmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AdversarySource, String, String> $convertersource =
      const EnumNameConverter<AdversarySource>(AdversarySource.values);
}

class Environment extends DataClass implements Insertable<Environment> {
  final String id;

  /// Null = global library entry; non-null = homebrew for that campaign —
  /// same convention as [Adversaries.campaignId].
  final String? campaignId;
  final String name;
  final int tier;
  final String type;
  final String description;
  final String impulses;

  /// Free text: the SRD uses things like "Special (see 'Relative
  /// Strength')" alongside plain numbers, so this isn't a plain int.
  final String difficulty;
  final String potentialAdversaries;
  final String featsJson;
  final AdversarySource source;
  final String sourceBook;
  final String defaultLocale;
  final bool isFavorite;

  /// Soft-retirement flag (ADR-008 §4) — see Adversaries.isArchived.
  final bool isArchived;
  const Environment({
    required this.id,
    this.campaignId,
    required this.name,
    required this.tier,
    required this.type,
    required this.description,
    required this.impulses,
    required this.difficulty,
    required this.potentialAdversaries,
    required this.featsJson,
    required this.source,
    required this.sourceBook,
    required this.defaultLocale,
    required this.isFavorite,
    required this.isArchived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || campaignId != null) {
      map['campaign_id'] = Variable<String>(campaignId);
    }
    map['name'] = Variable<String>(name);
    map['tier'] = Variable<int>(tier);
    map['type'] = Variable<String>(type);
    map['description'] = Variable<String>(description);
    map['impulses'] = Variable<String>(impulses);
    map['difficulty'] = Variable<String>(difficulty);
    map['potential_adversaries'] = Variable<String>(potentialAdversaries);
    map['feats_json'] = Variable<String>(featsJson);
    {
      map['source'] = Variable<String>(
        $EnvironmentsTable.$convertersource.toSql(source),
      );
    }
    map['source_book'] = Variable<String>(sourceBook);
    map['default_locale'] = Variable<String>(defaultLocale);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['is_archived'] = Variable<bool>(isArchived);
    return map;
  }

  EnvironmentsCompanion toCompanion(bool nullToAbsent) {
    return EnvironmentsCompanion(
      id: Value(id),
      campaignId: campaignId == null && nullToAbsent
          ? const Value.absent()
          : Value(campaignId),
      name: Value(name),
      tier: Value(tier),
      type: Value(type),
      description: Value(description),
      impulses: Value(impulses),
      difficulty: Value(difficulty),
      potentialAdversaries: Value(potentialAdversaries),
      featsJson: Value(featsJson),
      source: Value(source),
      sourceBook: Value(sourceBook),
      defaultLocale: Value(defaultLocale),
      isFavorite: Value(isFavorite),
      isArchived: Value(isArchived),
    );
  }

  factory Environment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Environment(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String?>(json['campaignId']),
      name: serializer.fromJson<String>(json['name']),
      tier: serializer.fromJson<int>(json['tier']),
      type: serializer.fromJson<String>(json['type']),
      description: serializer.fromJson<String>(json['description']),
      impulses: serializer.fromJson<String>(json['impulses']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      potentialAdversaries: serializer.fromJson<String>(
        json['potentialAdversaries'],
      ),
      featsJson: serializer.fromJson<String>(json['featsJson']),
      source: $EnvironmentsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      sourceBook: serializer.fromJson<String>(json['sourceBook']),
      defaultLocale: serializer.fromJson<String>(json['defaultLocale']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String?>(campaignId),
      'name': serializer.toJson<String>(name),
      'tier': serializer.toJson<int>(tier),
      'type': serializer.toJson<String>(type),
      'description': serializer.toJson<String>(description),
      'impulses': serializer.toJson<String>(impulses),
      'difficulty': serializer.toJson<String>(difficulty),
      'potentialAdversaries': serializer.toJson<String>(potentialAdversaries),
      'featsJson': serializer.toJson<String>(featsJson),
      'source': serializer.toJson<String>(
        $EnvironmentsTable.$convertersource.toJson(source),
      ),
      'sourceBook': serializer.toJson<String>(sourceBook),
      'defaultLocale': serializer.toJson<String>(defaultLocale),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'isArchived': serializer.toJson<bool>(isArchived),
    };
  }

  Environment copyWith({
    String? id,
    Value<String?> campaignId = const Value.absent(),
    String? name,
    int? tier,
    String? type,
    String? description,
    String? impulses,
    String? difficulty,
    String? potentialAdversaries,
    String? featsJson,
    AdversarySource? source,
    String? sourceBook,
    String? defaultLocale,
    bool? isFavorite,
    bool? isArchived,
  }) => Environment(
    id: id ?? this.id,
    campaignId: campaignId.present ? campaignId.value : this.campaignId,
    name: name ?? this.name,
    tier: tier ?? this.tier,
    type: type ?? this.type,
    description: description ?? this.description,
    impulses: impulses ?? this.impulses,
    difficulty: difficulty ?? this.difficulty,
    potentialAdversaries: potentialAdversaries ?? this.potentialAdversaries,
    featsJson: featsJson ?? this.featsJson,
    source: source ?? this.source,
    sourceBook: sourceBook ?? this.sourceBook,
    defaultLocale: defaultLocale ?? this.defaultLocale,
    isFavorite: isFavorite ?? this.isFavorite,
    isArchived: isArchived ?? this.isArchived,
  );
  Environment copyWithCompanion(EnvironmentsCompanion data) {
    return Environment(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      name: data.name.present ? data.name.value : this.name,
      tier: data.tier.present ? data.tier.value : this.tier,
      type: data.type.present ? data.type.value : this.type,
      description: data.description.present
          ? data.description.value
          : this.description,
      impulses: data.impulses.present ? data.impulses.value : this.impulses,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      potentialAdversaries: data.potentialAdversaries.present
          ? data.potentialAdversaries.value
          : this.potentialAdversaries,
      featsJson: data.featsJson.present ? data.featsJson.value : this.featsJson,
      source: data.source.present ? data.source.value : this.source,
      sourceBook: data.sourceBook.present
          ? data.sourceBook.value
          : this.sourceBook,
      defaultLocale: data.defaultLocale.present
          ? data.defaultLocale.value
          : this.defaultLocale,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Environment(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('tier: $tier, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('impulses: $impulses, ')
          ..write('difficulty: $difficulty, ')
          ..write('potentialAdversaries: $potentialAdversaries, ')
          ..write('featsJson: $featsJson, ')
          ..write('source: $source, ')
          ..write('sourceBook: $sourceBook, ')
          ..write('defaultLocale: $defaultLocale, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    name,
    tier,
    type,
    description,
    impulses,
    difficulty,
    potentialAdversaries,
    featsJson,
    source,
    sourceBook,
    defaultLocale,
    isFavorite,
    isArchived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Environment &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.name == this.name &&
          other.tier == this.tier &&
          other.type == this.type &&
          other.description == this.description &&
          other.impulses == this.impulses &&
          other.difficulty == this.difficulty &&
          other.potentialAdversaries == this.potentialAdversaries &&
          other.featsJson == this.featsJson &&
          other.source == this.source &&
          other.sourceBook == this.sourceBook &&
          other.defaultLocale == this.defaultLocale &&
          other.isFavorite == this.isFavorite &&
          other.isArchived == this.isArchived);
}

class EnvironmentsCompanion extends UpdateCompanion<Environment> {
  final Value<String> id;
  final Value<String?> campaignId;
  final Value<String> name;
  final Value<int> tier;
  final Value<String> type;
  final Value<String> description;
  final Value<String> impulses;
  final Value<String> difficulty;
  final Value<String> potentialAdversaries;
  final Value<String> featsJson;
  final Value<AdversarySource> source;
  final Value<String> sourceBook;
  final Value<String> defaultLocale;
  final Value<bool> isFavorite;
  final Value<bool> isArchived;
  final Value<int> rowid;
  const EnvironmentsCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.name = const Value.absent(),
    this.tier = const Value.absent(),
    this.type = const Value.absent(),
    this.description = const Value.absent(),
    this.impulses = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.potentialAdversaries = const Value.absent(),
    this.featsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceBook = const Value.absent(),
    this.defaultLocale = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnvironmentsCompanion.insert({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    required String name,
    this.tier = const Value.absent(),
    this.type = const Value.absent(),
    this.description = const Value.absent(),
    this.impulses = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.potentialAdversaries = const Value.absent(),
    this.featsJson = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceBook = const Value.absent(),
    this.defaultLocale = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Environment> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? name,
    Expression<int>? tier,
    Expression<String>? type,
    Expression<String>? description,
    Expression<String>? impulses,
    Expression<String>? difficulty,
    Expression<String>? potentialAdversaries,
    Expression<String>? featsJson,
    Expression<String>? source,
    Expression<String>? sourceBook,
    Expression<String>? defaultLocale,
    Expression<bool>? isFavorite,
    Expression<bool>? isArchived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (name != null) 'name': name,
      if (tier != null) 'tier': tier,
      if (type != null) 'type': type,
      if (description != null) 'description': description,
      if (impulses != null) 'impulses': impulses,
      if (difficulty != null) 'difficulty': difficulty,
      if (potentialAdversaries != null)
        'potential_adversaries': potentialAdversaries,
      if (featsJson != null) 'feats_json': featsJson,
      if (source != null) 'source': source,
      if (sourceBook != null) 'source_book': sourceBook,
      if (defaultLocale != null) 'default_locale': defaultLocale,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (isArchived != null) 'is_archived': isArchived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnvironmentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? campaignId,
    Value<String>? name,
    Value<int>? tier,
    Value<String>? type,
    Value<String>? description,
    Value<String>? impulses,
    Value<String>? difficulty,
    Value<String>? potentialAdversaries,
    Value<String>? featsJson,
    Value<AdversarySource>? source,
    Value<String>? sourceBook,
    Value<String>? defaultLocale,
    Value<bool>? isFavorite,
    Value<bool>? isArchived,
    Value<int>? rowid,
  }) {
    return EnvironmentsCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      name: name ?? this.name,
      tier: tier ?? this.tier,
      type: type ?? this.type,
      description: description ?? this.description,
      impulses: impulses ?? this.impulses,
      difficulty: difficulty ?? this.difficulty,
      potentialAdversaries: potentialAdversaries ?? this.potentialAdversaries,
      featsJson: featsJson ?? this.featsJson,
      source: source ?? this.source,
      sourceBook: sourceBook ?? this.sourceBook,
      defaultLocale: defaultLocale ?? this.defaultLocale,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (tier.present) {
      map['tier'] = Variable<int>(tier.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (impulses.present) {
      map['impulses'] = Variable<String>(impulses.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (potentialAdversaries.present) {
      map['potential_adversaries'] = Variable<String>(
        potentialAdversaries.value,
      );
    }
    if (featsJson.present) {
      map['feats_json'] = Variable<String>(featsJson.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $EnvironmentsTable.$convertersource.toSql(source.value),
      );
    }
    if (sourceBook.present) {
      map['source_book'] = Variable<String>(sourceBook.value);
    }
    if (defaultLocale.present) {
      map['default_locale'] = Variable<String>(defaultLocale.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvironmentsCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('tier: $tier, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('impulses: $impulses, ')
          ..write('difficulty: $difficulty, ')
          ..write('potentialAdversaries: $potentialAdversaries, ')
          ..write('featsJson: $featsJson, ')
          ..write('source: $source, ')
          ..write('sourceBook: $sourceBook, ')
          ..write('defaultLocale: $defaultLocale, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('isArchived: $isArchived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EnvironmentTranslationsTable extends EnvironmentTranslations
    with TableInfo<$EnvironmentTranslationsTable, EnvironmentTranslation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnvironmentTranslationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _environmentIdMeta = const VerificationMeta(
    'environmentId',
  );
  @override
  late final GeneratedColumn<String> environmentId = GeneratedColumn<String>(
    'environment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES environments (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalNameMeta = const VerificationMeta(
    'originalName',
  );
  @override
  late final GeneratedColumn<String> originalName = GeneratedColumn<String>(
    'original_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _impulsesMeta = const VerificationMeta(
    'impulses',
  );
  @override
  late final GeneratedColumn<String> impulses = GeneratedColumn<String>(
    'impulses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _potentialAdversariesMeta =
      const VerificationMeta('potentialAdversaries');
  @override
  late final GeneratedColumn<String> potentialAdversaries =
      GeneratedColumn<String>(
        'potential_adversaries',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _featsJsonMeta = const VerificationMeta(
    'featsJson',
  );
  @override
  late final GeneratedColumn<String> featsJson = GeneratedColumn<String>(
    'feats_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    environmentId,
    locale,
    name,
    originalName,
    type,
    description,
    impulses,
    potentialAdversaries,
    featsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'environment_translations';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnvironmentTranslation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('environment_id')) {
      context.handle(
        _environmentIdMeta,
        environmentId.isAcceptableOrUnknown(
          data['environment_id']!,
          _environmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_environmentIdMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('original_name')) {
      context.handle(
        _originalNameMeta,
        originalName.isAcceptableOrUnknown(
          data['original_name']!,
          _originalNameMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('impulses')) {
      context.handle(
        _impulsesMeta,
        impulses.isAcceptableOrUnknown(data['impulses']!, _impulsesMeta),
      );
    }
    if (data.containsKey('potential_adversaries')) {
      context.handle(
        _potentialAdversariesMeta,
        potentialAdversaries.isAcceptableOrUnknown(
          data['potential_adversaries']!,
          _potentialAdversariesMeta,
        ),
      );
    }
    if (data.containsKey('feats_json')) {
      context.handle(
        _featsJsonMeta,
        featsJson.isAcceptableOrUnknown(data['feats_json']!, _featsJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {environmentId, locale};
  @override
  EnvironmentTranslation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnvironmentTranslation(
      environmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}environment_id'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      originalName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      impulses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}impulses'],
      )!,
      potentialAdversaries: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}potential_adversaries'],
      )!,
      featsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feats_json'],
      )!,
    );
  }

  @override
  $EnvironmentTranslationsTable createAlias(String alias) {
    return $EnvironmentTranslationsTable(attachedDatabase, alias);
  }
}

class EnvironmentTranslation extends DataClass
    implements Insertable<EnvironmentTranslation> {
  final String environmentId;
  final String locale;
  final String name;
  final String originalName;
  final String type;
  final String description;
  final String impulses;
  final String potentialAdversaries;
  final String featsJson;
  const EnvironmentTranslation({
    required this.environmentId,
    required this.locale,
    required this.name,
    required this.originalName,
    required this.type,
    required this.description,
    required this.impulses,
    required this.potentialAdversaries,
    required this.featsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['environment_id'] = Variable<String>(environmentId);
    map['locale'] = Variable<String>(locale);
    map['name'] = Variable<String>(name);
    map['original_name'] = Variable<String>(originalName);
    map['type'] = Variable<String>(type);
    map['description'] = Variable<String>(description);
    map['impulses'] = Variable<String>(impulses);
    map['potential_adversaries'] = Variable<String>(potentialAdversaries);
    map['feats_json'] = Variable<String>(featsJson);
    return map;
  }

  EnvironmentTranslationsCompanion toCompanion(bool nullToAbsent) {
    return EnvironmentTranslationsCompanion(
      environmentId: Value(environmentId),
      locale: Value(locale),
      name: Value(name),
      originalName: Value(originalName),
      type: Value(type),
      description: Value(description),
      impulses: Value(impulses),
      potentialAdversaries: Value(potentialAdversaries),
      featsJson: Value(featsJson),
    );
  }

  factory EnvironmentTranslation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnvironmentTranslation(
      environmentId: serializer.fromJson<String>(json['environmentId']),
      locale: serializer.fromJson<String>(json['locale']),
      name: serializer.fromJson<String>(json['name']),
      originalName: serializer.fromJson<String>(json['originalName']),
      type: serializer.fromJson<String>(json['type']),
      description: serializer.fromJson<String>(json['description']),
      impulses: serializer.fromJson<String>(json['impulses']),
      potentialAdversaries: serializer.fromJson<String>(
        json['potentialAdversaries'],
      ),
      featsJson: serializer.fromJson<String>(json['featsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'environmentId': serializer.toJson<String>(environmentId),
      'locale': serializer.toJson<String>(locale),
      'name': serializer.toJson<String>(name),
      'originalName': serializer.toJson<String>(originalName),
      'type': serializer.toJson<String>(type),
      'description': serializer.toJson<String>(description),
      'impulses': serializer.toJson<String>(impulses),
      'potentialAdversaries': serializer.toJson<String>(potentialAdversaries),
      'featsJson': serializer.toJson<String>(featsJson),
    };
  }

  EnvironmentTranslation copyWith({
    String? environmentId,
    String? locale,
    String? name,
    String? originalName,
    String? type,
    String? description,
    String? impulses,
    String? potentialAdversaries,
    String? featsJson,
  }) => EnvironmentTranslation(
    environmentId: environmentId ?? this.environmentId,
    locale: locale ?? this.locale,
    name: name ?? this.name,
    originalName: originalName ?? this.originalName,
    type: type ?? this.type,
    description: description ?? this.description,
    impulses: impulses ?? this.impulses,
    potentialAdversaries: potentialAdversaries ?? this.potentialAdversaries,
    featsJson: featsJson ?? this.featsJson,
  );
  EnvironmentTranslation copyWithCompanion(
    EnvironmentTranslationsCompanion data,
  ) {
    return EnvironmentTranslation(
      environmentId: data.environmentId.present
          ? data.environmentId.value
          : this.environmentId,
      locale: data.locale.present ? data.locale.value : this.locale,
      name: data.name.present ? data.name.value : this.name,
      originalName: data.originalName.present
          ? data.originalName.value
          : this.originalName,
      type: data.type.present ? data.type.value : this.type,
      description: data.description.present
          ? data.description.value
          : this.description,
      impulses: data.impulses.present ? data.impulses.value : this.impulses,
      potentialAdversaries: data.potentialAdversaries.present
          ? data.potentialAdversaries.value
          : this.potentialAdversaries,
      featsJson: data.featsJson.present ? data.featsJson.value : this.featsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnvironmentTranslation(')
          ..write('environmentId: $environmentId, ')
          ..write('locale: $locale, ')
          ..write('name: $name, ')
          ..write('originalName: $originalName, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('impulses: $impulses, ')
          ..write('potentialAdversaries: $potentialAdversaries, ')
          ..write('featsJson: $featsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    environmentId,
    locale,
    name,
    originalName,
    type,
    description,
    impulses,
    potentialAdversaries,
    featsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnvironmentTranslation &&
          other.environmentId == this.environmentId &&
          other.locale == this.locale &&
          other.name == this.name &&
          other.originalName == this.originalName &&
          other.type == this.type &&
          other.description == this.description &&
          other.impulses == this.impulses &&
          other.potentialAdversaries == this.potentialAdversaries &&
          other.featsJson == this.featsJson);
}

class EnvironmentTranslationsCompanion
    extends UpdateCompanion<EnvironmentTranslation> {
  final Value<String> environmentId;
  final Value<String> locale;
  final Value<String> name;
  final Value<String> originalName;
  final Value<String> type;
  final Value<String> description;
  final Value<String> impulses;
  final Value<String> potentialAdversaries;
  final Value<String> featsJson;
  final Value<int> rowid;
  const EnvironmentTranslationsCompanion({
    this.environmentId = const Value.absent(),
    this.locale = const Value.absent(),
    this.name = const Value.absent(),
    this.originalName = const Value.absent(),
    this.type = const Value.absent(),
    this.description = const Value.absent(),
    this.impulses = const Value.absent(),
    this.potentialAdversaries = const Value.absent(),
    this.featsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnvironmentTranslationsCompanion.insert({
    required String environmentId,
    required String locale,
    required String name,
    this.originalName = const Value.absent(),
    this.type = const Value.absent(),
    this.description = const Value.absent(),
    this.impulses = const Value.absent(),
    this.potentialAdversaries = const Value.absent(),
    this.featsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : environmentId = Value(environmentId),
       locale = Value(locale),
       name = Value(name);
  static Insertable<EnvironmentTranslation> custom({
    Expression<String>? environmentId,
    Expression<String>? locale,
    Expression<String>? name,
    Expression<String>? originalName,
    Expression<String>? type,
    Expression<String>? description,
    Expression<String>? impulses,
    Expression<String>? potentialAdversaries,
    Expression<String>? featsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (environmentId != null) 'environment_id': environmentId,
      if (locale != null) 'locale': locale,
      if (name != null) 'name': name,
      if (originalName != null) 'original_name': originalName,
      if (type != null) 'type': type,
      if (description != null) 'description': description,
      if (impulses != null) 'impulses': impulses,
      if (potentialAdversaries != null)
        'potential_adversaries': potentialAdversaries,
      if (featsJson != null) 'feats_json': featsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnvironmentTranslationsCompanion copyWith({
    Value<String>? environmentId,
    Value<String>? locale,
    Value<String>? name,
    Value<String>? originalName,
    Value<String>? type,
    Value<String>? description,
    Value<String>? impulses,
    Value<String>? potentialAdversaries,
    Value<String>? featsJson,
    Value<int>? rowid,
  }) {
    return EnvironmentTranslationsCompanion(
      environmentId: environmentId ?? this.environmentId,
      locale: locale ?? this.locale,
      name: name ?? this.name,
      originalName: originalName ?? this.originalName,
      type: type ?? this.type,
      description: description ?? this.description,
      impulses: impulses ?? this.impulses,
      potentialAdversaries: potentialAdversaries ?? this.potentialAdversaries,
      featsJson: featsJson ?? this.featsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (environmentId.present) {
      map['environment_id'] = Variable<String>(environmentId.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (originalName.present) {
      map['original_name'] = Variable<String>(originalName.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (impulses.present) {
      map['impulses'] = Variable<String>(impulses.value);
    }
    if (potentialAdversaries.present) {
      map['potential_adversaries'] = Variable<String>(
        potentialAdversaries.value,
      );
    }
    if (featsJson.present) {
      map['feats_json'] = Variable<String>(featsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvironmentTranslationsCompanion(')
          ..write('environmentId: $environmentId, ')
          ..write('locale: $locale, ')
          ..write('name: $name, ')
          ..write('originalName: $originalName, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('impulses: $impulses, ')
          ..write('potentialAdversaries: $potentialAdversaries, ')
          ..write('featsJson: $featsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SrdReferenceEntriesTable extends SrdReferenceEntries
    with TableInfo<$SrdReferenceEntriesTable, SrdReferenceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SrdReferenceEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localeMeta = const VerificationMeta('locale');
  @override
  late final GeneratedColumn<String> locale = GeneratedColumn<String>(
    'locale',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<int> tier = GeneratedColumn<int>(
    'tier',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    category,
    locale,
    name,
    tier,
    dataJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'srd_reference_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SrdReferenceEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('locale')) {
      context.handle(
        _localeMeta,
        locale.isAcceptableOrUnknown(data['locale']!, _localeMeta),
      );
    } else if (isInserting) {
      context.missing(_localeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_dataJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {category, locale, name},
  ];
  @override
  SrdReferenceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SrdReferenceEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      locale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}locale'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tier'],
      ),
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
    );
  }

  @override
  $SrdReferenceEntriesTable createAlias(String alias) {
    return $SrdReferenceEntriesTable(attachedDatabase, alias);
  }
}

class SrdReferenceEntry extends DataClass
    implements Insertable<SrdReferenceEntry> {
  final String id;
  final String category;
  final String locale;
  final String name;
  final int? tier;

  /// The full raw JSON object for this entry, for detail rendering.
  final String dataJson;
  const SrdReferenceEntry({
    required this.id,
    required this.category,
    required this.locale,
    required this.name,
    this.tier,
    required this.dataJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['category'] = Variable<String>(category);
    map['locale'] = Variable<String>(locale);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || tier != null) {
      map['tier'] = Variable<int>(tier);
    }
    map['data_json'] = Variable<String>(dataJson);
    return map;
  }

  SrdReferenceEntriesCompanion toCompanion(bool nullToAbsent) {
    return SrdReferenceEntriesCompanion(
      id: Value(id),
      category: Value(category),
      locale: Value(locale),
      name: Value(name),
      tier: tier == null && nullToAbsent ? const Value.absent() : Value(tier),
      dataJson: Value(dataJson),
    );
  }

  factory SrdReferenceEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SrdReferenceEntry(
      id: serializer.fromJson<String>(json['id']),
      category: serializer.fromJson<String>(json['category']),
      locale: serializer.fromJson<String>(json['locale']),
      name: serializer.fromJson<String>(json['name']),
      tier: serializer.fromJson<int?>(json['tier']),
      dataJson: serializer.fromJson<String>(json['dataJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'category': serializer.toJson<String>(category),
      'locale': serializer.toJson<String>(locale),
      'name': serializer.toJson<String>(name),
      'tier': serializer.toJson<int?>(tier),
      'dataJson': serializer.toJson<String>(dataJson),
    };
  }

  SrdReferenceEntry copyWith({
    String? id,
    String? category,
    String? locale,
    String? name,
    Value<int?> tier = const Value.absent(),
    String? dataJson,
  }) => SrdReferenceEntry(
    id: id ?? this.id,
    category: category ?? this.category,
    locale: locale ?? this.locale,
    name: name ?? this.name,
    tier: tier.present ? tier.value : this.tier,
    dataJson: dataJson ?? this.dataJson,
  );
  SrdReferenceEntry copyWithCompanion(SrdReferenceEntriesCompanion data) {
    return SrdReferenceEntry(
      id: data.id.present ? data.id.value : this.id,
      category: data.category.present ? data.category.value : this.category,
      locale: data.locale.present ? data.locale.value : this.locale,
      name: data.name.present ? data.name.value : this.name,
      tier: data.tier.present ? data.tier.value : this.tier,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SrdReferenceEntry(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('locale: $locale, ')
          ..write('name: $name, ')
          ..write('tier: $tier, ')
          ..write('dataJson: $dataJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, category, locale, name, tier, dataJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SrdReferenceEntry &&
          other.id == this.id &&
          other.category == this.category &&
          other.locale == this.locale &&
          other.name == this.name &&
          other.tier == this.tier &&
          other.dataJson == this.dataJson);
}

class SrdReferenceEntriesCompanion extends UpdateCompanion<SrdReferenceEntry> {
  final Value<String> id;
  final Value<String> category;
  final Value<String> locale;
  final Value<String> name;
  final Value<int?> tier;
  final Value<String> dataJson;
  final Value<int> rowid;
  const SrdReferenceEntriesCompanion({
    this.id = const Value.absent(),
    this.category = const Value.absent(),
    this.locale = const Value.absent(),
    this.name = const Value.absent(),
    this.tier = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SrdReferenceEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String category,
    required String locale,
    required String name,
    this.tier = const Value.absent(),
    required String dataJson,
    this.rowid = const Value.absent(),
  }) : category = Value(category),
       locale = Value(locale),
       name = Value(name),
       dataJson = Value(dataJson);
  static Insertable<SrdReferenceEntry> custom({
    Expression<String>? id,
    Expression<String>? category,
    Expression<String>? locale,
    Expression<String>? name,
    Expression<int>? tier,
    Expression<String>? dataJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (category != null) 'category': category,
      if (locale != null) 'locale': locale,
      if (name != null) 'name': name,
      if (tier != null) 'tier': tier,
      if (dataJson != null) 'data_json': dataJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SrdReferenceEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? category,
    Value<String>? locale,
    Value<String>? name,
    Value<int?>? tier,
    Value<String>? dataJson,
    Value<int>? rowid,
  }) {
    return SrdReferenceEntriesCompanion(
      id: id ?? this.id,
      category: category ?? this.category,
      locale: locale ?? this.locale,
      name: name ?? this.name,
      tier: tier ?? this.tier,
      dataJson: dataJson ?? this.dataJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (locale.present) {
      map['locale'] = Variable<String>(locale.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (tier.present) {
      map['tier'] = Variable<int>(tier.value);
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SrdReferenceEntriesCompanion(')
          ..write('id: $id, ')
          ..write('category: $category, ')
          ..write('locale: $locale, ')
          ..write('name: $name, ')
          ..write('tier: $tier, ')
          ..write('dataJson: $dataJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EncountersTable extends Encounters
    with TableInfo<$EncountersTable, Encounter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EncountersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tierMeta = const VerificationMeta('tier');
  @override
  late final GeneratedColumn<int> tier = GeneratedColumn<int>(
    'tier',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _environmentIdMeta = const VerificationMeta(
    'environmentId',
  );
  @override
  late final GeneratedColumn<String> environmentId = GeneratedColumn<String>(
    'environment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES environments (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _objectivesMeta = const VerificationMeta(
    'objectives',
  );
  @override
  late final GeneratedColumn<String> objectives = GeneratedColumn<String>(
    'objectives',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rewardsMeta = const VerificationMeta(
    'rewards',
  );
  @override
  late final GeneratedColumn<String> rewards = GeneratedColumn<String>(
    'rewards',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EncounterStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(EncounterStatus.prepared.name),
      ).withConverter<EncounterStatus>($EncountersTable.$converterstatus);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    sessionId,
    name,
    description,
    tier,
    environmentId,
    objectives,
    notes,
    rewards,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'encounters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Encounter> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('tier')) {
      context.handle(
        _tierMeta,
        tier.isAcceptableOrUnknown(data['tier']!, _tierMeta),
      );
    }
    if (data.containsKey('environment_id')) {
      context.handle(
        _environmentIdMeta,
        environmentId.isAcceptableOrUnknown(
          data['environment_id']!,
          _environmentIdMeta,
        ),
      );
    }
    if (data.containsKey('objectives')) {
      context.handle(
        _objectivesMeta,
        objectives.isAcceptableOrUnknown(data['objectives']!, _objectivesMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('rewards')) {
      context.handle(
        _rewardsMeta,
        rewards.isAcceptableOrUnknown(data['rewards']!, _rewardsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Encounter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Encounter(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      tier: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tier'],
      )!,
      environmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}environment_id'],
      ),
      objectives: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}objectives'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      rewards: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rewards'],
      )!,
      status: $EncountersTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EncountersTable createAlias(String alias) {
    return $EncountersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EncounterStatus, String, String> $converterstatus =
      const EnumNameConverter<EncounterStatus>(EncounterStatus.values);
}

class Encounter extends DataClass implements Insertable<Encounter> {
  final String id;
  final String campaignId;
  final String? sessionId;
  final String name;
  final String description;
  final int tier;
  final String? environmentId;
  final String objectives;
  final String notes;
  final String rewards;
  final EncounterStatus status;
  final DateTime createdAt;
  const Encounter({
    required this.id,
    required this.campaignId,
    this.sessionId,
    required this.name,
    required this.description,
    required this.tier,
    this.environmentId,
    required this.objectives,
    required this.notes,
    required this.rewards,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<String>(sessionId);
    }
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['tier'] = Variable<int>(tier);
    if (!nullToAbsent || environmentId != null) {
      map['environment_id'] = Variable<String>(environmentId);
    }
    map['objectives'] = Variable<String>(objectives);
    map['notes'] = Variable<String>(notes);
    map['rewards'] = Variable<String>(rewards);
    {
      map['status'] = Variable<String>(
        $EncountersTable.$converterstatus.toSql(status),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EncountersCompanion toCompanion(bool nullToAbsent) {
    return EncountersCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      name: Value(name),
      description: Value(description),
      tier: Value(tier),
      environmentId: environmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(environmentId),
      objectives: Value(objectives),
      notes: Value(notes),
      rewards: Value(rewards),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory Encounter.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Encounter(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      sessionId: serializer.fromJson<String?>(json['sessionId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      tier: serializer.fromJson<int>(json['tier']),
      environmentId: serializer.fromJson<String?>(json['environmentId']),
      objectives: serializer.fromJson<String>(json['objectives']),
      notes: serializer.fromJson<String>(json['notes']),
      rewards: serializer.fromJson<String>(json['rewards']),
      status: $EncountersTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'sessionId': serializer.toJson<String?>(sessionId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'tier': serializer.toJson<int>(tier),
      'environmentId': serializer.toJson<String?>(environmentId),
      'objectives': serializer.toJson<String>(objectives),
      'notes': serializer.toJson<String>(notes),
      'rewards': serializer.toJson<String>(rewards),
      'status': serializer.toJson<String>(
        $EncountersTable.$converterstatus.toJson(status),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Encounter copyWith({
    String? id,
    String? campaignId,
    Value<String?> sessionId = const Value.absent(),
    String? name,
    String? description,
    int? tier,
    Value<String?> environmentId = const Value.absent(),
    String? objectives,
    String? notes,
    String? rewards,
    EncounterStatus? status,
    DateTime? createdAt,
  }) => Encounter(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    name: name ?? this.name,
    description: description ?? this.description,
    tier: tier ?? this.tier,
    environmentId: environmentId.present
        ? environmentId.value
        : this.environmentId,
    objectives: objectives ?? this.objectives,
    notes: notes ?? this.notes,
    rewards: rewards ?? this.rewards,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  Encounter copyWithCompanion(EncountersCompanion data) {
    return Encounter(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      tier: data.tier.present ? data.tier.value : this.tier,
      environmentId: data.environmentId.present
          ? data.environmentId.value
          : this.environmentId,
      objectives: data.objectives.present
          ? data.objectives.value
          : this.objectives,
      notes: data.notes.present ? data.notes.value : this.notes,
      rewards: data.rewards.present ? data.rewards.value : this.rewards,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Encounter(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('tier: $tier, ')
          ..write('environmentId: $environmentId, ')
          ..write('objectives: $objectives, ')
          ..write('notes: $notes, ')
          ..write('rewards: $rewards, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    sessionId,
    name,
    description,
    tier,
    environmentId,
    objectives,
    notes,
    rewards,
    status,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Encounter &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.sessionId == this.sessionId &&
          other.name == this.name &&
          other.description == this.description &&
          other.tier == this.tier &&
          other.environmentId == this.environmentId &&
          other.objectives == this.objectives &&
          other.notes == this.notes &&
          other.rewards == this.rewards &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class EncountersCompanion extends UpdateCompanion<Encounter> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String?> sessionId;
  final Value<String> name;
  final Value<String> description;
  final Value<int> tier;
  final Value<String?> environmentId;
  final Value<String> objectives;
  final Value<String> notes;
  final Value<String> rewards;
  final Value<EncounterStatus> status;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const EncountersCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.tier = const Value.absent(),
    this.environmentId = const Value.absent(),
    this.objectives = const Value.absent(),
    this.notes = const Value.absent(),
    this.rewards = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EncountersCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    this.sessionId = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.tier = const Value.absent(),
    this.environmentId = const Value.absent(),
    this.objectives = const Value.absent(),
    this.notes = const Value.absent(),
    this.rewards = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       name = Value(name);
  static Insertable<Encounter> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? sessionId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? tier,
    Expression<String>? environmentId,
    Expression<String>? objectives,
    Expression<String>? notes,
    Expression<String>? rewards,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (sessionId != null) 'session_id': sessionId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (tier != null) 'tier': tier,
      if (environmentId != null) 'environment_id': environmentId,
      if (objectives != null) 'objectives': objectives,
      if (notes != null) 'notes': notes,
      if (rewards != null) 'rewards': rewards,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EncountersCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String?>? sessionId,
    Value<String>? name,
    Value<String>? description,
    Value<int>? tier,
    Value<String?>? environmentId,
    Value<String>? objectives,
    Value<String>? notes,
    Value<String>? rewards,
    Value<EncounterStatus>? status,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return EncountersCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      sessionId: sessionId ?? this.sessionId,
      name: name ?? this.name,
      description: description ?? this.description,
      tier: tier ?? this.tier,
      environmentId: environmentId ?? this.environmentId,
      objectives: objectives ?? this.objectives,
      notes: notes ?? this.notes,
      rewards: rewards ?? this.rewards,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (tier.present) {
      map['tier'] = Variable<int>(tier.value);
    }
    if (environmentId.present) {
      map['environment_id'] = Variable<String>(environmentId.value);
    }
    if (objectives.present) {
      map['objectives'] = Variable<String>(objectives.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rewards.present) {
      map['rewards'] = Variable<String>(rewards.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $EncountersTable.$converterstatus.toSql(status.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EncountersCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('sessionId: $sessionId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('tier: $tier, ')
          ..write('environmentId: $environmentId, ')
          ..write('objectives: $objectives, ')
          ..write('notes: $notes, ')
          ..write('rewards: $rewards, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EncounterAdversariesTable extends EncounterAdversaries
    with TableInfo<$EncounterAdversariesTable, EncounterAdversary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EncounterAdversariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _encounterIdMeta = const VerificationMeta(
    'encounterId',
  );
  @override
  late final GeneratedColumn<String> encounterId = GeneratedColumn<String>(
    'encounter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES encounters (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _adversaryIdMeta = const VerificationMeta(
    'adversaryId',
  );
  @override
  late final GeneratedColumn<String> adversaryId = GeneratedColumn<String>(
    'adversary_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES adversaries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _customNameMeta = const VerificationMeta(
    'customName',
  );
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
    'custom_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentHpMeta = const VerificationMeta(
    'currentHp',
  );
  @override
  late final GeneratedColumn<int> currentHp = GeneratedColumn<int>(
    'current_hp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currentStressMeta = const VerificationMeta(
    'currentStress',
  );
  @override
  late final GeneratedColumn<int> currentStress = GeneratedColumn<int>(
    'current_stress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isDefeatedMeta = const VerificationMeta(
    'isDefeated',
  );
  @override
  late final GeneratedColumn<bool> isDefeated = GeneratedColumn<bool>(
    'is_defeated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_defeated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    encounterId,
    adversaryId,
    customName,
    currentHp,
    currentStress,
    isDefeated,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'encounter_adversaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<EncounterAdversary> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('encounter_id')) {
      context.handle(
        _encounterIdMeta,
        encounterId.isAcceptableOrUnknown(
          data['encounter_id']!,
          _encounterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_encounterIdMeta);
    }
    if (data.containsKey('adversary_id')) {
      context.handle(
        _adversaryIdMeta,
        adversaryId.isAcceptableOrUnknown(
          data['adversary_id']!,
          _adversaryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_adversaryIdMeta);
    }
    if (data.containsKey('custom_name')) {
      context.handle(
        _customNameMeta,
        customName.isAcceptableOrUnknown(data['custom_name']!, _customNameMeta),
      );
    }
    if (data.containsKey('current_hp')) {
      context.handle(
        _currentHpMeta,
        currentHp.isAcceptableOrUnknown(data['current_hp']!, _currentHpMeta),
      );
    }
    if (data.containsKey('current_stress')) {
      context.handle(
        _currentStressMeta,
        currentStress.isAcceptableOrUnknown(
          data['current_stress']!,
          _currentStressMeta,
        ),
      );
    }
    if (data.containsKey('is_defeated')) {
      context.handle(
        _isDefeatedMeta,
        isDefeated.isAcceptableOrUnknown(data['is_defeated']!, _isDefeatedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EncounterAdversary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EncounterAdversary(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      encounterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encounter_id'],
      )!,
      adversaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adversary_id'],
      )!,
      customName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name'],
      ),
      currentHp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_hp'],
      )!,
      currentStress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_stress'],
      )!,
      isDefeated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_defeated'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $EncounterAdversariesTable createAlias(String alias) {
    return $EncounterAdversariesTable(attachedDatabase, alias);
  }
}

class EncounterAdversary extends DataClass
    implements Insertable<EncounterAdversary> {
  final String id;
  final String encounterId;
  final String adversaryId;

  /// e.g. "Raider #2" to tell duplicates apart — null uses the template's
  /// name as-is.
  final String? customName;
  final int currentHp;
  final int currentStress;
  final bool isDefeated;
  final int sortOrder;
  const EncounterAdversary({
    required this.id,
    required this.encounterId,
    required this.adversaryId,
    this.customName,
    required this.currentHp,
    required this.currentStress,
    required this.isDefeated,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['encounter_id'] = Variable<String>(encounterId);
    map['adversary_id'] = Variable<String>(adversaryId);
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    map['current_hp'] = Variable<int>(currentHp);
    map['current_stress'] = Variable<int>(currentStress);
    map['is_defeated'] = Variable<bool>(isDefeated);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  EncounterAdversariesCompanion toCompanion(bool nullToAbsent) {
    return EncounterAdversariesCompanion(
      id: Value(id),
      encounterId: Value(encounterId),
      adversaryId: Value(adversaryId),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      currentHp: Value(currentHp),
      currentStress: Value(currentStress),
      isDefeated: Value(isDefeated),
      sortOrder: Value(sortOrder),
    );
  }

  factory EncounterAdversary.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EncounterAdversary(
      id: serializer.fromJson<String>(json['id']),
      encounterId: serializer.fromJson<String>(json['encounterId']),
      adversaryId: serializer.fromJson<String>(json['adversaryId']),
      customName: serializer.fromJson<String?>(json['customName']),
      currentHp: serializer.fromJson<int>(json['currentHp']),
      currentStress: serializer.fromJson<int>(json['currentStress']),
      isDefeated: serializer.fromJson<bool>(json['isDefeated']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'encounterId': serializer.toJson<String>(encounterId),
      'adversaryId': serializer.toJson<String>(adversaryId),
      'customName': serializer.toJson<String?>(customName),
      'currentHp': serializer.toJson<int>(currentHp),
      'currentStress': serializer.toJson<int>(currentStress),
      'isDefeated': serializer.toJson<bool>(isDefeated),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  EncounterAdversary copyWith({
    String? id,
    String? encounterId,
    String? adversaryId,
    Value<String?> customName = const Value.absent(),
    int? currentHp,
    int? currentStress,
    bool? isDefeated,
    int? sortOrder,
  }) => EncounterAdversary(
    id: id ?? this.id,
    encounterId: encounterId ?? this.encounterId,
    adversaryId: adversaryId ?? this.adversaryId,
    customName: customName.present ? customName.value : this.customName,
    currentHp: currentHp ?? this.currentHp,
    currentStress: currentStress ?? this.currentStress,
    isDefeated: isDefeated ?? this.isDefeated,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  EncounterAdversary copyWithCompanion(EncounterAdversariesCompanion data) {
    return EncounterAdversary(
      id: data.id.present ? data.id.value : this.id,
      encounterId: data.encounterId.present
          ? data.encounterId.value
          : this.encounterId,
      adversaryId: data.adversaryId.present
          ? data.adversaryId.value
          : this.adversaryId,
      customName: data.customName.present
          ? data.customName.value
          : this.customName,
      currentHp: data.currentHp.present ? data.currentHp.value : this.currentHp,
      currentStress: data.currentStress.present
          ? data.currentStress.value
          : this.currentStress,
      isDefeated: data.isDefeated.present
          ? data.isDefeated.value
          : this.isDefeated,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EncounterAdversary(')
          ..write('id: $id, ')
          ..write('encounterId: $encounterId, ')
          ..write('adversaryId: $adversaryId, ')
          ..write('customName: $customName, ')
          ..write('currentHp: $currentHp, ')
          ..write('currentStress: $currentStress, ')
          ..write('isDefeated: $isDefeated, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    encounterId,
    adversaryId,
    customName,
    currentHp,
    currentStress,
    isDefeated,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EncounterAdversary &&
          other.id == this.id &&
          other.encounterId == this.encounterId &&
          other.adversaryId == this.adversaryId &&
          other.customName == this.customName &&
          other.currentHp == this.currentHp &&
          other.currentStress == this.currentStress &&
          other.isDefeated == this.isDefeated &&
          other.sortOrder == this.sortOrder);
}

class EncounterAdversariesCompanion
    extends UpdateCompanion<EncounterAdversary> {
  final Value<String> id;
  final Value<String> encounterId;
  final Value<String> adversaryId;
  final Value<String?> customName;
  final Value<int> currentHp;
  final Value<int> currentStress;
  final Value<bool> isDefeated;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const EncounterAdversariesCompanion({
    this.id = const Value.absent(),
    this.encounterId = const Value.absent(),
    this.adversaryId = const Value.absent(),
    this.customName = const Value.absent(),
    this.currentHp = const Value.absent(),
    this.currentStress = const Value.absent(),
    this.isDefeated = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EncounterAdversariesCompanion.insert({
    this.id = const Value.absent(),
    required String encounterId,
    required String adversaryId,
    this.customName = const Value.absent(),
    this.currentHp = const Value.absent(),
    this.currentStress = const Value.absent(),
    this.isDefeated = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : encounterId = Value(encounterId),
       adversaryId = Value(adversaryId);
  static Insertable<EncounterAdversary> custom({
    Expression<String>? id,
    Expression<String>? encounterId,
    Expression<String>? adversaryId,
    Expression<String>? customName,
    Expression<int>? currentHp,
    Expression<int>? currentStress,
    Expression<bool>? isDefeated,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (encounterId != null) 'encounter_id': encounterId,
      if (adversaryId != null) 'adversary_id': adversaryId,
      if (customName != null) 'custom_name': customName,
      if (currentHp != null) 'current_hp': currentHp,
      if (currentStress != null) 'current_stress': currentStress,
      if (isDefeated != null) 'is_defeated': isDefeated,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EncounterAdversariesCompanion copyWith({
    Value<String>? id,
    Value<String>? encounterId,
    Value<String>? adversaryId,
    Value<String?>? customName,
    Value<int>? currentHp,
    Value<int>? currentStress,
    Value<bool>? isDefeated,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return EncounterAdversariesCompanion(
      id: id ?? this.id,
      encounterId: encounterId ?? this.encounterId,
      adversaryId: adversaryId ?? this.adversaryId,
      customName: customName ?? this.customName,
      currentHp: currentHp ?? this.currentHp,
      currentStress: currentStress ?? this.currentStress,
      isDefeated: isDefeated ?? this.isDefeated,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (encounterId.present) {
      map['encounter_id'] = Variable<String>(encounterId.value);
    }
    if (adversaryId.present) {
      map['adversary_id'] = Variable<String>(adversaryId.value);
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (currentHp.present) {
      map['current_hp'] = Variable<int>(currentHp.value);
    }
    if (currentStress.present) {
      map['current_stress'] = Variable<int>(currentStress.value);
    }
    if (isDefeated.present) {
      map['is_defeated'] = Variable<bool>(isDefeated.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EncounterAdversariesCompanion(')
          ..write('id: $id, ')
          ..write('encounterId: $encounterId, ')
          ..write('adversaryId: $adversaryId, ')
          ..write('customName: $customName, ')
          ..write('currentHp: $currentHp, ')
          ..write('currentStress: $currentStress, ')
          ..write('isDefeated: $isDefeated, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CanvasNodesTable extends CanvasNodes
    with TableInfo<$CanvasNodesTable, CanvasNode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CanvasNodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stickyTextMeta = const VerificationMeta(
    'stickyText',
  );
  @override
  late final GeneratedColumn<String> stickyText = GeneratedColumn<String>(
    'sticky_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sticky'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<double> width = GeneratedColumn<double>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(160),
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<double> height = GeneratedColumn<double>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    entityType,
    entityId,
    stickyText,
    kind,
    title,
    width,
    height,
    x,
    y,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'canvas_nodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CanvasNode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    }
    if (data.containsKey('sticky_text')) {
      context.handle(
        _stickyTextMeta,
        stickyText.isAcceptableOrUnknown(data['sticky_text']!, _stickyTextMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CanvasNode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CanvasNode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      ),
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      ),
      stickyText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sticky_text'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y'],
      )!,
    );
  }

  @override
  $CanvasNodesTable createAlias(String alias) {
    return $CanvasNodesTable(attachedDatabase, alias);
  }
}

class CanvasNode extends DataClass implements Insertable<CanvasNode> {
  final String id;
  final String campaignId;
  final String? entityType;
  final String? entityId;
  final String stickyText;

  /// `entity`, `sticky`, `image` or `group` (ADR-014). Derived for rows created
  /// before v12: entity when [entityType] is set, otherwise sticky.
  final String kind;
  final String title;

  /// Width/height in canvas units; height 0 means "fit content".
  final double width;
  final double height;
  final double x;
  final double y;
  const CanvasNode({
    required this.id,
    required this.campaignId,
    this.entityType,
    this.entityId,
    required this.stickyText,
    required this.kind,
    required this.title,
    required this.width,
    required this.height,
    required this.x,
    required this.y,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    if (!nullToAbsent || entityType != null) {
      map['entity_type'] = Variable<String>(entityType);
    }
    if (!nullToAbsent || entityId != null) {
      map['entity_id'] = Variable<String>(entityId);
    }
    map['sticky_text'] = Variable<String>(stickyText);
    map['kind'] = Variable<String>(kind);
    map['title'] = Variable<String>(title);
    map['width'] = Variable<double>(width);
    map['height'] = Variable<double>(height);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    return map;
  }

  CanvasNodesCompanion toCompanion(bool nullToAbsent) {
    return CanvasNodesCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      entityType: entityType == null && nullToAbsent
          ? const Value.absent()
          : Value(entityType),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      stickyText: Value(stickyText),
      kind: Value(kind),
      title: Value(title),
      width: Value(width),
      height: Value(height),
      x: Value(x),
      y: Value(y),
    );
  }

  factory CanvasNode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CanvasNode(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      entityType: serializer.fromJson<String?>(json['entityType']),
      entityId: serializer.fromJson<String?>(json['entityId']),
      stickyText: serializer.fromJson<String>(json['stickyText']),
      kind: serializer.fromJson<String>(json['kind']),
      title: serializer.fromJson<String>(json['title']),
      width: serializer.fromJson<double>(json['width']),
      height: serializer.fromJson<double>(json['height']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'entityType': serializer.toJson<String?>(entityType),
      'entityId': serializer.toJson<String?>(entityId),
      'stickyText': serializer.toJson<String>(stickyText),
      'kind': serializer.toJson<String>(kind),
      'title': serializer.toJson<String>(title),
      'width': serializer.toJson<double>(width),
      'height': serializer.toJson<double>(height),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
    };
  }

  CanvasNode copyWith({
    String? id,
    String? campaignId,
    Value<String?> entityType = const Value.absent(),
    Value<String?> entityId = const Value.absent(),
    String? stickyText,
    String? kind,
    String? title,
    double? width,
    double? height,
    double? x,
    double? y,
  }) => CanvasNode(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    entityType: entityType.present ? entityType.value : this.entityType,
    entityId: entityId.present ? entityId.value : this.entityId,
    stickyText: stickyText ?? this.stickyText,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    width: width ?? this.width,
    height: height ?? this.height,
    x: x ?? this.x,
    y: y ?? this.y,
  );
  CanvasNode copyWithCompanion(CanvasNodesCompanion data) {
    return CanvasNode(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      stickyText: data.stickyText.present
          ? data.stickyText.value
          : this.stickyText,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CanvasNode(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('stickyText: $stickyText, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('x: $x, ')
          ..write('y: $y')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    entityType,
    entityId,
    stickyText,
    kind,
    title,
    width,
    height,
    x,
    y,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CanvasNode &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.stickyText == this.stickyText &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.width == this.width &&
          other.height == this.height &&
          other.x == this.x &&
          other.y == this.y);
}

class CanvasNodesCompanion extends UpdateCompanion<CanvasNode> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String?> entityType;
  final Value<String?> entityId;
  final Value<String> stickyText;
  final Value<String> kind;
  final Value<String> title;
  final Value<double> width;
  final Value<double> height;
  final Value<double> x;
  final Value<double> y;
  final Value<int> rowid;
  const CanvasNodesCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.stickyText = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CanvasNodesCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.stickyText = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId);
  static Insertable<CanvasNode> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? stickyText,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<double>? width,
    Expression<double>? height,
    Expression<double>? x,
    Expression<double>? y,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (stickyText != null) 'sticky_text': stickyText,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CanvasNodesCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String?>? entityType,
    Value<String?>? entityId,
    Value<String>? stickyText,
    Value<String>? kind,
    Value<String>? title,
    Value<double>? width,
    Value<double>? height,
    Value<double>? x,
    Value<double>? y,
    Value<int>? rowid,
  }) {
    return CanvasNodesCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      stickyText: stickyText ?? this.stickyText,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      width: width ?? this.width,
      height: height ?? this.height,
      x: x ?? this.x,
      y: y ?? this.y,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (stickyText.present) {
      map['sticky_text'] = Variable<String>(stickyText.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (width.present) {
      map['width'] = Variable<double>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<double>(height.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CanvasNodesCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('stickyText: $stickyText, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorldEntriesTable extends WorldEntries
    with TableInfo<$WorldEntriesTable, WorldEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorldEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _propertiesJsonMeta = const VerificationMeta(
    'propertiesJson',
  );
  @override
  late final GeneratedColumn<String> propertiesJson = GeneratedColumn<String>(
    'properties_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _blocksJsonMeta = const VerificationMeta(
    'blocksJson',
  );
  @override
  late final GeneratedColumn<String> blocksJson = GeneratedColumn<String>(
    'blocks_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gmOnlyMeta = const VerificationMeta('gmOnly');
  @override
  late final GeneratedColumn<bool> gmOnly = GeneratedColumn<bool>(
    'gm_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("gm_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    kind,
    name,
    description,
    propertiesJson,
    blocksJson,
    deletedAt,
    gmOnly,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'world_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorldEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('properties_json')) {
      context.handle(
        _propertiesJsonMeta,
        propertiesJson.isAcceptableOrUnknown(
          data['properties_json']!,
          _propertiesJsonMeta,
        ),
      );
    }
    if (data.containsKey('blocks_json')) {
      context.handle(
        _blocksJsonMeta,
        blocksJson.isAcceptableOrUnknown(data['blocks_json']!, _blocksJsonMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('gm_only')) {
      context.handle(
        _gmOnlyMeta,
        gmOnly.isAcceptableOrUnknown(data['gm_only']!, _gmOnlyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorldEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorldEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      propertiesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}properties_json'],
      )!,
      blocksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blocks_json'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      gmOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}gm_only'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WorldEntriesTable createAlias(String alias) {
    return $WorldEntriesTable(attachedDatabase, alias);
  }
}

class WorldEntryRow extends DataClass implements Insertable<WorldEntryRow> {
  final String id;
  final String campaignId;
  final String kind;
  final String name;
  final String description;
  final String propertiesJson;
  final String blocksJson;

  /// Set when the entry is in the trash; null means active (ADR-015).
  final DateTime? deletedAt;

  /// Hidden from every publishable output: Markdown/HTML exports (ADR-016).
  final bool gmOnly;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WorldEntryRow({
    required this.id,
    required this.campaignId,
    required this.kind,
    required this.name,
    required this.description,
    required this.propertiesJson,
    required this.blocksJson,
    this.deletedAt,
    required this.gmOnly,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['properties_json'] = Variable<String>(propertiesJson);
    map['blocks_json'] = Variable<String>(blocksJson);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['gm_only'] = Variable<bool>(gmOnly);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WorldEntriesCompanion toCompanion(bool nullToAbsent) {
    return WorldEntriesCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      kind: Value(kind),
      name: Value(name),
      description: Value(description),
      propertiesJson: Value(propertiesJson),
      blocksJson: Value(blocksJson),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      gmOnly: Value(gmOnly),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WorldEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorldEntryRow(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      propertiesJson: serializer.fromJson<String>(json['propertiesJson']),
      blocksJson: serializer.fromJson<String>(json['blocksJson']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      gmOnly: serializer.fromJson<bool>(json['gmOnly']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'propertiesJson': serializer.toJson<String>(propertiesJson),
      'blocksJson': serializer.toJson<String>(blocksJson),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'gmOnly': serializer.toJson<bool>(gmOnly),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WorldEntryRow copyWith({
    String? id,
    String? campaignId,
    String? kind,
    String? name,
    String? description,
    String? propertiesJson,
    String? blocksJson,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? gmOnly,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WorldEntryRow(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    description: description ?? this.description,
    propertiesJson: propertiesJson ?? this.propertiesJson,
    blocksJson: blocksJson ?? this.blocksJson,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    gmOnly: gmOnly ?? this.gmOnly,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WorldEntryRow copyWithCompanion(WorldEntriesCompanion data) {
    return WorldEntryRow(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      propertiesJson: data.propertiesJson.present
          ? data.propertiesJson.value
          : this.propertiesJson,
      blocksJson: data.blocksJson.present
          ? data.blocksJson.value
          : this.blocksJson,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      gmOnly: data.gmOnly.present ? data.gmOnly.value : this.gmOnly,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorldEntryRow(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('propertiesJson: $propertiesJson, ')
          ..write('blocksJson: $blocksJson, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('gmOnly: $gmOnly, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    kind,
    name,
    description,
    propertiesJson,
    blocksJson,
    deletedAt,
    gmOnly,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorldEntryRow &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.description == this.description &&
          other.propertiesJson == this.propertiesJson &&
          other.blocksJson == this.blocksJson &&
          other.deletedAt == this.deletedAt &&
          other.gmOnly == this.gmOnly &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WorldEntriesCompanion extends UpdateCompanion<WorldEntryRow> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> kind;
  final Value<String> name;
  final Value<String> description;
  final Value<String> propertiesJson;
  final Value<String> blocksJson;
  final Value<DateTime?> deletedAt;
  final Value<bool> gmOnly;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WorldEntriesCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.propertiesJson = const Value.absent(),
    this.blocksJson = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.gmOnly = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorldEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required String kind,
    required String name,
    this.description = const Value.absent(),
    this.propertiesJson = const Value.absent(),
    this.blocksJson = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.gmOnly = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       kind = Value(kind),
       name = Value(name);
  static Insertable<WorldEntryRow> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? propertiesJson,
    Expression<String>? blocksJson,
    Expression<DateTime>? deletedAt,
    Expression<bool>? gmOnly,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (propertiesJson != null) 'properties_json': propertiesJson,
      if (blocksJson != null) 'blocks_json': blocksJson,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (gmOnly != null) 'gm_only': gmOnly,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorldEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? kind,
    Value<String>? name,
    Value<String>? description,
    Value<String>? propertiesJson,
    Value<String>? blocksJson,
    Value<DateTime?>? deletedAt,
    Value<bool>? gmOnly,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WorldEntriesCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      description: description ?? this.description,
      propertiesJson: propertiesJson ?? this.propertiesJson,
      blocksJson: blocksJson ?? this.blocksJson,
      deletedAt: deletedAt ?? this.deletedAt,
      gmOnly: gmOnly ?? this.gmOnly,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (propertiesJson.present) {
      map['properties_json'] = Variable<String>(propertiesJson.value);
    }
    if (blocksJson.present) {
      map['blocks_json'] = Variable<String>(blocksJson.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (gmOnly.present) {
      map['gm_only'] = Variable<bool>(gmOnly.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorldEntriesCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('propertiesJson: $propertiesJson, ')
          ..write('blocksJson: $blocksJson, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('gmOnly: $gmOnly, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, AttachmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ownerTypeMeta = const VerificationMeta(
    'ownerType',
  );
  @override
  late final GeneratedColumn<String> ownerType = GeneratedColumn<String>(
    'owner_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extensionMeta = const VerificationMeta(
    'extension',
  );
  @override
  late final GeneratedColumn<String> extension = GeneratedColumn<String>(
    'extension',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    ownerType,
    ownerId,
    role,
    extension,
    byteSize,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('owner_type')) {
      context.handle(
        _ownerTypeMeta,
        ownerType.isAcceptableOrUnknown(data['owner_type']!, _ownerTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerTypeMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('extension')) {
      context.handle(
        _extensionMeta,
        extension.isAcceptableOrUnknown(data['extension']!, _extensionMeta),
      );
    } else if (isInserting) {
      context.missing(_extensionMeta);
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerType, ownerId, role},
  ];
  @override
  AttachmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      ownerType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_type'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      extension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extension'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class AttachmentRow extends DataClass implements Insertable<AttachmentRow> {
  final String id;
  final String campaignId;
  final String ownerType;
  final String ownerId;
  final String role;
  final String extension;
  final int byteSize;
  final DateTime createdAt;
  const AttachmentRow({
    required this.id,
    required this.campaignId,
    required this.ownerType,
    required this.ownerId,
    required this.role,
    required this.extension,
    required this.byteSize,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['owner_type'] = Variable<String>(ownerType);
    map['owner_id'] = Variable<String>(ownerId);
    map['role'] = Variable<String>(role);
    map['extension'] = Variable<String>(extension);
    map['byte_size'] = Variable<int>(byteSize);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      ownerType: Value(ownerType),
      ownerId: Value(ownerId),
      role: Value(role),
      extension: Value(extension),
      byteSize: Value(byteSize),
      createdAt: Value(createdAt),
    );
  }

  factory AttachmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentRow(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      ownerType: serializer.fromJson<String>(json['ownerType']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      role: serializer.fromJson<String>(json['role']),
      extension: serializer.fromJson<String>(json['extension']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'ownerType': serializer.toJson<String>(ownerType),
      'ownerId': serializer.toJson<String>(ownerId),
      'role': serializer.toJson<String>(role),
      'extension': serializer.toJson<String>(extension),
      'byteSize': serializer.toJson<int>(byteSize),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AttachmentRow copyWith({
    String? id,
    String? campaignId,
    String? ownerType,
    String? ownerId,
    String? role,
    String? extension,
    int? byteSize,
    DateTime? createdAt,
  }) => AttachmentRow(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    ownerType: ownerType ?? this.ownerType,
    ownerId: ownerId ?? this.ownerId,
    role: role ?? this.role,
    extension: extension ?? this.extension,
    byteSize: byteSize ?? this.byteSize,
    createdAt: createdAt ?? this.createdAt,
  );
  AttachmentRow copyWithCompanion(AttachmentsCompanion data) {
    return AttachmentRow(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      ownerType: data.ownerType.present ? data.ownerType.value : this.ownerType,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      role: data.role.present ? data.role.value : this.role,
      extension: data.extension.present ? data.extension.value : this.extension,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentRow(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('role: $role, ')
          ..write('extension: $extension, ')
          ..write('byteSize: $byteSize, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    ownerType,
    ownerId,
    role,
    extension,
    byteSize,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentRow &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.ownerType == this.ownerType &&
          other.ownerId == this.ownerId &&
          other.role == this.role &&
          other.extension == this.extension &&
          other.byteSize == this.byteSize &&
          other.createdAt == this.createdAt);
}

class AttachmentsCompanion extends UpdateCompanion<AttachmentRow> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> ownerType;
  final Value<String> ownerId;
  final Value<String> role;
  final Value<String> extension;
  final Value<int> byteSize;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.ownerType = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.role = const Value.absent(),
    this.extension = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required String ownerType,
    required String ownerId,
    required String role,
    required String extension,
    required int byteSize,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       ownerType = Value(ownerType),
       ownerId = Value(ownerId),
       role = Value(role),
       extension = Value(extension),
       byteSize = Value(byteSize);
  static Insertable<AttachmentRow> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? ownerType,
    Expression<String>? ownerId,
    Expression<String>? role,
    Expression<String>? extension,
    Expression<int>? byteSize,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (ownerType != null) 'owner_type': ownerType,
      if (ownerId != null) 'owner_id': ownerId,
      if (role != null) 'role': role,
      if (extension != null) 'extension': extension,
      if (byteSize != null) 'byte_size': byteSize,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? ownerType,
    Value<String>? ownerId,
    Value<String>? role,
    Value<String>? extension,
    Value<int>? byteSize,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      ownerType: ownerType ?? this.ownerType,
      ownerId: ownerId ?? this.ownerId,
      role: role ?? this.role,
      extension: extension ?? this.extension,
      byteSize: byteSize ?? this.byteSize,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (ownerType.present) {
      map['owner_type'] = Variable<String>(ownerType.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (extension.present) {
      map['extension'] = Variable<String>(extension.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('role: $role, ')
          ..write('extension: $extension, ')
          ..write('byteSize: $byteSize, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CampaignMapsTable extends CampaignMaps
    with TableInfo<$CampaignMapsTable, MapRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CampaignMapsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, campaignId, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'campaign_maps';
  @override
  VerificationContext validateIntegrity(
    Insertable<MapRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MapRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MapRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CampaignMapsTable createAlias(String alias) {
    return $CampaignMapsTable(attachedDatabase, alias);
  }
}

class MapRow extends DataClass implements Insertable<MapRow> {
  final String id;
  final String campaignId;
  final String name;
  final DateTime createdAt;
  const MapRow({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CampaignMapsCompanion toCompanion(bool nullToAbsent) {
    return CampaignMapsCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory MapRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MapRow(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MapRow copyWith({
    String? id,
    String? campaignId,
    String? name,
    DateTime? createdAt,
  }) => MapRow(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
  );
  MapRow copyWithCompanion(CampaignMapsCompanion data) {
    return MapRow(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MapRow(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, campaignId, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MapRow &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class CampaignMapsCompanion extends UpdateCompanion<MapRow> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CampaignMapsCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CampaignMapsCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required String name,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       name = Value(name);
  static Insertable<MapRow> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CampaignMapsCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CampaignMapsCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CampaignMapsCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MapPinsTable extends MapPins with TableInfo<$MapPinsTable, MapPinRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MapPinsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _mapIdMeta = const VerificationMeta('mapId');
  @override
  late final GeneratedColumn<String> mapId = GeneratedColumn<String>(
    'map_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaign_maps (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('place'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetTypeMeta = const VerificationMeta(
    'targetType',
  );
  @override
  late final GeneratedColumn<String> targetType = GeneratedColumn<String>(
    'target_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mapId,
    x,
    y,
    label,
    icon,
    color,
    targetType,
    targetId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'map_pins';
  @override
  VerificationContext validateIntegrity(
    Insertable<MapPinRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('map_id')) {
      context.handle(
        _mapIdMeta,
        mapId.isAcceptableOrUnknown(data['map_id']!, _mapIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mapIdMeta);
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    } else if (isInserting) {
      context.missing(_xMeta);
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    } else if (isInserting) {
      context.missing(_yMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('target_type')) {
      context.handle(
        _targetTypeMeta,
        targetType.isAcceptableOrUnknown(data['target_type']!, _targetTypeMeta),
      );
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MapPinRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MapPinRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mapId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}map_id'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      targetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_type'],
      ),
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      ),
    );
  }

  @override
  $MapPinsTable createAlias(String alias) {
    return $MapPinsTable(attachedDatabase, alias);
  }
}

class MapPinRow extends DataClass implements Insertable<MapPinRow> {
  final String id;
  final String mapId;
  final double x;
  final double y;
  final String label;
  final String icon;

  /// Index into the palette roles of `mapPinColors` (theme-aware, not ARGB).
  final int color;
  final String? targetType;
  final String? targetId;
  const MapPinRow({
    required this.id,
    required this.mapId,
    required this.x,
    required this.y,
    required this.label,
    required this.icon,
    required this.color,
    this.targetType,
    this.targetId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['map_id'] = Variable<String>(mapId);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    map['label'] = Variable<String>(label);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    if (!nullToAbsent || targetType != null) {
      map['target_type'] = Variable<String>(targetType);
    }
    if (!nullToAbsent || targetId != null) {
      map['target_id'] = Variable<String>(targetId);
    }
    return map;
  }

  MapPinsCompanion toCompanion(bool nullToAbsent) {
    return MapPinsCompanion(
      id: Value(id),
      mapId: Value(mapId),
      x: Value(x),
      y: Value(y),
      label: Value(label),
      icon: Value(icon),
      color: Value(color),
      targetType: targetType == null && nullToAbsent
          ? const Value.absent()
          : Value(targetType),
      targetId: targetId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetId),
    );
  }

  factory MapPinRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MapPinRow(
      id: serializer.fromJson<String>(json['id']),
      mapId: serializer.fromJson<String>(json['mapId']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
      label: serializer.fromJson<String>(json['label']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      targetType: serializer.fromJson<String?>(json['targetType']),
      targetId: serializer.fromJson<String?>(json['targetId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mapId': serializer.toJson<String>(mapId),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
      'label': serializer.toJson<String>(label),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'targetType': serializer.toJson<String?>(targetType),
      'targetId': serializer.toJson<String?>(targetId),
    };
  }

  MapPinRow copyWith({
    String? id,
    String? mapId,
    double? x,
    double? y,
    String? label,
    String? icon,
    int? color,
    Value<String?> targetType = const Value.absent(),
    Value<String?> targetId = const Value.absent(),
  }) => MapPinRow(
    id: id ?? this.id,
    mapId: mapId ?? this.mapId,
    x: x ?? this.x,
    y: y ?? this.y,
    label: label ?? this.label,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    targetType: targetType.present ? targetType.value : this.targetType,
    targetId: targetId.present ? targetId.value : this.targetId,
  );
  MapPinRow copyWithCompanion(MapPinsCompanion data) {
    return MapPinRow(
      id: data.id.present ? data.id.value : this.id,
      mapId: data.mapId.present ? data.mapId.value : this.mapId,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
      label: data.label.present ? data.label.value : this.label,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      targetType: data.targetType.present
          ? data.targetType.value
          : this.targetType,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MapPinRow(')
          ..write('id: $id, ')
          ..write('mapId: $mapId, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('label: $label, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, mapId, x, y, label, icon, color, targetType, targetId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MapPinRow &&
          other.id == this.id &&
          other.mapId == this.mapId &&
          other.x == this.x &&
          other.y == this.y &&
          other.label == this.label &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.targetType == this.targetType &&
          other.targetId == this.targetId);
}

class MapPinsCompanion extends UpdateCompanion<MapPinRow> {
  final Value<String> id;
  final Value<String> mapId;
  final Value<double> x;
  final Value<double> y;
  final Value<String> label;
  final Value<String> icon;
  final Value<int> color;
  final Value<String?> targetType;
  final Value<String?> targetId;
  final Value<int> rowid;
  const MapPinsCompanion({
    this.id = const Value.absent(),
    this.mapId = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.label = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MapPinsCompanion.insert({
    this.id = const Value.absent(),
    required String mapId,
    required double x,
    required double y,
    this.label = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mapId = Value(mapId),
       x = Value(x),
       y = Value(y);
  static Insertable<MapPinRow> custom({
    Expression<String>? id,
    Expression<String>? mapId,
    Expression<double>? x,
    Expression<double>? y,
    Expression<String>? label,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<String>? targetType,
    Expression<String>? targetId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mapId != null) 'map_id': mapId,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (label != null) 'label': label,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (targetType != null) 'target_type': targetType,
      if (targetId != null) 'target_id': targetId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MapPinsCompanion copyWith({
    Value<String>? id,
    Value<String>? mapId,
    Value<double>? x,
    Value<double>? y,
    Value<String>? label,
    Value<String>? icon,
    Value<int>? color,
    Value<String?>? targetType,
    Value<String?>? targetId,
    Value<int>? rowid,
  }) {
    return MapPinsCompanion(
      id: id ?? this.id,
      mapId: mapId ?? this.mapId,
      x: x ?? this.x,
      y: y ?? this.y,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mapId.present) {
      map['map_id'] = Variable<String>(mapId.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (targetType.present) {
      map['target_type'] = Variable<String>(targetType.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MapPinsCompanion(')
          ..write('id: $id, ')
          ..write('mapId: $mapId, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('label: $label, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TimelineTracksTable extends TimelineTracks
    with TableInfo<$TimelineTracksTable, TimelineTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimelineTracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, campaignId, name, color, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timeline_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimelineTrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimelineTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimelineTrackRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $TimelineTracksTable createAlias(String alias) {
    return $TimelineTracksTable(attachedDatabase, alias);
  }
}

class TimelineTrackRow extends DataClass
    implements Insertable<TimelineTrackRow> {
  final String id;
  final String campaignId;
  final String name;

  /// Index into the palette roles of `mapPinColors` (shared with map pins).
  final int color;
  final int position;
  const TimelineTrackRow({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.color,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<int>(color);
    map['position'] = Variable<int>(position);
    return map;
  }

  TimelineTracksCompanion toCompanion(bool nullToAbsent) {
    return TimelineTracksCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      name: Value(name),
      color: Value(color),
      position: Value(position),
    );
  }

  factory TimelineTrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimelineTrackRow(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int>(json['color']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int>(color),
      'position': serializer.toJson<int>(position),
    };
  }

  TimelineTrackRow copyWith({
    String? id,
    String? campaignId,
    String? name,
    int? color,
    int? position,
  }) => TimelineTrackRow(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    name: name ?? this.name,
    color: color ?? this.color,
    position: position ?? this.position,
  );
  TimelineTrackRow copyWithCompanion(TimelineTracksCompanion data) {
    return TimelineTrackRow(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimelineTrackRow(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, campaignId, name, color, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimelineTrackRow &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.name == this.name &&
          other.color == this.color &&
          other.position == this.position);
}

class TimelineTracksCompanion extends UpdateCompanion<TimelineTrackRow> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> name;
  final Value<int> color;
  final Value<int> position;
  final Value<int> rowid;
  const TimelineTracksCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TimelineTracksCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required String name,
    this.color = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       name = Value(name);
  static Insertable<TimelineTrackRow> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? name,
    Expression<int>? color,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TimelineTracksCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? name,
    Value<int>? color,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return TimelineTracksCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      name: name ?? this.name,
      color: color ?? this.color,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimelineTracksCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TimelineEventsTable extends TimelineEvents
    with TableInfo<$TimelineEventsTable, TimelineEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TimelineEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES timeline_tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta(
    'startDay',
  );
  @override
  late final GeneratedColumn<int> startDay = GeneratedColumn<int>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDayMeta = const VerificationMeta('endDay');
  @override
  late final GeneratedColumn<int> endDay = GeneratedColumn<int>(
    'end_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetTypeMeta = const VerificationMeta(
    'targetType',
  );
  @override
  late final GeneratedColumn<String> targetType = GeneratedColumn<String>(
    'target_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trackId,
    title,
    startDay,
    endDay,
    targetType,
    targetId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'timeline_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<TimelineEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('start_day')) {
      context.handle(
        _startDayMeta,
        startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta),
      );
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('end_day')) {
      context.handle(
        _endDayMeta,
        endDay.isAcceptableOrUnknown(data['end_day']!, _endDayMeta),
      );
    }
    if (data.containsKey('target_type')) {
      context.handle(
        _targetTypeMeta,
        targetType.isAcceptableOrUnknown(data['target_type']!, _targetTypeMeta),
      );
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TimelineEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TimelineEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}track_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      startDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_day'],
      )!,
      endDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_day'],
      ),
      targetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_type'],
      ),
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      ),
    );
  }

  @override
  $TimelineEventsTable createAlias(String alias) {
    return $TimelineEventsTable(attachedDatabase, alias);
  }
}

class TimelineEventRow extends DataClass
    implements Insertable<TimelineEventRow> {
  final String id;
  final String trackId;
  final String title;
  final int startDay;
  final int? endDay;
  final String? targetType;
  final String? targetId;
  const TimelineEventRow({
    required this.id,
    required this.trackId,
    required this.title,
    required this.startDay,
    this.endDay,
    this.targetType,
    this.targetId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['track_id'] = Variable<String>(trackId);
    map['title'] = Variable<String>(title);
    map['start_day'] = Variable<int>(startDay);
    if (!nullToAbsent || endDay != null) {
      map['end_day'] = Variable<int>(endDay);
    }
    if (!nullToAbsent || targetType != null) {
      map['target_type'] = Variable<String>(targetType);
    }
    if (!nullToAbsent || targetId != null) {
      map['target_id'] = Variable<String>(targetId);
    }
    return map;
  }

  TimelineEventsCompanion toCompanion(bool nullToAbsent) {
    return TimelineEventsCompanion(
      id: Value(id),
      trackId: Value(trackId),
      title: Value(title),
      startDay: Value(startDay),
      endDay: endDay == null && nullToAbsent
          ? const Value.absent()
          : Value(endDay),
      targetType: targetType == null && nullToAbsent
          ? const Value.absent()
          : Value(targetType),
      targetId: targetId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetId),
    );
  }

  factory TimelineEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TimelineEventRow(
      id: serializer.fromJson<String>(json['id']),
      trackId: serializer.fromJson<String>(json['trackId']),
      title: serializer.fromJson<String>(json['title']),
      startDay: serializer.fromJson<int>(json['startDay']),
      endDay: serializer.fromJson<int?>(json['endDay']),
      targetType: serializer.fromJson<String?>(json['targetType']),
      targetId: serializer.fromJson<String?>(json['targetId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'trackId': serializer.toJson<String>(trackId),
      'title': serializer.toJson<String>(title),
      'startDay': serializer.toJson<int>(startDay),
      'endDay': serializer.toJson<int?>(endDay),
      'targetType': serializer.toJson<String?>(targetType),
      'targetId': serializer.toJson<String?>(targetId),
    };
  }

  TimelineEventRow copyWith({
    String? id,
    String? trackId,
    String? title,
    int? startDay,
    Value<int?> endDay = const Value.absent(),
    Value<String?> targetType = const Value.absent(),
    Value<String?> targetId = const Value.absent(),
  }) => TimelineEventRow(
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    title: title ?? this.title,
    startDay: startDay ?? this.startDay,
    endDay: endDay.present ? endDay.value : this.endDay,
    targetType: targetType.present ? targetType.value : this.targetType,
    targetId: targetId.present ? targetId.value : this.targetId,
  );
  TimelineEventRow copyWithCompanion(TimelineEventsCompanion data) {
    return TimelineEventRow(
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      title: data.title.present ? data.title.value : this.title,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      endDay: data.endDay.present ? data.endDay.value : this.endDay,
      targetType: data.targetType.present
          ? data.targetType.value
          : this.targetType,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TimelineEventRow(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('title: $title, ')
          ..write('startDay: $startDay, ')
          ..write('endDay: $endDay, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, trackId, title, startDay, endDay, targetType, targetId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TimelineEventRow &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.title == this.title &&
          other.startDay == this.startDay &&
          other.endDay == this.endDay &&
          other.targetType == this.targetType &&
          other.targetId == this.targetId);
}

class TimelineEventsCompanion extends UpdateCompanion<TimelineEventRow> {
  final Value<String> id;
  final Value<String> trackId;
  final Value<String> title;
  final Value<int> startDay;
  final Value<int?> endDay;
  final Value<String?> targetType;
  final Value<String?> targetId;
  final Value<int> rowid;
  const TimelineEventsCompanion({
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.title = const Value.absent(),
    this.startDay = const Value.absent(),
    this.endDay = const Value.absent(),
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TimelineEventsCompanion.insert({
    this.id = const Value.absent(),
    required String trackId,
    required String title,
    required int startDay,
    this.endDay = const Value.absent(),
    this.targetType = const Value.absent(),
    this.targetId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       title = Value(title),
       startDay = Value(startDay);
  static Insertable<TimelineEventRow> custom({
    Expression<String>? id,
    Expression<String>? trackId,
    Expression<String>? title,
    Expression<int>? startDay,
    Expression<int>? endDay,
    Expression<String>? targetType,
    Expression<String>? targetId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (title != null) 'title': title,
      if (startDay != null) 'start_day': startDay,
      if (endDay != null) 'end_day': endDay,
      if (targetType != null) 'target_type': targetType,
      if (targetId != null) 'target_id': targetId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TimelineEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? trackId,
    Value<String>? title,
    Value<int>? startDay,
    Value<int?>? endDay,
    Value<String?>? targetType,
    Value<String?>? targetId,
    Value<int>? rowid,
  }) {
    return TimelineEventsCompanion(
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      title: title ?? this.title,
      startDay: startDay ?? this.startDay,
      endDay: endDay ?? this.endDay,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<int>(startDay.value);
    }
    if (endDay.present) {
      map['end_day'] = Variable<int>(endDay.value);
    }
    if (targetType.present) {
      map['target_type'] = Variable<String>(targetType.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TimelineEventsCompanion(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('title: $title, ')
          ..write('startDay: $startDay, ')
          ..write('endDay: $endDay, ')
          ..write('targetType: $targetType, ')
          ..write('targetId: $targetId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RevisionsTable extends Revisions
    with TableInfo<$RevisionsTable, RevisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => const Uuid().v4(),
  );
  static const VerificationMeta _campaignIdMeta = const VerificationMeta(
    'campaignId',
  );
  @override
  late final GeneratedColumn<String> campaignId = GeneratedColumn<String>(
    'campaign_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES campaigns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _ownerTypeMeta = const VerificationMeta(
    'ownerType',
  );
  @override
  late final GeneratedColumn<String> ownerType = GeneratedColumn<String>(
    'owner_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMarkdownMeta = const VerificationMeta(
    'contentMarkdown',
  );
  @override
  late final GeneratedColumn<String> contentMarkdown = GeneratedColumn<String>(
    'content_markdown',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    campaignId,
    ownerType,
    ownerId,
    title,
    contentMarkdown,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RevisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('campaign_id')) {
      context.handle(
        _campaignIdMeta,
        campaignId.isAcceptableOrUnknown(data['campaign_id']!, _campaignIdMeta),
      );
    } else if (isInserting) {
      context.missing(_campaignIdMeta);
    }
    if (data.containsKey('owner_type')) {
      context.handle(
        _ownerTypeMeta,
        ownerType.isAcceptableOrUnknown(data['owner_type']!, _ownerTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerTypeMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content_markdown')) {
      context.handle(
        _contentMarkdownMeta,
        contentMarkdown.isAcceptableOrUnknown(
          data['content_markdown']!,
          _contentMarkdownMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RevisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RevisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      campaignId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign_id'],
      )!,
      ownerType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_type'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      contentMarkdown: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_markdown'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RevisionsTable createAlias(String alias) {
    return $RevisionsTable(attachedDatabase, alias);
  }
}

class RevisionRow extends DataClass implements Insertable<RevisionRow> {
  final String id;
  final String campaignId;
  final String ownerType;
  final String ownerId;
  final String title;
  final String contentMarkdown;

  /// Start of the 5-minute window this revision coalesces edits into.
  final DateTime createdAt;
  const RevisionRow({
    required this.id,
    required this.campaignId,
    required this.ownerType,
    required this.ownerId,
    required this.title,
    required this.contentMarkdown,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['campaign_id'] = Variable<String>(campaignId);
    map['owner_type'] = Variable<String>(ownerType);
    map['owner_id'] = Variable<String>(ownerId);
    map['title'] = Variable<String>(title);
    map['content_markdown'] = Variable<String>(contentMarkdown);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RevisionsCompanion toCompanion(bool nullToAbsent) {
    return RevisionsCompanion(
      id: Value(id),
      campaignId: Value(campaignId),
      ownerType: Value(ownerType),
      ownerId: Value(ownerId),
      title: Value(title),
      contentMarkdown: Value(contentMarkdown),
      createdAt: Value(createdAt),
    );
  }

  factory RevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RevisionRow(
      id: serializer.fromJson<String>(json['id']),
      campaignId: serializer.fromJson<String>(json['campaignId']),
      ownerType: serializer.fromJson<String>(json['ownerType']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      title: serializer.fromJson<String>(json['title']),
      contentMarkdown: serializer.fromJson<String>(json['contentMarkdown']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'campaignId': serializer.toJson<String>(campaignId),
      'ownerType': serializer.toJson<String>(ownerType),
      'ownerId': serializer.toJson<String>(ownerId),
      'title': serializer.toJson<String>(title),
      'contentMarkdown': serializer.toJson<String>(contentMarkdown),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RevisionRow copyWith({
    String? id,
    String? campaignId,
    String? ownerType,
    String? ownerId,
    String? title,
    String? contentMarkdown,
    DateTime? createdAt,
  }) => RevisionRow(
    id: id ?? this.id,
    campaignId: campaignId ?? this.campaignId,
    ownerType: ownerType ?? this.ownerType,
    ownerId: ownerId ?? this.ownerId,
    title: title ?? this.title,
    contentMarkdown: contentMarkdown ?? this.contentMarkdown,
    createdAt: createdAt ?? this.createdAt,
  );
  RevisionRow copyWithCompanion(RevisionsCompanion data) {
    return RevisionRow(
      id: data.id.present ? data.id.value : this.id,
      campaignId: data.campaignId.present
          ? data.campaignId.value
          : this.campaignId,
      ownerType: data.ownerType.present ? data.ownerType.value : this.ownerType,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      title: data.title.present ? data.title.value : this.title,
      contentMarkdown: data.contentMarkdown.present
          ? data.contentMarkdown.value
          : this.contentMarkdown,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RevisionRow(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    campaignId,
    ownerType,
    ownerId,
    title,
    contentMarkdown,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RevisionRow &&
          other.id == this.id &&
          other.campaignId == this.campaignId &&
          other.ownerType == this.ownerType &&
          other.ownerId == this.ownerId &&
          other.title == this.title &&
          other.contentMarkdown == this.contentMarkdown &&
          other.createdAt == this.createdAt);
}

class RevisionsCompanion extends UpdateCompanion<RevisionRow> {
  final Value<String> id;
  final Value<String> campaignId;
  final Value<String> ownerType;
  final Value<String> ownerId;
  final Value<String> title;
  final Value<String> contentMarkdown;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const RevisionsCompanion({
    this.id = const Value.absent(),
    this.campaignId = const Value.absent(),
    this.ownerType = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.title = const Value.absent(),
    this.contentMarkdown = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RevisionsCompanion.insert({
    this.id = const Value.absent(),
    required String campaignId,
    required String ownerType,
    required String ownerId,
    required String title,
    this.contentMarkdown = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : campaignId = Value(campaignId),
       ownerType = Value(ownerType),
       ownerId = Value(ownerId),
       title = Value(title);
  static Insertable<RevisionRow> custom({
    Expression<String>? id,
    Expression<String>? campaignId,
    Expression<String>? ownerType,
    Expression<String>? ownerId,
    Expression<String>? title,
    Expression<String>? contentMarkdown,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (campaignId != null) 'campaign_id': campaignId,
      if (ownerType != null) 'owner_type': ownerType,
      if (ownerId != null) 'owner_id': ownerId,
      if (title != null) 'title': title,
      if (contentMarkdown != null) 'content_markdown': contentMarkdown,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RevisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? campaignId,
    Value<String>? ownerType,
    Value<String>? ownerId,
    Value<String>? title,
    Value<String>? contentMarkdown,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return RevisionsCompanion(
      id: id ?? this.id,
      campaignId: campaignId ?? this.campaignId,
      ownerType: ownerType ?? this.ownerType,
      ownerId: ownerId ?? this.ownerId,
      title: title ?? this.title,
      contentMarkdown: contentMarkdown ?? this.contentMarkdown,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (campaignId.present) {
      map['campaign_id'] = Variable<String>(campaignId.value);
    }
    if (ownerType.present) {
      map['owner_type'] = Variable<String>(ownerType.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (contentMarkdown.present) {
      map['content_markdown'] = Variable<String>(contentMarkdown.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RevisionsCompanion(')
          ..write('id: $id, ')
          ..write('campaignId: $campaignId, ')
          ..write('ownerType: $ownerType, ')
          ..write('ownerId: $ownerId, ')
          ..write('title: $title, ')
          ..write('contentMarkdown: $contentMarkdown, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CampaignsTable campaigns = $CampaignsTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $EntityTagsTable entityTags = $EntityTagsTable(this);
  late final $EntityLinksTable entityLinks = $EntityLinksTable(this);
  late final $CharactersTable characters = $CharactersTable(this);
  late final $CountdownsTable countdowns = $CountdownsTable(this);
  late final $FearHistoryTable fearHistory = $FearHistoryTable(this);
  late final $AdversariesTable adversaries = $AdversariesTable(this);
  late final $AdversaryTranslationsTable adversaryTranslations =
      $AdversaryTranslationsTable(this);
  late final $EnvironmentsTable environments = $EnvironmentsTable(this);
  late final $EnvironmentTranslationsTable environmentTranslations =
      $EnvironmentTranslationsTable(this);
  late final $SrdReferenceEntriesTable srdReferenceEntries =
      $SrdReferenceEntriesTable(this);
  late final $EncountersTable encounters = $EncountersTable(this);
  late final $EncounterAdversariesTable encounterAdversaries =
      $EncounterAdversariesTable(this);
  late final $CanvasNodesTable canvasNodes = $CanvasNodesTable(this);
  late final $WorldEntriesTable worldEntries = $WorldEntriesTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $CampaignMapsTable campaignMaps = $CampaignMapsTable(this);
  late final $MapPinsTable mapPins = $MapPinsTable(this);
  late final $TimelineTracksTable timelineTracks = $TimelineTracksTable(this);
  late final $TimelineEventsTable timelineEvents = $TimelineEventsTable(this);
  late final $RevisionsTable revisions = $RevisionsTable(this);
  late final Index revisionsOwner = Index(
    'revisions_owner',
    'CREATE INDEX revisions_owner ON revisions (owner_type, owner_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    campaigns,
    notes,
    sessions,
    tags,
    entityTags,
    entityLinks,
    characters,
    countdowns,
    fearHistory,
    adversaries,
    adversaryTranslations,
    environments,
    environmentTranslations,
    srdReferenceEntries,
    encounters,
    encounterAdversaries,
    canvasNodes,
    worldEntries,
    attachments,
    campaignMaps,
    mapPins,
    timelineTracks,
    timelineEvents,
    revisions,
    revisionsOwner,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entity_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('entity_links', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('characters', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('countdowns', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('countdowns', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fear_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fear_history', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('adversaries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'adversaries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('adversary_translations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('environments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'environments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('environment_translations', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('encounters', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('encounters', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'environments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('encounters', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'encounters',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('encounter_adversaries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'adversaries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('encounter_adversaries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('canvas_nodes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('world_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('campaign_maps', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaign_maps',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('map_pins', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('timeline_tracks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'timeline_tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('timeline_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'campaigns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('revisions', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CampaignsTableCreateCompanionBuilder =
    CampaignsCompanion Function({
      Value<String> id,
      required String name,
      Value<String> description,
      Value<String?> bannerImagePath,
      Value<int> fear,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CampaignsTableUpdateCompanionBuilder =
    CampaignsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String?> bannerImagePath,
      Value<int> fear,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CampaignsTableReferences
    extends BaseReferences<_$AppDatabase, $CampaignsTable, Campaign> {
  $$CampaignsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$NotesTable, List<Note>> _notesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.notes,
    aliasName: 'campaigns__id__notes__campaign_id',
  );

  $$NotesTableProcessedTableManager get notesRefs {
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<Session>> _sessionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'campaigns__id__sessions__campaign_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TagsTable, List<Tag>> _tagsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.tags,
    aliasName: 'campaigns__id__tags__campaign_id',
  );

  $$TagsTableProcessedTableManager get tagsRefs {
    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntityLinksTable, List<EntityLink>>
  _entityLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.entityLinks,
    aliasName: 'campaigns__id__entity_links__campaign_id',
  );

  $$EntityLinksTableProcessedTableManager get entityLinksRefs {
    final manager = $$EntityLinksTableTableManager(
      $_db,
      $_db.entityLinks,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entityLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CharactersTable, List<Character>>
  _charactersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.characters,
    aliasName: 'campaigns__id__characters__campaign_id',
  );

  $$CharactersTableProcessedTableManager get charactersRefs {
    final manager = $$CharactersTableTableManager(
      $_db,
      $_db.characters,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_charactersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CountdownsTable, List<Countdown>>
  _countdownsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.countdowns,
    aliasName: 'campaigns__id__countdowns__campaign_id',
  );

  $$CountdownsTableProcessedTableManager get countdownsRefs {
    final manager = $$CountdownsTableTableManager(
      $_db,
      $_db.countdowns,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_countdownsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FearHistoryTable, List<FearHistoryEntry>>
  _fearHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fearHistory,
    aliasName: 'campaigns__id__fear_history__campaign_id',
  );

  $$FearHistoryTableProcessedTableManager get fearHistoryRefs {
    final manager = $$FearHistoryTableTableManager(
      $_db,
      $_db.fearHistory,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fearHistoryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AdversariesTable, List<Adversary>>
  _adversariesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.adversaries,
    aliasName: 'campaigns__id__adversaries__campaign_id',
  );

  $$AdversariesTableProcessedTableManager get adversariesRefs {
    final manager = $$AdversariesTableTableManager(
      $_db,
      $_db.adversaries,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_adversariesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EnvironmentsTable, List<Environment>>
  _environmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.environments,
    aliasName: 'campaigns__id__environments__campaign_id',
  );

  $$EnvironmentsTableProcessedTableManager get environmentsRefs {
    final manager = $$EnvironmentsTableTableManager(
      $_db,
      $_db.environments,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_environmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EncountersTable, List<Encounter>>
  _encountersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.encounters,
    aliasName: 'campaigns__id__encounters__campaign_id',
  );

  $$EncountersTableProcessedTableManager get encountersRefs {
    final manager = $$EncountersTableTableManager(
      $_db,
      $_db.encounters,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_encountersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CanvasNodesTable, List<CanvasNode>>
  _canvasNodesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.canvasNodes,
    aliasName: 'campaigns__id__canvas_nodes__campaign_id',
  );

  $$CanvasNodesTableProcessedTableManager get canvasNodesRefs {
    final manager = $$CanvasNodesTableTableManager(
      $_db,
      $_db.canvasNodes,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_canvasNodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorldEntriesTable, List<WorldEntryRow>>
  _worldEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.worldEntries,
    aliasName: 'campaigns__id__world_entries__campaign_id',
  );

  $$WorldEntriesTableProcessedTableManager get worldEntriesRefs {
    final manager = $$WorldEntriesTableTableManager(
      $_db,
      $_db.worldEntries,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_worldEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<AttachmentRow>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'campaigns__id__attachments__campaign_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CampaignMapsTable, List<MapRow>>
  _campaignMapsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.campaignMaps,
    aliasName: 'campaigns__id__campaign_maps__campaign_id',
  );

  $$CampaignMapsTableProcessedTableManager get campaignMapsRefs {
    final manager = $$CampaignMapsTableTableManager(
      $_db,
      $_db.campaignMaps,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_campaignMapsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TimelineTracksTable, List<TimelineTrackRow>>
  _timelineTracksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.timelineTracks,
    aliasName: 'campaigns__id__timeline_tracks__campaign_id',
  );

  $$TimelineTracksTableProcessedTableManager get timelineTracksRefs {
    final manager = $$TimelineTracksTableTableManager(
      $_db,
      $_db.timelineTracks,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_timelineTracksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RevisionsTable, List<RevisionRow>>
  _revisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.revisions,
    aliasName: 'campaigns__id__revisions__campaign_id',
  );

  $$RevisionsTableProcessedTableManager get revisionsRefs {
    final manager = $$RevisionsTableTableManager(
      $_db,
      $_db.revisions,
    ).filter((f) => f.campaignId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_revisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CampaignsTableFilterComposer
    extends Composer<_$AppDatabase, $CampaignsTable> {
  $$CampaignsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bannerImagePath => $composableBuilder(
    column: $table.bannerImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fear => $composableBuilder(
    column: $table.fear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> notesRefs(
    Expression<bool> Function($$NotesTableFilterComposer f) f,
  ) {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tagsRefs(
    Expression<bool> Function($$TagsTableFilterComposer f) f,
  ) {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entityLinksRefs(
    Expression<bool> Function($$EntityLinksTableFilterComposer f) f,
  ) {
    final $$EntityLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entityLinks,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntityLinksTableFilterComposer(
            $db: $db,
            $table: $db.entityLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> charactersRefs(
    Expression<bool> Function($$CharactersTableFilterComposer f) f,
  ) {
    final $$CharactersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.characters,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableFilterComposer(
            $db: $db,
            $table: $db.characters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> countdownsRefs(
    Expression<bool> Function($$CountdownsTableFilterComposer f) f,
  ) {
    final $$CountdownsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.countdowns,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CountdownsTableFilterComposer(
            $db: $db,
            $table: $db.countdowns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fearHistoryRefs(
    Expression<bool> Function($$FearHistoryTableFilterComposer f) f,
  ) {
    final $$FearHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fearHistory,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FearHistoryTableFilterComposer(
            $db: $db,
            $table: $db.fearHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> adversariesRefs(
    Expression<bool> Function($$AdversariesTableFilterComposer f) f,
  ) {
    final $$AdversariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adversaries,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdversariesTableFilterComposer(
            $db: $db,
            $table: $db.adversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> environmentsRefs(
    Expression<bool> Function($$EnvironmentsTableFilterComposer f) f,
  ) {
    final $$EnvironmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.environments,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvironmentsTableFilterComposer(
            $db: $db,
            $table: $db.environments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> encountersRefs(
    Expression<bool> Function($$EncountersTableFilterComposer f) f,
  ) {
    final $$EncountersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encounters,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncountersTableFilterComposer(
            $db: $db,
            $table: $db.encounters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> canvasNodesRefs(
    Expression<bool> Function($$CanvasNodesTableFilterComposer f) f,
  ) {
    final $$CanvasNodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.canvasNodes,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CanvasNodesTableFilterComposer(
            $db: $db,
            $table: $db.canvasNodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> worldEntriesRefs(
    Expression<bool> Function($$WorldEntriesTableFilterComposer f) f,
  ) {
    final $$WorldEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.worldEntries,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorldEntriesTableFilterComposer(
            $db: $db,
            $table: $db.worldEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableFilterComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> campaignMapsRefs(
    Expression<bool> Function($$CampaignMapsTableFilterComposer f) f,
  ) {
    final $$CampaignMapsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.campaignMaps,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignMapsTableFilterComposer(
            $db: $db,
            $table: $db.campaignMaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> timelineTracksRefs(
    Expression<bool> Function($$TimelineTracksTableFilterComposer f) f,
  ) {
    final $$TimelineTracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timelineTracks,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimelineTracksTableFilterComposer(
            $db: $db,
            $table: $db.timelineTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> revisionsRefs(
    Expression<bool> Function($$RevisionsTableFilterComposer f) f,
  ) {
    final $$RevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.revisions,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RevisionsTableFilterComposer(
            $db: $db,
            $table: $db.revisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CampaignsTableOrderingComposer
    extends Composer<_$AppDatabase, $CampaignsTable> {
  $$CampaignsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bannerImagePath => $composableBuilder(
    column: $table.bannerImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fear => $composableBuilder(
    column: $table.fear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CampaignsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CampaignsTable> {
  $$CampaignsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bannerImagePath => $composableBuilder(
    column: $table.bannerImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fear =>
      $composableBuilder(column: $table.fear, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> notesRefs<T extends Object>(
    Expression<T> Function($$NotesTableAnnotationComposer a) f,
  ) {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tagsRefs<T extends Object>(
    Expression<T> Function($$TagsTableAnnotationComposer a) f,
  ) {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entityLinksRefs<T extends Object>(
    Expression<T> Function($$EntityLinksTableAnnotationComposer a) f,
  ) {
    final $$EntityLinksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entityLinks,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntityLinksTableAnnotationComposer(
            $db: $db,
            $table: $db.entityLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> charactersRefs<T extends Object>(
    Expression<T> Function($$CharactersTableAnnotationComposer a) f,
  ) {
    final $$CharactersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.characters,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableAnnotationComposer(
            $db: $db,
            $table: $db.characters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> countdownsRefs<T extends Object>(
    Expression<T> Function($$CountdownsTableAnnotationComposer a) f,
  ) {
    final $$CountdownsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.countdowns,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CountdownsTableAnnotationComposer(
            $db: $db,
            $table: $db.countdowns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fearHistoryRefs<T extends Object>(
    Expression<T> Function($$FearHistoryTableAnnotationComposer a) f,
  ) {
    final $$FearHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fearHistory,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FearHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.fearHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> adversariesRefs<T extends Object>(
    Expression<T> Function($$AdversariesTableAnnotationComposer a) f,
  ) {
    final $$AdversariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.adversaries,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdversariesTableAnnotationComposer(
            $db: $db,
            $table: $db.adversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> environmentsRefs<T extends Object>(
    Expression<T> Function($$EnvironmentsTableAnnotationComposer a) f,
  ) {
    final $$EnvironmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.environments,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvironmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.environments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> encountersRefs<T extends Object>(
    Expression<T> Function($$EncountersTableAnnotationComposer a) f,
  ) {
    final $$EncountersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encounters,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncountersTableAnnotationComposer(
            $db: $db,
            $table: $db.encounters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> canvasNodesRefs<T extends Object>(
    Expression<T> Function($$CanvasNodesTableAnnotationComposer a) f,
  ) {
    final $$CanvasNodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.canvasNodes,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CanvasNodesTableAnnotationComposer(
            $db: $db,
            $table: $db.canvasNodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> worldEntriesRefs<T extends Object>(
    Expression<T> Function($$WorldEntriesTableAnnotationComposer a) f,
  ) {
    final $$WorldEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.worldEntries,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorldEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.worldEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttachmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.attachments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> campaignMapsRefs<T extends Object>(
    Expression<T> Function($$CampaignMapsTableAnnotationComposer a) f,
  ) {
    final $$CampaignMapsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.campaignMaps,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignMapsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaignMaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> timelineTracksRefs<T extends Object>(
    Expression<T> Function($$TimelineTracksTableAnnotationComposer a) f,
  ) {
    final $$TimelineTracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timelineTracks,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimelineTracksTableAnnotationComposer(
            $db: $db,
            $table: $db.timelineTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> revisionsRefs<T extends Object>(
    Expression<T> Function($$RevisionsTableAnnotationComposer a) f,
  ) {
    final $$RevisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.revisions,
      getReferencedColumn: (t) => t.campaignId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RevisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.revisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CampaignsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CampaignsTable,
          Campaign,
          $$CampaignsTableFilterComposer,
          $$CampaignsTableOrderingComposer,
          $$CampaignsTableAnnotationComposer,
          $$CampaignsTableCreateCompanionBuilder,
          $$CampaignsTableUpdateCompanionBuilder,
          (Campaign, $$CampaignsTableReferences),
          Campaign,
          PrefetchHooks Function({
            bool notesRefs,
            bool sessionsRefs,
            bool tagsRefs,
            bool entityLinksRefs,
            bool charactersRefs,
            bool countdownsRefs,
            bool fearHistoryRefs,
            bool adversariesRefs,
            bool environmentsRefs,
            bool encountersRefs,
            bool canvasNodesRefs,
            bool worldEntriesRefs,
            bool attachmentsRefs,
            bool campaignMapsRefs,
            bool timelineTracksRefs,
            bool revisionsRefs,
          })
        > {
  $$CampaignsTableTableManager(_$AppDatabase db, $CampaignsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CampaignsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CampaignsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CampaignsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> bannerImagePath = const Value.absent(),
                Value<int> fear = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CampaignsCompanion(
                id: id,
                name: name,
                description: description,
                bannerImagePath: bannerImagePath,
                fear: fear,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<String?> bannerImagePath = const Value.absent(),
                Value<int> fear = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CampaignsCompanion.insert(
                id: id,
                name: name,
                description: description,
                bannerImagePath: bannerImagePath,
                fear: fear,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CampaignsTable, Campaign>(table),
                  $$CampaignsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                notesRefs = false,
                sessionsRefs = false,
                tagsRefs = false,
                entityLinksRefs = false,
                charactersRefs = false,
                countdownsRefs = false,
                fearHistoryRefs = false,
                adversariesRefs = false,
                environmentsRefs = false,
                encountersRefs = false,
                canvasNodesRefs = false,
                worldEntriesRefs = false,
                attachmentsRefs = false,
                campaignMapsRefs = false,
                timelineTracksRefs = false,
                revisionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (notesRefs) db.notes,
                    if (sessionsRefs) db.sessions,
                    if (tagsRefs) db.tags,
                    if (entityLinksRefs) db.entityLinks,
                    if (charactersRefs) db.characters,
                    if (countdownsRefs) db.countdowns,
                    if (fearHistoryRefs) db.fearHistory,
                    if (adversariesRefs) db.adversaries,
                    if (environmentsRefs) db.environments,
                    if (encountersRefs) db.encounters,
                    if (canvasNodesRefs) db.canvasNodes,
                    if (worldEntriesRefs) db.worldEntries,
                    if (attachmentsRefs) db.attachments,
                    if (campaignMapsRefs) db.campaignMaps,
                    if (timelineTracksRefs) db.timelineTracks,
                    if (revisionsRefs) db.revisions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (notesRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          Note,
                          $NotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._notesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).notesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (sessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          Session,
                          $SessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._sessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (tagsRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          Tag,
                          $TagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._tagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).tagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (entityLinksRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          EntityLink,
                          $EntityLinksTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._entityLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).entityLinksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (charactersRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          Character,
                          $CharactersTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._charactersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).charactersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (countdownsRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          Countdown,
                          $CountdownsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._countdownsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).countdownsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (fearHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          FearHistoryEntry,
                          $FearHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._fearHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).fearHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (adversariesRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          Adversary,
                          $AdversariesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._adversariesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).adversariesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (environmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          Environment,
                          $EnvironmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._environmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).environmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (encountersRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          Encounter,
                          $EncountersTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._encountersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).encountersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (canvasNodesRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          CanvasNode,
                          $CanvasNodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._canvasNodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).canvasNodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (worldEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          WorldEntryRow,
                          $WorldEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._worldEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).worldEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (attachmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          AttachmentRow,
                          $AttachmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (campaignMapsRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          MapRow,
                          $CampaignMapsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._campaignMapsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).campaignMapsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (timelineTracksRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          TimelineTrackRow,
                          $TimelineTracksTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._timelineTracksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).timelineTracksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                      if (revisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Campaign,
                          $CampaignsTable,
                          RevisionRow,
                          $RevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CampaignsTableReferences
                              ._revisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CampaignsTableReferences(
                                db,
                                table,
                                p0,
                              ).revisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'campaign_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CampaignsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CampaignsTable,
      Campaign,
      $$CampaignsTableFilterComposer,
      $$CampaignsTableOrderingComposer,
      $$CampaignsTableAnnotationComposer,
      $$CampaignsTableCreateCompanionBuilder,
      $$CampaignsTableUpdateCompanionBuilder,
      (Campaign, $$CampaignsTableReferences),
      Campaign,
      PrefetchHooks Function({
        bool notesRefs,
        bool sessionsRefs,
        bool tagsRefs,
        bool entityLinksRefs,
        bool charactersRefs,
        bool countdownsRefs,
        bool fearHistoryRefs,
        bool adversariesRefs,
        bool environmentsRefs,
        bool encountersRefs,
        bool canvasNodesRefs,
        bool worldEntriesRefs,
        bool attachmentsRefs,
        bool campaignMapsRefs,
        bool timelineTracksRefs,
        bool revisionsRefs,
      })
    >;
typedef $$NotesTableCreateCompanionBuilder =
    NotesCompanion Function({
      Value<String> id,
      required String campaignId,
      required String title,
      Value<String> contentMarkdown,
      Value<bool> isPinned,
      Value<bool> isFavorite,
      Value<DateTime?> deletedAt,
      Value<String?> parentId,
      Value<bool> gmOnly,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$NotesTableUpdateCompanionBuilder =
    NotesCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> title,
      Value<String> contentMarkdown,
      Value<bool> isPinned,
      Value<bool> isFavorite,
      Value<DateTime?> deletedAt,
      Value<String?> parentId,
      Value<bool> gmOnly,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$NotesTableReferences
    extends BaseReferences<_$AppDatabase, $NotesTable, Note> {
  $$NotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('notes__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<Session>> _sessionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'notes__id__sessions__recap_note_id',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.recapNoteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentMarkdown => $composableBuilder(
    column: $table.contentMarkdown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gmOnly => $composableBuilder(
    column: $table.gmOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.recapNoteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentMarkdown => $composableBuilder(
    column: $table.contentMarkdown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gmOnly => $composableBuilder(
    column: $table.gmOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get contentMarkdown => $composableBuilder(
    column: $table.contentMarkdown,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<bool> get gmOnly =>
      $composableBuilder(column: $table.gmOnly, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.recapNoteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, $$NotesTableReferences),
          Note,
          PrefetchHooks Function({bool campaignId, bool sessionsRefs})
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> contentMarkdown = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<bool> gmOnly = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                campaignId: campaignId,
                title: title,
                contentMarkdown: contentMarkdown,
                isPinned: isPinned,
                isFavorite: isFavorite,
                deletedAt: deletedAt,
                parentId: parentId,
                gmOnly: gmOnly,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required String title,
                Value<String> contentMarkdown = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<bool> gmOnly = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                campaignId: campaignId,
                title: title,
                contentMarkdown: contentMarkdown,
                isPinned: isPinned,
                isFavorite: isFavorite,
                deletedAt: deletedAt,
                parentId: parentId,
                gmOnly: gmOnly,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, Note>(table),
                  $$NotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false, sessionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (sessionsRefs) db.sessions],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$NotesTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$NotesTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionsRefs)
                    await $_getPrefetchedDataByColumns<
                      Note,
                      $NotesTable,
                      Session,
                      $SessionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$NotesTableReferences
                          ._sessionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$NotesTableReferences(db, table, p0).sessionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'recap_note_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, $$NotesTableReferences),
      Note,
      PrefetchHooks Function({bool campaignId, bool sessionsRefs})
    >;
typedef $$SessionsTableCreateCompanionBuilder =
    SessionsCompanion Function({
      Value<String> id,
      required String campaignId,
      required int number,
      Value<String> title,
      required DateTime date,
      Value<SessionStatus> status,
      Value<String?> recapNoteId,
      Value<String> scratchpadContent,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$SessionsTableUpdateCompanionBuilder =
    SessionsCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<int> number,
      Value<String> title,
      Value<DateTime> date,
      Value<SessionStatus> status,
      Value<String?> recapNoteId,
      Value<String> scratchpadContent,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, Session> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('sessions__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $NotesTable _recapNoteIdTable(_$AppDatabase db) =>
      db.notes.createAlias('sessions__recap_note_id__notes__id');

  $$NotesTableProcessedTableManager? get recapNoteId {
    final $_column = $_itemColumn<String>('recap_note_id');
    if ($_column == null) return null;
    final manager = $$NotesTableTableManager(
      $_db,
      $_db.notes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recapNoteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CountdownsTable, List<Countdown>>
  _countdownsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.countdowns,
    aliasName: 'sessions__id__countdowns__session_id',
  );

  $$CountdownsTableProcessedTableManager get countdownsRefs {
    final manager = $$CountdownsTableTableManager(
      $_db,
      $_db.countdowns,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_countdownsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FearHistoryTable, List<FearHistoryEntry>>
  _fearHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fearHistory,
    aliasName: 'sessions__id__fear_history__session_id',
  );

  $$FearHistoryTableProcessedTableManager get fearHistoryRefs {
    final manager = $$FearHistoryTableTableManager(
      $_db,
      $_db.fearHistory,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fearHistoryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EncountersTable, List<Encounter>>
  _encountersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.encounters,
    aliasName: 'sessions__id__encounters__session_id',
  );

  $$EncountersTableProcessedTableManager get encountersRefs {
    final manager = $$EncountersTableTableManager(
      $_db,
      $_db.encounters,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_encountersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SessionStatus, SessionStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get scratchpadContent => $composableBuilder(
    column: $table.scratchpadContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$NotesTableFilterComposer get recapNoteId {
    final $$NotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recapNoteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableFilterComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> countdownsRefs(
    Expression<bool> Function($$CountdownsTableFilterComposer f) f,
  ) {
    final $$CountdownsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.countdowns,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CountdownsTableFilterComposer(
            $db: $db,
            $table: $db.countdowns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fearHistoryRefs(
    Expression<bool> Function($$FearHistoryTableFilterComposer f) f,
  ) {
    final $$FearHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fearHistory,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FearHistoryTableFilterComposer(
            $db: $db,
            $table: $db.fearHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> encountersRefs(
    Expression<bool> Function($$EncountersTableFilterComposer f) f,
  ) {
    final $$EncountersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encounters,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncountersTableFilterComposer(
            $db: $db,
            $table: $db.encounters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scratchpadContent => $composableBuilder(
    column: $table.scratchpadContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$NotesTableOrderingComposer get recapNoteId {
    final $$NotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recapNoteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableOrderingComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SessionStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get scratchpadContent => $composableBuilder(
    column: $table.scratchpadContent,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$NotesTableAnnotationComposer get recapNoteId {
    final $$NotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recapNoteId,
      referencedTable: $db.notes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotesTableAnnotationComposer(
            $db: $db,
            $table: $db.notes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> countdownsRefs<T extends Object>(
    Expression<T> Function($$CountdownsTableAnnotationComposer a) f,
  ) {
    final $$CountdownsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.countdowns,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CountdownsTableAnnotationComposer(
            $db: $db,
            $table: $db.countdowns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fearHistoryRefs<T extends Object>(
    Expression<T> Function($$FearHistoryTableAnnotationComposer a) f,
  ) {
    final $$FearHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fearHistory,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FearHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.fearHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> encountersRefs<T extends Object>(
    Expression<T> Function($$EncountersTableAnnotationComposer a) f,
  ) {
    final $$EncountersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encounters,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncountersTableAnnotationComposer(
            $db: $db,
            $table: $db.encounters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, $$SessionsTableReferences),
          Session,
          PrefetchHooks Function({
            bool campaignId,
            bool recapNoteId,
            bool countdownsRefs,
            bool fearHistoryRefs,
            bool encountersRefs,
          })
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<SessionStatus> status = const Value.absent(),
                Value<String?> recapNoteId = const Value.absent(),
                Value<String> scratchpadContent = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                campaignId: campaignId,
                number: number,
                title: title,
                date: date,
                status: status,
                recapNoteId: recapNoteId,
                scratchpadContent: scratchpadContent,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required int number,
                Value<String> title = const Value.absent(),
                required DateTime date,
                Value<SessionStatus> status = const Value.absent(),
                Value<String?> recapNoteId = const Value.absent(),
                Value<String> scratchpadContent = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                campaignId: campaignId,
                number: number,
                title: title,
                date: date,
                status: status,
                recapNoteId: recapNoteId,
                scratchpadContent: scratchpadContent,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, Session>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                campaignId = false,
                recapNoteId = false,
                countdownsRefs = false,
                fearHistoryRefs = false,
                encountersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (countdownsRefs) db.countdowns,
                    if (fearHistoryRefs) db.fearHistory,
                    if (encountersRefs) db.encounters,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (campaignId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.campaignId,
                                    referencedTable: $$SessionsTableReferences
                                        ._campaignIdTable(db),
                                    referencedColumn: $$SessionsTableReferences
                                        ._campaignIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (recapNoteId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.recapNoteId,
                                    referencedTable: $$SessionsTableReferences
                                        ._recapNoteIdTable(db),
                                    referencedColumn: $$SessionsTableReferences
                                        ._recapNoteIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (countdownsRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          Countdown,
                          $CountdownsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._countdownsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).countdownsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (fearHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          FearHistoryEntry,
                          $FearHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._fearHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).fearHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                      if (encountersRefs)
                        await $_getPrefetchedDataByColumns<
                          Session,
                          $SessionsTable,
                          Encounter,
                          $EncountersTable
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._encountersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).encountersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'session_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, $$SessionsTableReferences),
      Session,
      PrefetchHooks Function({
        bool campaignId,
        bool recapNoteId,
        bool countdownsRefs,
        bool fearHistoryRefs,
        bool encountersRefs,
      })
    >;
typedef $$TagsTableCreateCompanionBuilder =
    TagsCompanion Function({
      Value<String> id,
      required String campaignId,
      required String name,
      Value<int> rowid,
    });
typedef $$TagsTableUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> name,
      Value<int> rowid,
    });

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, Tag> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('tags__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EntityTagsTable, List<EntityTag>>
  _entityTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.entityTags,
    aliasName: 'tags__id__entity_tags__tag_id',
  );

  $$EntityTagsTableProcessedTableManager get entityTagsRefs {
    final manager = $$EntityTagsTableTableManager(
      $_db,
      $_db.entityTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entityTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> entityTagsRefs(
    Expression<bool> Function($$EntityTagsTableFilterComposer f) f,
  ) {
    final $$EntityTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entityTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntityTagsTableFilterComposer(
            $db: $db,
            $table: $db.entityTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> entityTagsRefs<T extends Object>(
    Expression<T> Function($$EntityTagsTableAnnotationComposer a) f,
  ) {
    final $$EntityTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entityTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntityTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.entityTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, $$TagsTableReferences),
          Tag,
          PrefetchHooks Function({bool campaignId, bool entityTagsRefs})
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                campaignId: campaignId,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                campaignId: campaignId,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, Tag>(table),
                  $$TagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({campaignId = false, entityTagsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (entityTagsRefs) db.entityTags],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (campaignId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.campaignId,
                                    referencedTable: $$TagsTableReferences
                                        ._campaignIdTable(db),
                                    referencedColumn: $$TagsTableReferences
                                        ._campaignIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (entityTagsRefs)
                        await $_getPrefetchedDataByColumns<
                          Tag,
                          $TagsTable,
                          EntityTag,
                          $EntityTagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TagsTableReferences
                              ._entityTagsRefsTable(db),
                          managerFromTypedResult: (p0) => $$TagsTableReferences(
                            db,
                            table,
                            p0,
                          ).entityTagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tag_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, $$TagsTableReferences),
      Tag,
      PrefetchHooks Function({bool campaignId, bool entityTagsRefs})
    >;
typedef $$EntityTagsTableCreateCompanionBuilder =
    EntityTagsCompanion Function({
      Value<String> id,
      required String tagId,
      required String entityType,
      required String entityId,
      Value<int> rowid,
    });
typedef $$EntityTagsTableUpdateCompanionBuilder =
    EntityTagsCompanion Function({
      Value<String> id,
      Value<String> tagId,
      Value<String> entityType,
      Value<String> entityId,
      Value<int> rowid,
    });

final class $$EntityTagsTableReferences
    extends BaseReferences<_$AppDatabase, $EntityTagsTable, EntityTag> {
  $$EntityTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TagsTable _tagIdTable(_$AppDatabase db) =>
      db.tags.createAlias('entity_tags__tag_id__tags__id');

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<String>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EntityTagsTableFilterComposer
    extends Composer<_$AppDatabase, $EntityTagsTable> {
  $$EntityTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntityTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $EntityTagsTable> {
  $$EntityTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntityTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntityTagsTable> {
  $$EntityTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntityTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntityTagsTable,
          EntityTag,
          $$EntityTagsTableFilterComposer,
          $$EntityTagsTableOrderingComposer,
          $$EntityTagsTableAnnotationComposer,
          $$EntityTagsTableCreateCompanionBuilder,
          $$EntityTagsTableUpdateCompanionBuilder,
          (EntityTag, $$EntityTagsTableReferences),
          EntityTag,
          PrefetchHooks Function({bool tagId})
        > {
  $$EntityTagsTableTableManager(_$AppDatabase db, $EntityTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntityTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntityTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntityTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityTagsCompanion(
                id: id,
                tagId: tagId,
                entityType: entityType,
                entityId: entityId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String tagId,
                required String entityType,
                required String entityId,
                Value<int> rowid = const Value.absent(),
              }) => EntityTagsCompanion.insert(
                id: id,
                tagId: tagId,
                entityType: entityType,
                entityId: entityId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntityTagsTable, EntityTag>(table),
                  $$EntityTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $$EntityTagsTableReferences
                                    ._tagIdTable(db),
                                referencedColumn: $$EntityTagsTableReferences
                                    ._tagIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EntityTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntityTagsTable,
      EntityTag,
      $$EntityTagsTableFilterComposer,
      $$EntityTagsTableOrderingComposer,
      $$EntityTagsTableAnnotationComposer,
      $$EntityTagsTableCreateCompanionBuilder,
      $$EntityTagsTableUpdateCompanionBuilder,
      (EntityTag, $$EntityTagsTableReferences),
      EntityTag,
      PrefetchHooks Function({bool tagId})
    >;
typedef $$EntityLinksTableCreateCompanionBuilder =
    EntityLinksCompanion Function({
      Value<String> id,
      required String campaignId,
      required String sourceType,
      required String sourceId,
      required String targetType,
      required String targetId,
      Value<String?> relationLabel,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$EntityLinksTableUpdateCompanionBuilder =
    EntityLinksCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> sourceType,
      Value<String> sourceId,
      Value<String> targetType,
      Value<String> targetId,
      Value<String?> relationLabel,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$EntityLinksTableReferences
    extends BaseReferences<_$AppDatabase, $EntityLinksTable, EntityLink> {
  $$EntityLinksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('entity_links__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EntityLinksTableFilterComposer
    extends Composer<_$AppDatabase, $EntityLinksTable> {
  $$EntityLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationLabel => $composableBuilder(
    column: $table.relationLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntityLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $EntityLinksTable> {
  $$EntityLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationLabel => $composableBuilder(
    column: $table.relationLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntityLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntityLinksTable> {
  $$EntityLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get relationLabel => $composableBuilder(
    column: $table.relationLabel,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntityLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntityLinksTable,
          EntityLink,
          $$EntityLinksTableFilterComposer,
          $$EntityLinksTableOrderingComposer,
          $$EntityLinksTableAnnotationComposer,
          $$EntityLinksTableCreateCompanionBuilder,
          $$EntityLinksTableUpdateCompanionBuilder,
          (EntityLink, $$EntityLinksTableReferences),
          EntityLink,
          PrefetchHooks Function({bool campaignId})
        > {
  $$EntityLinksTableTableManager(_$AppDatabase db, $EntityLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntityLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntityLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntityLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> targetType = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String?> relationLabel = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityLinksCompanion(
                id: id,
                campaignId: campaignId,
                sourceType: sourceType,
                sourceId: sourceId,
                targetType: targetType,
                targetId: targetId,
                relationLabel: relationLabel,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required String sourceType,
                required String sourceId,
                required String targetType,
                required String targetId,
                Value<String?> relationLabel = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntityLinksCompanion.insert(
                id: id,
                campaignId: campaignId,
                sourceType: sourceType,
                sourceId: sourceId,
                targetType: targetType,
                targetId: targetId,
                relationLabel: relationLabel,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntityLinksTable, EntityLink>(table),
                  $$EntityLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$EntityLinksTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$EntityLinksTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EntityLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntityLinksTable,
      EntityLink,
      $$EntityLinksTableFilterComposer,
      $$EntityLinksTableOrderingComposer,
      $$EntityLinksTableAnnotationComposer,
      $$EntityLinksTableCreateCompanionBuilder,
      $$EntityLinksTableUpdateCompanionBuilder,
      (EntityLink, $$EntityLinksTableReferences),
      EntityLink,
      PrefetchHooks Function({bool campaignId})
    >;
typedef $$CharactersTableCreateCompanionBuilder =
    CharactersCompanion Function({
      Value<String> id,
      required String campaignId,
      required String name,
      Value<String> className,
      Value<int> level,
      Value<int> hp,
      Value<int> hpMax,
      Value<int> stress,
      Value<int> stressMax,
      Value<int> armor,
      Value<int> armorMax,
      Value<int> hope,
      Value<String?> portraitPath,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CharactersTableUpdateCompanionBuilder =
    CharactersCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> name,
      Value<String> className,
      Value<int> level,
      Value<int> hp,
      Value<int> hpMax,
      Value<int> stress,
      Value<int> stressMax,
      Value<int> armor,
      Value<int> armorMax,
      Value<int> hope,
      Value<String?> portraitPath,
      Value<String> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CharactersTableReferences
    extends BaseReferences<_$AppDatabase, $CharactersTable, Character> {
  $$CharactersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('characters__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CharactersTableFilterComposer
    extends Composer<_$AppDatabase, $CharactersTable> {
  $$CharactersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get className => $composableBuilder(
    column: $table.className,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hp => $composableBuilder(
    column: $table.hp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hpMax => $composableBuilder(
    column: $table.hpMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stress => $composableBuilder(
    column: $table.stress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stressMax => $composableBuilder(
    column: $table.stressMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get armor => $composableBuilder(
    column: $table.armor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get armorMax => $composableBuilder(
    column: $table.armorMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hope => $composableBuilder(
    column: $table.hope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get portraitPath => $composableBuilder(
    column: $table.portraitPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CharactersTableOrderingComposer
    extends Composer<_$AppDatabase, $CharactersTable> {
  $$CharactersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get className => $composableBuilder(
    column: $table.className,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hp => $composableBuilder(
    column: $table.hp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hpMax => $composableBuilder(
    column: $table.hpMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stress => $composableBuilder(
    column: $table.stress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stressMax => $composableBuilder(
    column: $table.stressMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get armor => $composableBuilder(
    column: $table.armor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get armorMax => $composableBuilder(
    column: $table.armorMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hope => $composableBuilder(
    column: $table.hope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get portraitPath => $composableBuilder(
    column: $table.portraitPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CharactersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CharactersTable> {
  $$CharactersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get className =>
      $composableBuilder(column: $table.className, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get hp =>
      $composableBuilder(column: $table.hp, builder: (column) => column);

  GeneratedColumn<int> get hpMax =>
      $composableBuilder(column: $table.hpMax, builder: (column) => column);

  GeneratedColumn<int> get stress =>
      $composableBuilder(column: $table.stress, builder: (column) => column);

  GeneratedColumn<int> get stressMax =>
      $composableBuilder(column: $table.stressMax, builder: (column) => column);

  GeneratedColumn<int> get armor =>
      $composableBuilder(column: $table.armor, builder: (column) => column);

  GeneratedColumn<int> get armorMax =>
      $composableBuilder(column: $table.armorMax, builder: (column) => column);

  GeneratedColumn<int> get hope =>
      $composableBuilder(column: $table.hope, builder: (column) => column);

  GeneratedColumn<String> get portraitPath => $composableBuilder(
    column: $table.portraitPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CharactersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CharactersTable,
          Character,
          $$CharactersTableFilterComposer,
          $$CharactersTableOrderingComposer,
          $$CharactersTableAnnotationComposer,
          $$CharactersTableCreateCompanionBuilder,
          $$CharactersTableUpdateCompanionBuilder,
          (Character, $$CharactersTableReferences),
          Character,
          PrefetchHooks Function({bool campaignId})
        > {
  $$CharactersTableTableManager(_$AppDatabase db, $CharactersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CharactersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CharactersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CharactersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> className = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> hp = const Value.absent(),
                Value<int> hpMax = const Value.absent(),
                Value<int> stress = const Value.absent(),
                Value<int> stressMax = const Value.absent(),
                Value<int> armor = const Value.absent(),
                Value<int> armorMax = const Value.absent(),
                Value<int> hope = const Value.absent(),
                Value<String?> portraitPath = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CharactersCompanion(
                id: id,
                campaignId: campaignId,
                name: name,
                className: className,
                level: level,
                hp: hp,
                hpMax: hpMax,
                stress: stress,
                stressMax: stressMax,
                armor: armor,
                armorMax: armorMax,
                hope: hope,
                portraitPath: portraitPath,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required String name,
                Value<String> className = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> hp = const Value.absent(),
                Value<int> hpMax = const Value.absent(),
                Value<int> stress = const Value.absent(),
                Value<int> stressMax = const Value.absent(),
                Value<int> armor = const Value.absent(),
                Value<int> armorMax = const Value.absent(),
                Value<int> hope = const Value.absent(),
                Value<String?> portraitPath = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CharactersCompanion.insert(
                id: id,
                campaignId: campaignId,
                name: name,
                className: className,
                level: level,
                hp: hp,
                hpMax: hpMax,
                stress: stress,
                stressMax: stressMax,
                armor: armor,
                armorMax: armorMax,
                hope: hope,
                portraitPath: portraitPath,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CharactersTable, Character>(table),
                  $$CharactersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$CharactersTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$CharactersTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CharactersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CharactersTable,
      Character,
      $$CharactersTableFilterComposer,
      $$CharactersTableOrderingComposer,
      $$CharactersTableAnnotationComposer,
      $$CharactersTableCreateCompanionBuilder,
      $$CharactersTableUpdateCompanionBuilder,
      (Character, $$CharactersTableReferences),
      Character,
      PrefetchHooks Function({bool campaignId})
    >;
typedef $$CountdownsTableCreateCompanionBuilder =
    CountdownsCompanion Function({
      Value<String> id,
      required String campaignId,
      Value<String?> sessionId,
      required String name,
      Value<CountdownType> type,
      Value<int> currentValue,
      Value<int> maxValue,
      Value<bool> isPinned,
      Value<bool> isCompleted,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$CountdownsTableUpdateCompanionBuilder =
    CountdownsCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String?> sessionId,
      Value<String> name,
      Value<CountdownType> type,
      Value<int> currentValue,
      Value<int> maxValue,
      Value<bool> isPinned,
      Value<bool> isCompleted,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$CountdownsTableReferences
    extends BaseReferences<_$AppDatabase, $CountdownsTable, Countdown> {
  $$CountdownsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('countdowns__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('countdowns__session_id__sessions__id');

  $$SessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<String>('session_id');
    if ($_column == null) return null;
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CountdownsTableFilterComposer
    extends Composer<_$AppDatabase, $CountdownsTable> {
  $$CountdownsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CountdownType, CountdownType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get currentValue => $composableBuilder(
    column: $table.currentValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxValue => $composableBuilder(
    column: $table.maxValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CountdownsTableOrderingComposer
    extends Composer<_$AppDatabase, $CountdownsTable> {
  $$CountdownsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentValue => $composableBuilder(
    column: $table.currentValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxValue => $composableBuilder(
    column: $table.maxValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CountdownsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CountdownsTable> {
  $$CountdownsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CountdownType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get currentValue => $composableBuilder(
    column: $table.currentValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxValue =>
      $composableBuilder(column: $table.maxValue, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CountdownsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CountdownsTable,
          Countdown,
          $$CountdownsTableFilterComposer,
          $$CountdownsTableOrderingComposer,
          $$CountdownsTableAnnotationComposer,
          $$CountdownsTableCreateCompanionBuilder,
          $$CountdownsTableUpdateCompanionBuilder,
          (Countdown, $$CountdownsTableReferences),
          Countdown,
          PrefetchHooks Function({bool campaignId, bool sessionId})
        > {
  $$CountdownsTableTableManager(_$AppDatabase db, $CountdownsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CountdownsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CountdownsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CountdownsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<CountdownType> type = const Value.absent(),
                Value<int> currentValue = const Value.absent(),
                Value<int> maxValue = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CountdownsCompanion(
                id: id,
                campaignId: campaignId,
                sessionId: sessionId,
                name: name,
                type: type,
                currentValue: currentValue,
                maxValue: maxValue,
                isPinned: isPinned,
                isCompleted: isCompleted,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                Value<String?> sessionId = const Value.absent(),
                required String name,
                Value<CountdownType> type = const Value.absent(),
                Value<int> currentValue = const Value.absent(),
                Value<int> maxValue = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CountdownsCompanion.insert(
                id: id,
                campaignId: campaignId,
                sessionId: sessionId,
                name: name,
                type: type,
                currentValue: currentValue,
                maxValue: maxValue,
                isPinned: isPinned,
                isCompleted: isCompleted,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CountdownsTable, Countdown>(table),
                  $$CountdownsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false, sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$CountdownsTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$CountdownsTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable: $$CountdownsTableReferences
                                    ._sessionIdTable(db),
                                referencedColumn: $$CountdownsTableReferences
                                    ._sessionIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CountdownsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CountdownsTable,
      Countdown,
      $$CountdownsTableFilterComposer,
      $$CountdownsTableOrderingComposer,
      $$CountdownsTableAnnotationComposer,
      $$CountdownsTableCreateCompanionBuilder,
      $$CountdownsTableUpdateCompanionBuilder,
      (Countdown, $$CountdownsTableReferences),
      Countdown,
      PrefetchHooks Function({bool campaignId, bool sessionId})
    >;
typedef $$FearHistoryTableCreateCompanionBuilder =
    FearHistoryCompanion Function({
      Value<String> id,
      required String campaignId,
      Value<String?> sessionId,
      required int delta,
      required int newValue,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$FearHistoryTableUpdateCompanionBuilder =
    FearHistoryCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String?> sessionId,
      Value<int> delta,
      Value<int> newValue,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$FearHistoryTableReferences
    extends BaseReferences<_$AppDatabase, $FearHistoryTable, FearHistoryEntry> {
  $$FearHistoryTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('fear_history__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('fear_history__session_id__sessions__id');

  $$SessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<String>('session_id');
    if ($_column == null) return null;
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FearHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $FearHistoryTable> {
  $$FearHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FearHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $FearHistoryTable> {
  $$FearHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FearHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $FearHistoryTable> {
  $$FearHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get delta =>
      $composableBuilder(column: $table.delta, builder: (column) => column);

  GeneratedColumn<int> get newValue =>
      $composableBuilder(column: $table.newValue, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FearHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FearHistoryTable,
          FearHistoryEntry,
          $$FearHistoryTableFilterComposer,
          $$FearHistoryTableOrderingComposer,
          $$FearHistoryTableAnnotationComposer,
          $$FearHistoryTableCreateCompanionBuilder,
          $$FearHistoryTableUpdateCompanionBuilder,
          (FearHistoryEntry, $$FearHistoryTableReferences),
          FearHistoryEntry,
          PrefetchHooks Function({bool campaignId, bool sessionId})
        > {
  $$FearHistoryTableTableManager(_$AppDatabase db, $FearHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FearHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FearHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FearHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<int> delta = const Value.absent(),
                Value<int> newValue = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FearHistoryCompanion(
                id: id,
                campaignId: campaignId,
                sessionId: sessionId,
                delta: delta,
                newValue: newValue,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                Value<String?> sessionId = const Value.absent(),
                required int delta,
                required int newValue,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FearHistoryCompanion.insert(
                id: id,
                campaignId: campaignId,
                sessionId: sessionId,
                delta: delta,
                newValue: newValue,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FearHistoryTable, FearHistoryEntry>(table),
                  $$FearHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false, sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$FearHistoryTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$FearHistoryTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable: $$FearHistoryTableReferences
                                    ._sessionIdTable(db),
                                referencedColumn: $$FearHistoryTableReferences
                                    ._sessionIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FearHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FearHistoryTable,
      FearHistoryEntry,
      $$FearHistoryTableFilterComposer,
      $$FearHistoryTableOrderingComposer,
      $$FearHistoryTableAnnotationComposer,
      $$FearHistoryTableCreateCompanionBuilder,
      $$FearHistoryTableUpdateCompanionBuilder,
      (FearHistoryEntry, $$FearHistoryTableReferences),
      FearHistoryEntry,
      PrefetchHooks Function({bool campaignId, bool sessionId})
    >;
typedef $$AdversariesTableCreateCompanionBuilder =
    AdversariesCompanion Function({
      Value<String> id,
      Value<String?> campaignId,
      required String name,
      Value<int> tier,
      Value<String> role,
      Value<String> description,
      Value<String> motivesAndTactics,
      Value<int> difficulty,
      Value<String> thresholds,
      Value<int> hpMax,
      Value<int> stressMax,
      Value<String> attackModifier,
      Value<String> attackName,
      Value<String> attackRange,
      Value<String> damage,
      Value<String> experience,
      Value<String> featsJson,
      Value<AdversarySource> source,
      Value<String> sourceBook,
      Value<String> defaultLocale,
      Value<bool> isFavorite,
      Value<bool> isArchived,
      Value<int> rowid,
    });
typedef $$AdversariesTableUpdateCompanionBuilder =
    AdversariesCompanion Function({
      Value<String> id,
      Value<String?> campaignId,
      Value<String> name,
      Value<int> tier,
      Value<String> role,
      Value<String> description,
      Value<String> motivesAndTactics,
      Value<int> difficulty,
      Value<String> thresholds,
      Value<int> hpMax,
      Value<int> stressMax,
      Value<String> attackModifier,
      Value<String> attackName,
      Value<String> attackRange,
      Value<String> damage,
      Value<String> experience,
      Value<String> featsJson,
      Value<AdversarySource> source,
      Value<String> sourceBook,
      Value<String> defaultLocale,
      Value<bool> isFavorite,
      Value<bool> isArchived,
      Value<int> rowid,
    });

final class $$AdversariesTableReferences
    extends BaseReferences<_$AppDatabase, $AdversariesTable, Adversary> {
  $$AdversariesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('adversaries__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager? get campaignId {
    final $_column = $_itemColumn<String>('campaign_id');
    if ($_column == null) return null;
    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $AdversaryTranslationsTable,
    List<AdversaryTranslation>
  >
  _adversaryTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.adversaryTranslations,
        aliasName: 'adversaries__id__adversary_translations__adversary_id',
      );

  $$AdversaryTranslationsTableProcessedTableManager
  get adversaryTranslationsRefs {
    final manager = $$AdversaryTranslationsTableTableManager(
      $_db,
      $_db.adversaryTranslations,
    ).filter((f) => f.adversaryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _adversaryTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $EncounterAdversariesTable,
    List<EncounterAdversary>
  >
  _encounterAdversariesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.encounterAdversaries,
        aliasName: 'adversaries__id__encounter_adversaries__adversary_id',
      );

  $$EncounterAdversariesTableProcessedTableManager
  get encounterAdversariesRefs {
    final manager = $$EncounterAdversariesTableTableManager(
      $_db,
      $_db.encounterAdversaries,
    ).filter((f) => f.adversaryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _encounterAdversariesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AdversariesTableFilterComposer
    extends Composer<_$AppDatabase, $AdversariesTable> {
  $$AdversariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivesAndTactics => $composableBuilder(
    column: $table.motivesAndTactics,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thresholds => $composableBuilder(
    column: $table.thresholds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hpMax => $composableBuilder(
    column: $table.hpMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stressMax => $composableBuilder(
    column: $table.stressMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attackModifier => $composableBuilder(
    column: $table.attackModifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attackName => $composableBuilder(
    column: $table.attackName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attackRange => $composableBuilder(
    column: $table.attackRange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get damage => $composableBuilder(
    column: $table.damage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get experience => $composableBuilder(
    column: $table.experience,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get featsJson => $composableBuilder(
    column: $table.featsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AdversarySource, AdversarySource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get sourceBook => $composableBuilder(
    column: $table.sourceBook,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultLocale => $composableBuilder(
    column: $table.defaultLocale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> adversaryTranslationsRefs(
    Expression<bool> Function($$AdversaryTranslationsTableFilterComposer f) f,
  ) {
    final $$AdversaryTranslationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.adversaryTranslations,
          getReferencedColumn: (t) => t.adversaryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AdversaryTranslationsTableFilterComposer(
                $db: $db,
                $table: $db.adversaryTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> encounterAdversariesRefs(
    Expression<bool> Function($$EncounterAdversariesTableFilterComposer f) f,
  ) {
    final $$EncounterAdversariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encounterAdversaries,
      getReferencedColumn: (t) => t.adversaryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncounterAdversariesTableFilterComposer(
            $db: $db,
            $table: $db.encounterAdversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AdversariesTableOrderingComposer
    extends Composer<_$AppDatabase, $AdversariesTable> {
  $$AdversariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivesAndTactics => $composableBuilder(
    column: $table.motivesAndTactics,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thresholds => $composableBuilder(
    column: $table.thresholds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hpMax => $composableBuilder(
    column: $table.hpMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stressMax => $composableBuilder(
    column: $table.stressMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attackModifier => $composableBuilder(
    column: $table.attackModifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attackName => $composableBuilder(
    column: $table.attackName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attackRange => $composableBuilder(
    column: $table.attackRange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get damage => $composableBuilder(
    column: $table.damage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get experience => $composableBuilder(
    column: $table.experience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get featsJson => $composableBuilder(
    column: $table.featsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceBook => $composableBuilder(
    column: $table.sourceBook,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultLocale => $composableBuilder(
    column: $table.defaultLocale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdversariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdversariesTable> {
  $$AdversariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motivesAndTactics => $composableBuilder(
    column: $table.motivesAndTactics,
    builder: (column) => column,
  );

  GeneratedColumn<int> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thresholds => $composableBuilder(
    column: $table.thresholds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hpMax =>
      $composableBuilder(column: $table.hpMax, builder: (column) => column);

  GeneratedColumn<int> get stressMax =>
      $composableBuilder(column: $table.stressMax, builder: (column) => column);

  GeneratedColumn<String> get attackModifier => $composableBuilder(
    column: $table.attackModifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attackName => $composableBuilder(
    column: $table.attackName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attackRange => $composableBuilder(
    column: $table.attackRange,
    builder: (column) => column,
  );

  GeneratedColumn<String> get damage =>
      $composableBuilder(column: $table.damage, builder: (column) => column);

  GeneratedColumn<String> get experience => $composableBuilder(
    column: $table.experience,
    builder: (column) => column,
  );

  GeneratedColumn<String> get featsJson =>
      $composableBuilder(column: $table.featsJson, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AdversarySource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceBook => $composableBuilder(
    column: $table.sourceBook,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultLocale => $composableBuilder(
    column: $table.defaultLocale,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> adversaryTranslationsRefs<T extends Object>(
    Expression<T> Function($$AdversaryTranslationsTableAnnotationComposer a) f,
  ) {
    final $$AdversaryTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.adversaryTranslations,
          getReferencedColumn: (t) => t.adversaryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AdversaryTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.adversaryTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> encounterAdversariesRefs<T extends Object>(
    Expression<T> Function($$EncounterAdversariesTableAnnotationComposer a) f,
  ) {
    final $$EncounterAdversariesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.encounterAdversaries,
          getReferencedColumn: (t) => t.adversaryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EncounterAdversariesTableAnnotationComposer(
                $db: $db,
                $table: $db.encounterAdversaries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AdversariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdversariesTable,
          Adversary,
          $$AdversariesTableFilterComposer,
          $$AdversariesTableOrderingComposer,
          $$AdversariesTableAnnotationComposer,
          $$AdversariesTableCreateCompanionBuilder,
          $$AdversariesTableUpdateCompanionBuilder,
          (Adversary, $$AdversariesTableReferences),
          Adversary,
          PrefetchHooks Function({
            bool campaignId,
            bool adversaryTranslationsRefs,
            bool encounterAdversariesRefs,
          })
        > {
  $$AdversariesTableTableManager(_$AppDatabase db, $AdversariesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdversariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdversariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdversariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> campaignId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> tier = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> motivesAndTactics = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<String> thresholds = const Value.absent(),
                Value<int> hpMax = const Value.absent(),
                Value<int> stressMax = const Value.absent(),
                Value<String> attackModifier = const Value.absent(),
                Value<String> attackName = const Value.absent(),
                Value<String> attackRange = const Value.absent(),
                Value<String> damage = const Value.absent(),
                Value<String> experience = const Value.absent(),
                Value<String> featsJson = const Value.absent(),
                Value<AdversarySource> source = const Value.absent(),
                Value<String> sourceBook = const Value.absent(),
                Value<String> defaultLocale = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdversariesCompanion(
                id: id,
                campaignId: campaignId,
                name: name,
                tier: tier,
                role: role,
                description: description,
                motivesAndTactics: motivesAndTactics,
                difficulty: difficulty,
                thresholds: thresholds,
                hpMax: hpMax,
                stressMax: stressMax,
                attackModifier: attackModifier,
                attackName: attackName,
                attackRange: attackRange,
                damage: damage,
                experience: experience,
                featsJson: featsJson,
                source: source,
                sourceBook: sourceBook,
                defaultLocale: defaultLocale,
                isFavorite: isFavorite,
                isArchived: isArchived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> campaignId = const Value.absent(),
                required String name,
                Value<int> tier = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> motivesAndTactics = const Value.absent(),
                Value<int> difficulty = const Value.absent(),
                Value<String> thresholds = const Value.absent(),
                Value<int> hpMax = const Value.absent(),
                Value<int> stressMax = const Value.absent(),
                Value<String> attackModifier = const Value.absent(),
                Value<String> attackName = const Value.absent(),
                Value<String> attackRange = const Value.absent(),
                Value<String> damage = const Value.absent(),
                Value<String> experience = const Value.absent(),
                Value<String> featsJson = const Value.absent(),
                Value<AdversarySource> source = const Value.absent(),
                Value<String> sourceBook = const Value.absent(),
                Value<String> defaultLocale = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdversariesCompanion.insert(
                id: id,
                campaignId: campaignId,
                name: name,
                tier: tier,
                role: role,
                description: description,
                motivesAndTactics: motivesAndTactics,
                difficulty: difficulty,
                thresholds: thresholds,
                hpMax: hpMax,
                stressMax: stressMax,
                attackModifier: attackModifier,
                attackName: attackName,
                attackRange: attackRange,
                damage: damage,
                experience: experience,
                featsJson: featsJson,
                source: source,
                sourceBook: sourceBook,
                defaultLocale: defaultLocale,
                isFavorite: isFavorite,
                isArchived: isArchived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdversariesTable, Adversary>(table),
                  $$AdversariesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                campaignId = false,
                adversaryTranslationsRefs = false,
                encounterAdversariesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (adversaryTranslationsRefs) db.adversaryTranslations,
                    if (encounterAdversariesRefs) db.encounterAdversaries,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (campaignId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.campaignId,
                                    referencedTable:
                                        $$AdversariesTableReferences
                                            ._campaignIdTable(db),
                                    referencedColumn:
                                        $$AdversariesTableReferences
                                            ._campaignIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (adversaryTranslationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Adversary,
                          $AdversariesTable,
                          AdversaryTranslation,
                          $AdversaryTranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AdversariesTableReferences
                              ._adversaryTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AdversariesTableReferences(
                                db,
                                table,
                                p0,
                              ).adversaryTranslationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'adversary_id',
                          typedResults: items,
                        ),
                      if (encounterAdversariesRefs)
                        await $_getPrefetchedDataByColumns<
                          Adversary,
                          $AdversariesTable,
                          EncounterAdversary,
                          $EncounterAdversariesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AdversariesTableReferences
                              ._encounterAdversariesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AdversariesTableReferences(
                                db,
                                table,
                                p0,
                              ).encounterAdversariesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'adversary_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AdversariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdversariesTable,
      Adversary,
      $$AdversariesTableFilterComposer,
      $$AdversariesTableOrderingComposer,
      $$AdversariesTableAnnotationComposer,
      $$AdversariesTableCreateCompanionBuilder,
      $$AdversariesTableUpdateCompanionBuilder,
      (Adversary, $$AdversariesTableReferences),
      Adversary,
      PrefetchHooks Function({
        bool campaignId,
        bool adversaryTranslationsRefs,
        bool encounterAdversariesRefs,
      })
    >;
typedef $$AdversaryTranslationsTableCreateCompanionBuilder =
    AdversaryTranslationsCompanion Function({
      required String adversaryId,
      required String locale,
      required String name,
      Value<String> originalName,
      Value<String> role,
      Value<String> description,
      Value<String> motivesAndTactics,
      Value<String> attackName,
      Value<String> attackRange,
      Value<String> experience,
      Value<String> featsJson,
      Value<int> rowid,
    });
typedef $$AdversaryTranslationsTableUpdateCompanionBuilder =
    AdversaryTranslationsCompanion Function({
      Value<String> adversaryId,
      Value<String> locale,
      Value<String> name,
      Value<String> originalName,
      Value<String> role,
      Value<String> description,
      Value<String> motivesAndTactics,
      Value<String> attackName,
      Value<String> attackRange,
      Value<String> experience,
      Value<String> featsJson,
      Value<int> rowid,
    });

final class $$AdversaryTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AdversaryTranslationsTable,
          AdversaryTranslation
        > {
  $$AdversaryTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AdversariesTable _adversaryIdTable(_$AppDatabase db) => db.adversaries
      .createAlias('adversary_translations__adversary_id__adversaries__id');

  $$AdversariesTableProcessedTableManager get adversaryId {
    final $_column = $_itemColumn<String>('adversary_id')!;

    final manager = $$AdversariesTableTableManager(
      $_db,
      $_db.adversaries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_adversaryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AdversaryTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $AdversaryTranslationsTable> {
  $$AdversaryTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivesAndTactics => $composableBuilder(
    column: $table.motivesAndTactics,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attackName => $composableBuilder(
    column: $table.attackName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attackRange => $composableBuilder(
    column: $table.attackRange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get experience => $composableBuilder(
    column: $table.experience,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get featsJson => $composableBuilder(
    column: $table.featsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$AdversariesTableFilterComposer get adversaryId {
    final $$AdversariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.adversaryId,
      referencedTable: $db.adversaries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdversariesTableFilterComposer(
            $db: $db,
            $table: $db.adversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdversaryTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AdversaryTranslationsTable> {
  $$AdversaryTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivesAndTactics => $composableBuilder(
    column: $table.motivesAndTactics,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attackName => $composableBuilder(
    column: $table.attackName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attackRange => $composableBuilder(
    column: $table.attackRange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get experience => $composableBuilder(
    column: $table.experience,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get featsJson => $composableBuilder(
    column: $table.featsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$AdversariesTableOrderingComposer get adversaryId {
    final $$AdversariesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.adversaryId,
      referencedTable: $db.adversaries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdversariesTableOrderingComposer(
            $db: $db,
            $table: $db.adversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdversaryTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdversaryTranslationsTable> {
  $$AdversaryTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motivesAndTactics => $composableBuilder(
    column: $table.motivesAndTactics,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attackName => $composableBuilder(
    column: $table.attackName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attackRange => $composableBuilder(
    column: $table.attackRange,
    builder: (column) => column,
  );

  GeneratedColumn<String> get experience => $composableBuilder(
    column: $table.experience,
    builder: (column) => column,
  );

  GeneratedColumn<String> get featsJson =>
      $composableBuilder(column: $table.featsJson, builder: (column) => column);

  $$AdversariesTableAnnotationComposer get adversaryId {
    final $$AdversariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.adversaryId,
      referencedTable: $db.adversaries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdversariesTableAnnotationComposer(
            $db: $db,
            $table: $db.adversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AdversaryTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdversaryTranslationsTable,
          AdversaryTranslation,
          $$AdversaryTranslationsTableFilterComposer,
          $$AdversaryTranslationsTableOrderingComposer,
          $$AdversaryTranslationsTableAnnotationComposer,
          $$AdversaryTranslationsTableCreateCompanionBuilder,
          $$AdversaryTranslationsTableUpdateCompanionBuilder,
          (AdversaryTranslation, $$AdversaryTranslationsTableReferences),
          AdversaryTranslation,
          PrefetchHooks Function({bool adversaryId})
        > {
  $$AdversaryTranslationsTableTableManager(
    _$AppDatabase db,
    $AdversaryTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdversaryTranslationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AdversaryTranslationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AdversaryTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> adversaryId = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> originalName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> motivesAndTactics = const Value.absent(),
                Value<String> attackName = const Value.absent(),
                Value<String> attackRange = const Value.absent(),
                Value<String> experience = const Value.absent(),
                Value<String> featsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdversaryTranslationsCompanion(
                adversaryId: adversaryId,
                locale: locale,
                name: name,
                originalName: originalName,
                role: role,
                description: description,
                motivesAndTactics: motivesAndTactics,
                attackName: attackName,
                attackRange: attackRange,
                experience: experience,
                featsJson: featsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String adversaryId,
                required String locale,
                required String name,
                Value<String> originalName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> motivesAndTactics = const Value.absent(),
                Value<String> attackName = const Value.absent(),
                Value<String> attackRange = const Value.absent(),
                Value<String> experience = const Value.absent(),
                Value<String> featsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdversaryTranslationsCompanion.insert(
                adversaryId: adversaryId,
                locale: locale,
                name: name,
                originalName: originalName,
                role: role,
                description: description,
                motivesAndTactics: motivesAndTactics,
                attackName: attackName,
                attackRange: attackRange,
                experience: experience,
                featsJson: featsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AdversaryTranslationsTable,
                    AdversaryTranslation
                  >(table),
                  $$AdversaryTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({adversaryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (adversaryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.adversaryId,
                                referencedTable:
                                    $$AdversaryTranslationsTableReferences
                                        ._adversaryIdTable(db),
                                referencedColumn:
                                    $$AdversaryTranslationsTableReferences
                                        ._adversaryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AdversaryTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdversaryTranslationsTable,
      AdversaryTranslation,
      $$AdversaryTranslationsTableFilterComposer,
      $$AdversaryTranslationsTableOrderingComposer,
      $$AdversaryTranslationsTableAnnotationComposer,
      $$AdversaryTranslationsTableCreateCompanionBuilder,
      $$AdversaryTranslationsTableUpdateCompanionBuilder,
      (AdversaryTranslation, $$AdversaryTranslationsTableReferences),
      AdversaryTranslation,
      PrefetchHooks Function({bool adversaryId})
    >;
typedef $$EnvironmentsTableCreateCompanionBuilder =
    EnvironmentsCompanion Function({
      Value<String> id,
      Value<String?> campaignId,
      required String name,
      Value<int> tier,
      Value<String> type,
      Value<String> description,
      Value<String> impulses,
      Value<String> difficulty,
      Value<String> potentialAdversaries,
      Value<String> featsJson,
      Value<AdversarySource> source,
      Value<String> sourceBook,
      Value<String> defaultLocale,
      Value<bool> isFavorite,
      Value<bool> isArchived,
      Value<int> rowid,
    });
typedef $$EnvironmentsTableUpdateCompanionBuilder =
    EnvironmentsCompanion Function({
      Value<String> id,
      Value<String?> campaignId,
      Value<String> name,
      Value<int> tier,
      Value<String> type,
      Value<String> description,
      Value<String> impulses,
      Value<String> difficulty,
      Value<String> potentialAdversaries,
      Value<String> featsJson,
      Value<AdversarySource> source,
      Value<String> sourceBook,
      Value<String> defaultLocale,
      Value<bool> isFavorite,
      Value<bool> isArchived,
      Value<int> rowid,
    });

final class $$EnvironmentsTableReferences
    extends BaseReferences<_$AppDatabase, $EnvironmentsTable, Environment> {
  $$EnvironmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('environments__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager? get campaignId {
    final $_column = $_itemColumn<String>('campaign_id');
    if ($_column == null) return null;
    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $EnvironmentTranslationsTable,
    List<EnvironmentTranslation>
  >
  _environmentTranslationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.environmentTranslations,
        aliasName: 'environments__id__environment_translations__environment_id',
      );

  $$EnvironmentTranslationsTableProcessedTableManager
  get environmentTranslationsRefs {
    final manager = $$EnvironmentTranslationsTableTableManager(
      $_db,
      $_db.environmentTranslations,
    ).filter((f) => f.environmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _environmentTranslationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EncountersTable, List<Encounter>>
  _encountersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.encounters,
    aliasName: 'environments__id__encounters__environment_id',
  );

  $$EncountersTableProcessedTableManager get encountersRefs {
    final manager = $$EncountersTableTableManager(
      $_db,
      $_db.encounters,
    ).filter((f) => f.environmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_encountersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EnvironmentsTableFilterComposer
    extends Composer<_$AppDatabase, $EnvironmentsTable> {
  $$EnvironmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get impulses => $composableBuilder(
    column: $table.impulses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get potentialAdversaries => $composableBuilder(
    column: $table.potentialAdversaries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get featsJson => $composableBuilder(
    column: $table.featsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AdversarySource, AdversarySource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get sourceBook => $composableBuilder(
    column: $table.sourceBook,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultLocale => $composableBuilder(
    column: $table.defaultLocale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> environmentTranslationsRefs(
    Expression<bool> Function($$EnvironmentTranslationsTableFilterComposer f) f,
  ) {
    final $$EnvironmentTranslationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.environmentTranslations,
          getReferencedColumn: (t) => t.environmentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EnvironmentTranslationsTableFilterComposer(
                $db: $db,
                $table: $db.environmentTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> encountersRefs(
    Expression<bool> Function($$EncountersTableFilterComposer f) f,
  ) {
    final $$EncountersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encounters,
      getReferencedColumn: (t) => t.environmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncountersTableFilterComposer(
            $db: $db,
            $table: $db.encounters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EnvironmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $EnvironmentsTable> {
  $$EnvironmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get impulses => $composableBuilder(
    column: $table.impulses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get potentialAdversaries => $composableBuilder(
    column: $table.potentialAdversaries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get featsJson => $composableBuilder(
    column: $table.featsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceBook => $composableBuilder(
    column: $table.sourceBook,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultLocale => $composableBuilder(
    column: $table.defaultLocale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EnvironmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EnvironmentsTable> {
  $$EnvironmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get impulses =>
      $composableBuilder(column: $table.impulses, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get potentialAdversaries => $composableBuilder(
    column: $table.potentialAdversaries,
    builder: (column) => column,
  );

  GeneratedColumn<String> get featsJson =>
      $composableBuilder(column: $table.featsJson, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AdversarySource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceBook => $composableBuilder(
    column: $table.sourceBook,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultLocale => $composableBuilder(
    column: $table.defaultLocale,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> environmentTranslationsRefs<T extends Object>(
    Expression<T> Function($$EnvironmentTranslationsTableAnnotationComposer a)
    f,
  ) {
    final $$EnvironmentTranslationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.environmentTranslations,
          getReferencedColumn: (t) => t.environmentId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EnvironmentTranslationsTableAnnotationComposer(
                $db: $db,
                $table: $db.environmentTranslations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> encountersRefs<T extends Object>(
    Expression<T> Function($$EncountersTableAnnotationComposer a) f,
  ) {
    final $$EncountersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encounters,
      getReferencedColumn: (t) => t.environmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncountersTableAnnotationComposer(
            $db: $db,
            $table: $db.encounters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EnvironmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EnvironmentsTable,
          Environment,
          $$EnvironmentsTableFilterComposer,
          $$EnvironmentsTableOrderingComposer,
          $$EnvironmentsTableAnnotationComposer,
          $$EnvironmentsTableCreateCompanionBuilder,
          $$EnvironmentsTableUpdateCompanionBuilder,
          (Environment, $$EnvironmentsTableReferences),
          Environment,
          PrefetchHooks Function({
            bool campaignId,
            bool environmentTranslationsRefs,
            bool encountersRefs,
          })
        > {
  $$EnvironmentsTableTableManager(_$AppDatabase db, $EnvironmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EnvironmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EnvironmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EnvironmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> campaignId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> tier = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> impulses = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> potentialAdversaries = const Value.absent(),
                Value<String> featsJson = const Value.absent(),
                Value<AdversarySource> source = const Value.absent(),
                Value<String> sourceBook = const Value.absent(),
                Value<String> defaultLocale = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvironmentsCompanion(
                id: id,
                campaignId: campaignId,
                name: name,
                tier: tier,
                type: type,
                description: description,
                impulses: impulses,
                difficulty: difficulty,
                potentialAdversaries: potentialAdversaries,
                featsJson: featsJson,
                source: source,
                sourceBook: sourceBook,
                defaultLocale: defaultLocale,
                isFavorite: isFavorite,
                isArchived: isArchived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> campaignId = const Value.absent(),
                required String name,
                Value<int> tier = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> impulses = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> potentialAdversaries = const Value.absent(),
                Value<String> featsJson = const Value.absent(),
                Value<AdversarySource> source = const Value.absent(),
                Value<String> sourceBook = const Value.absent(),
                Value<String> defaultLocale = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvironmentsCompanion.insert(
                id: id,
                campaignId: campaignId,
                name: name,
                tier: tier,
                type: type,
                description: description,
                impulses: impulses,
                difficulty: difficulty,
                potentialAdversaries: potentialAdversaries,
                featsJson: featsJson,
                source: source,
                sourceBook: sourceBook,
                defaultLocale: defaultLocale,
                isFavorite: isFavorite,
                isArchived: isArchived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EnvironmentsTable, Environment>(table),
                  $$EnvironmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                campaignId = false,
                environmentTranslationsRefs = false,
                encountersRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (environmentTranslationsRefs) db.environmentTranslations,
                    if (encountersRefs) db.encounters,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (campaignId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.campaignId,
                                    referencedTable:
                                        $$EnvironmentsTableReferences
                                            ._campaignIdTable(db),
                                    referencedColumn:
                                        $$EnvironmentsTableReferences
                                            ._campaignIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (environmentTranslationsRefs)
                        await $_getPrefetchedDataByColumns<
                          Environment,
                          $EnvironmentsTable,
                          EnvironmentTranslation,
                          $EnvironmentTranslationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$EnvironmentsTableReferences
                              ._environmentTranslationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EnvironmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).environmentTranslationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'environment_id',
                          typedResults: items,
                        ),
                      if (encountersRefs)
                        await $_getPrefetchedDataByColumns<
                          Environment,
                          $EnvironmentsTable,
                          Encounter,
                          $EncountersTable
                        >(
                          currentTable: table,
                          referencedTable: $$EnvironmentsTableReferences
                              ._encountersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EnvironmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).encountersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'environment_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EnvironmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EnvironmentsTable,
      Environment,
      $$EnvironmentsTableFilterComposer,
      $$EnvironmentsTableOrderingComposer,
      $$EnvironmentsTableAnnotationComposer,
      $$EnvironmentsTableCreateCompanionBuilder,
      $$EnvironmentsTableUpdateCompanionBuilder,
      (Environment, $$EnvironmentsTableReferences),
      Environment,
      PrefetchHooks Function({
        bool campaignId,
        bool environmentTranslationsRefs,
        bool encountersRefs,
      })
    >;
typedef $$EnvironmentTranslationsTableCreateCompanionBuilder =
    EnvironmentTranslationsCompanion Function({
      required String environmentId,
      required String locale,
      required String name,
      Value<String> originalName,
      Value<String> type,
      Value<String> description,
      Value<String> impulses,
      Value<String> potentialAdversaries,
      Value<String> featsJson,
      Value<int> rowid,
    });
typedef $$EnvironmentTranslationsTableUpdateCompanionBuilder =
    EnvironmentTranslationsCompanion Function({
      Value<String> environmentId,
      Value<String> locale,
      Value<String> name,
      Value<String> originalName,
      Value<String> type,
      Value<String> description,
      Value<String> impulses,
      Value<String> potentialAdversaries,
      Value<String> featsJson,
      Value<int> rowid,
    });

final class $$EnvironmentTranslationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $EnvironmentTranslationsTable,
          EnvironmentTranslation
        > {
  $$EnvironmentTranslationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $EnvironmentsTable _environmentIdTable(_$AppDatabase db) =>
      db.environments.createAlias(
        'environment_translations__environment_id__environments__id',
      );

  $$EnvironmentsTableProcessedTableManager get environmentId {
    final $_column = $_itemColumn<String>('environment_id')!;

    final manager = $$EnvironmentsTableTableManager(
      $_db,
      $_db.environments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_environmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EnvironmentTranslationsTableFilterComposer
    extends Composer<_$AppDatabase, $EnvironmentTranslationsTable> {
  $$EnvironmentTranslationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get impulses => $composableBuilder(
    column: $table.impulses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get potentialAdversaries => $composableBuilder(
    column: $table.potentialAdversaries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get featsJson => $composableBuilder(
    column: $table.featsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$EnvironmentsTableFilterComposer get environmentId {
    final $$EnvironmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.environmentId,
      referencedTable: $db.environments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvironmentsTableFilterComposer(
            $db: $db,
            $table: $db.environments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EnvironmentTranslationsTableOrderingComposer
    extends Composer<_$AppDatabase, $EnvironmentTranslationsTable> {
  $$EnvironmentTranslationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get impulses => $composableBuilder(
    column: $table.impulses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get potentialAdversaries => $composableBuilder(
    column: $table.potentialAdversaries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get featsJson => $composableBuilder(
    column: $table.featsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$EnvironmentsTableOrderingComposer get environmentId {
    final $$EnvironmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.environmentId,
      referencedTable: $db.environments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvironmentsTableOrderingComposer(
            $db: $db,
            $table: $db.environments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EnvironmentTranslationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EnvironmentTranslationsTable> {
  $$EnvironmentTranslationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get impulses =>
      $composableBuilder(column: $table.impulses, builder: (column) => column);

  GeneratedColumn<String> get potentialAdversaries => $composableBuilder(
    column: $table.potentialAdversaries,
    builder: (column) => column,
  );

  GeneratedColumn<String> get featsJson =>
      $composableBuilder(column: $table.featsJson, builder: (column) => column);

  $$EnvironmentsTableAnnotationComposer get environmentId {
    final $$EnvironmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.environmentId,
      referencedTable: $db.environments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvironmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.environments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EnvironmentTranslationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EnvironmentTranslationsTable,
          EnvironmentTranslation,
          $$EnvironmentTranslationsTableFilterComposer,
          $$EnvironmentTranslationsTableOrderingComposer,
          $$EnvironmentTranslationsTableAnnotationComposer,
          $$EnvironmentTranslationsTableCreateCompanionBuilder,
          $$EnvironmentTranslationsTableUpdateCompanionBuilder,
          (EnvironmentTranslation, $$EnvironmentTranslationsTableReferences),
          EnvironmentTranslation,
          PrefetchHooks Function({bool environmentId})
        > {
  $$EnvironmentTranslationsTableTableManager(
    _$AppDatabase db,
    $EnvironmentTranslationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EnvironmentTranslationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$EnvironmentTranslationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EnvironmentTranslationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> environmentId = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> originalName = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> impulses = const Value.absent(),
                Value<String> potentialAdversaries = const Value.absent(),
                Value<String> featsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvironmentTranslationsCompanion(
                environmentId: environmentId,
                locale: locale,
                name: name,
                originalName: originalName,
                type: type,
                description: description,
                impulses: impulses,
                potentialAdversaries: potentialAdversaries,
                featsJson: featsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String environmentId,
                required String locale,
                required String name,
                Value<String> originalName = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> impulses = const Value.absent(),
                Value<String> potentialAdversaries = const Value.absent(),
                Value<String> featsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvironmentTranslationsCompanion.insert(
                environmentId: environmentId,
                locale: locale,
                name: name,
                originalName: originalName,
                type: type,
                description: description,
                impulses: impulses,
                potentialAdversaries: potentialAdversaries,
                featsJson: featsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $EnvironmentTranslationsTable,
                    EnvironmentTranslation
                  >(table),
                  $$EnvironmentTranslationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({environmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (environmentId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.environmentId,
                                referencedTable:
                                    $$EnvironmentTranslationsTableReferences
                                        ._environmentIdTable(db),
                                referencedColumn:
                                    $$EnvironmentTranslationsTableReferences
                                        ._environmentIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EnvironmentTranslationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EnvironmentTranslationsTable,
      EnvironmentTranslation,
      $$EnvironmentTranslationsTableFilterComposer,
      $$EnvironmentTranslationsTableOrderingComposer,
      $$EnvironmentTranslationsTableAnnotationComposer,
      $$EnvironmentTranslationsTableCreateCompanionBuilder,
      $$EnvironmentTranslationsTableUpdateCompanionBuilder,
      (EnvironmentTranslation, $$EnvironmentTranslationsTableReferences),
      EnvironmentTranslation,
      PrefetchHooks Function({bool environmentId})
    >;
typedef $$SrdReferenceEntriesTableCreateCompanionBuilder =
    SrdReferenceEntriesCompanion Function({
      Value<String> id,
      required String category,
      required String locale,
      required String name,
      Value<int?> tier,
      required String dataJson,
      Value<int> rowid,
    });
typedef $$SrdReferenceEntriesTableUpdateCompanionBuilder =
    SrdReferenceEntriesCompanion Function({
      Value<String> id,
      Value<String> category,
      Value<String> locale,
      Value<String> name,
      Value<int?> tier,
      Value<String> dataJson,
      Value<int> rowid,
    });

class $$SrdReferenceEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SrdReferenceEntriesTable> {
  $$SrdReferenceEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SrdReferenceEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SrdReferenceEntriesTable> {
  $$SrdReferenceEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locale => $composableBuilder(
    column: $table.locale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SrdReferenceEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SrdReferenceEntriesTable> {
  $$SrdReferenceEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get locale =>
      $composableBuilder(column: $table.locale, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);
}

class $$SrdReferenceEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SrdReferenceEntriesTable,
          SrdReferenceEntry,
          $$SrdReferenceEntriesTableFilterComposer,
          $$SrdReferenceEntriesTableOrderingComposer,
          $$SrdReferenceEntriesTableAnnotationComposer,
          $$SrdReferenceEntriesTableCreateCompanionBuilder,
          $$SrdReferenceEntriesTableUpdateCompanionBuilder,
          (
            SrdReferenceEntry,
            BaseReferences<
              _$AppDatabase,
              $SrdReferenceEntriesTable,
              SrdReferenceEntry
            >,
          ),
          SrdReferenceEntry,
          PrefetchHooks Function()
        > {
  $$SrdReferenceEntriesTableTableManager(
    _$AppDatabase db,
    $SrdReferenceEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SrdReferenceEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SrdReferenceEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SrdReferenceEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> locale = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> tier = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SrdReferenceEntriesCompanion(
                id: id,
                category: category,
                locale: locale,
                name: name,
                tier: tier,
                dataJson: dataJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String category,
                required String locale,
                required String name,
                Value<int?> tier = const Value.absent(),
                required String dataJson,
                Value<int> rowid = const Value.absent(),
              }) => SrdReferenceEntriesCompanion.insert(
                id: id,
                category: category,
                locale: locale,
                name: name,
                tier: tier,
                dataJson: dataJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SrdReferenceEntriesTable, SrdReferenceEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SrdReferenceEntriesTable,
                    SrdReferenceEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SrdReferenceEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SrdReferenceEntriesTable,
      SrdReferenceEntry,
      $$SrdReferenceEntriesTableFilterComposer,
      $$SrdReferenceEntriesTableOrderingComposer,
      $$SrdReferenceEntriesTableAnnotationComposer,
      $$SrdReferenceEntriesTableCreateCompanionBuilder,
      $$SrdReferenceEntriesTableUpdateCompanionBuilder,
      (
        SrdReferenceEntry,
        BaseReferences<
          _$AppDatabase,
          $SrdReferenceEntriesTable,
          SrdReferenceEntry
        >,
      ),
      SrdReferenceEntry,
      PrefetchHooks Function()
    >;
typedef $$EncountersTableCreateCompanionBuilder =
    EncountersCompanion Function({
      Value<String> id,
      required String campaignId,
      Value<String?> sessionId,
      required String name,
      Value<String> description,
      Value<int> tier,
      Value<String?> environmentId,
      Value<String> objectives,
      Value<String> notes,
      Value<String> rewards,
      Value<EncounterStatus> status,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$EncountersTableUpdateCompanionBuilder =
    EncountersCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String?> sessionId,
      Value<String> name,
      Value<String> description,
      Value<int> tier,
      Value<String?> environmentId,
      Value<String> objectives,
      Value<String> notes,
      Value<String> rewards,
      Value<EncounterStatus> status,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$EncountersTableReferences
    extends BaseReferences<_$AppDatabase, $EncountersTable, Encounter> {
  $$EncountersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('encounters__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('encounters__session_id__sessions__id');

  $$SessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<String>('session_id');
    if ($_column == null) return null;
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EnvironmentsTable _environmentIdTable(_$AppDatabase db) => db
      .environments
      .createAlias('encounters__environment_id__environments__id');

  $$EnvironmentsTableProcessedTableManager? get environmentId {
    final $_column = $_itemColumn<String>('environment_id');
    if ($_column == null) return null;
    final manager = $$EnvironmentsTableTableManager(
      $_db,
      $_db.environments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_environmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $EncounterAdversariesTable,
    List<EncounterAdversary>
  >
  _encounterAdversariesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.encounterAdversaries,
        aliasName: 'encounters__id__encounter_adversaries__encounter_id',
      );

  $$EncounterAdversariesTableProcessedTableManager
  get encounterAdversariesRefs {
    final manager = $$EncounterAdversariesTableTableManager(
      $_db,
      $_db.encounterAdversaries,
    ).filter((f) => f.encounterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _encounterAdversariesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EncountersTableFilterComposer
    extends Composer<_$AppDatabase, $EncountersTable> {
  $$EncountersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get objectives => $composableBuilder(
    column: $table.objectives,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rewards => $composableBuilder(
    column: $table.rewards,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EncounterStatus, EncounterStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvironmentsTableFilterComposer get environmentId {
    final $$EnvironmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.environmentId,
      referencedTable: $db.environments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvironmentsTableFilterComposer(
            $db: $db,
            $table: $db.environments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> encounterAdversariesRefs(
    Expression<bool> Function($$EncounterAdversariesTableFilterComposer f) f,
  ) {
    final $$EncounterAdversariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.encounterAdversaries,
      getReferencedColumn: (t) => t.encounterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncounterAdversariesTableFilterComposer(
            $db: $db,
            $table: $db.encounterAdversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EncountersTableOrderingComposer
    extends Composer<_$AppDatabase, $EncountersTable> {
  $$EncountersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tier => $composableBuilder(
    column: $table.tier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get objectives => $composableBuilder(
    column: $table.objectives,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rewards => $composableBuilder(
    column: $table.rewards,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvironmentsTableOrderingComposer get environmentId {
    final $$EnvironmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.environmentId,
      referencedTable: $db.environments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvironmentsTableOrderingComposer(
            $db: $db,
            $table: $db.environments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EncountersTableAnnotationComposer
    extends Composer<_$AppDatabase, $EncountersTable> {
  $$EncountersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tier =>
      $composableBuilder(column: $table.tier, builder: (column) => column);

  GeneratedColumn<String> get objectives => $composableBuilder(
    column: $table.objectives,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get rewards =>
      $composableBuilder(column: $table.rewards, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EncounterStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EnvironmentsTableAnnotationComposer get environmentId {
    final $$EnvironmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.environmentId,
      referencedTable: $db.environments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EnvironmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.environments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> encounterAdversariesRefs<T extends Object>(
    Expression<T> Function($$EncounterAdversariesTableAnnotationComposer a) f,
  ) {
    final $$EncounterAdversariesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.encounterAdversaries,
          getReferencedColumn: (t) => t.encounterId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EncounterAdversariesTableAnnotationComposer(
                $db: $db,
                $table: $db.encounterAdversaries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$EncountersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EncountersTable,
          Encounter,
          $$EncountersTableFilterComposer,
          $$EncountersTableOrderingComposer,
          $$EncountersTableAnnotationComposer,
          $$EncountersTableCreateCompanionBuilder,
          $$EncountersTableUpdateCompanionBuilder,
          (Encounter, $$EncountersTableReferences),
          Encounter,
          PrefetchHooks Function({
            bool campaignId,
            bool sessionId,
            bool environmentId,
            bool encounterAdversariesRefs,
          })
        > {
  $$EncountersTableTableManager(_$AppDatabase db, $EncountersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EncountersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EncountersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EncountersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String?> sessionId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> tier = const Value.absent(),
                Value<String?> environmentId = const Value.absent(),
                Value<String> objectives = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> rewards = const Value.absent(),
                Value<EncounterStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EncountersCompanion(
                id: id,
                campaignId: campaignId,
                sessionId: sessionId,
                name: name,
                description: description,
                tier: tier,
                environmentId: environmentId,
                objectives: objectives,
                notes: notes,
                rewards: rewards,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                Value<String?> sessionId = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                Value<int> tier = const Value.absent(),
                Value<String?> environmentId = const Value.absent(),
                Value<String> objectives = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> rewards = const Value.absent(),
                Value<EncounterStatus> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EncountersCompanion.insert(
                id: id,
                campaignId: campaignId,
                sessionId: sessionId,
                name: name,
                description: description,
                tier: tier,
                environmentId: environmentId,
                objectives: objectives,
                notes: notes,
                rewards: rewards,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EncountersTable, Encounter>(table),
                  $$EncountersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                campaignId = false,
                sessionId = false,
                environmentId = false,
                encounterAdversariesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (encounterAdversariesRefs) db.encounterAdversaries,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (campaignId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.campaignId,
                                    referencedTable: $$EncountersTableReferences
                                        ._campaignIdTable(db),
                                    referencedColumn:
                                        $$EncountersTableReferences
                                            ._campaignIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (sessionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sessionId,
                                    referencedTable: $$EncountersTableReferences
                                        ._sessionIdTable(db),
                                    referencedColumn:
                                        $$EncountersTableReferences
                                            ._sessionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (environmentId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.environmentId,
                                    referencedTable: $$EncountersTableReferences
                                        ._environmentIdTable(db),
                                    referencedColumn:
                                        $$EncountersTableReferences
                                            ._environmentIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (encounterAdversariesRefs)
                        await $_getPrefetchedDataByColumns<
                          Encounter,
                          $EncountersTable,
                          EncounterAdversary,
                          $EncounterAdversariesTable
                        >(
                          currentTable: table,
                          referencedTable: $$EncountersTableReferences
                              ._encounterAdversariesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EncountersTableReferences(
                                db,
                                table,
                                p0,
                              ).encounterAdversariesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'encounter_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EncountersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EncountersTable,
      Encounter,
      $$EncountersTableFilterComposer,
      $$EncountersTableOrderingComposer,
      $$EncountersTableAnnotationComposer,
      $$EncountersTableCreateCompanionBuilder,
      $$EncountersTableUpdateCompanionBuilder,
      (Encounter, $$EncountersTableReferences),
      Encounter,
      PrefetchHooks Function({
        bool campaignId,
        bool sessionId,
        bool environmentId,
        bool encounterAdversariesRefs,
      })
    >;
typedef $$EncounterAdversariesTableCreateCompanionBuilder =
    EncounterAdversariesCompanion Function({
      Value<String> id,
      required String encounterId,
      required String adversaryId,
      Value<String?> customName,
      Value<int> currentHp,
      Value<int> currentStress,
      Value<bool> isDefeated,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$EncounterAdversariesTableUpdateCompanionBuilder =
    EncounterAdversariesCompanion Function({
      Value<String> id,
      Value<String> encounterId,
      Value<String> adversaryId,
      Value<String?> customName,
      Value<int> currentHp,
      Value<int> currentStress,
      Value<bool> isDefeated,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$EncounterAdversariesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $EncounterAdversariesTable,
          EncounterAdversary
        > {
  $$EncounterAdversariesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $EncountersTable _encounterIdTable(_$AppDatabase db) => db.encounters
      .createAlias('encounter_adversaries__encounter_id__encounters__id');

  $$EncountersTableProcessedTableManager get encounterId {
    final $_column = $_itemColumn<String>('encounter_id')!;

    final manager = $$EncountersTableTableManager(
      $_db,
      $_db.encounters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_encounterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AdversariesTable _adversaryIdTable(_$AppDatabase db) => db.adversaries
      .createAlias('encounter_adversaries__adversary_id__adversaries__id');

  $$AdversariesTableProcessedTableManager get adversaryId {
    final $_column = $_itemColumn<String>('adversary_id')!;

    final manager = $$AdversariesTableTableManager(
      $_db,
      $_db.adversaries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_adversaryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EncounterAdversariesTableFilterComposer
    extends Composer<_$AppDatabase, $EncounterAdversariesTable> {
  $$EncounterAdversariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentHp => $composableBuilder(
    column: $table.currentHp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStress => $composableBuilder(
    column: $table.currentStress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefeated => $composableBuilder(
    column: $table.isDefeated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  $$EncountersTableFilterComposer get encounterId {
    final $$EncountersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.encounterId,
      referencedTable: $db.encounters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncountersTableFilterComposer(
            $db: $db,
            $table: $db.encounters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AdversariesTableFilterComposer get adversaryId {
    final $$AdversariesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.adversaryId,
      referencedTable: $db.adversaries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdversariesTableFilterComposer(
            $db: $db,
            $table: $db.adversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EncounterAdversariesTableOrderingComposer
    extends Composer<_$AppDatabase, $EncounterAdversariesTable> {
  $$EncounterAdversariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentHp => $composableBuilder(
    column: $table.currentHp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStress => $composableBuilder(
    column: $table.currentStress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefeated => $composableBuilder(
    column: $table.isDefeated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  $$EncountersTableOrderingComposer get encounterId {
    final $$EncountersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.encounterId,
      referencedTable: $db.encounters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncountersTableOrderingComposer(
            $db: $db,
            $table: $db.encounters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AdversariesTableOrderingComposer get adversaryId {
    final $$AdversariesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.adversaryId,
      referencedTable: $db.adversaries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdversariesTableOrderingComposer(
            $db: $db,
            $table: $db.adversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EncounterAdversariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EncounterAdversariesTable> {
  $$EncounterAdversariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentHp =>
      $composableBuilder(column: $table.currentHp, builder: (column) => column);

  GeneratedColumn<int> get currentStress => $composableBuilder(
    column: $table.currentStress,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefeated => $composableBuilder(
    column: $table.isDefeated,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  $$EncountersTableAnnotationComposer get encounterId {
    final $$EncountersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.encounterId,
      referencedTable: $db.encounters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EncountersTableAnnotationComposer(
            $db: $db,
            $table: $db.encounters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AdversariesTableAnnotationComposer get adversaryId {
    final $$AdversariesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.adversaryId,
      referencedTable: $db.adversaries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AdversariesTableAnnotationComposer(
            $db: $db,
            $table: $db.adversaries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EncounterAdversariesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EncounterAdversariesTable,
          EncounterAdversary,
          $$EncounterAdversariesTableFilterComposer,
          $$EncounterAdversariesTableOrderingComposer,
          $$EncounterAdversariesTableAnnotationComposer,
          $$EncounterAdversariesTableCreateCompanionBuilder,
          $$EncounterAdversariesTableUpdateCompanionBuilder,
          (EncounterAdversary, $$EncounterAdversariesTableReferences),
          EncounterAdversary,
          PrefetchHooks Function({bool encounterId, bool adversaryId})
        > {
  $$EncounterAdversariesTableTableManager(
    _$AppDatabase db,
    $EncounterAdversariesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EncounterAdversariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EncounterAdversariesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EncounterAdversariesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> encounterId = const Value.absent(),
                Value<String> adversaryId = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<int> currentHp = const Value.absent(),
                Value<int> currentStress = const Value.absent(),
                Value<bool> isDefeated = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EncounterAdversariesCompanion(
                id: id,
                encounterId: encounterId,
                adversaryId: adversaryId,
                customName: customName,
                currentHp: currentHp,
                currentStress: currentStress,
                isDefeated: isDefeated,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String encounterId,
                required String adversaryId,
                Value<String?> customName = const Value.absent(),
                Value<int> currentHp = const Value.absent(),
                Value<int> currentStress = const Value.absent(),
                Value<bool> isDefeated = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EncounterAdversariesCompanion.insert(
                id: id,
                encounterId: encounterId,
                adversaryId: adversaryId,
                customName: customName,
                currentHp: currentHp,
                currentStress: currentStress,
                isDefeated: isDefeated,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EncounterAdversariesTable, EncounterAdversary>(
                    table,
                  ),
                  $$EncounterAdversariesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({encounterId = false, adversaryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (encounterId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.encounterId,
                                referencedTable:
                                    $$EncounterAdversariesTableReferences
                                        ._encounterIdTable(db),
                                referencedColumn:
                                    $$EncounterAdversariesTableReferences
                                        ._encounterIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (adversaryId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.adversaryId,
                                referencedTable:
                                    $$EncounterAdversariesTableReferences
                                        ._adversaryIdTable(db),
                                referencedColumn:
                                    $$EncounterAdversariesTableReferences
                                        ._adversaryIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EncounterAdversariesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EncounterAdversariesTable,
      EncounterAdversary,
      $$EncounterAdversariesTableFilterComposer,
      $$EncounterAdversariesTableOrderingComposer,
      $$EncounterAdversariesTableAnnotationComposer,
      $$EncounterAdversariesTableCreateCompanionBuilder,
      $$EncounterAdversariesTableUpdateCompanionBuilder,
      (EncounterAdversary, $$EncounterAdversariesTableReferences),
      EncounterAdversary,
      PrefetchHooks Function({bool encounterId, bool adversaryId})
    >;
typedef $$CanvasNodesTableCreateCompanionBuilder =
    CanvasNodesCompanion Function({
      Value<String> id,
      required String campaignId,
      Value<String?> entityType,
      Value<String?> entityId,
      Value<String> stickyText,
      Value<String> kind,
      Value<String> title,
      Value<double> width,
      Value<double> height,
      Value<double> x,
      Value<double> y,
      Value<int> rowid,
    });
typedef $$CanvasNodesTableUpdateCompanionBuilder =
    CanvasNodesCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String?> entityType,
      Value<String?> entityId,
      Value<String> stickyText,
      Value<String> kind,
      Value<String> title,
      Value<double> width,
      Value<double> height,
      Value<double> x,
      Value<double> y,
      Value<int> rowid,
    });

final class $$CanvasNodesTableReferences
    extends BaseReferences<_$AppDatabase, $CanvasNodesTable, CanvasNode> {
  $$CanvasNodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('canvas_nodes__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CanvasNodesTableFilterComposer
    extends Composer<_$AppDatabase, $CanvasNodesTable> {
  $$CanvasNodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stickyText => $composableBuilder(
    column: $table.stickyText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CanvasNodesTableOrderingComposer
    extends Composer<_$AppDatabase, $CanvasNodesTable> {
  $$CanvasNodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stickyText => $composableBuilder(
    column: $table.stickyText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CanvasNodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CanvasNodesTable> {
  $$CanvasNodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get stickyText => $composableBuilder(
    column: $table.stickyText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<double> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<double> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CanvasNodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CanvasNodesTable,
          CanvasNode,
          $$CanvasNodesTableFilterComposer,
          $$CanvasNodesTableOrderingComposer,
          $$CanvasNodesTableAnnotationComposer,
          $$CanvasNodesTableCreateCompanionBuilder,
          $$CanvasNodesTableUpdateCompanionBuilder,
          (CanvasNode, $$CanvasNodesTableReferences),
          CanvasNode,
          PrefetchHooks Function({bool campaignId})
        > {
  $$CanvasNodesTableTableManager(_$AppDatabase db, $CanvasNodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CanvasNodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CanvasNodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CanvasNodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String?> entityType = const Value.absent(),
                Value<String?> entityId = const Value.absent(),
                Value<String> stickyText = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<double> width = const Value.absent(),
                Value<double> height = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CanvasNodesCompanion(
                id: id,
                campaignId: campaignId,
                entityType: entityType,
                entityId: entityId,
                stickyText: stickyText,
                kind: kind,
                title: title,
                width: width,
                height: height,
                x: x,
                y: y,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                Value<String?> entityType = const Value.absent(),
                Value<String?> entityId = const Value.absent(),
                Value<String> stickyText = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<double> width = const Value.absent(),
                Value<double> height = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CanvasNodesCompanion.insert(
                id: id,
                campaignId: campaignId,
                entityType: entityType,
                entityId: entityId,
                stickyText: stickyText,
                kind: kind,
                title: title,
                width: width,
                height: height,
                x: x,
                y: y,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CanvasNodesTable, CanvasNode>(table),
                  $$CanvasNodesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$CanvasNodesTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$CanvasNodesTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CanvasNodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CanvasNodesTable,
      CanvasNode,
      $$CanvasNodesTableFilterComposer,
      $$CanvasNodesTableOrderingComposer,
      $$CanvasNodesTableAnnotationComposer,
      $$CanvasNodesTableCreateCompanionBuilder,
      $$CanvasNodesTableUpdateCompanionBuilder,
      (CanvasNode, $$CanvasNodesTableReferences),
      CanvasNode,
      PrefetchHooks Function({bool campaignId})
    >;
typedef $$WorldEntriesTableCreateCompanionBuilder =
    WorldEntriesCompanion Function({
      Value<String> id,
      required String campaignId,
      required String kind,
      required String name,
      Value<String> description,
      Value<String> propertiesJson,
      Value<String> blocksJson,
      Value<DateTime?> deletedAt,
      Value<bool> gmOnly,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$WorldEntriesTableUpdateCompanionBuilder =
    WorldEntriesCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> kind,
      Value<String> name,
      Value<String> description,
      Value<String> propertiesJson,
      Value<String> blocksJson,
      Value<DateTime?> deletedAt,
      Value<bool> gmOnly,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$WorldEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $WorldEntriesTable, WorldEntryRow> {
  $$WorldEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('world_entries__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorldEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $WorldEntriesTable> {
  $$WorldEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get propertiesJson => $composableBuilder(
    column: $table.propertiesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gmOnly => $composableBuilder(
    column: $table.gmOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorldEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorldEntriesTable> {
  $$WorldEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get propertiesJson => $composableBuilder(
    column: $table.propertiesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gmOnly => $composableBuilder(
    column: $table.gmOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorldEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorldEntriesTable> {
  $$WorldEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get propertiesJson => $composableBuilder(
    column: $table.propertiesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get blocksJson => $composableBuilder(
    column: $table.blocksJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get gmOnly =>
      $composableBuilder(column: $table.gmOnly, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorldEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorldEntriesTable,
          WorldEntryRow,
          $$WorldEntriesTableFilterComposer,
          $$WorldEntriesTableOrderingComposer,
          $$WorldEntriesTableAnnotationComposer,
          $$WorldEntriesTableCreateCompanionBuilder,
          $$WorldEntriesTableUpdateCompanionBuilder,
          (WorldEntryRow, $$WorldEntriesTableReferences),
          WorldEntryRow,
          PrefetchHooks Function({bool campaignId})
        > {
  $$WorldEntriesTableTableManager(_$AppDatabase db, $WorldEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorldEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorldEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorldEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> propertiesJson = const Value.absent(),
                Value<String> blocksJson = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> gmOnly = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorldEntriesCompanion(
                id: id,
                campaignId: campaignId,
                kind: kind,
                name: name,
                description: description,
                propertiesJson: propertiesJson,
                blocksJson: blocksJson,
                deletedAt: deletedAt,
                gmOnly: gmOnly,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required String kind,
                required String name,
                Value<String> description = const Value.absent(),
                Value<String> propertiesJson = const Value.absent(),
                Value<String> blocksJson = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> gmOnly = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorldEntriesCompanion.insert(
                id: id,
                campaignId: campaignId,
                kind: kind,
                name: name,
                description: description,
                propertiesJson: propertiesJson,
                blocksJson: blocksJson,
                deletedAt: deletedAt,
                gmOnly: gmOnly,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorldEntriesTable, WorldEntryRow>(table),
                  $$WorldEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$WorldEntriesTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$WorldEntriesTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WorldEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorldEntriesTable,
      WorldEntryRow,
      $$WorldEntriesTableFilterComposer,
      $$WorldEntriesTableOrderingComposer,
      $$WorldEntriesTableAnnotationComposer,
      $$WorldEntriesTableCreateCompanionBuilder,
      $$WorldEntriesTableUpdateCompanionBuilder,
      (WorldEntryRow, $$WorldEntriesTableReferences),
      WorldEntryRow,
      PrefetchHooks Function({bool campaignId})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      required String campaignId,
      required String ownerType,
      required String ownerId,
      required String role,
      required String extension,
      required int byteSize,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> ownerType,
      Value<String> ownerId,
      Value<String> role,
      Value<String> extension,
      Value<int> byteSize,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$AttachmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AttachmentsTable, AttachmentRow> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('attachments__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerType =>
      $composableBuilder(column: $table.ownerType, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get extension =>
      $composableBuilder(column: $table.extension, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          AttachmentRow,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (AttachmentRow, $$AttachmentsTableReferences),
          AttachmentRow,
          PrefetchHooks Function({bool campaignId})
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> ownerType = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> extension = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                campaignId: campaignId,
                ownerType: ownerType,
                ownerId: ownerId,
                role: role,
                extension: extension,
                byteSize: byteSize,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required String ownerType,
                required String ownerId,
                required String role,
                required String extension,
                required int byteSize,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                campaignId: campaignId,
                ownerType: ownerType,
                ownerId: ownerId,
                role: role,
                extension: extension,
                byteSize: byteSize,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentsTable, AttachmentRow>(table),
                  $$AttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$AttachmentsTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$AttachmentsTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      AttachmentRow,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (AttachmentRow, $$AttachmentsTableReferences),
      AttachmentRow,
      PrefetchHooks Function({bool campaignId})
    >;
typedef $$CampaignMapsTableCreateCompanionBuilder =
    CampaignMapsCompanion Function({
      Value<String> id,
      required String campaignId,
      required String name,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$CampaignMapsTableUpdateCompanionBuilder =
    CampaignMapsCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> name,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$CampaignMapsTableReferences
    extends BaseReferences<_$AppDatabase, $CampaignMapsTable, MapRow> {
  $$CampaignMapsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('campaign_maps__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MapPinsTable, List<MapPinRow>> _mapPinsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.mapPins,
    aliasName: 'campaign_maps__id__map_pins__map_id',
  );

  $$MapPinsTableProcessedTableManager get mapPinsRefs {
    final manager = $$MapPinsTableTableManager(
      $_db,
      $_db.mapPins,
    ).filter((f) => f.mapId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mapPinsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CampaignMapsTableFilterComposer
    extends Composer<_$AppDatabase, $CampaignMapsTable> {
  $$CampaignMapsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> mapPinsRefs(
    Expression<bool> Function($$MapPinsTableFilterComposer f) f,
  ) {
    final $$MapPinsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mapPins,
      getReferencedColumn: (t) => t.mapId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MapPinsTableFilterComposer(
            $db: $db,
            $table: $db.mapPins,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CampaignMapsTableOrderingComposer
    extends Composer<_$AppDatabase, $CampaignMapsTable> {
  $$CampaignMapsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CampaignMapsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CampaignMapsTable> {
  $$CampaignMapsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> mapPinsRefs<T extends Object>(
    Expression<T> Function($$MapPinsTableAnnotationComposer a) f,
  ) {
    final $$MapPinsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mapPins,
      getReferencedColumn: (t) => t.mapId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MapPinsTableAnnotationComposer(
            $db: $db,
            $table: $db.mapPins,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CampaignMapsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CampaignMapsTable,
          MapRow,
          $$CampaignMapsTableFilterComposer,
          $$CampaignMapsTableOrderingComposer,
          $$CampaignMapsTableAnnotationComposer,
          $$CampaignMapsTableCreateCompanionBuilder,
          $$CampaignMapsTableUpdateCompanionBuilder,
          (MapRow, $$CampaignMapsTableReferences),
          MapRow,
          PrefetchHooks Function({bool campaignId, bool mapPinsRefs})
        > {
  $$CampaignMapsTableTableManager(_$AppDatabase db, $CampaignMapsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CampaignMapsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CampaignMapsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CampaignMapsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CampaignMapsCompanion(
                id: id,
                campaignId: campaignId,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required String name,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CampaignMapsCompanion.insert(
                id: id,
                campaignId: campaignId,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CampaignMapsTable, MapRow>(table),
                  $$CampaignMapsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false, mapPinsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (mapPinsRefs) db.mapPins],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$CampaignMapsTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$CampaignMapsTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mapPinsRefs)
                    await $_getPrefetchedDataByColumns<
                      MapRow,
                      $CampaignMapsTable,
                      MapPinRow,
                      $MapPinsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CampaignMapsTableReferences
                          ._mapPinsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CampaignMapsTableReferences(
                            db,
                            table,
                            p0,
                          ).mapPinsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'map_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CampaignMapsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CampaignMapsTable,
      MapRow,
      $$CampaignMapsTableFilterComposer,
      $$CampaignMapsTableOrderingComposer,
      $$CampaignMapsTableAnnotationComposer,
      $$CampaignMapsTableCreateCompanionBuilder,
      $$CampaignMapsTableUpdateCompanionBuilder,
      (MapRow, $$CampaignMapsTableReferences),
      MapRow,
      PrefetchHooks Function({bool campaignId, bool mapPinsRefs})
    >;
typedef $$MapPinsTableCreateCompanionBuilder =
    MapPinsCompanion Function({
      Value<String> id,
      required String mapId,
      required double x,
      required double y,
      Value<String> label,
      Value<String> icon,
      Value<int> color,
      Value<String?> targetType,
      Value<String?> targetId,
      Value<int> rowid,
    });
typedef $$MapPinsTableUpdateCompanionBuilder =
    MapPinsCompanion Function({
      Value<String> id,
      Value<String> mapId,
      Value<double> x,
      Value<double> y,
      Value<String> label,
      Value<String> icon,
      Value<int> color,
      Value<String?> targetType,
      Value<String?> targetId,
      Value<int> rowid,
    });

final class $$MapPinsTableReferences
    extends BaseReferences<_$AppDatabase, $MapPinsTable, MapPinRow> {
  $$MapPinsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignMapsTable _mapIdTable(_$AppDatabase db) =>
      db.campaignMaps.createAlias('map_pins__map_id__campaign_maps__id');

  $$CampaignMapsTableProcessedTableManager get mapId {
    final $_column = $_itemColumn<String>('map_id')!;

    final manager = $$CampaignMapsTableTableManager(
      $_db,
      $_db.campaignMaps,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mapIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MapPinsTableFilterComposer
    extends Composer<_$AppDatabase, $MapPinsTable> {
  $$MapPinsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignMapsTableFilterComposer get mapId {
    final $$CampaignMapsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mapId,
      referencedTable: $db.campaignMaps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignMapsTableFilterComposer(
            $db: $db,
            $table: $db.campaignMaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MapPinsTableOrderingComposer
    extends Composer<_$AppDatabase, $MapPinsTable> {
  $$MapPinsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignMapsTableOrderingComposer get mapId {
    final $$CampaignMapsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mapId,
      referencedTable: $db.campaignMaps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignMapsTableOrderingComposer(
            $db: $db,
            $table: $db.campaignMaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MapPinsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MapPinsTable> {
  $$MapPinsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  $$CampaignMapsTableAnnotationComposer get mapId {
    final $$CampaignMapsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mapId,
      referencedTable: $db.campaignMaps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignMapsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaignMaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MapPinsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MapPinsTable,
          MapPinRow,
          $$MapPinsTableFilterComposer,
          $$MapPinsTableOrderingComposer,
          $$MapPinsTableAnnotationComposer,
          $$MapPinsTableCreateCompanionBuilder,
          $$MapPinsTableUpdateCompanionBuilder,
          (MapPinRow, $$MapPinsTableReferences),
          MapPinRow,
          PrefetchHooks Function({bool mapId})
        > {
  $$MapPinsTableTableManager(_$AppDatabase db, $MapPinsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MapPinsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MapPinsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MapPinsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mapId = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> targetType = const Value.absent(),
                Value<String?> targetId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MapPinsCompanion(
                id: id,
                mapId: mapId,
                x: x,
                y: y,
                label: label,
                icon: icon,
                color: color,
                targetType: targetType,
                targetId: targetId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String mapId,
                required double x,
                required double y,
                Value<String> label = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<String?> targetType = const Value.absent(),
                Value<String?> targetId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MapPinsCompanion.insert(
                id: id,
                mapId: mapId,
                x: x,
                y: y,
                label: label,
                icon: icon,
                color: color,
                targetType: targetType,
                targetId: targetId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MapPinsTable, MapPinRow>(table),
                  $$MapPinsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mapId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (mapId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.mapId,
                                referencedTable: $$MapPinsTableReferences
                                    ._mapIdTable(db),
                                referencedColumn: $$MapPinsTableReferences
                                    ._mapIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MapPinsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MapPinsTable,
      MapPinRow,
      $$MapPinsTableFilterComposer,
      $$MapPinsTableOrderingComposer,
      $$MapPinsTableAnnotationComposer,
      $$MapPinsTableCreateCompanionBuilder,
      $$MapPinsTableUpdateCompanionBuilder,
      (MapPinRow, $$MapPinsTableReferences),
      MapPinRow,
      PrefetchHooks Function({bool mapId})
    >;
typedef $$TimelineTracksTableCreateCompanionBuilder =
    TimelineTracksCompanion Function({
      Value<String> id,
      required String campaignId,
      required String name,
      Value<int> color,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$TimelineTracksTableUpdateCompanionBuilder =
    TimelineTracksCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> name,
      Value<int> color,
      Value<int> position,
      Value<int> rowid,
    });

final class $$TimelineTracksTableReferences
    extends
        BaseReferences<_$AppDatabase, $TimelineTracksTable, TimelineTrackRow> {
  $$TimelineTracksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('timeline_tracks__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TimelineEventsTable, List<TimelineEventRow>>
  _timelineEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.timelineEvents,
    aliasName: 'timeline_tracks__id__timeline_events__track_id',
  );

  $$TimelineEventsTableProcessedTableManager get timelineEventsRefs {
    final manager = $$TimelineEventsTableTableManager(
      $_db,
      $_db.timelineEvents,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_timelineEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TimelineTracksTableFilterComposer
    extends Composer<_$AppDatabase, $TimelineTracksTable> {
  $$TimelineTracksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> timelineEventsRefs(
    Expression<bool> Function($$TimelineEventsTableFilterComposer f) f,
  ) {
    final $$TimelineEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timelineEvents,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimelineEventsTableFilterComposer(
            $db: $db,
            $table: $db.timelineEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TimelineTracksTableOrderingComposer
    extends Composer<_$AppDatabase, $TimelineTracksTable> {
  $$TimelineTracksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimelineTracksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimelineTracksTable> {
  $$TimelineTracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> timelineEventsRefs<T extends Object>(
    Expression<T> Function($$TimelineEventsTableAnnotationComposer a) f,
  ) {
    final $$TimelineEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.timelineEvents,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimelineEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.timelineEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TimelineTracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimelineTracksTable,
          TimelineTrackRow,
          $$TimelineTracksTableFilterComposer,
          $$TimelineTracksTableOrderingComposer,
          $$TimelineTracksTableAnnotationComposer,
          $$TimelineTracksTableCreateCompanionBuilder,
          $$TimelineTracksTableUpdateCompanionBuilder,
          (TimelineTrackRow, $$TimelineTracksTableReferences),
          TimelineTrackRow,
          PrefetchHooks Function({bool campaignId, bool timelineEventsRefs})
        > {
  $$TimelineTracksTableTableManager(
    _$AppDatabase db,
    $TimelineTracksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimelineTracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimelineTracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimelineTracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimelineTracksCompanion(
                id: id,
                campaignId: campaignId,
                name: name,
                color: color,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required String name,
                Value<int> color = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimelineTracksCompanion.insert(
                id: id,
                campaignId: campaignId,
                name: name,
                color: color,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimelineTracksTable, TimelineTrackRow>(table),
                  $$TimelineTracksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({campaignId = false, timelineEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (timelineEventsRefs) db.timelineEvents,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (campaignId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.campaignId,
                                    referencedTable:
                                        $$TimelineTracksTableReferences
                                            ._campaignIdTable(db),
                                    referencedColumn:
                                        $$TimelineTracksTableReferences
                                            ._campaignIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (timelineEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          TimelineTrackRow,
                          $TimelineTracksTable,
                          TimelineEventRow,
                          $TimelineEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TimelineTracksTableReferences
                              ._timelineEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TimelineTracksTableReferences(
                                db,
                                table,
                                p0,
                              ).timelineEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TimelineTracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimelineTracksTable,
      TimelineTrackRow,
      $$TimelineTracksTableFilterComposer,
      $$TimelineTracksTableOrderingComposer,
      $$TimelineTracksTableAnnotationComposer,
      $$TimelineTracksTableCreateCompanionBuilder,
      $$TimelineTracksTableUpdateCompanionBuilder,
      (TimelineTrackRow, $$TimelineTracksTableReferences),
      TimelineTrackRow,
      PrefetchHooks Function({bool campaignId, bool timelineEventsRefs})
    >;
typedef $$TimelineEventsTableCreateCompanionBuilder =
    TimelineEventsCompanion Function({
      Value<String> id,
      required String trackId,
      required String title,
      required int startDay,
      Value<int?> endDay,
      Value<String?> targetType,
      Value<String?> targetId,
      Value<int> rowid,
    });
typedef $$TimelineEventsTableUpdateCompanionBuilder =
    TimelineEventsCompanion Function({
      Value<String> id,
      Value<String> trackId,
      Value<String> title,
      Value<int> startDay,
      Value<int?> endDay,
      Value<String?> targetType,
      Value<String?> targetId,
      Value<int> rowid,
    });

final class $$TimelineEventsTableReferences
    extends
        BaseReferences<_$AppDatabase, $TimelineEventsTable, TimelineEventRow> {
  $$TimelineEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TimelineTracksTable _trackIdTable(_$AppDatabase db) => db
      .timelineTracks
      .createAlias('timeline_events__track_id__timeline_tracks__id');

  $$TimelineTracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<String>('track_id')!;

    final manager = $$TimelineTracksTableTableManager(
      $_db,
      $_db.timelineTracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TimelineEventsTableFilterComposer
    extends Composer<_$AppDatabase, $TimelineEventsTable> {
  $$TimelineEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endDay => $composableBuilder(
    column: $table.endDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  $$TimelineTracksTableFilterComposer get trackId {
    final $$TimelineTracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.timelineTracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimelineTracksTableFilterComposer(
            $db: $db,
            $table: $db.timelineTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimelineEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $TimelineEventsTable> {
  $$TimelineEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endDay => $composableBuilder(
    column: $table.endDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  $$TimelineTracksTableOrderingComposer get trackId {
    final $$TimelineTracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.timelineTracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimelineTracksTableOrderingComposer(
            $db: $db,
            $table: $db.timelineTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimelineEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TimelineEventsTable> {
  $$TimelineEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<int> get endDay =>
      $composableBuilder(column: $table.endDay, builder: (column) => column);

  GeneratedColumn<String> get targetType => $composableBuilder(
    column: $table.targetType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  $$TimelineTracksTableAnnotationComposer get trackId {
    final $$TimelineTracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.timelineTracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TimelineTracksTableAnnotationComposer(
            $db: $db,
            $table: $db.timelineTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TimelineEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TimelineEventsTable,
          TimelineEventRow,
          $$TimelineEventsTableFilterComposer,
          $$TimelineEventsTableOrderingComposer,
          $$TimelineEventsTableAnnotationComposer,
          $$TimelineEventsTableCreateCompanionBuilder,
          $$TimelineEventsTableUpdateCompanionBuilder,
          (TimelineEventRow, $$TimelineEventsTableReferences),
          TimelineEventRow,
          PrefetchHooks Function({bool trackId})
        > {
  $$TimelineEventsTableTableManager(
    _$AppDatabase db,
    $TimelineEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TimelineEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TimelineEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TimelineEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> startDay = const Value.absent(),
                Value<int?> endDay = const Value.absent(),
                Value<String?> targetType = const Value.absent(),
                Value<String?> targetId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimelineEventsCompanion(
                id: id,
                trackId: trackId,
                title: title,
                startDay: startDay,
                endDay: endDay,
                targetType: targetType,
                targetId: targetId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String trackId,
                required String title,
                required int startDay,
                Value<int?> endDay = const Value.absent(),
                Value<String?> targetType = const Value.absent(),
                Value<String?> targetId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TimelineEventsCompanion.insert(
                id: id,
                trackId: trackId,
                title: title,
                startDay: startDay,
                endDay: endDay,
                targetType: targetType,
                targetId: targetId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TimelineEventsTable, TimelineEventRow>(table),
                  $$TimelineEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (trackId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.trackId,
                                referencedTable: $$TimelineEventsTableReferences
                                    ._trackIdTable(db),
                                referencedColumn:
                                    $$TimelineEventsTableReferences
                                        ._trackIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TimelineEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TimelineEventsTable,
      TimelineEventRow,
      $$TimelineEventsTableFilterComposer,
      $$TimelineEventsTableOrderingComposer,
      $$TimelineEventsTableAnnotationComposer,
      $$TimelineEventsTableCreateCompanionBuilder,
      $$TimelineEventsTableUpdateCompanionBuilder,
      (TimelineEventRow, $$TimelineEventsTableReferences),
      TimelineEventRow,
      PrefetchHooks Function({bool trackId})
    >;
typedef $$RevisionsTableCreateCompanionBuilder =
    RevisionsCompanion Function({
      Value<String> id,
      required String campaignId,
      required String ownerType,
      required String ownerId,
      required String title,
      Value<String> contentMarkdown,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$RevisionsTableUpdateCompanionBuilder =
    RevisionsCompanion Function({
      Value<String> id,
      Value<String> campaignId,
      Value<String> ownerType,
      Value<String> ownerId,
      Value<String> title,
      Value<String> contentMarkdown,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$RevisionsTableReferences
    extends BaseReferences<_$AppDatabase, $RevisionsTable, RevisionRow> {
  $$RevisionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CampaignsTable _campaignIdTable(_$AppDatabase db) =>
      db.campaigns.createAlias('revisions__campaign_id__campaigns__id');

  $$CampaignsTableProcessedTableManager get campaignId {
    final $_column = $_itemColumn<String>('campaign_id')!;

    final manager = $$CampaignsTableTableManager(
      $_db,
      $_db.campaigns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_campaignIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RevisionsTableFilterComposer
    extends Composer<_$AppDatabase, $RevisionsTable> {
  $$RevisionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentMarkdown => $composableBuilder(
    column: $table.contentMarkdown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CampaignsTableFilterComposer get campaignId {
    final $$CampaignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableFilterComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RevisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $RevisionsTable> {
  $$RevisionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerType => $composableBuilder(
    column: $table.ownerType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentMarkdown => $composableBuilder(
    column: $table.contentMarkdown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CampaignsTableOrderingComposer get campaignId {
    final $$CampaignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableOrderingComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RevisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RevisionsTable> {
  $$RevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerType =>
      $composableBuilder(column: $table.ownerType, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get contentMarkdown => $composableBuilder(
    column: $table.contentMarkdown,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CampaignsTableAnnotationComposer get campaignId {
    final $$CampaignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.campaignId,
      referencedTable: $db.campaigns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CampaignsTableAnnotationComposer(
            $db: $db,
            $table: $db.campaigns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RevisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RevisionsTable,
          RevisionRow,
          $$RevisionsTableFilterComposer,
          $$RevisionsTableOrderingComposer,
          $$RevisionsTableAnnotationComposer,
          $$RevisionsTableCreateCompanionBuilder,
          $$RevisionsTableUpdateCompanionBuilder,
          (RevisionRow, $$RevisionsTableReferences),
          RevisionRow,
          PrefetchHooks Function({bool campaignId})
        > {
  $$RevisionsTableTableManager(_$AppDatabase db, $RevisionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> campaignId = const Value.absent(),
                Value<String> ownerType = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> contentMarkdown = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RevisionsCompanion(
                id: id,
                campaignId: campaignId,
                ownerType: ownerType,
                ownerId: ownerId,
                title: title,
                contentMarkdown: contentMarkdown,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String campaignId,
                required String ownerType,
                required String ownerId,
                required String title,
                Value<String> contentMarkdown = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RevisionsCompanion.insert(
                id: id,
                campaignId: campaignId,
                ownerType: ownerType,
                ownerId: ownerId,
                title: title,
                contentMarkdown: contentMarkdown,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RevisionsTable, RevisionRow>(table),
                  $$RevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({campaignId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (campaignId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.campaignId,
                                referencedTable: $$RevisionsTableReferences
                                    ._campaignIdTable(db),
                                referencedColumn: $$RevisionsTableReferences
                                    ._campaignIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RevisionsTable,
      RevisionRow,
      $$RevisionsTableFilterComposer,
      $$RevisionsTableOrderingComposer,
      $$RevisionsTableAnnotationComposer,
      $$RevisionsTableCreateCompanionBuilder,
      $$RevisionsTableUpdateCompanionBuilder,
      (RevisionRow, $$RevisionsTableReferences),
      RevisionRow,
      PrefetchHooks Function({bool campaignId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CampaignsTableTableManager get campaigns =>
      $$CampaignsTableTableManager(_db, _db.campaigns);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$EntityTagsTableTableManager get entityTags =>
      $$EntityTagsTableTableManager(_db, _db.entityTags);
  $$EntityLinksTableTableManager get entityLinks =>
      $$EntityLinksTableTableManager(_db, _db.entityLinks);
  $$CharactersTableTableManager get characters =>
      $$CharactersTableTableManager(_db, _db.characters);
  $$CountdownsTableTableManager get countdowns =>
      $$CountdownsTableTableManager(_db, _db.countdowns);
  $$FearHistoryTableTableManager get fearHistory =>
      $$FearHistoryTableTableManager(_db, _db.fearHistory);
  $$AdversariesTableTableManager get adversaries =>
      $$AdversariesTableTableManager(_db, _db.adversaries);
  $$AdversaryTranslationsTableTableManager get adversaryTranslations =>
      $$AdversaryTranslationsTableTableManager(_db, _db.adversaryTranslations);
  $$EnvironmentsTableTableManager get environments =>
      $$EnvironmentsTableTableManager(_db, _db.environments);
  $$EnvironmentTranslationsTableTableManager get environmentTranslations =>
      $$EnvironmentTranslationsTableTableManager(
        _db,
        _db.environmentTranslations,
      );
  $$SrdReferenceEntriesTableTableManager get srdReferenceEntries =>
      $$SrdReferenceEntriesTableTableManager(_db, _db.srdReferenceEntries);
  $$EncountersTableTableManager get encounters =>
      $$EncountersTableTableManager(_db, _db.encounters);
  $$EncounterAdversariesTableTableManager get encounterAdversaries =>
      $$EncounterAdversariesTableTableManager(_db, _db.encounterAdversaries);
  $$CanvasNodesTableTableManager get canvasNodes =>
      $$CanvasNodesTableTableManager(_db, _db.canvasNodes);
  $$WorldEntriesTableTableManager get worldEntries =>
      $$WorldEntriesTableTableManager(_db, _db.worldEntries);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$CampaignMapsTableTableManager get campaignMaps =>
      $$CampaignMapsTableTableManager(_db, _db.campaignMaps);
  $$MapPinsTableTableManager get mapPins =>
      $$MapPinsTableTableManager(_db, _db.mapPins);
  $$TimelineTracksTableTableManager get timelineTracks =>
      $$TimelineTracksTableTableManager(_db, _db.timelineTracks);
  $$TimelineEventsTableTableManager get timelineEvents =>
      $$TimelineEventsTableTableManager(_db, _db.timelineEvents);
  $$RevisionsTableTableManager get revisions =>
      $$RevisionsTableTableManager(_db, _db.revisions);
}
