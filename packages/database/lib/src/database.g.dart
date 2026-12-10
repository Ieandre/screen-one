// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SourcesTable extends Sources with TableInfo<$SourcesTable, SourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<int> key = GeneratedColumn<int>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [key, sourceId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}key'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
    );
  }

  @override
  $SourcesTable createAlias(String alias) {
    return $SourcesTable(attachedDatabase, alias);
  }
}

class SourceRow extends DataClass implements Insertable<SourceRow> {
  /// The number standing for the source in the other tables.
  final int key;

  /// The identifier of the source.
  final String sourceId;
  const SourceRow({required this.key, required this.sourceId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<int>(key);
    map['source_id'] = Variable<String>(sourceId);
    return map;
  }

  SourcesCompanion toCompanion(bool nullToAbsent) {
    return SourcesCompanion(key: Value(key), sourceId: Value(sourceId));
  }

  factory SourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceRow(
      key: serializer.fromJson<int>(json['key']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<int>(key),
      'sourceId': serializer.toJson<String>(sourceId),
    };
  }

  SourceRow copyWith({int? key, String? sourceId}) =>
      SourceRow(key: key ?? this.key, sourceId: sourceId ?? this.sourceId);
  SourceRow copyWithCompanion(SourcesCompanion data) {
    return SourceRow(
      key: data.key.present ? data.key.value : this.key,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceRow(')
          ..write('key: $key, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, sourceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceRow &&
          other.key == this.key &&
          other.sourceId == this.sourceId);
}

class SourcesCompanion extends UpdateCompanion<SourceRow> {
  final Value<int> key;
  final Value<String> sourceId;
  const SourcesCompanion({
    this.key = const Value.absent(),
    this.sourceId = const Value.absent(),
  });
  SourcesCompanion.insert({
    this.key = const Value.absent(),
    required String sourceId,
  }) : sourceId = Value(sourceId);
  static Insertable<SourceRow> custom({
    Expression<int>? key,
    Expression<String>? sourceId,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (sourceId != null) 'source_id': sourceId,
    });
  }

  SourcesCompanion copyWith({Value<int>? key, Value<String>? sourceId}) {
    return SourcesCompanion(
      key: key ?? this.key,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<int>(key.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourcesCompanion(')
          ..write('key: $key, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<int> source = GeneratedColumn<int>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($CategoriesTable.$converterkind);
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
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
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemCountMeta = const VerificationMeta(
    'itemCount',
  );
  @override
  late final GeneratedColumn<int> itemCount = GeneratedColumn<int>(
    'item_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    source,
    kind,
    categoryId,
    name,
    position,
    itemCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('item_count')) {
      context.handle(
        _itemCountMeta,
        itemCount.isAcceptableOrUnknown(data['item_count']!, _itemCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {source, kind, categoryId};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source'],
      )!,
      kind: $CategoriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      itemCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_count'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  /// The source the category belongs to: its key in [Sources].
  final int source;

  /// The part of the catalog.
  final CatalogKind kind;

  /// The provider's identifier of the category.
  final String categoryId;

  /// The provider's name of the category.
  final String name;

  /// Place in the provider's order.
  final int position;

  /// Number of titles, counted at import: counting on demand is too slow
  /// on a modest box (DECISIONS.md, point 8).
  final int itemCount;
  const CategoryRow({
    required this.source,
    required this.kind,
    required this.categoryId,
    required this.name,
    required this.position,
    required this.itemCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source'] = Variable<int>(source);
    {
      map['kind'] = Variable<int>($CategoriesTable.$converterkind.toSql(kind));
    }
    map['category_id'] = Variable<String>(categoryId);
    map['name'] = Variable<String>(name);
    map['position'] = Variable<int>(position);
    map['item_count'] = Variable<int>(itemCount);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      source: Value(source),
      kind: Value(kind),
      categoryId: Value(categoryId),
      name: Value(name),
      position: Value(position),
      itemCount: Value(itemCount),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      source: serializer.fromJson<int>(json['source']),
      kind: $CategoriesTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      name: serializer.fromJson<String>(json['name']),
      position: serializer.fromJson<int>(json['position']),
      itemCount: serializer.fromJson<int>(json['itemCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source': serializer.toJson<int>(source),
      'kind': serializer.toJson<int>(
        $CategoriesTable.$converterkind.toJson(kind),
      ),
      'categoryId': serializer.toJson<String>(categoryId),
      'name': serializer.toJson<String>(name),
      'position': serializer.toJson<int>(position),
      'itemCount': serializer.toJson<int>(itemCount),
    };
  }

  CategoryRow copyWith({
    int? source,
    CatalogKind? kind,
    String? categoryId,
    String? name,
    int? position,
    int? itemCount,
  }) => CategoryRow(
    source: source ?? this.source,
    kind: kind ?? this.kind,
    categoryId: categoryId ?? this.categoryId,
    name: name ?? this.name,
    position: position ?? this.position,
    itemCount: itemCount ?? this.itemCount,
  );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      source: data.source.present ? data.source.value : this.source,
      kind: data.kind.present ? data.kind.value : this.kind,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      name: data.name.present ? data.name.value : this.name,
      position: data.position.present ? data.position.value : this.position,
      itemCount: data.itemCount.present ? data.itemCount.value : this.itemCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('itemCount: $itemCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(source, kind, categoryId, name, position, itemCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.source == this.source &&
          other.kind == this.kind &&
          other.categoryId == this.categoryId &&
          other.name == this.name &&
          other.position == this.position &&
          other.itemCount == this.itemCount);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<int> source;
  final Value<CatalogKind> kind;
  final Value<String> categoryId;
  final Value<String> name;
  final Value<int> position;
  final Value<int> itemCount;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.source = const Value.absent(),
    this.kind = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.name = const Value.absent(),
    this.position = const Value.absent(),
    this.itemCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required int source,
    required CatalogKind kind,
    required String categoryId,
    required String name,
    required int position,
    this.itemCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : source = Value(source),
       kind = Value(kind),
       categoryId = Value(categoryId),
       name = Value(name),
       position = Value(position);
  static Insertable<CategoryRow> custom({
    Expression<int>? source,
    Expression<int>? kind,
    Expression<String>? categoryId,
    Expression<String>? name,
    Expression<int>? position,
    Expression<int>? itemCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (source != null) 'source': source,
      if (kind != null) 'kind': kind,
      if (categoryId != null) 'category_id': categoryId,
      if (name != null) 'name': name,
      if (position != null) 'position': position,
      if (itemCount != null) 'item_count': itemCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? source,
    Value<CatalogKind>? kind,
    Value<String>? categoryId,
    Value<String>? name,
    Value<int>? position,
    Value<int>? itemCount,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      source: source ?? this.source,
      kind: kind ?? this.kind,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      position: position ?? this.position,
      itemCount: itemCount ?? this.itemCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (source.present) {
      map['source'] = Variable<int>(source.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $CategoriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (itemCount.present) {
      map['item_count'] = Variable<int>(itemCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('categoryId: $categoryId, ')
          ..write('name: $name, ')
          ..write('position: $position, ')
          ..write('itemCount: $itemCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatalogItemsTable extends CatalogItems
    with TableInfo<$CatalogItemsTable, CatalogItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<int> source = GeneratedColumn<int>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($CatalogItemsTable.$converterkind);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _guideIdMeta = const VerificationMeta(
    'guideId',
  );
  @override
  late final GeneratedColumn<String> guideId = GeneratedColumn<String>(
    'guide_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archiveDaysMeta = const VerificationMeta(
    'archiveDays',
  );
  @override
  late final GeneratedColumn<int> archiveDays = GeneratedColumn<int>(
    'archive_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _extensionMeta = const VerificationMeta(
    'extension',
  );
  @override
  late final GeneratedColumn<String> extension = GeneratedColumn<String>(
    'extension',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _releasedAtMeta = const VerificationMeta(
    'releasedAt',
  );
  @override
  late final GeneratedColumn<int> releasedAt = GeneratedColumn<int>(
    'released_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    kind,
    itemId,
    name,
    categoryId,
    image,
    addedAt,
    rating,
    number,
    guideId,
    archiveDays,
    extension,
    genre,
    releasedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('guide_id')) {
      context.handle(
        _guideIdMeta,
        guideId.isAcceptableOrUnknown(data['guide_id']!, _guideIdMeta),
      );
    }
    if (data.containsKey('archive_days')) {
      context.handle(
        _archiveDaysMeta,
        archiveDays.isAcceptableOrUnknown(
          data['archive_days']!,
          _archiveDaysMeta,
        ),
      );
    }
    if (data.containsKey('extension')) {
      context.handle(
        _extensionMeta,
        extension.isAcceptableOrUnknown(data['extension']!, _extensionMeta),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    }
    if (data.containsKey('released_at')) {
      context.handle(
        _releasedAtMeta,
        releasedAt.isAcceptableOrUnknown(data['released_at']!, _releasedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CatalogItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source'],
      )!,
      kind: $CatalogItemsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating'],
      ),
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      ),
      guideId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guide_id'],
      ),
      archiveDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archive_days'],
      )!,
      extension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extension'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      ),
      releasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}released_at'],
      ),
    );
  }

  @override
  $CatalogItemsTable createAlias(String alias) {
    return $CatalogItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
}

class CatalogItemRow extends DataClass implements Insertable<CatalogItemRow> {
  /// Row number, in the provider's order. It changes at each import: other
  /// tables refer to an entry by its source, kind and [itemId].
  final int id;

  /// The source the entry belongs to: its key in [Sources].
  final int source;

  /// The part of the catalog.
  final CatalogKind kind;

  /// The provider's identifier: stream id, or series id.
  final int itemId;

  /// The name, as the provider writes it.
  final String name;

  /// The provider's category.
  final String? categoryId;

  /// Logo, poster or cover.
  final String? image;

  /// Seconds since 1970, UTC: when the provider added the channel or the
  /// movie, or last updated the series.
  final int? addedAt;

  /// Out of 10.
  final double? rating;

  /// Live channels: the provider's number.
  final int? number;

  /// Live channels: identifier in the TV guide.
  final String? guideId;

  /// Live channels: days of past programs kept by the provider.
  final int archiveDays;

  /// Movies: file extension of the video.
  final String? extension;

  /// Series: genres, as the provider writes them.
  final String? genre;

  /// Series: release date, in seconds since 1970, UTC.
  final int? releasedAt;
  const CatalogItemRow({
    required this.id,
    required this.source,
    required this.kind,
    required this.itemId,
    required this.name,
    this.categoryId,
    this.image,
    this.addedAt,
    this.rating,
    this.number,
    this.guideId,
    required this.archiveDays,
    this.extension,
    this.genre,
    this.releasedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source'] = Variable<int>(source);
    {
      map['kind'] = Variable<int>(
        $CatalogItemsTable.$converterkind.toSql(kind),
      );
    }
    map['item_id'] = Variable<int>(itemId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    if (!nullToAbsent || addedAt != null) {
      map['added_at'] = Variable<int>(addedAt);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<double>(rating);
    }
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<int>(number);
    }
    if (!nullToAbsent || guideId != null) {
      map['guide_id'] = Variable<String>(guideId);
    }
    map['archive_days'] = Variable<int>(archiveDays);
    if (!nullToAbsent || extension != null) {
      map['extension'] = Variable<String>(extension);
    }
    if (!nullToAbsent || genre != null) {
      map['genre'] = Variable<String>(genre);
    }
    if (!nullToAbsent || releasedAt != null) {
      map['released_at'] = Variable<int>(releasedAt);
    }
    return map;
  }

  CatalogItemsCompanion toCompanion(bool nullToAbsent) {
    return CatalogItemsCompanion(
      id: Value(id),
      source: Value(source),
      kind: Value(kind),
      itemId: Value(itemId),
      name: Value(name),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      addedAt: addedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(addedAt),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      guideId: guideId == null && nullToAbsent
          ? const Value.absent()
          : Value(guideId),
      archiveDays: Value(archiveDays),
      extension: extension == null && nullToAbsent
          ? const Value.absent()
          : Value(extension),
      genre: genre == null && nullToAbsent
          ? const Value.absent()
          : Value(genre),
      releasedAt: releasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(releasedAt),
    );
  }

  factory CatalogItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogItemRow(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<int>(json['source']),
      kind: $CatalogItemsTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      itemId: serializer.fromJson<int>(json['itemId']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      image: serializer.fromJson<String?>(json['image']),
      addedAt: serializer.fromJson<int?>(json['addedAt']),
      rating: serializer.fromJson<double?>(json['rating']),
      number: serializer.fromJson<int?>(json['number']),
      guideId: serializer.fromJson<String?>(json['guideId']),
      archiveDays: serializer.fromJson<int>(json['archiveDays']),
      extension: serializer.fromJson<String?>(json['extension']),
      genre: serializer.fromJson<String?>(json['genre']),
      releasedAt: serializer.fromJson<int?>(json['releasedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<int>(source),
      'kind': serializer.toJson<int>(
        $CatalogItemsTable.$converterkind.toJson(kind),
      ),
      'itemId': serializer.toJson<int>(itemId),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<String?>(categoryId),
      'image': serializer.toJson<String?>(image),
      'addedAt': serializer.toJson<int?>(addedAt),
      'rating': serializer.toJson<double?>(rating),
      'number': serializer.toJson<int?>(number),
      'guideId': serializer.toJson<String?>(guideId),
      'archiveDays': serializer.toJson<int>(archiveDays),
      'extension': serializer.toJson<String?>(extension),
      'genre': serializer.toJson<String?>(genre),
      'releasedAt': serializer.toJson<int?>(releasedAt),
    };
  }

  CatalogItemRow copyWith({
    int? id,
    int? source,
    CatalogKind? kind,
    int? itemId,
    String? name,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> image = const Value.absent(),
    Value<int?> addedAt = const Value.absent(),
    Value<double?> rating = const Value.absent(),
    Value<int?> number = const Value.absent(),
    Value<String?> guideId = const Value.absent(),
    int? archiveDays,
    Value<String?> extension = const Value.absent(),
    Value<String?> genre = const Value.absent(),
    Value<int?> releasedAt = const Value.absent(),
  }) => CatalogItemRow(
    id: id ?? this.id,
    source: source ?? this.source,
    kind: kind ?? this.kind,
    itemId: itemId ?? this.itemId,
    name: name ?? this.name,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    image: image.present ? image.value : this.image,
    addedAt: addedAt.present ? addedAt.value : this.addedAt,
    rating: rating.present ? rating.value : this.rating,
    number: number.present ? number.value : this.number,
    guideId: guideId.present ? guideId.value : this.guideId,
    archiveDays: archiveDays ?? this.archiveDays,
    extension: extension.present ? extension.value : this.extension,
    genre: genre.present ? genre.value : this.genre,
    releasedAt: releasedAt.present ? releasedAt.value : this.releasedAt,
  );
  CatalogItemRow copyWithCompanion(CatalogItemsCompanion data) {
    return CatalogItemRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      kind: data.kind.present ? data.kind.value : this.kind,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      image: data.image.present ? data.image.value : this.image,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      rating: data.rating.present ? data.rating.value : this.rating,
      number: data.number.present ? data.number.value : this.number,
      guideId: data.guideId.present ? data.guideId.value : this.guideId,
      archiveDays: data.archiveDays.present
          ? data.archiveDays.value
          : this.archiveDays,
      extension: data.extension.present ? data.extension.value : this.extension,
      genre: data.genre.present ? data.genre.value : this.genre,
      releasedAt: data.releasedAt.present
          ? data.releasedAt.value
          : this.releasedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogItemRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('itemId: $itemId, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('image: $image, ')
          ..write('addedAt: $addedAt, ')
          ..write('rating: $rating, ')
          ..write('number: $number, ')
          ..write('guideId: $guideId, ')
          ..write('archiveDays: $archiveDays, ')
          ..write('extension: $extension, ')
          ..write('genre: $genre, ')
          ..write('releasedAt: $releasedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    kind,
    itemId,
    name,
    categoryId,
    image,
    addedAt,
    rating,
    number,
    guideId,
    archiveDays,
    extension,
    genre,
    releasedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogItemRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.kind == this.kind &&
          other.itemId == this.itemId &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.image == this.image &&
          other.addedAt == this.addedAt &&
          other.rating == this.rating &&
          other.number == this.number &&
          other.guideId == this.guideId &&
          other.archiveDays == this.archiveDays &&
          other.extension == this.extension &&
          other.genre == this.genre &&
          other.releasedAt == this.releasedAt);
}

class CatalogItemsCompanion extends UpdateCompanion<CatalogItemRow> {
  final Value<int> id;
  final Value<int> source;
  final Value<CatalogKind> kind;
  final Value<int> itemId;
  final Value<String> name;
  final Value<String?> categoryId;
  final Value<String?> image;
  final Value<int?> addedAt;
  final Value<double?> rating;
  final Value<int?> number;
  final Value<String?> guideId;
  final Value<int> archiveDays;
  final Value<String?> extension;
  final Value<String?> genre;
  final Value<int?> releasedAt;
  const CatalogItemsCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.kind = const Value.absent(),
    this.itemId = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.image = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.number = const Value.absent(),
    this.guideId = const Value.absent(),
    this.archiveDays = const Value.absent(),
    this.extension = const Value.absent(),
    this.genre = const Value.absent(),
    this.releasedAt = const Value.absent(),
  });
  CatalogItemsCompanion.insert({
    this.id = const Value.absent(),
    required int source,
    required CatalogKind kind,
    required int itemId,
    required String name,
    this.categoryId = const Value.absent(),
    this.image = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rating = const Value.absent(),
    this.number = const Value.absent(),
    this.guideId = const Value.absent(),
    this.archiveDays = const Value.absent(),
    this.extension = const Value.absent(),
    this.genre = const Value.absent(),
    this.releasedAt = const Value.absent(),
  }) : source = Value(source),
       kind = Value(kind),
       itemId = Value(itemId),
       name = Value(name);
  static Insertable<CatalogItemRow> custom({
    Expression<int>? id,
    Expression<int>? source,
    Expression<int>? kind,
    Expression<int>? itemId,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<String>? image,
    Expression<int>? addedAt,
    Expression<double>? rating,
    Expression<int>? number,
    Expression<String>? guideId,
    Expression<int>? archiveDays,
    Expression<String>? extension,
    Expression<String>? genre,
    Expression<int>? releasedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (kind != null) 'kind': kind,
      if (itemId != null) 'item_id': itemId,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (image != null) 'image': image,
      if (addedAt != null) 'added_at': addedAt,
      if (rating != null) 'rating': rating,
      if (number != null) 'number': number,
      if (guideId != null) 'guide_id': guideId,
      if (archiveDays != null) 'archive_days': archiveDays,
      if (extension != null) 'extension': extension,
      if (genre != null) 'genre': genre,
      if (releasedAt != null) 'released_at': releasedAt,
    });
  }

  CatalogItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? source,
    Value<CatalogKind>? kind,
    Value<int>? itemId,
    Value<String>? name,
    Value<String?>? categoryId,
    Value<String?>? image,
    Value<int?>? addedAt,
    Value<double?>? rating,
    Value<int?>? number,
    Value<String?>? guideId,
    Value<int>? archiveDays,
    Value<String?>? extension,
    Value<String?>? genre,
    Value<int?>? releasedAt,
  }) {
    return CatalogItemsCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      kind: kind ?? this.kind,
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      image: image ?? this.image,
      addedAt: addedAt ?? this.addedAt,
      rating: rating ?? this.rating,
      number: number ?? this.number,
      guideId: guideId ?? this.guideId,
      archiveDays: archiveDays ?? this.archiveDays,
      extension: extension ?? this.extension,
      genre: genre ?? this.genre,
      releasedAt: releasedAt ?? this.releasedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<int>(source.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $CatalogItemsTable.$converterkind.toSql(kind.value),
      );
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (guideId.present) {
      map['guide_id'] = Variable<String>(guideId.value);
    }
    if (archiveDays.present) {
      map['archive_days'] = Variable<int>(archiveDays.value);
    }
    if (extension.present) {
      map['extension'] = Variable<String>(extension.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (releasedAt.present) {
      map['released_at'] = Variable<int>(releasedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogItemsCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('itemId: $itemId, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('image: $image, ')
          ..write('addedAt: $addedAt, ')
          ..write('rating: $rating, ')
          ..write('number: $number, ')
          ..write('guideId: $guideId, ')
          ..write('archiveDays: $archiveDays, ')
          ..write('extension: $extension, ')
          ..write('genre: $genre, ')
          ..write('releasedAt: $releasedAt')
          ..write(')'))
        .toString();
  }
}

class $CatalogImportsTable extends CatalogImports
    with TableInfo<$CatalogImportsTable, CatalogImportRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogImportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<int> source = GeneratedColumn<int>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($CatalogImportsTable.$converterkind);
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<int> importedAt = GeneratedColumn<int>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemCountMeta = const VerificationMeta(
    'itemCount',
  );
  @override
  late final GeneratedColumn<int> itemCount = GeneratedColumn<int>(
    'item_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstIdMeta = const VerificationMeta(
    'firstId',
  );
  @override
  late final GeneratedColumn<int> firstId = GeneratedColumn<int>(
    'first_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastIdMeta = const VerificationMeta('lastId');
  @override
  late final GeneratedColumn<int> lastId = GeneratedColumn<int>(
    'last_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    source,
    kind,
    importedAt,
    itemCount,
    firstId,
    lastId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_imports';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogImportRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    if (data.containsKey('item_count')) {
      context.handle(
        _itemCountMeta,
        itemCount.isAcceptableOrUnknown(data['item_count']!, _itemCountMeta),
      );
    } else if (isInserting) {
      context.missing(_itemCountMeta);
    }
    if (data.containsKey('first_id')) {
      context.handle(
        _firstIdMeta,
        firstId.isAcceptableOrUnknown(data['first_id']!, _firstIdMeta),
      );
    }
    if (data.containsKey('last_id')) {
      context.handle(
        _lastIdMeta,
        lastId.isAcceptableOrUnknown(data['last_id']!, _lastIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {source, kind};
  @override
  CatalogImportRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogImportRow(
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source'],
      )!,
      kind: $CatalogImportsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imported_at'],
      )!,
      itemCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_count'],
      )!,
      firstId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_id'],
      ),
      lastId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_id'],
      ),
    );
  }

  @override
  $CatalogImportsTable createAlias(String alias) {
    return $CatalogImportsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
}

class CatalogImportRow extends DataClass
    implements Insertable<CatalogImportRow> {
  /// The source imported: its key in [Sources].
  final int source;

  /// The part of the catalog imported.
  final CatalogKind kind;

  /// Seconds since 1970, UTC.
  final int importedAt;

  /// Number of entries imported.
  final int itemCount;

  /// Row number of the first entry; null when there is none.
  final int? firstId;

  /// Row number of the last entry; null when there is none.
  final int? lastId;
  const CatalogImportRow({
    required this.source,
    required this.kind,
    required this.importedAt,
    required this.itemCount,
    this.firstId,
    this.lastId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source'] = Variable<int>(source);
    {
      map['kind'] = Variable<int>(
        $CatalogImportsTable.$converterkind.toSql(kind),
      );
    }
    map['imported_at'] = Variable<int>(importedAt);
    map['item_count'] = Variable<int>(itemCount);
    if (!nullToAbsent || firstId != null) {
      map['first_id'] = Variable<int>(firstId);
    }
    if (!nullToAbsent || lastId != null) {
      map['last_id'] = Variable<int>(lastId);
    }
    return map;
  }

  CatalogImportsCompanion toCompanion(bool nullToAbsent) {
    return CatalogImportsCompanion(
      source: Value(source),
      kind: Value(kind),
      importedAt: Value(importedAt),
      itemCount: Value(itemCount),
      firstId: firstId == null && nullToAbsent
          ? const Value.absent()
          : Value(firstId),
      lastId: lastId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastId),
    );
  }

  factory CatalogImportRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogImportRow(
      source: serializer.fromJson<int>(json['source']),
      kind: $CatalogImportsTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      importedAt: serializer.fromJson<int>(json['importedAt']),
      itemCount: serializer.fromJson<int>(json['itemCount']),
      firstId: serializer.fromJson<int?>(json['firstId']),
      lastId: serializer.fromJson<int?>(json['lastId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source': serializer.toJson<int>(source),
      'kind': serializer.toJson<int>(
        $CatalogImportsTable.$converterkind.toJson(kind),
      ),
      'importedAt': serializer.toJson<int>(importedAt),
      'itemCount': serializer.toJson<int>(itemCount),
      'firstId': serializer.toJson<int?>(firstId),
      'lastId': serializer.toJson<int?>(lastId),
    };
  }

  CatalogImportRow copyWith({
    int? source,
    CatalogKind? kind,
    int? importedAt,
    int? itemCount,
    Value<int?> firstId = const Value.absent(),
    Value<int?> lastId = const Value.absent(),
  }) => CatalogImportRow(
    source: source ?? this.source,
    kind: kind ?? this.kind,
    importedAt: importedAt ?? this.importedAt,
    itemCount: itemCount ?? this.itemCount,
    firstId: firstId.present ? firstId.value : this.firstId,
    lastId: lastId.present ? lastId.value : this.lastId,
  );
  CatalogImportRow copyWithCompanion(CatalogImportsCompanion data) {
    return CatalogImportRow(
      source: data.source.present ? data.source.value : this.source,
      kind: data.kind.present ? data.kind.value : this.kind,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      itemCount: data.itemCount.present ? data.itemCount.value : this.itemCount,
      firstId: data.firstId.present ? data.firstId.value : this.firstId,
      lastId: data.lastId.present ? data.lastId.value : this.lastId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogImportRow(')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('importedAt: $importedAt, ')
          ..write('itemCount: $itemCount, ')
          ..write('firstId: $firstId, ')
          ..write('lastId: $lastId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(source, kind, importedAt, itemCount, firstId, lastId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogImportRow &&
          other.source == this.source &&
          other.kind == this.kind &&
          other.importedAt == this.importedAt &&
          other.itemCount == this.itemCount &&
          other.firstId == this.firstId &&
          other.lastId == this.lastId);
}

class CatalogImportsCompanion extends UpdateCompanion<CatalogImportRow> {
  final Value<int> source;
  final Value<CatalogKind> kind;
  final Value<int> importedAt;
  final Value<int> itemCount;
  final Value<int?> firstId;
  final Value<int?> lastId;
  final Value<int> rowid;
  const CatalogImportsCompanion({
    this.source = const Value.absent(),
    this.kind = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.itemCount = const Value.absent(),
    this.firstId = const Value.absent(),
    this.lastId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogImportsCompanion.insert({
    required int source,
    required CatalogKind kind,
    required int importedAt,
    required int itemCount,
    this.firstId = const Value.absent(),
    this.lastId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : source = Value(source),
       kind = Value(kind),
       importedAt = Value(importedAt),
       itemCount = Value(itemCount);
  static Insertable<CatalogImportRow> custom({
    Expression<int>? source,
    Expression<int>? kind,
    Expression<int>? importedAt,
    Expression<int>? itemCount,
    Expression<int>? firstId,
    Expression<int>? lastId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (source != null) 'source': source,
      if (kind != null) 'kind': kind,
      if (importedAt != null) 'imported_at': importedAt,
      if (itemCount != null) 'item_count': itemCount,
      if (firstId != null) 'first_id': firstId,
      if (lastId != null) 'last_id': lastId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogImportsCompanion copyWith({
    Value<int>? source,
    Value<CatalogKind>? kind,
    Value<int>? importedAt,
    Value<int>? itemCount,
    Value<int?>? firstId,
    Value<int?>? lastId,
    Value<int>? rowid,
  }) {
    return CatalogImportsCompanion(
      source: source ?? this.source,
      kind: kind ?? this.kind,
      importedAt: importedAt ?? this.importedAt,
      itemCount: itemCount ?? this.itemCount,
      firstId: firstId ?? this.firstId,
      lastId: lastId ?? this.lastId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (source.present) {
      map['source'] = Variable<int>(source.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $CatalogImportsTable.$converterkind.toSql(kind.value),
      );
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<int>(importedAt.value);
    }
    if (itemCount.present) {
      map['item_count'] = Variable<int>(itemCount.value);
    }
    if (firstId.present) {
      map['first_id'] = Variable<int>(firstId.value);
    }
    if (lastId.present) {
      map['last_id'] = Variable<int>(lastId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogImportsCompanion(')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('importedAt: $importedAt, ')
          ..write('itemCount: $itemCount, ')
          ..write('firstId: $firstId, ')
          ..write('lastId: $lastId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuideChannelsTable extends GuideChannels
    with TableInfo<$GuideChannelsTable, GuideChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuideChannelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _guideMeta = const VerificationMeta('guide');
  @override
  late final GeneratedColumn<int> guide = GeneratedColumn<int>(
    'guide',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _channelKeyMeta = const VerificationMeta(
    'channelKey',
  );
  @override
  late final GeneratedColumn<String> channelKey = GeneratedColumn<String>(
    'channel_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _channelIdMeta = const VerificationMeta(
    'channelId',
  );
  @override
  late final GeneratedColumn<String> channelId = GeneratedColumn<String>(
    'channel_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namesMeta = const VerificationMeta('names');
  @override
  late final GeneratedColumn<String> names = GeneratedColumn<String>(
    'names',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logoMeta = const VerificationMeta('logo');
  @override
  late final GeneratedColumn<String> logo = GeneratedColumn<String>(
    'logo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    guide,
    channelKey,
    channelId,
    names,
    logo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guide_channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<GuideChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('guide')) {
      context.handle(
        _guideMeta,
        guide.isAcceptableOrUnknown(data['guide']!, _guideMeta),
      );
    } else if (isInserting) {
      context.missing(_guideMeta);
    }
    if (data.containsKey('channel_key')) {
      context.handle(
        _channelKeyMeta,
        channelKey.isAcceptableOrUnknown(data['channel_key']!, _channelKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_channelKeyMeta);
    }
    if (data.containsKey('channel_id')) {
      context.handle(
        _channelIdMeta,
        channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('names')) {
      context.handle(
        _namesMeta,
        names.isAcceptableOrUnknown(data['names']!, _namesMeta),
      );
    } else if (isInserting) {
      context.missing(_namesMeta);
    }
    if (data.containsKey('logo')) {
      context.handle(
        _logoMeta,
        logo.isAcceptableOrUnknown(data['logo']!, _logoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {guide, channelKey};
  @override
  GuideChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuideChannelRow(
      guide: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}guide'],
      )!,
      channelKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel_key'],
      )!,
      channelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel_id'],
      )!,
      names: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}names'],
      )!,
      logo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo'],
      ),
    );
  }

  @override
  $GuideChannelsTable createAlias(String alias) {
    return $GuideChannelsTable(attachedDatabase, alias);
  }
}

class GuideChannelRow extends DataClass implements Insertable<GuideChannelRow> {
  /// The number of the guide: [GuideImports] tells the one in use for each
  /// source.
  final int guide;

  /// The guide identifier, lower-cased: identifiers are compared without
  /// case.
  final String channelKey;

  /// The guide identifier, as the guide writes it.
  final String channelId;

  /// The names of the channel, the main one first, one per line.
  final String names;

  /// The logo the guide gives.
  final String? logo;
  const GuideChannelRow({
    required this.guide,
    required this.channelKey,
    required this.channelId,
    required this.names,
    this.logo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['guide'] = Variable<int>(guide);
    map['channel_key'] = Variable<String>(channelKey);
    map['channel_id'] = Variable<String>(channelId);
    map['names'] = Variable<String>(names);
    if (!nullToAbsent || logo != null) {
      map['logo'] = Variable<String>(logo);
    }
    return map;
  }

  GuideChannelsCompanion toCompanion(bool nullToAbsent) {
    return GuideChannelsCompanion(
      guide: Value(guide),
      channelKey: Value(channelKey),
      channelId: Value(channelId),
      names: Value(names),
      logo: logo == null && nullToAbsent ? const Value.absent() : Value(logo),
    );
  }

  factory GuideChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuideChannelRow(
      guide: serializer.fromJson<int>(json['guide']),
      channelKey: serializer.fromJson<String>(json['channelKey']),
      channelId: serializer.fromJson<String>(json['channelId']),
      names: serializer.fromJson<String>(json['names']),
      logo: serializer.fromJson<String?>(json['logo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'guide': serializer.toJson<int>(guide),
      'channelKey': serializer.toJson<String>(channelKey),
      'channelId': serializer.toJson<String>(channelId),
      'names': serializer.toJson<String>(names),
      'logo': serializer.toJson<String?>(logo),
    };
  }

  GuideChannelRow copyWith({
    int? guide,
    String? channelKey,
    String? channelId,
    String? names,
    Value<String?> logo = const Value.absent(),
  }) => GuideChannelRow(
    guide: guide ?? this.guide,
    channelKey: channelKey ?? this.channelKey,
    channelId: channelId ?? this.channelId,
    names: names ?? this.names,
    logo: logo.present ? logo.value : this.logo,
  );
  GuideChannelRow copyWithCompanion(GuideChannelsCompanion data) {
    return GuideChannelRow(
      guide: data.guide.present ? data.guide.value : this.guide,
      channelKey: data.channelKey.present
          ? data.channelKey.value
          : this.channelKey,
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      names: data.names.present ? data.names.value : this.names,
      logo: data.logo.present ? data.logo.value : this.logo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuideChannelRow(')
          ..write('guide: $guide, ')
          ..write('channelKey: $channelKey, ')
          ..write('channelId: $channelId, ')
          ..write('names: $names, ')
          ..write('logo: $logo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(guide, channelKey, channelId, names, logo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuideChannelRow &&
          other.guide == this.guide &&
          other.channelKey == this.channelKey &&
          other.channelId == this.channelId &&
          other.names == this.names &&
          other.logo == this.logo);
}

class GuideChannelsCompanion extends UpdateCompanion<GuideChannelRow> {
  final Value<int> guide;
  final Value<String> channelKey;
  final Value<String> channelId;
  final Value<String> names;
  final Value<String?> logo;
  final Value<int> rowid;
  const GuideChannelsCompanion({
    this.guide = const Value.absent(),
    this.channelKey = const Value.absent(),
    this.channelId = const Value.absent(),
    this.names = const Value.absent(),
    this.logo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuideChannelsCompanion.insert({
    required int guide,
    required String channelKey,
    required String channelId,
    required String names,
    this.logo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : guide = Value(guide),
       channelKey = Value(channelKey),
       channelId = Value(channelId),
       names = Value(names);
  static Insertable<GuideChannelRow> custom({
    Expression<int>? guide,
    Expression<String>? channelKey,
    Expression<String>? channelId,
    Expression<String>? names,
    Expression<String>? logo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (guide != null) 'guide': guide,
      if (channelKey != null) 'channel_key': channelKey,
      if (channelId != null) 'channel_id': channelId,
      if (names != null) 'names': names,
      if (logo != null) 'logo': logo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuideChannelsCompanion copyWith({
    Value<int>? guide,
    Value<String>? channelKey,
    Value<String>? channelId,
    Value<String>? names,
    Value<String?>? logo,
    Value<int>? rowid,
  }) {
    return GuideChannelsCompanion(
      guide: guide ?? this.guide,
      channelKey: channelKey ?? this.channelKey,
      channelId: channelId ?? this.channelId,
      names: names ?? this.names,
      logo: logo ?? this.logo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (guide.present) {
      map['guide'] = Variable<int>(guide.value);
    }
    if (channelKey.present) {
      map['channel_key'] = Variable<String>(channelKey.value);
    }
    if (channelId.present) {
      map['channel_id'] = Variable<String>(channelId.value);
    }
    if (names.present) {
      map['names'] = Variable<String>(names.value);
    }
    if (logo.present) {
      map['logo'] = Variable<String>(logo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GuideChannelsCompanion(')
          ..write('guide: $guide, ')
          ..write('channelKey: $channelKey, ')
          ..write('channelId: $channelId, ')
          ..write('names: $names, ')
          ..write('logo: $logo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuideProgramsTable extends GuidePrograms
    with TableInfo<$GuideProgramsTable, GuideProgramRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuideProgramsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _guideMeta = const VerificationMeta('guide');
  @override
  late final GeneratedColumn<int> guide = GeneratedColumn<int>(
    'guide',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta(
    'startsAt',
  );
  @override
  late final GeneratedColumn<int> startsAt = GeneratedColumn<int>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<int> endsAt = GeneratedColumn<int>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoriesMeta = const VerificationMeta(
    'categories',
  );
  @override
  late final GeneratedColumn<String> categories = GeneratedColumn<String>(
    'categories',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonMeta = const VerificationMeta('season');
  @override
  late final GeneratedColumn<int> season = GeneratedColumn<int>(
    'season',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeMeta = const VerificationMeta(
    'episode',
  );
  @override
  late final GeneratedColumn<int> episode = GeneratedColumn<int>(
    'episode',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<String> rating = GeneratedColumn<String>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isNewMeta = const VerificationMeta('isNew');
  @override
  late final GeneratedColumn<bool> isNew = GeneratedColumn<bool>(
    'is_new',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_new" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    guide,
    channel,
    startsAt,
    endsAt,
    title,
    subtitle,
    description,
    categories,
    season,
    episode,
    year,
    rating,
    isNew,
    image,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guide_programs';
  @override
  VerificationContext validateIntegrity(
    Insertable<GuideProgramRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('guide')) {
      context.handle(
        _guideMeta,
        guide.isAcceptableOrUnknown(data['guide']!, _guideMeta),
      );
    } else if (isInserting) {
      context.missing(_guideMeta);
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    } else if (isInserting) {
      context.missing(_channelMeta);
    }
    if (data.containsKey('starts_at')) {
      context.handle(
        _startsAtMeta,
        startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('ends_at')) {
      context.handle(
        _endsAtMeta,
        endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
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
    if (data.containsKey('categories')) {
      context.handle(
        _categoriesMeta,
        categories.isAcceptableOrUnknown(data['categories']!, _categoriesMeta),
      );
    }
    if (data.containsKey('season')) {
      context.handle(
        _seasonMeta,
        season.isAcceptableOrUnknown(data['season']!, _seasonMeta),
      );
    }
    if (data.containsKey('episode')) {
      context.handle(
        _episodeMeta,
        episode.isAcceptableOrUnknown(data['episode']!, _episodeMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('is_new')) {
      context.handle(
        _isNewMeta,
        isNew.isAcceptableOrUnknown(data['is_new']!, _isNewMeta),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {guide, channel, startsAt};
  @override
  GuideProgramRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuideProgramRow(
      guide: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}guide'],
      )!,
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      )!,
      startsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}starts_at'],
      )!,
      endsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ends_at'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      categories: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categories'],
      ),
      season: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season'],
      ),
      episode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rating'],
      ),
      isNew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_new'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
    );
  }

  @override
  $GuideProgramsTable createAlias(String alias) {
    return $GuideProgramsTable(attachedDatabase, alias);
  }
}

class GuideProgramRow extends DataClass implements Insertable<GuideProgramRow> {
  /// The number of the guide: [GuideImports] tells the one in use for each
  /// source.
  final int guide;

  /// The guide identifier of the channel, lower-cased.
  final String channel;

  /// When the program starts.
  final int startsAt;

  /// When the program ends. When the guide does not say, the start of the
  /// next program of the channel; null for the last one.
  final int? endsAt;

  /// The title.
  final String title;

  /// The episode title, or a short line about the program.
  final String? subtitle;

  /// The summary.
  final String? description;

  /// Genres, as the guide writes them, one per line.
  final String? categories;

  /// Season number.
  final int? season;

  /// Episode number.
  final int? episode;

  /// Year the program was made.
  final int? year;

  /// Age rating, as the guide writes it.
  final String? rating;

  /// Whether it is a first broadcast.
  final bool isNew;

  /// The image the guide gives.
  final String? image;
  const GuideProgramRow({
    required this.guide,
    required this.channel,
    required this.startsAt,
    this.endsAt,
    required this.title,
    this.subtitle,
    this.description,
    this.categories,
    this.season,
    this.episode,
    this.year,
    this.rating,
    required this.isNew,
    this.image,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['guide'] = Variable<int>(guide);
    map['channel'] = Variable<String>(channel);
    map['starts_at'] = Variable<int>(startsAt);
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<int>(endsAt);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || subtitle != null) {
      map['subtitle'] = Variable<String>(subtitle);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || categories != null) {
      map['categories'] = Variable<String>(categories);
    }
    if (!nullToAbsent || season != null) {
      map['season'] = Variable<int>(season);
    }
    if (!nullToAbsent || episode != null) {
      map['episode'] = Variable<int>(episode);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<String>(rating);
    }
    map['is_new'] = Variable<bool>(isNew);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    return map;
  }

  GuideProgramsCompanion toCompanion(bool nullToAbsent) {
    return GuideProgramsCompanion(
      guide: Value(guide),
      channel: Value(channel),
      startsAt: Value(startsAt),
      endsAt: endsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endsAt),
      title: Value(title),
      subtitle: subtitle == null && nullToAbsent
          ? const Value.absent()
          : Value(subtitle),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      categories: categories == null && nullToAbsent
          ? const Value.absent()
          : Value(categories),
      season: season == null && nullToAbsent
          ? const Value.absent()
          : Value(season),
      episode: episode == null && nullToAbsent
          ? const Value.absent()
          : Value(episode),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      isNew: Value(isNew),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
    );
  }

  factory GuideProgramRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuideProgramRow(
      guide: serializer.fromJson<int>(json['guide']),
      channel: serializer.fromJson<String>(json['channel']),
      startsAt: serializer.fromJson<int>(json['startsAt']),
      endsAt: serializer.fromJson<int?>(json['endsAt']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String?>(json['subtitle']),
      description: serializer.fromJson<String?>(json['description']),
      categories: serializer.fromJson<String?>(json['categories']),
      season: serializer.fromJson<int?>(json['season']),
      episode: serializer.fromJson<int?>(json['episode']),
      year: serializer.fromJson<int?>(json['year']),
      rating: serializer.fromJson<String?>(json['rating']),
      isNew: serializer.fromJson<bool>(json['isNew']),
      image: serializer.fromJson<String?>(json['image']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'guide': serializer.toJson<int>(guide),
      'channel': serializer.toJson<String>(channel),
      'startsAt': serializer.toJson<int>(startsAt),
      'endsAt': serializer.toJson<int?>(endsAt),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String?>(subtitle),
      'description': serializer.toJson<String?>(description),
      'categories': serializer.toJson<String?>(categories),
      'season': serializer.toJson<int?>(season),
      'episode': serializer.toJson<int?>(episode),
      'year': serializer.toJson<int?>(year),
      'rating': serializer.toJson<String?>(rating),
      'isNew': serializer.toJson<bool>(isNew),
      'image': serializer.toJson<String?>(image),
    };
  }

  GuideProgramRow copyWith({
    int? guide,
    String? channel,
    int? startsAt,
    Value<int?> endsAt = const Value.absent(),
    String? title,
    Value<String?> subtitle = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> categories = const Value.absent(),
    Value<int?> season = const Value.absent(),
    Value<int?> episode = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<String?> rating = const Value.absent(),
    bool? isNew,
    Value<String?> image = const Value.absent(),
  }) => GuideProgramRow(
    guide: guide ?? this.guide,
    channel: channel ?? this.channel,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    title: title ?? this.title,
    subtitle: subtitle.present ? subtitle.value : this.subtitle,
    description: description.present ? description.value : this.description,
    categories: categories.present ? categories.value : this.categories,
    season: season.present ? season.value : this.season,
    episode: episode.present ? episode.value : this.episode,
    year: year.present ? year.value : this.year,
    rating: rating.present ? rating.value : this.rating,
    isNew: isNew ?? this.isNew,
    image: image.present ? image.value : this.image,
  );
  GuideProgramRow copyWithCompanion(GuideProgramsCompanion data) {
    return GuideProgramRow(
      guide: data.guide.present ? data.guide.value : this.guide,
      channel: data.channel.present ? data.channel.value : this.channel,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      description: data.description.present
          ? data.description.value
          : this.description,
      categories: data.categories.present
          ? data.categories.value
          : this.categories,
      season: data.season.present ? data.season.value : this.season,
      episode: data.episode.present ? data.episode.value : this.episode,
      year: data.year.present ? data.year.value : this.year,
      rating: data.rating.present ? data.rating.value : this.rating,
      isNew: data.isNew.present ? data.isNew.value : this.isNew,
      image: data.image.present ? data.image.value : this.image,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuideProgramRow(')
          ..write('guide: $guide, ')
          ..write('channel: $channel, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('description: $description, ')
          ..write('categories: $categories, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('year: $year, ')
          ..write('rating: $rating, ')
          ..write('isNew: $isNew, ')
          ..write('image: $image')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    guide,
    channel,
    startsAt,
    endsAt,
    title,
    subtitle,
    description,
    categories,
    season,
    episode,
    year,
    rating,
    isNew,
    image,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuideProgramRow &&
          other.guide == this.guide &&
          other.channel == this.channel &&
          other.startsAt == this.startsAt &&
          other.endsAt == this.endsAt &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.description == this.description &&
          other.categories == this.categories &&
          other.season == this.season &&
          other.episode == this.episode &&
          other.year == this.year &&
          other.rating == this.rating &&
          other.isNew == this.isNew &&
          other.image == this.image);
}

class GuideProgramsCompanion extends UpdateCompanion<GuideProgramRow> {
  final Value<int> guide;
  final Value<String> channel;
  final Value<int> startsAt;
  final Value<int?> endsAt;
  final Value<String> title;
  final Value<String?> subtitle;
  final Value<String?> description;
  final Value<String?> categories;
  final Value<int?> season;
  final Value<int?> episode;
  final Value<int?> year;
  final Value<String?> rating;
  final Value<bool> isNew;
  final Value<String?> image;
  final Value<int> rowid;
  const GuideProgramsCompanion({
    this.guide = const Value.absent(),
    this.channel = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.description = const Value.absent(),
    this.categories = const Value.absent(),
    this.season = const Value.absent(),
    this.episode = const Value.absent(),
    this.year = const Value.absent(),
    this.rating = const Value.absent(),
    this.isNew = const Value.absent(),
    this.image = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuideProgramsCompanion.insert({
    required int guide,
    required String channel,
    required int startsAt,
    this.endsAt = const Value.absent(),
    required String title,
    this.subtitle = const Value.absent(),
    this.description = const Value.absent(),
    this.categories = const Value.absent(),
    this.season = const Value.absent(),
    this.episode = const Value.absent(),
    this.year = const Value.absent(),
    this.rating = const Value.absent(),
    this.isNew = const Value.absent(),
    this.image = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : guide = Value(guide),
       channel = Value(channel),
       startsAt = Value(startsAt),
       title = Value(title);
  static Insertable<GuideProgramRow> custom({
    Expression<int>? guide,
    Expression<String>? channel,
    Expression<int>? startsAt,
    Expression<int>? endsAt,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? description,
    Expression<String>? categories,
    Expression<int>? season,
    Expression<int>? episode,
    Expression<int>? year,
    Expression<String>? rating,
    Expression<bool>? isNew,
    Expression<String>? image,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (guide != null) 'guide': guide,
      if (channel != null) 'channel': channel,
      if (startsAt != null) 'starts_at': startsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (description != null) 'description': description,
      if (categories != null) 'categories': categories,
      if (season != null) 'season': season,
      if (episode != null) 'episode': episode,
      if (year != null) 'year': year,
      if (rating != null) 'rating': rating,
      if (isNew != null) 'is_new': isNew,
      if (image != null) 'image': image,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuideProgramsCompanion copyWith({
    Value<int>? guide,
    Value<String>? channel,
    Value<int>? startsAt,
    Value<int?>? endsAt,
    Value<String>? title,
    Value<String?>? subtitle,
    Value<String?>? description,
    Value<String?>? categories,
    Value<int?>? season,
    Value<int?>? episode,
    Value<int?>? year,
    Value<String?>? rating,
    Value<bool>? isNew,
    Value<String?>? image,
    Value<int>? rowid,
  }) {
    return GuideProgramsCompanion(
      guide: guide ?? this.guide,
      channel: channel ?? this.channel,
      startsAt: startsAt ?? this.startsAt,
      endsAt: endsAt ?? this.endsAt,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      categories: categories ?? this.categories,
      season: season ?? this.season,
      episode: episode ?? this.episode,
      year: year ?? this.year,
      rating: rating ?? this.rating,
      isNew: isNew ?? this.isNew,
      image: image ?? this.image,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (guide.present) {
      map['guide'] = Variable<int>(guide.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<int>(startsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<int>(endsAt.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (categories.present) {
      map['categories'] = Variable<String>(categories.value);
    }
    if (season.present) {
      map['season'] = Variable<int>(season.value);
    }
    if (episode.present) {
      map['episode'] = Variable<int>(episode.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (rating.present) {
      map['rating'] = Variable<String>(rating.value);
    }
    if (isNew.present) {
      map['is_new'] = Variable<bool>(isNew.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GuideProgramsCompanion(')
          ..write('guide: $guide, ')
          ..write('channel: $channel, ')
          ..write('startsAt: $startsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('description: $description, ')
          ..write('categories: $categories, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('year: $year, ')
          ..write('rating: $rating, ')
          ..write('isNew: $isNew, ')
          ..write('image: $image, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuideImportsTable extends GuideImports
    with TableInfo<$GuideImportsTable, GuideImportRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuideImportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<int> source = GeneratedColumn<int>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _guideMeta = const VerificationMeta('guide');
  @override
  late final GeneratedColumn<int> guide = GeneratedColumn<int>(
    'guide',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<int> importedAt = GeneratedColumn<int>(
    'imported_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _programCountMeta = const VerificationMeta(
    'programCount',
  );
  @override
  late final GeneratedColumn<int> programCount = GeneratedColumn<int>(
    'program_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstStartMeta = const VerificationMeta(
    'firstStart',
  );
  @override
  late final GeneratedColumn<int> firstStart = GeneratedColumn<int>(
    'first_start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastEndMeta = const VerificationMeta(
    'lastEnd',
  );
  @override
  late final GeneratedColumn<int> lastEnd = GeneratedColumn<int>(
    'last_end',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    source,
    guide,
    importedAt,
    programCount,
    firstStart,
    lastEnd,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guide_imports';
  @override
  VerificationContext validateIntegrity(
    Insertable<GuideImportRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('guide')) {
      context.handle(
        _guideMeta,
        guide.isAcceptableOrUnknown(data['guide']!, _guideMeta),
      );
    } else if (isInserting) {
      context.missing(_guideMeta);
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_importedAtMeta);
    }
    if (data.containsKey('program_count')) {
      context.handle(
        _programCountMeta,
        programCount.isAcceptableOrUnknown(
          data['program_count']!,
          _programCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_programCountMeta);
    }
    if (data.containsKey('first_start')) {
      context.handle(
        _firstStartMeta,
        firstStart.isAcceptableOrUnknown(data['first_start']!, _firstStartMeta),
      );
    }
    if (data.containsKey('last_end')) {
      context.handle(
        _lastEndMeta,
        lastEnd.isAcceptableOrUnknown(data['last_end']!, _lastEndMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {source};
  @override
  GuideImportRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuideImportRow(
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source'],
      )!,
      guide: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}guide'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imported_at'],
      )!,
      programCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}program_count'],
      )!,
      firstStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_start'],
      ),
      lastEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_end'],
      ),
    );
  }

  @override
  $GuideImportsTable createAlias(String alias) {
    return $GuideImportsTable(attachedDatabase, alias);
  }
}

class GuideImportRow extends DataClass implements Insertable<GuideImportRow> {
  /// The source: its key in [Sources].
  final int source;

  /// The number of its guide, in [GuidePrograms] and [GuideChannels].
  final int guide;

  /// Seconds since 1970, UTC.
  final int importedAt;

  /// Number of programs imported.
  final int programCount;

  /// Start of the first program; null when there is none.
  final int? firstStart;

  /// End of the last program; null when there is none.
  final int? lastEnd;
  const GuideImportRow({
    required this.source,
    required this.guide,
    required this.importedAt,
    required this.programCount,
    this.firstStart,
    this.lastEnd,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source'] = Variable<int>(source);
    map['guide'] = Variable<int>(guide);
    map['imported_at'] = Variable<int>(importedAt);
    map['program_count'] = Variable<int>(programCount);
    if (!nullToAbsent || firstStart != null) {
      map['first_start'] = Variable<int>(firstStart);
    }
    if (!nullToAbsent || lastEnd != null) {
      map['last_end'] = Variable<int>(lastEnd);
    }
    return map;
  }

  GuideImportsCompanion toCompanion(bool nullToAbsent) {
    return GuideImportsCompanion(
      source: Value(source),
      guide: Value(guide),
      importedAt: Value(importedAt),
      programCount: Value(programCount),
      firstStart: firstStart == null && nullToAbsent
          ? const Value.absent()
          : Value(firstStart),
      lastEnd: lastEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(lastEnd),
    );
  }

  factory GuideImportRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuideImportRow(
      source: serializer.fromJson<int>(json['source']),
      guide: serializer.fromJson<int>(json['guide']),
      importedAt: serializer.fromJson<int>(json['importedAt']),
      programCount: serializer.fromJson<int>(json['programCount']),
      firstStart: serializer.fromJson<int?>(json['firstStart']),
      lastEnd: serializer.fromJson<int?>(json['lastEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source': serializer.toJson<int>(source),
      'guide': serializer.toJson<int>(guide),
      'importedAt': serializer.toJson<int>(importedAt),
      'programCount': serializer.toJson<int>(programCount),
      'firstStart': serializer.toJson<int?>(firstStart),
      'lastEnd': serializer.toJson<int?>(lastEnd),
    };
  }

  GuideImportRow copyWith({
    int? source,
    int? guide,
    int? importedAt,
    int? programCount,
    Value<int?> firstStart = const Value.absent(),
    Value<int?> lastEnd = const Value.absent(),
  }) => GuideImportRow(
    source: source ?? this.source,
    guide: guide ?? this.guide,
    importedAt: importedAt ?? this.importedAt,
    programCount: programCount ?? this.programCount,
    firstStart: firstStart.present ? firstStart.value : this.firstStart,
    lastEnd: lastEnd.present ? lastEnd.value : this.lastEnd,
  );
  GuideImportRow copyWithCompanion(GuideImportsCompanion data) {
    return GuideImportRow(
      source: data.source.present ? data.source.value : this.source,
      guide: data.guide.present ? data.guide.value : this.guide,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
      programCount: data.programCount.present
          ? data.programCount.value
          : this.programCount,
      firstStart: data.firstStart.present
          ? data.firstStart.value
          : this.firstStart,
      lastEnd: data.lastEnd.present ? data.lastEnd.value : this.lastEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuideImportRow(')
          ..write('source: $source, ')
          ..write('guide: $guide, ')
          ..write('importedAt: $importedAt, ')
          ..write('programCount: $programCount, ')
          ..write('firstStart: $firstStart, ')
          ..write('lastEnd: $lastEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(source, guide, importedAt, programCount, firstStart, lastEnd);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuideImportRow &&
          other.source == this.source &&
          other.guide == this.guide &&
          other.importedAt == this.importedAt &&
          other.programCount == this.programCount &&
          other.firstStart == this.firstStart &&
          other.lastEnd == this.lastEnd);
}

class GuideImportsCompanion extends UpdateCompanion<GuideImportRow> {
  final Value<int> source;
  final Value<int> guide;
  final Value<int> importedAt;
  final Value<int> programCount;
  final Value<int?> firstStart;
  final Value<int?> lastEnd;
  const GuideImportsCompanion({
    this.source = const Value.absent(),
    this.guide = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.programCount = const Value.absent(),
    this.firstStart = const Value.absent(),
    this.lastEnd = const Value.absent(),
  });
  GuideImportsCompanion.insert({
    this.source = const Value.absent(),
    required int guide,
    required int importedAt,
    required int programCount,
    this.firstStart = const Value.absent(),
    this.lastEnd = const Value.absent(),
  }) : guide = Value(guide),
       importedAt = Value(importedAt),
       programCount = Value(programCount);
  static Insertable<GuideImportRow> custom({
    Expression<int>? source,
    Expression<int>? guide,
    Expression<int>? importedAt,
    Expression<int>? programCount,
    Expression<int>? firstStart,
    Expression<int>? lastEnd,
  }) {
    return RawValuesInsertable({
      if (source != null) 'source': source,
      if (guide != null) 'guide': guide,
      if (importedAt != null) 'imported_at': importedAt,
      if (programCount != null) 'program_count': programCount,
      if (firstStart != null) 'first_start': firstStart,
      if (lastEnd != null) 'last_end': lastEnd,
    });
  }

  GuideImportsCompanion copyWith({
    Value<int>? source,
    Value<int>? guide,
    Value<int>? importedAt,
    Value<int>? programCount,
    Value<int?>? firstStart,
    Value<int?>? lastEnd,
  }) {
    return GuideImportsCompanion(
      source: source ?? this.source,
      guide: guide ?? this.guide,
      importedAt: importedAt ?? this.importedAt,
      programCount: programCount ?? this.programCount,
      firstStart: firstStart ?? this.firstStart,
      lastEnd: lastEnd ?? this.lastEnd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (source.present) {
      map['source'] = Variable<int>(source.value);
    }
    if (guide.present) {
      map['guide'] = Variable<int>(guide.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<int>(importedAt.value);
    }
    if (programCount.present) {
      map['program_count'] = Variable<int>(programCount.value);
    }
    if (firstStart.present) {
      map['first_start'] = Variable<int>(firstStart.value);
    }
    if (lastEnd.present) {
      map['last_end'] = Variable<int>(lastEnd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GuideImportsCompanion(')
          ..write('source: $source, ')
          ..write('guide: $guide, ')
          ..write('importedAt: $importedAt, ')
          ..write('programCount: $programCount, ')
          ..write('firstStart: $firstStart, ')
          ..write('lastEnd: $lastEnd')
          ..write(')'))
        .toString();
  }
}

class $SortedChannelsTable extends SortedChannels
    with TableInfo<$SortedChannelsTable, SortedChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SortedChannelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<int> source = GeneratedColumn<int>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subgroupMeta = const VerificationMeta(
    'subgroup',
  );
  @override
  late final GeneratedColumn<String> subgroup = GeneratedColumn<String>(
    'subgroup',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionsMeta = const VerificationMeta(
    'versions',
  );
  @override
  late final GeneratedColumn<String> versions = GeneratedColumn<String>(
    'versions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdsMeta = const VerificationMeta(
    'categoryIds',
  );
  @override
  late final GeneratedColumn<String> categoryIds = GeneratedColumn<String>(
    'category_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guideIdsMeta = const VerificationMeta(
    'guideIds',
  );
  @override
  late final GeneratedColumn<String> guideIds = GeneratedColumn<String>(
    'guide_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tntNumberMeta = const VerificationMeta(
    'tntNumber',
  );
  @override
  late final GeneratedColumn<int> tntNumber = GeneratedColumn<int>(
    'tnt_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _providerNumberMeta = const VerificationMeta(
    'providerNumber',
  );
  @override
  late final GeneratedColumn<int> providerNumber = GeneratedColumn<int>(
    'provider_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logoMeta = const VerificationMeta('logo');
  @override
  late final GeneratedColumn<String> logo = GeneratedColumn<String>(
    'logo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventTitleMeta = const VerificationMeta(
    'eventTitle',
  );
  @override
  late final GeneratedColumn<String> eventTitle = GeneratedColumn<String>(
    'event_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventCompetitionMeta = const VerificationMeta(
    'eventCompetition',
  );
  @override
  late final GeneratedColumn<String> eventCompetition = GeneratedColumn<String>(
    'event_competition',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventStartMeta = const VerificationMeta(
    'eventStart',
  );
  @override
  late final GeneratedColumn<int> eventStart = GeneratedColumn<int>(
    'event_start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventEndMeta = const VerificationMeta(
    'eventEnd',
  );
  @override
  late final GeneratedColumn<int> eventEnd = GeneratedColumn<int>(
    'event_end',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caribbeanFeedMeta = const VerificationMeta(
    'caribbeanFeed',
  );
  @override
  late final GeneratedColumn<bool> caribbeanFeed = GeneratedColumn<bool>(
    'caribbean_feed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("caribbean_feed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    source,
    position,
    name,
    country,
    genre,
    brand,
    subgroup,
    versions,
    categoryIds,
    guideIds,
    tntNumber,
    providerNumber,
    logo,
    eventTitle,
    eventCompetition,
    eventStart,
    eventEnd,
    caribbeanFeed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sorted_channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<SortedChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    } else if (isInserting) {
      context.missing(_genreMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('subgroup')) {
      context.handle(
        _subgroupMeta,
        subgroup.isAcceptableOrUnknown(data['subgroup']!, _subgroupMeta),
      );
    }
    if (data.containsKey('versions')) {
      context.handle(
        _versionsMeta,
        versions.isAcceptableOrUnknown(data['versions']!, _versionsMeta),
      );
    } else if (isInserting) {
      context.missing(_versionsMeta);
    }
    if (data.containsKey('category_ids')) {
      context.handle(
        _categoryIdsMeta,
        categoryIds.isAcceptableOrUnknown(
          data['category_ids']!,
          _categoryIdsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryIdsMeta);
    }
    if (data.containsKey('guide_ids')) {
      context.handle(
        _guideIdsMeta,
        guideIds.isAcceptableOrUnknown(data['guide_ids']!, _guideIdsMeta),
      );
    } else if (isInserting) {
      context.missing(_guideIdsMeta);
    }
    if (data.containsKey('tnt_number')) {
      context.handle(
        _tntNumberMeta,
        tntNumber.isAcceptableOrUnknown(data['tnt_number']!, _tntNumberMeta),
      );
    }
    if (data.containsKey('provider_number')) {
      context.handle(
        _providerNumberMeta,
        providerNumber.isAcceptableOrUnknown(
          data['provider_number']!,
          _providerNumberMeta,
        ),
      );
    }
    if (data.containsKey('logo')) {
      context.handle(
        _logoMeta,
        logo.isAcceptableOrUnknown(data['logo']!, _logoMeta),
      );
    }
    if (data.containsKey('event_title')) {
      context.handle(
        _eventTitleMeta,
        eventTitle.isAcceptableOrUnknown(data['event_title']!, _eventTitleMeta),
      );
    }
    if (data.containsKey('event_competition')) {
      context.handle(
        _eventCompetitionMeta,
        eventCompetition.isAcceptableOrUnknown(
          data['event_competition']!,
          _eventCompetitionMeta,
        ),
      );
    }
    if (data.containsKey('event_start')) {
      context.handle(
        _eventStartMeta,
        eventStart.isAcceptableOrUnknown(data['event_start']!, _eventStartMeta),
      );
    }
    if (data.containsKey('event_end')) {
      context.handle(
        _eventEndMeta,
        eventEnd.isAcceptableOrUnknown(data['event_end']!, _eventEndMeta),
      );
    }
    if (data.containsKey('caribbean_feed')) {
      context.handle(
        _caribbeanFeedMeta,
        caribbeanFeed.isAcceptableOrUnknown(
          data['caribbean_feed']!,
          _caribbeanFeedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_caribbeanFeedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {source, position};
  @override
  SortedChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SortedChannelRow(
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      subgroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subgroup'],
      ),
      versions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}versions'],
      )!,
      categoryIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_ids'],
      )!,
      guideIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guide_ids'],
      )!,
      tntNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tnt_number'],
      ),
      providerNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}provider_number'],
      ),
      logo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo'],
      ),
      eventTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_title'],
      ),
      eventCompetition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_competition'],
      ),
      eventStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_start'],
      ),
      eventEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}event_end'],
      ),
      caribbeanFeed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}caribbean_feed'],
      )!,
    );
  }

  @override
  $SortedChannelsTable createAlias(String alias) {
    return $SortedChannelsTable(attachedDatabase, alias);
  }
}

class SortedChannelRow extends DataClass
    implements Insertable<SortedChannelRow> {
  /// The source the channel belongs to: its key in [Sources].
  final int source;

  /// Its rank in the provider's order.
  final int position;

  /// The clean name.
  final String name;

  /// The country or region.
  final String country;

  /// Its `ChannelGenre`, by name.
  final String genre;

  /// A subgroup that is a brand, as it is written.
  final String? brand;

  /// A subgroup that the screens name: its `SubgroupName`, by name.
  final String? subgroup;

  /// The versions, the one to play first at the head, one per line: the
  /// provider's stream, its `ChannelQuality` by name, and `backup` for a
  /// backup, separated by spaces.
  final String versions;

  /// The provider's categories where the channel appears, one per line.
  final String categoryIds;

  /// The identifiers of the channel in the TV guide, one per line.
  final String guideIds;

  /// Number on French digital terrestrial television (TNT).
  final int? tntNumber;

  /// The provider's channel number.
  final int? providerNumber;

  /// The logo.
  final String? logo;

  /// The title of the match or show that the channel announces.
  final String? eventTitle;

  /// Its competition.
  final String? eventCompetition;

  /// When it starts, in seconds since 1970, UTC.
  final int? eventStart;

  /// When it is expected to end, in seconds since 1970, UTC.
  final int? eventEnd;

  /// Whether it is the feed of a French channel for the French West Indies.
  final bool caribbeanFeed;
  const SortedChannelRow({
    required this.source,
    required this.position,
    required this.name,
    required this.country,
    required this.genre,
    this.brand,
    this.subgroup,
    required this.versions,
    required this.categoryIds,
    required this.guideIds,
    this.tntNumber,
    this.providerNumber,
    this.logo,
    this.eventTitle,
    this.eventCompetition,
    this.eventStart,
    this.eventEnd,
    required this.caribbeanFeed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source'] = Variable<int>(source);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['country'] = Variable<String>(country);
    map['genre'] = Variable<String>(genre);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || subgroup != null) {
      map['subgroup'] = Variable<String>(subgroup);
    }
    map['versions'] = Variable<String>(versions);
    map['category_ids'] = Variable<String>(categoryIds);
    map['guide_ids'] = Variable<String>(guideIds);
    if (!nullToAbsent || tntNumber != null) {
      map['tnt_number'] = Variable<int>(tntNumber);
    }
    if (!nullToAbsent || providerNumber != null) {
      map['provider_number'] = Variable<int>(providerNumber);
    }
    if (!nullToAbsent || logo != null) {
      map['logo'] = Variable<String>(logo);
    }
    if (!nullToAbsent || eventTitle != null) {
      map['event_title'] = Variable<String>(eventTitle);
    }
    if (!nullToAbsent || eventCompetition != null) {
      map['event_competition'] = Variable<String>(eventCompetition);
    }
    if (!nullToAbsent || eventStart != null) {
      map['event_start'] = Variable<int>(eventStart);
    }
    if (!nullToAbsent || eventEnd != null) {
      map['event_end'] = Variable<int>(eventEnd);
    }
    map['caribbean_feed'] = Variable<bool>(caribbeanFeed);
    return map;
  }

  SortedChannelsCompanion toCompanion(bool nullToAbsent) {
    return SortedChannelsCompanion(
      source: Value(source),
      position: Value(position),
      name: Value(name),
      country: Value(country),
      genre: Value(genre),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      subgroup: subgroup == null && nullToAbsent
          ? const Value.absent()
          : Value(subgroup),
      versions: Value(versions),
      categoryIds: Value(categoryIds),
      guideIds: Value(guideIds),
      tntNumber: tntNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(tntNumber),
      providerNumber: providerNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(providerNumber),
      logo: logo == null && nullToAbsent ? const Value.absent() : Value(logo),
      eventTitle: eventTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(eventTitle),
      eventCompetition: eventCompetition == null && nullToAbsent
          ? const Value.absent()
          : Value(eventCompetition),
      eventStart: eventStart == null && nullToAbsent
          ? const Value.absent()
          : Value(eventStart),
      eventEnd: eventEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(eventEnd),
      caribbeanFeed: Value(caribbeanFeed),
    );
  }

  factory SortedChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SortedChannelRow(
      source: serializer.fromJson<int>(json['source']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      country: serializer.fromJson<String>(json['country']),
      genre: serializer.fromJson<String>(json['genre']),
      brand: serializer.fromJson<String?>(json['brand']),
      subgroup: serializer.fromJson<String?>(json['subgroup']),
      versions: serializer.fromJson<String>(json['versions']),
      categoryIds: serializer.fromJson<String>(json['categoryIds']),
      guideIds: serializer.fromJson<String>(json['guideIds']),
      tntNumber: serializer.fromJson<int?>(json['tntNumber']),
      providerNumber: serializer.fromJson<int?>(json['providerNumber']),
      logo: serializer.fromJson<String?>(json['logo']),
      eventTitle: serializer.fromJson<String?>(json['eventTitle']),
      eventCompetition: serializer.fromJson<String?>(json['eventCompetition']),
      eventStart: serializer.fromJson<int?>(json['eventStart']),
      eventEnd: serializer.fromJson<int?>(json['eventEnd']),
      caribbeanFeed: serializer.fromJson<bool>(json['caribbeanFeed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source': serializer.toJson<int>(source),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'country': serializer.toJson<String>(country),
      'genre': serializer.toJson<String>(genre),
      'brand': serializer.toJson<String?>(brand),
      'subgroup': serializer.toJson<String?>(subgroup),
      'versions': serializer.toJson<String>(versions),
      'categoryIds': serializer.toJson<String>(categoryIds),
      'guideIds': serializer.toJson<String>(guideIds),
      'tntNumber': serializer.toJson<int?>(tntNumber),
      'providerNumber': serializer.toJson<int?>(providerNumber),
      'logo': serializer.toJson<String?>(logo),
      'eventTitle': serializer.toJson<String?>(eventTitle),
      'eventCompetition': serializer.toJson<String?>(eventCompetition),
      'eventStart': serializer.toJson<int?>(eventStart),
      'eventEnd': serializer.toJson<int?>(eventEnd),
      'caribbeanFeed': serializer.toJson<bool>(caribbeanFeed),
    };
  }

  SortedChannelRow copyWith({
    int? source,
    int? position,
    String? name,
    String? country,
    String? genre,
    Value<String?> brand = const Value.absent(),
    Value<String?> subgroup = const Value.absent(),
    String? versions,
    String? categoryIds,
    String? guideIds,
    Value<int?> tntNumber = const Value.absent(),
    Value<int?> providerNumber = const Value.absent(),
    Value<String?> logo = const Value.absent(),
    Value<String?> eventTitle = const Value.absent(),
    Value<String?> eventCompetition = const Value.absent(),
    Value<int?> eventStart = const Value.absent(),
    Value<int?> eventEnd = const Value.absent(),
    bool? caribbeanFeed,
  }) => SortedChannelRow(
    source: source ?? this.source,
    position: position ?? this.position,
    name: name ?? this.name,
    country: country ?? this.country,
    genre: genre ?? this.genre,
    brand: brand.present ? brand.value : this.brand,
    subgroup: subgroup.present ? subgroup.value : this.subgroup,
    versions: versions ?? this.versions,
    categoryIds: categoryIds ?? this.categoryIds,
    guideIds: guideIds ?? this.guideIds,
    tntNumber: tntNumber.present ? tntNumber.value : this.tntNumber,
    providerNumber: providerNumber.present
        ? providerNumber.value
        : this.providerNumber,
    logo: logo.present ? logo.value : this.logo,
    eventTitle: eventTitle.present ? eventTitle.value : this.eventTitle,
    eventCompetition: eventCompetition.present
        ? eventCompetition.value
        : this.eventCompetition,
    eventStart: eventStart.present ? eventStart.value : this.eventStart,
    eventEnd: eventEnd.present ? eventEnd.value : this.eventEnd,
    caribbeanFeed: caribbeanFeed ?? this.caribbeanFeed,
  );
  SortedChannelRow copyWithCompanion(SortedChannelsCompanion data) {
    return SortedChannelRow(
      source: data.source.present ? data.source.value : this.source,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      country: data.country.present ? data.country.value : this.country,
      genre: data.genre.present ? data.genre.value : this.genre,
      brand: data.brand.present ? data.brand.value : this.brand,
      subgroup: data.subgroup.present ? data.subgroup.value : this.subgroup,
      versions: data.versions.present ? data.versions.value : this.versions,
      categoryIds: data.categoryIds.present
          ? data.categoryIds.value
          : this.categoryIds,
      guideIds: data.guideIds.present ? data.guideIds.value : this.guideIds,
      tntNumber: data.tntNumber.present ? data.tntNumber.value : this.tntNumber,
      providerNumber: data.providerNumber.present
          ? data.providerNumber.value
          : this.providerNumber,
      logo: data.logo.present ? data.logo.value : this.logo,
      eventTitle: data.eventTitle.present
          ? data.eventTitle.value
          : this.eventTitle,
      eventCompetition: data.eventCompetition.present
          ? data.eventCompetition.value
          : this.eventCompetition,
      eventStart: data.eventStart.present
          ? data.eventStart.value
          : this.eventStart,
      eventEnd: data.eventEnd.present ? data.eventEnd.value : this.eventEnd,
      caribbeanFeed: data.caribbeanFeed.present
          ? data.caribbeanFeed.value
          : this.caribbeanFeed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SortedChannelRow(')
          ..write('source: $source, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('country: $country, ')
          ..write('genre: $genre, ')
          ..write('brand: $brand, ')
          ..write('subgroup: $subgroup, ')
          ..write('versions: $versions, ')
          ..write('categoryIds: $categoryIds, ')
          ..write('guideIds: $guideIds, ')
          ..write('tntNumber: $tntNumber, ')
          ..write('providerNumber: $providerNumber, ')
          ..write('logo: $logo, ')
          ..write('eventTitle: $eventTitle, ')
          ..write('eventCompetition: $eventCompetition, ')
          ..write('eventStart: $eventStart, ')
          ..write('eventEnd: $eventEnd, ')
          ..write('caribbeanFeed: $caribbeanFeed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    source,
    position,
    name,
    country,
    genre,
    brand,
    subgroup,
    versions,
    categoryIds,
    guideIds,
    tntNumber,
    providerNumber,
    logo,
    eventTitle,
    eventCompetition,
    eventStart,
    eventEnd,
    caribbeanFeed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SortedChannelRow &&
          other.source == this.source &&
          other.position == this.position &&
          other.name == this.name &&
          other.country == this.country &&
          other.genre == this.genre &&
          other.brand == this.brand &&
          other.subgroup == this.subgroup &&
          other.versions == this.versions &&
          other.categoryIds == this.categoryIds &&
          other.guideIds == this.guideIds &&
          other.tntNumber == this.tntNumber &&
          other.providerNumber == this.providerNumber &&
          other.logo == this.logo &&
          other.eventTitle == this.eventTitle &&
          other.eventCompetition == this.eventCompetition &&
          other.eventStart == this.eventStart &&
          other.eventEnd == this.eventEnd &&
          other.caribbeanFeed == this.caribbeanFeed);
}

class SortedChannelsCompanion extends UpdateCompanion<SortedChannelRow> {
  final Value<int> source;
  final Value<int> position;
  final Value<String> name;
  final Value<String> country;
  final Value<String> genre;
  final Value<String?> brand;
  final Value<String?> subgroup;
  final Value<String> versions;
  final Value<String> categoryIds;
  final Value<String> guideIds;
  final Value<int?> tntNumber;
  final Value<int?> providerNumber;
  final Value<String?> logo;
  final Value<String?> eventTitle;
  final Value<String?> eventCompetition;
  final Value<int?> eventStart;
  final Value<int?> eventEnd;
  final Value<bool> caribbeanFeed;
  final Value<int> rowid;
  const SortedChannelsCompanion({
    this.source = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.country = const Value.absent(),
    this.genre = const Value.absent(),
    this.brand = const Value.absent(),
    this.subgroup = const Value.absent(),
    this.versions = const Value.absent(),
    this.categoryIds = const Value.absent(),
    this.guideIds = const Value.absent(),
    this.tntNumber = const Value.absent(),
    this.providerNumber = const Value.absent(),
    this.logo = const Value.absent(),
    this.eventTitle = const Value.absent(),
    this.eventCompetition = const Value.absent(),
    this.eventStart = const Value.absent(),
    this.eventEnd = const Value.absent(),
    this.caribbeanFeed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SortedChannelsCompanion.insert({
    required int source,
    required int position,
    required String name,
    required String country,
    required String genre,
    this.brand = const Value.absent(),
    this.subgroup = const Value.absent(),
    required String versions,
    required String categoryIds,
    required String guideIds,
    this.tntNumber = const Value.absent(),
    this.providerNumber = const Value.absent(),
    this.logo = const Value.absent(),
    this.eventTitle = const Value.absent(),
    this.eventCompetition = const Value.absent(),
    this.eventStart = const Value.absent(),
    this.eventEnd = const Value.absent(),
    required bool caribbeanFeed,
    this.rowid = const Value.absent(),
  }) : source = Value(source),
       position = Value(position),
       name = Value(name),
       country = Value(country),
       genre = Value(genre),
       versions = Value(versions),
       categoryIds = Value(categoryIds),
       guideIds = Value(guideIds),
       caribbeanFeed = Value(caribbeanFeed);
  static Insertable<SortedChannelRow> custom({
    Expression<int>? source,
    Expression<int>? position,
    Expression<String>? name,
    Expression<String>? country,
    Expression<String>? genre,
    Expression<String>? brand,
    Expression<String>? subgroup,
    Expression<String>? versions,
    Expression<String>? categoryIds,
    Expression<String>? guideIds,
    Expression<int>? tntNumber,
    Expression<int>? providerNumber,
    Expression<String>? logo,
    Expression<String>? eventTitle,
    Expression<String>? eventCompetition,
    Expression<int>? eventStart,
    Expression<int>? eventEnd,
    Expression<bool>? caribbeanFeed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (source != null) 'source': source,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (country != null) 'country': country,
      if (genre != null) 'genre': genre,
      if (brand != null) 'brand': brand,
      if (subgroup != null) 'subgroup': subgroup,
      if (versions != null) 'versions': versions,
      if (categoryIds != null) 'category_ids': categoryIds,
      if (guideIds != null) 'guide_ids': guideIds,
      if (tntNumber != null) 'tnt_number': tntNumber,
      if (providerNumber != null) 'provider_number': providerNumber,
      if (logo != null) 'logo': logo,
      if (eventTitle != null) 'event_title': eventTitle,
      if (eventCompetition != null) 'event_competition': eventCompetition,
      if (eventStart != null) 'event_start': eventStart,
      if (eventEnd != null) 'event_end': eventEnd,
      if (caribbeanFeed != null) 'caribbean_feed': caribbeanFeed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SortedChannelsCompanion copyWith({
    Value<int>? source,
    Value<int>? position,
    Value<String>? name,
    Value<String>? country,
    Value<String>? genre,
    Value<String?>? brand,
    Value<String?>? subgroup,
    Value<String>? versions,
    Value<String>? categoryIds,
    Value<String>? guideIds,
    Value<int?>? tntNumber,
    Value<int?>? providerNumber,
    Value<String?>? logo,
    Value<String?>? eventTitle,
    Value<String?>? eventCompetition,
    Value<int?>? eventStart,
    Value<int?>? eventEnd,
    Value<bool>? caribbeanFeed,
    Value<int>? rowid,
  }) {
    return SortedChannelsCompanion(
      source: source ?? this.source,
      position: position ?? this.position,
      name: name ?? this.name,
      country: country ?? this.country,
      genre: genre ?? this.genre,
      brand: brand ?? this.brand,
      subgroup: subgroup ?? this.subgroup,
      versions: versions ?? this.versions,
      categoryIds: categoryIds ?? this.categoryIds,
      guideIds: guideIds ?? this.guideIds,
      tntNumber: tntNumber ?? this.tntNumber,
      providerNumber: providerNumber ?? this.providerNumber,
      logo: logo ?? this.logo,
      eventTitle: eventTitle ?? this.eventTitle,
      eventCompetition: eventCompetition ?? this.eventCompetition,
      eventStart: eventStart ?? this.eventStart,
      eventEnd: eventEnd ?? this.eventEnd,
      caribbeanFeed: caribbeanFeed ?? this.caribbeanFeed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (source.present) {
      map['source'] = Variable<int>(source.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (subgroup.present) {
      map['subgroup'] = Variable<String>(subgroup.value);
    }
    if (versions.present) {
      map['versions'] = Variable<String>(versions.value);
    }
    if (categoryIds.present) {
      map['category_ids'] = Variable<String>(categoryIds.value);
    }
    if (guideIds.present) {
      map['guide_ids'] = Variable<String>(guideIds.value);
    }
    if (tntNumber.present) {
      map['tnt_number'] = Variable<int>(tntNumber.value);
    }
    if (providerNumber.present) {
      map['provider_number'] = Variable<int>(providerNumber.value);
    }
    if (logo.present) {
      map['logo'] = Variable<String>(logo.value);
    }
    if (eventTitle.present) {
      map['event_title'] = Variable<String>(eventTitle.value);
    }
    if (eventCompetition.present) {
      map['event_competition'] = Variable<String>(eventCompetition.value);
    }
    if (eventStart.present) {
      map['event_start'] = Variable<int>(eventStart.value);
    }
    if (eventEnd.present) {
      map['event_end'] = Variable<int>(eventEnd.value);
    }
    if (caribbeanFeed.present) {
      map['caribbean_feed'] = Variable<bool>(caribbeanFeed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SortedChannelsCompanion(')
          ..write('source: $source, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('country: $country, ')
          ..write('genre: $genre, ')
          ..write('brand: $brand, ')
          ..write('subgroup: $subgroup, ')
          ..write('versions: $versions, ')
          ..write('categoryIds: $categoryIds, ')
          ..write('guideIds: $guideIds, ')
          ..write('tntNumber: $tntNumber, ')
          ..write('providerNumber: $providerNumber, ')
          ..write('logo: $logo, ')
          ..write('eventTitle: $eventTitle, ')
          ..write('eventCompetition: $eventCompetition, ')
          ..write('eventStart: $eventStart, ')
          ..write('eventEnd: $eventEnd, ')
          ..write('caribbeanFeed: $caribbeanFeed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChannelSortingsTable extends ChannelSortings
    with TableInfo<$ChannelSortingsTable, ChannelSortingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelSortingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<int> source = GeneratedColumn<int>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortedAtMeta = const VerificationMeta(
    'sortedAt',
  );
  @override
  late final GeneratedColumn<int> sortedAt = GeneratedColumn<int>(
    'sorted_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entriesMeta = const VerificationMeta(
    'entries',
  );
  @override
  late final GeneratedColumn<int> entries = GeneratedColumn<int>(
    'entries',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriesMeta = const VerificationMeta(
    'categories',
  );
  @override
  late final GeneratedColumn<int> categories = GeneratedColumn<int>(
    'categories',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _separatorsMeta = const VerificationMeta(
    'separators',
  );
  @override
  late final GeneratedColumn<int> separators = GeneratedColumn<int>(
    'separators',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _junkMeta = const VerificationMeta('junk');
  @override
  late final GeneratedColumn<int> junk = GeneratedColumn<int>(
    'junk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typosMeta = const VerificationMeta('typos');
  @override
  late final GeneratedColumn<int> typos = GeneratedColumn<int>(
    'typos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examplesMeta = const VerificationMeta(
    'examples',
  );
  @override
  late final GeneratedColumn<String> examples = GeneratedColumn<String>(
    'examples',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    source,
    sortedAt,
    entries,
    categories,
    separators,
    junk,
    typos,
    examples,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channel_sortings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChannelSortingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('sorted_at')) {
      context.handle(
        _sortedAtMeta,
        sortedAt.isAcceptableOrUnknown(data['sorted_at']!, _sortedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_sortedAtMeta);
    }
    if (data.containsKey('entries')) {
      context.handle(
        _entriesMeta,
        entries.isAcceptableOrUnknown(data['entries']!, _entriesMeta),
      );
    } else if (isInserting) {
      context.missing(_entriesMeta);
    }
    if (data.containsKey('categories')) {
      context.handle(
        _categoriesMeta,
        categories.isAcceptableOrUnknown(data['categories']!, _categoriesMeta),
      );
    } else if (isInserting) {
      context.missing(_categoriesMeta);
    }
    if (data.containsKey('separators')) {
      context.handle(
        _separatorsMeta,
        separators.isAcceptableOrUnknown(data['separators']!, _separatorsMeta),
      );
    } else if (isInserting) {
      context.missing(_separatorsMeta);
    }
    if (data.containsKey('junk')) {
      context.handle(
        _junkMeta,
        junk.isAcceptableOrUnknown(data['junk']!, _junkMeta),
      );
    } else if (isInserting) {
      context.missing(_junkMeta);
    }
    if (data.containsKey('typos')) {
      context.handle(
        _typosMeta,
        typos.isAcceptableOrUnknown(data['typos']!, _typosMeta),
      );
    } else if (isInserting) {
      context.missing(_typosMeta);
    }
    if (data.containsKey('examples')) {
      context.handle(
        _examplesMeta,
        examples.isAcceptableOrUnknown(data['examples']!, _examplesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {source};
  @override
  ChannelSortingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelSortingRow(
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source'],
      )!,
      sortedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sorted_at'],
      )!,
      entries: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entries'],
      )!,
      categories: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categories'],
      )!,
      separators: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}separators'],
      )!,
      junk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}junk'],
      )!,
      typos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}typos'],
      )!,
      examples: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}examples'],
      ),
    );
  }

  @override
  $ChannelSortingsTable createAlias(String alias) {
    return $ChannelSortingsTable(attachedDatabase, alias);
  }
}

class ChannelSortingRow extends DataClass
    implements Insertable<ChannelSortingRow> {
  /// The source sorted: its key in [Sources].
  final int source;

  /// When, in seconds since 1970, UTC.
  final int sortedAt;

  /// The provider's entries.
  final int entries;

  /// The provider's categories that hold entries.
  final int categories;

  /// Decorations listed as channels, left out.
  final int separators;

  /// Entries that are not channels, left out.
  final int junk;

  /// Channels whose names differed by a typo, gathered.
  final int typos;

  /// Examples of what it did, in JSON: for each, its kind, the entries of
  /// the provider shown (category, name, left out) and the positions of
  /// the channels they became. Null when sorted before version 5.
  final String? examples;
  const ChannelSortingRow({
    required this.source,
    required this.sortedAt,
    required this.entries,
    required this.categories,
    required this.separators,
    required this.junk,
    required this.typos,
    this.examples,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source'] = Variable<int>(source);
    map['sorted_at'] = Variable<int>(sortedAt);
    map['entries'] = Variable<int>(entries);
    map['categories'] = Variable<int>(categories);
    map['separators'] = Variable<int>(separators);
    map['junk'] = Variable<int>(junk);
    map['typos'] = Variable<int>(typos);
    if (!nullToAbsent || examples != null) {
      map['examples'] = Variable<String>(examples);
    }
    return map;
  }

  ChannelSortingsCompanion toCompanion(bool nullToAbsent) {
    return ChannelSortingsCompanion(
      source: Value(source),
      sortedAt: Value(sortedAt),
      entries: Value(entries),
      categories: Value(categories),
      separators: Value(separators),
      junk: Value(junk),
      typos: Value(typos),
      examples: examples == null && nullToAbsent
          ? const Value.absent()
          : Value(examples),
    );
  }

  factory ChannelSortingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelSortingRow(
      source: serializer.fromJson<int>(json['source']),
      sortedAt: serializer.fromJson<int>(json['sortedAt']),
      entries: serializer.fromJson<int>(json['entries']),
      categories: serializer.fromJson<int>(json['categories']),
      separators: serializer.fromJson<int>(json['separators']),
      junk: serializer.fromJson<int>(json['junk']),
      typos: serializer.fromJson<int>(json['typos']),
      examples: serializer.fromJson<String?>(json['examples']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source': serializer.toJson<int>(source),
      'sortedAt': serializer.toJson<int>(sortedAt),
      'entries': serializer.toJson<int>(entries),
      'categories': serializer.toJson<int>(categories),
      'separators': serializer.toJson<int>(separators),
      'junk': serializer.toJson<int>(junk),
      'typos': serializer.toJson<int>(typos),
      'examples': serializer.toJson<String?>(examples),
    };
  }

  ChannelSortingRow copyWith({
    int? source,
    int? sortedAt,
    int? entries,
    int? categories,
    int? separators,
    int? junk,
    int? typos,
    Value<String?> examples = const Value.absent(),
  }) => ChannelSortingRow(
    source: source ?? this.source,
    sortedAt: sortedAt ?? this.sortedAt,
    entries: entries ?? this.entries,
    categories: categories ?? this.categories,
    separators: separators ?? this.separators,
    junk: junk ?? this.junk,
    typos: typos ?? this.typos,
    examples: examples.present ? examples.value : this.examples,
  );
  ChannelSortingRow copyWithCompanion(ChannelSortingsCompanion data) {
    return ChannelSortingRow(
      source: data.source.present ? data.source.value : this.source,
      sortedAt: data.sortedAt.present ? data.sortedAt.value : this.sortedAt,
      entries: data.entries.present ? data.entries.value : this.entries,
      categories: data.categories.present
          ? data.categories.value
          : this.categories,
      separators: data.separators.present
          ? data.separators.value
          : this.separators,
      junk: data.junk.present ? data.junk.value : this.junk,
      typos: data.typos.present ? data.typos.value : this.typos,
      examples: data.examples.present ? data.examples.value : this.examples,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChannelSortingRow(')
          ..write('source: $source, ')
          ..write('sortedAt: $sortedAt, ')
          ..write('entries: $entries, ')
          ..write('categories: $categories, ')
          ..write('separators: $separators, ')
          ..write('junk: $junk, ')
          ..write('typos: $typos, ')
          ..write('examples: $examples')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    source,
    sortedAt,
    entries,
    categories,
    separators,
    junk,
    typos,
    examples,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChannelSortingRow &&
          other.source == this.source &&
          other.sortedAt == this.sortedAt &&
          other.entries == this.entries &&
          other.categories == this.categories &&
          other.separators == this.separators &&
          other.junk == this.junk &&
          other.typos == this.typos &&
          other.examples == this.examples);
}

class ChannelSortingsCompanion extends UpdateCompanion<ChannelSortingRow> {
  final Value<int> source;
  final Value<int> sortedAt;
  final Value<int> entries;
  final Value<int> categories;
  final Value<int> separators;
  final Value<int> junk;
  final Value<int> typos;
  final Value<String?> examples;
  const ChannelSortingsCompanion({
    this.source = const Value.absent(),
    this.sortedAt = const Value.absent(),
    this.entries = const Value.absent(),
    this.categories = const Value.absent(),
    this.separators = const Value.absent(),
    this.junk = const Value.absent(),
    this.typos = const Value.absent(),
    this.examples = const Value.absent(),
  });
  ChannelSortingsCompanion.insert({
    this.source = const Value.absent(),
    required int sortedAt,
    required int entries,
    required int categories,
    required int separators,
    required int junk,
    required int typos,
    this.examples = const Value.absent(),
  }) : sortedAt = Value(sortedAt),
       entries = Value(entries),
       categories = Value(categories),
       separators = Value(separators),
       junk = Value(junk),
       typos = Value(typos);
  static Insertable<ChannelSortingRow> custom({
    Expression<int>? source,
    Expression<int>? sortedAt,
    Expression<int>? entries,
    Expression<int>? categories,
    Expression<int>? separators,
    Expression<int>? junk,
    Expression<int>? typos,
    Expression<String>? examples,
  }) {
    return RawValuesInsertable({
      if (source != null) 'source': source,
      if (sortedAt != null) 'sorted_at': sortedAt,
      if (entries != null) 'entries': entries,
      if (categories != null) 'categories': categories,
      if (separators != null) 'separators': separators,
      if (junk != null) 'junk': junk,
      if (typos != null) 'typos': typos,
      if (examples != null) 'examples': examples,
    });
  }

  ChannelSortingsCompanion copyWith({
    Value<int>? source,
    Value<int>? sortedAt,
    Value<int>? entries,
    Value<int>? categories,
    Value<int>? separators,
    Value<int>? junk,
    Value<int>? typos,
    Value<String?>? examples,
  }) {
    return ChannelSortingsCompanion(
      source: source ?? this.source,
      sortedAt: sortedAt ?? this.sortedAt,
      entries: entries ?? this.entries,
      categories: categories ?? this.categories,
      separators: separators ?? this.separators,
      junk: junk ?? this.junk,
      typos: typos ?? this.typos,
      examples: examples ?? this.examples,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (source.present) {
      map['source'] = Variable<int>(source.value);
    }
    if (sortedAt.present) {
      map['sorted_at'] = Variable<int>(sortedAt.value);
    }
    if (entries.present) {
      map['entries'] = Variable<int>(entries.value);
    }
    if (categories.present) {
      map['categories'] = Variable<int>(categories.value);
    }
    if (separators.present) {
      map['separators'] = Variable<int>(separators.value);
    }
    if (junk.present) {
      map['junk'] = Variable<int>(junk.value);
    }
    if (typos.present) {
      map['typos'] = Variable<int>(typos.value);
    }
    if (examples.present) {
      map['examples'] = Variable<String>(examples.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelSortingsCompanion(')
          ..write('source: $source, ')
          ..write('sortedAt: $sortedAt, ')
          ..write('entries: $entries, ')
          ..write('categories: $categories, ')
          ..write('separators: $separators, ')
          ..write('junk: $junk, ')
          ..write('typos: $typos, ')
          ..write('examples: $examples')
          ..write(')'))
        .toString();
  }
}

class $PictureFilesTable extends PictureFiles
    with TableInfo<$PictureFilesTable, PictureFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PictureFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedAtMeta = const VerificationMeta('usedAt');
  @override
  late final GeneratedColumn<int> usedAt = GeneratedColumn<int>(
    'used_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, url, bytes, usedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'picture_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<PictureFileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('used_at')) {
      context.handle(
        _usedAtMeta,
        usedAt.isAcceptableOrUnknown(data['used_at']!, _usedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_usedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  PictureFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PictureFileRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      )!,
      usedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used_at'],
      )!,
    );
  }

  @override
  $PictureFilesTable createAlias(String alias) {
    return $PictureFilesTable(attachedDatabase, alias);
  }
}

class PictureFileRow extends DataClass implements Insertable<PictureFileRow> {
  /// The name of its file: a hash of its address.
  final String key;

  /// Its address: two addresses may share a key.
  final String url;

  /// Its size, in bytes.
  final int bytes;

  /// When it was last shown, in seconds since 1970, UTC.
  final int usedAt;
  const PictureFileRow({
    required this.key,
    required this.url,
    required this.bytes,
    required this.usedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['url'] = Variable<String>(url);
    map['bytes'] = Variable<int>(bytes);
    map['used_at'] = Variable<int>(usedAt);
    return map;
  }

  PictureFilesCompanion toCompanion(bool nullToAbsent) {
    return PictureFilesCompanion(
      key: Value(key),
      url: Value(url),
      bytes: Value(bytes),
      usedAt: Value(usedAt),
    );
  }

  factory PictureFileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PictureFileRow(
      key: serializer.fromJson<String>(json['key']),
      url: serializer.fromJson<String>(json['url']),
      bytes: serializer.fromJson<int>(json['bytes']),
      usedAt: serializer.fromJson<int>(json['usedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'url': serializer.toJson<String>(url),
      'bytes': serializer.toJson<int>(bytes),
      'usedAt': serializer.toJson<int>(usedAt),
    };
  }

  PictureFileRow copyWith({
    String? key,
    String? url,
    int? bytes,
    int? usedAt,
  }) => PictureFileRow(
    key: key ?? this.key,
    url: url ?? this.url,
    bytes: bytes ?? this.bytes,
    usedAt: usedAt ?? this.usedAt,
  );
  PictureFileRow copyWithCompanion(PictureFilesCompanion data) {
    return PictureFileRow(
      key: data.key.present ? data.key.value : this.key,
      url: data.url.present ? data.url.value : this.url,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      usedAt: data.usedAt.present ? data.usedAt.value : this.usedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PictureFileRow(')
          ..write('key: $key, ')
          ..write('url: $url, ')
          ..write('bytes: $bytes, ')
          ..write('usedAt: $usedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, url, bytes, usedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PictureFileRow &&
          other.key == this.key &&
          other.url == this.url &&
          other.bytes == this.bytes &&
          other.usedAt == this.usedAt);
}

class PictureFilesCompanion extends UpdateCompanion<PictureFileRow> {
  final Value<String> key;
  final Value<String> url;
  final Value<int> bytes;
  final Value<int> usedAt;
  final Value<int> rowid;
  const PictureFilesCompanion({
    this.key = const Value.absent(),
    this.url = const Value.absent(),
    this.bytes = const Value.absent(),
    this.usedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PictureFilesCompanion.insert({
    required String key,
    required String url,
    required int bytes,
    required int usedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       url = Value(url),
       bytes = Value(bytes),
       usedAt = Value(usedAt);
  static Insertable<PictureFileRow> custom({
    Expression<String>? key,
    Expression<String>? url,
    Expression<int>? bytes,
    Expression<int>? usedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (url != null) 'url': url,
      if (bytes != null) 'bytes': bytes,
      if (usedAt != null) 'used_at': usedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PictureFilesCompanion copyWith({
    Value<String>? key,
    Value<String>? url,
    Value<int>? bytes,
    Value<int>? usedAt,
    Value<int>? rowid,
  }) {
    return PictureFilesCompanion(
      key: key ?? this.key,
      url: url ?? this.url,
      bytes: bytes ?? this.bytes,
      usedAt: usedAt ?? this.usedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (usedAt.present) {
      map['used_at'] = Variable<int>(usedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PictureFilesCompanion(')
          ..write('key: $key, ')
          ..write('url: $url, ')
          ..write('bytes: $bytes, ')
          ..write('usedAt: $usedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShownCountriesTable extends ShownCountries
    with TableInfo<$ShownCountriesTable, ShownCountryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShownCountriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shownMeta = const VerificationMeta('shown');
  @override
  late final GeneratedColumn<bool> shown = GeneratedColumn<bool>(
    'shown',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("shown" IN (0, 1))',
    ),
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<int> modifiedAt = GeneratedColumn<int>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [sourceId, country, shown, modifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shown_countries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShownCountryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('shown')) {
      context.handle(
        _shownMeta,
        shown.isAcceptableOrUnknown(data['shown']!, _shownMeta),
      );
    } else if (isInserting) {
      context.missing(_shownMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, country};
  @override
  ShownCountryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShownCountryRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      shown: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}shown'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $ShownCountriesTable createAlias(String alias) {
    return $ShownCountriesTable(attachedDatabase, alias);
  }
}

class ShownCountryRow extends DataClass implements Insertable<ShownCountryRow> {
  /// The identifier of the source.
  final String sourceId;

  /// The code of the country or region, from the sorting.
  final String country;

  /// Whether it is shown: a country left stays, to keep when.
  final bool shown;

  /// When it was last shown or left, in seconds since 1970, UTC.
  final int modifiedAt;
  const ShownCountryRow({
    required this.sourceId,
    required this.country,
    required this.shown,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['country'] = Variable<String>(country);
    map['shown'] = Variable<bool>(shown);
    map['modified_at'] = Variable<int>(modifiedAt);
    return map;
  }

  ShownCountriesCompanion toCompanion(bool nullToAbsent) {
    return ShownCountriesCompanion(
      sourceId: Value(sourceId),
      country: Value(country),
      shown: Value(shown),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory ShownCountryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShownCountryRow(
      sourceId: serializer.fromJson<String>(json['sourceId']),
      country: serializer.fromJson<String>(json['country']),
      shown: serializer.fromJson<bool>(json['shown']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<String>(sourceId),
      'country': serializer.toJson<String>(country),
      'shown': serializer.toJson<bool>(shown),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
    };
  }

  ShownCountryRow copyWith({
    String? sourceId,
    String? country,
    bool? shown,
    int? modifiedAt,
  }) => ShownCountryRow(
    sourceId: sourceId ?? this.sourceId,
    country: country ?? this.country,
    shown: shown ?? this.shown,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  ShownCountryRow copyWithCompanion(ShownCountriesCompanion data) {
    return ShownCountryRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      country: data.country.present ? data.country.value : this.country,
      shown: data.shown.present ? data.shown.value : this.shown,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShownCountryRow(')
          ..write('sourceId: $sourceId, ')
          ..write('country: $country, ')
          ..write('shown: $shown, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sourceId, country, shown, modifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShownCountryRow &&
          other.sourceId == this.sourceId &&
          other.country == this.country &&
          other.shown == this.shown &&
          other.modifiedAt == this.modifiedAt);
}

class ShownCountriesCompanion extends UpdateCompanion<ShownCountryRow> {
  final Value<String> sourceId;
  final Value<String> country;
  final Value<bool> shown;
  final Value<int> modifiedAt;
  final Value<int> rowid;
  const ShownCountriesCompanion({
    this.sourceId = const Value.absent(),
    this.country = const Value.absent(),
    this.shown = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShownCountriesCompanion.insert({
    required String sourceId,
    required String country,
    required bool shown,
    required int modifiedAt,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       country = Value(country),
       shown = Value(shown),
       modifiedAt = Value(modifiedAt);
  static Insertable<ShownCountryRow> custom({
    Expression<String>? sourceId,
    Expression<String>? country,
    Expression<bool>? shown,
    Expression<int>? modifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (country != null) 'country': country,
      if (shown != null) 'shown': shown,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShownCountriesCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? country,
    Value<bool>? shown,
    Value<int>? modifiedAt,
    Value<int>? rowid,
  }) {
    return ShownCountriesCompanion(
      sourceId: sourceId ?? this.sourceId,
      country: country ?? this.country,
      shown: shown ?? this.shown,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (shown.present) {
      map['shown'] = Variable<bool>(shown.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<int>(modifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShownCountriesCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('country: $country, ')
          ..write('shown: $shown, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MyChannelsTable extends MyChannels
    with TableInfo<$MyChannelsTable, MyChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MyChannelsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<int> modifiedAt = GeneratedColumn<int>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [sourceId, channel, number, modifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'my_channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<MyChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    } else if (isInserting) {
      context.missing(_channelMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, channel};
  @override
  MyChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MyChannelRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      ),
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $MyChannelsTable createAlias(String alias) {
    return $MyChannelsTable(attachedDatabase, alias);
  }
}

class MyChannelRow extends DataClass implements Insertable<MyChannelRow> {
  /// The identifier of the source.
  final String sourceId;

  /// The key of the channel: its country and its clean name.
  final String channel;

  /// Its number; null once removed, to keep when.
  final int? number;

  /// When it was last numbered or removed, in seconds since 1970, UTC.
  final int modifiedAt;
  const MyChannelRow({
    required this.sourceId,
    required this.channel,
    this.number,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['channel'] = Variable<String>(channel);
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<int>(number);
    }
    map['modified_at'] = Variable<int>(modifiedAt);
    return map;
  }

  MyChannelsCompanion toCompanion(bool nullToAbsent) {
    return MyChannelsCompanion(
      sourceId: Value(sourceId),
      channel: Value(channel),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory MyChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MyChannelRow(
      sourceId: serializer.fromJson<String>(json['sourceId']),
      channel: serializer.fromJson<String>(json['channel']),
      number: serializer.fromJson<int?>(json['number']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<String>(sourceId),
      'channel': serializer.toJson<String>(channel),
      'number': serializer.toJson<int?>(number),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
    };
  }

  MyChannelRow copyWith({
    String? sourceId,
    String? channel,
    Value<int?> number = const Value.absent(),
    int? modifiedAt,
  }) => MyChannelRow(
    sourceId: sourceId ?? this.sourceId,
    channel: channel ?? this.channel,
    number: number.present ? number.value : this.number,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  MyChannelRow copyWithCompanion(MyChannelsCompanion data) {
    return MyChannelRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      channel: data.channel.present ? data.channel.value : this.channel,
      number: data.number.present ? data.number.value : this.number,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MyChannelRow(')
          ..write('sourceId: $sourceId, ')
          ..write('channel: $channel, ')
          ..write('number: $number, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sourceId, channel, number, modifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MyChannelRow &&
          other.sourceId == this.sourceId &&
          other.channel == this.channel &&
          other.number == this.number &&
          other.modifiedAt == this.modifiedAt);
}

class MyChannelsCompanion extends UpdateCompanion<MyChannelRow> {
  final Value<String> sourceId;
  final Value<String> channel;
  final Value<int?> number;
  final Value<int> modifiedAt;
  final Value<int> rowid;
  const MyChannelsCompanion({
    this.sourceId = const Value.absent(),
    this.channel = const Value.absent(),
    this.number = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MyChannelsCompanion.insert({
    required String sourceId,
    required String channel,
    this.number = const Value.absent(),
    required int modifiedAt,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       channel = Value(channel),
       modifiedAt = Value(modifiedAt);
  static Insertable<MyChannelRow> custom({
    Expression<String>? sourceId,
    Expression<String>? channel,
    Expression<int>? number,
    Expression<int>? modifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (channel != null) 'channel': channel,
      if (number != null) 'number': number,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MyChannelsCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? channel,
    Value<int?>? number,
    Value<int>? modifiedAt,
    Value<int>? rowid,
  }) {
    return MyChannelsCompanion(
      sourceId: sourceId ?? this.sourceId,
      channel: channel ?? this.channel,
      number: number ?? this.number,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<int>(modifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MyChannelsCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('channel: $channel, ')
          ..write('number: $number, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentChannelsTable extends RecentChannels
    with TableInfo<$RecentChannelsTable, RecentChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentChannelsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listMeta = const VerificationMeta('list');
  @override
  late final GeneratedColumn<String> list = GeneratedColumn<String>(
    'list',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<int> modifiedAt = GeneratedColumn<int>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [sourceId, channel, list, modifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    } else if (isInserting) {
      context.missing(_channelMeta);
    }
    if (data.containsKey('list')) {
      context.handle(
        _listMeta,
        list.isAcceptableOrUnknown(data['list']!, _listMeta),
      );
    } else if (isInserting) {
      context.missing(_listMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, channel};
  @override
  RecentChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentChannelRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      )!,
      list: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $RecentChannelsTable createAlias(String alias) {
    return $RecentChannelsTable(attachedDatabase, alias);
  }
}

class RecentChannelRow extends DataClass
    implements Insertable<RecentChannelRow> {
  /// The identifier of the source.
  final String sourceId;

  /// The key of the channel: its country and its clean name.
  final String channel;

  /// The list it was played from, as the screens name it.
  final String list;

  /// When it was last watched, in seconds since 1970, UTC: when the row
  /// was last modified.
  final int modifiedAt;
  const RecentChannelRow({
    required this.sourceId,
    required this.channel,
    required this.list,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['channel'] = Variable<String>(channel);
    map['list'] = Variable<String>(list);
    map['modified_at'] = Variable<int>(modifiedAt);
    return map;
  }

  RecentChannelsCompanion toCompanion(bool nullToAbsent) {
    return RecentChannelsCompanion(
      sourceId: Value(sourceId),
      channel: Value(channel),
      list: Value(list),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory RecentChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentChannelRow(
      sourceId: serializer.fromJson<String>(json['sourceId']),
      channel: serializer.fromJson<String>(json['channel']),
      list: serializer.fromJson<String>(json['list']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<String>(sourceId),
      'channel': serializer.toJson<String>(channel),
      'list': serializer.toJson<String>(list),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
    };
  }

  RecentChannelRow copyWith({
    String? sourceId,
    String? channel,
    String? list,
    int? modifiedAt,
  }) => RecentChannelRow(
    sourceId: sourceId ?? this.sourceId,
    channel: channel ?? this.channel,
    list: list ?? this.list,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  RecentChannelRow copyWithCompanion(RecentChannelsCompanion data) {
    return RecentChannelRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      channel: data.channel.present ? data.channel.value : this.channel,
      list: data.list.present ? data.list.value : this.list,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentChannelRow(')
          ..write('sourceId: $sourceId, ')
          ..write('channel: $channel, ')
          ..write('list: $list, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sourceId, channel, list, modifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentChannelRow &&
          other.sourceId == this.sourceId &&
          other.channel == this.channel &&
          other.list == this.list &&
          other.modifiedAt == this.modifiedAt);
}

class RecentChannelsCompanion extends UpdateCompanion<RecentChannelRow> {
  final Value<String> sourceId;
  final Value<String> channel;
  final Value<String> list;
  final Value<int> modifiedAt;
  final Value<int> rowid;
  const RecentChannelsCompanion({
    this.sourceId = const Value.absent(),
    this.channel = const Value.absent(),
    this.list = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentChannelsCompanion.insert({
    required String sourceId,
    required String channel,
    required String list,
    required int modifiedAt,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       channel = Value(channel),
       list = Value(list),
       modifiedAt = Value(modifiedAt);
  static Insertable<RecentChannelRow> custom({
    Expression<String>? sourceId,
    Expression<String>? channel,
    Expression<String>? list,
    Expression<int>? modifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (channel != null) 'channel': channel,
      if (list != null) 'list': list,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentChannelsCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? channel,
    Value<String>? list,
    Value<int>? modifiedAt,
    Value<int>? rowid,
  }) {
    return RecentChannelsCompanion(
      sourceId: sourceId ?? this.sourceId,
      channel: channel ?? this.channel,
      list: list ?? this.list,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (list.present) {
      map['list'] = Variable<String>(list.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<int>(modifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentChannelsCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('channel: $channel, ')
          ..write('list: $list, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GivenNoticesTable extends GivenNotices
    with TableInfo<$GivenNoticesTable, GivenNoticeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GivenNoticesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _noticeMeta = const VerificationMeta('notice');
  @override
  late final GeneratedColumn<String> notice = GeneratedColumn<String>(
    'notice',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _givenAtMeta = const VerificationMeta(
    'givenAt',
  );
  @override
  late final GeneratedColumn<int> givenAt = GeneratedColumn<int>(
    'given_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [sourceId, notice, givenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'given_notices';
  @override
  VerificationContext validateIntegrity(
    Insertable<GivenNoticeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('notice')) {
      context.handle(
        _noticeMeta,
        notice.isAcceptableOrUnknown(data['notice']!, _noticeMeta),
      );
    } else if (isInserting) {
      context.missing(_noticeMeta);
    }
    if (data.containsKey('given_at')) {
      context.handle(
        _givenAtMeta,
        givenAt.isAcceptableOrUnknown(data['given_at']!, _givenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_givenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, notice};
  @override
  GivenNoticeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GivenNoticeRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      notice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notice'],
      )!,
      givenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}given_at'],
      )!,
    );
  }

  @override
  $GivenNoticesTable createAlias(String alias) {
    return $GivenNoticesTable(attachedDatabase, alias);
  }
}

class GivenNoticeRow extends DataClass implements Insertable<GivenNoticeRow> {
  /// The identifier of the source.
  final String sourceId;

  /// The name of the notice.
  final String notice;

  /// When it was last given, in seconds since 1970, UTC.
  final int givenAt;
  const GivenNoticeRow({
    required this.sourceId,
    required this.notice,
    required this.givenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['notice'] = Variable<String>(notice);
    map['given_at'] = Variable<int>(givenAt);
    return map;
  }

  GivenNoticesCompanion toCompanion(bool nullToAbsent) {
    return GivenNoticesCompanion(
      sourceId: Value(sourceId),
      notice: Value(notice),
      givenAt: Value(givenAt),
    );
  }

  factory GivenNoticeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GivenNoticeRow(
      sourceId: serializer.fromJson<String>(json['sourceId']),
      notice: serializer.fromJson<String>(json['notice']),
      givenAt: serializer.fromJson<int>(json['givenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<String>(sourceId),
      'notice': serializer.toJson<String>(notice),
      'givenAt': serializer.toJson<int>(givenAt),
    };
  }

  GivenNoticeRow copyWith({String? sourceId, String? notice, int? givenAt}) =>
      GivenNoticeRow(
        sourceId: sourceId ?? this.sourceId,
        notice: notice ?? this.notice,
        givenAt: givenAt ?? this.givenAt,
      );
  GivenNoticeRow copyWithCompanion(GivenNoticesCompanion data) {
    return GivenNoticeRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      notice: data.notice.present ? data.notice.value : this.notice,
      givenAt: data.givenAt.present ? data.givenAt.value : this.givenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GivenNoticeRow(')
          ..write('sourceId: $sourceId, ')
          ..write('notice: $notice, ')
          ..write('givenAt: $givenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sourceId, notice, givenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GivenNoticeRow &&
          other.sourceId == this.sourceId &&
          other.notice == this.notice &&
          other.givenAt == this.givenAt);
}

class GivenNoticesCompanion extends UpdateCompanion<GivenNoticeRow> {
  final Value<String> sourceId;
  final Value<String> notice;
  final Value<int> givenAt;
  final Value<int> rowid;
  const GivenNoticesCompanion({
    this.sourceId = const Value.absent(),
    this.notice = const Value.absent(),
    this.givenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GivenNoticesCompanion.insert({
    required String sourceId,
    required String notice,
    required int givenAt,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       notice = Value(notice),
       givenAt = Value(givenAt);
  static Insertable<GivenNoticeRow> custom({
    Expression<String>? sourceId,
    Expression<String>? notice,
    Expression<int>? givenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (notice != null) 'notice': notice,
      if (givenAt != null) 'given_at': givenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GivenNoticesCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? notice,
    Value<int>? givenAt,
    Value<int>? rowid,
  }) {
    return GivenNoticesCompanion(
      sourceId: sourceId ?? this.sourceId,
      notice: notice ?? this.notice,
      givenAt: givenAt ?? this.givenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (notice.present) {
      map['notice'] = Variable<String>(notice.value);
    }
    if (givenAt.present) {
      map['given_at'] = Variable<int>(givenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GivenNoticesCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('notice: $notice, ')
          ..write('givenAt: $givenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ScreenOneDatabase extends GeneratedDatabase {
  _$ScreenOneDatabase(QueryExecutor e) : super(e);
  $ScreenOneDatabaseManager get managers => $ScreenOneDatabaseManager(this);
  late final $SourcesTable sources = $SourcesTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $CatalogItemsTable catalogItems = $CatalogItemsTable(this);
  late final $CatalogImportsTable catalogImports = $CatalogImportsTable(this);
  late final $GuideChannelsTable guideChannels = $GuideChannelsTable(this);
  late final $GuideProgramsTable guidePrograms = $GuideProgramsTable(this);
  late final $GuideImportsTable guideImports = $GuideImportsTable(this);
  late final $SortedChannelsTable sortedChannels = $SortedChannelsTable(this);
  late final $ChannelSortingsTable channelSortings = $ChannelSortingsTable(
    this,
  );
  late final $PictureFilesTable pictureFiles = $PictureFilesTable(this);
  late final $ShownCountriesTable shownCountries = $ShownCountriesTable(this);
  late final $MyChannelsTable myChannels = $MyChannelsTable(this);
  late final $RecentChannelsTable recentChannels = $RecentChannelsTable(this);
  late final $GivenNoticesTable givenNotices = $GivenNoticesTable(this);
  late final Index catalogItemsKey = Index(
    'catalog_items_key',
    'CREATE UNIQUE INDEX catalog_items_key ON catalog_items (source, kind, item_id)',
  );
  late final Index catalogItemsCategory = Index(
    'catalog_items_category',
    'CREATE INDEX catalog_items_category ON catalog_items (source, kind, category_id, added_at)',
  );
  late final Index catalogItemsAdded = Index(
    'catalog_items_added',
    'CREATE INDEX catalog_items_added ON catalog_items (source, kind, added_at)',
  );
  late final Index sortedChannelsByCountry = Index(
    'sorted_channels_by_country',
    'CREATE INDEX sorted_channels_by_country ON sorted_channels (source, country)',
  );
  late final Index pictureFilesByUse = Index(
    'picture_files_by_use',
    'CREATE INDEX picture_files_by_use ON picture_files (used_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sources,
    categories,
    catalogItems,
    catalogImports,
    guideChannels,
    guidePrograms,
    guideImports,
    sortedChannels,
    channelSortings,
    pictureFiles,
    shownCountries,
    myChannels,
    recentChannels,
    givenNotices,
    catalogItemsKey,
    catalogItemsCategory,
    catalogItemsAdded,
    sortedChannelsByCountry,
    pictureFilesByUse,
  ];
}

typedef $$SourcesTableCreateCompanionBuilder = SourcesCompanion Function({
  Value<int> key,
  required String sourceId,
});
typedef $$SourcesTableUpdateCompanionBuilder = SourcesCompanion Function({
  Value<int> key,
  Value<String> sourceId,
});

class $$SourcesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $SourcesTable> {
  $$SourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SourcesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $SourcesTable> {
  $$SourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SourcesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $SourcesTable> {
  $$SourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $$SourcesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $SourcesTable,
          SourceRow,
          $$SourcesTableFilterComposer,
          $$SourcesTableOrderingComposer,
          $$SourcesTableAnnotationComposer,
          $$SourcesTableCreateCompanionBuilder,
          $$SourcesTableUpdateCompanionBuilder,
          (
            SourceRow,
            BaseReferences<_$ScreenOneDatabase, $SourcesTable, SourceRow>,
          ),
          SourceRow,
          PrefetchHooks Function()
        > {
  $$SourcesTableTableManager(_$ScreenOneDatabase db, $SourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> key = const Value.absent(),
            Value<String> sourceId = const Value.absent(),
          }) => SourcesCompanion(key: key, sourceId: sourceId),
          createCompanionCallback: ({
            Value<int> key = const Value.absent(),
            required String sourceId,
          }) => SourcesCompanion.insert(key: key, sourceId: sourceId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourcesTable, SourceRow>(table),
                  BaseReferences<_$ScreenOneDatabase, $SourcesTable, SourceRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $SourcesTable,
      SourceRow,
      $$SourcesTableFilterComposer,
      $$SourcesTableOrderingComposer,
      $$SourcesTableAnnotationComposer,
      $$SourcesTableCreateCompanionBuilder,
      $$SourcesTableUpdateCompanionBuilder,
      (
        SourceRow,
        BaseReferences<_$ScreenOneDatabase, $SourcesTable, SourceRow>,
      ),
      SourceRow,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required int source,
  required CatalogKind kind,
  required String categoryId,
  required String name,
  required int position,
  Value<int> itemCount,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> source,
  Value<CatalogKind> kind,
  Value<String> categoryId,
  Value<String> name,
  Value<int> position,
  Value<int> itemCount,
  Value<int> rowid,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemCount => $composableBuilder(
    column: $table.itemCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemCount => $composableBuilder(
    column: $table.itemCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get itemCount =>
      $composableBuilder(column: $table.itemCount, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $CategoriesTable,
          CategoryRow,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (
            CategoryRow,
            BaseReferences<_$ScreenOneDatabase, $CategoriesTable, CategoryRow>,
          ),
          CategoryRow,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$ScreenOneDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> source = const Value.absent(),
                Value<CatalogKind> kind = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> itemCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                source: source,
                kind: kind,
                categoryId: categoryId,
                name: name,
                position: position,
                itemCount: itemCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int source,
                required CatalogKind kind,
                required String categoryId,
                required String name,
                required int position,
                Value<int> itemCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                source: source,
                kind: kind,
                categoryId: categoryId,
                name: name,
                position: position,
                itemCount: itemCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $CategoriesTable,
                    CategoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $CategoriesTable,
      CategoryRow,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (
        CategoryRow,
        BaseReferences<_$ScreenOneDatabase, $CategoriesTable, CategoryRow>,
      ),
      CategoryRow,
      PrefetchHooks Function()
    >;
typedef $$CatalogItemsTableCreateCompanionBuilder =
    CatalogItemsCompanion Function({
      Value<int> id,
      required int source,
      required CatalogKind kind,
      required int itemId,
      required String name,
      Value<String?> categoryId,
      Value<String?> image,
      Value<int?> addedAt,
      Value<double?> rating,
      Value<int?> number,
      Value<String?> guideId,
      Value<int> archiveDays,
      Value<String?> extension,
      Value<String?> genre,
      Value<int?> releasedAt,
    });
typedef $$CatalogItemsTableUpdateCompanionBuilder =
    CatalogItemsCompanion Function({
      Value<int> id,
      Value<int> source,
      Value<CatalogKind> kind,
      Value<int> itemId,
      Value<String> name,
      Value<String?> categoryId,
      Value<String?> image,
      Value<int?> addedAt,
      Value<double?> rating,
      Value<int?> number,
      Value<String?> guideId,
      Value<int> archiveDays,
      Value<String?> extension,
      Value<String?> genre,
      Value<int?> releasedAt,
    });

class $$CatalogItemsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $CatalogItemsTable> {
  $$CatalogItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get guideId => $composableBuilder(
    column: $table.guideId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archiveDays => $composableBuilder(
    column: $table.archiveDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CatalogItemsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $CatalogItemsTable> {
  $$CatalogItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guideId => $composableBuilder(
    column: $table.guideId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archiveDays => $composableBuilder(
    column: $table.archiveDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CatalogItemsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $CatalogItemsTable> {
  $$CatalogItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get guideId =>
      $composableBuilder(column: $table.guideId, builder: (column) => column);

  GeneratedColumn<int> get archiveDays => $composableBuilder(
    column: $table.archiveDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extension =>
      $composableBuilder(column: $table.extension, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<int> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => column,
  );
}

class $$CatalogItemsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $CatalogItemsTable,
          CatalogItemRow,
          $$CatalogItemsTableFilterComposer,
          $$CatalogItemsTableOrderingComposer,
          $$CatalogItemsTableAnnotationComposer,
          $$CatalogItemsTableCreateCompanionBuilder,
          $$CatalogItemsTableUpdateCompanionBuilder,
          (
            CatalogItemRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $CatalogItemsTable,
              CatalogItemRow
            >,
          ),
          CatalogItemRow,
          PrefetchHooks Function()
        > {
  $$CatalogItemsTableTableManager(
    _$ScreenOneDatabase db,
    $CatalogItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> source = const Value.absent(),
                Value<CatalogKind> kind = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<int?> addedAt = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<int?> number = const Value.absent(),
                Value<String?> guideId = const Value.absent(),
                Value<int> archiveDays = const Value.absent(),
                Value<String?> extension = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<int?> releasedAt = const Value.absent(),
              }) => CatalogItemsCompanion(
                id: id,
                source: source,
                kind: kind,
                itemId: itemId,
                name: name,
                categoryId: categoryId,
                image: image,
                addedAt: addedAt,
                rating: rating,
                number: number,
                guideId: guideId,
                archiveDays: archiveDays,
                extension: extension,
                genre: genre,
                releasedAt: releasedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int source,
                required CatalogKind kind,
                required int itemId,
                required String name,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<int?> addedAt = const Value.absent(),
                Value<double?> rating = const Value.absent(),
                Value<int?> number = const Value.absent(),
                Value<String?> guideId = const Value.absent(),
                Value<int> archiveDays = const Value.absent(),
                Value<String?> extension = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<int?> releasedAt = const Value.absent(),
              }) => CatalogItemsCompanion.insert(
                id: id,
                source: source,
                kind: kind,
                itemId: itemId,
                name: name,
                categoryId: categoryId,
                image: image,
                addedAt: addedAt,
                rating: rating,
                number: number,
                guideId: guideId,
                archiveDays: archiveDays,
                extension: extension,
                genre: genre,
                releasedAt: releasedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogItemsTable, CatalogItemRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $CatalogItemsTable,
                    CatalogItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CatalogItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $CatalogItemsTable,
      CatalogItemRow,
      $$CatalogItemsTableFilterComposer,
      $$CatalogItemsTableOrderingComposer,
      $$CatalogItemsTableAnnotationComposer,
      $$CatalogItemsTableCreateCompanionBuilder,
      $$CatalogItemsTableUpdateCompanionBuilder,
      (
        CatalogItemRow,
        BaseReferences<_$ScreenOneDatabase, $CatalogItemsTable, CatalogItemRow>,
      ),
      CatalogItemRow,
      PrefetchHooks Function()
    >;
typedef $$CatalogImportsTableCreateCompanionBuilder =
    CatalogImportsCompanion Function({
      required int source,
      required CatalogKind kind,
      required int importedAt,
      required int itemCount,
      Value<int?> firstId,
      Value<int?> lastId,
      Value<int> rowid,
    });
typedef $$CatalogImportsTableUpdateCompanionBuilder =
    CatalogImportsCompanion Function({
      Value<int> source,
      Value<CatalogKind> kind,
      Value<int> importedAt,
      Value<int> itemCount,
      Value<int?> firstId,
      Value<int?> lastId,
      Value<int> rowid,
    });

class $$CatalogImportsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $CatalogImportsTable> {
  $$CatalogImportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemCount => $composableBuilder(
    column: $table.itemCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstId => $composableBuilder(
    column: $table.firstId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastId => $composableBuilder(
    column: $table.lastId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CatalogImportsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $CatalogImportsTable> {
  $$CatalogImportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemCount => $composableBuilder(
    column: $table.itemCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstId => $composableBuilder(
    column: $table.firstId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastId => $composableBuilder(
    column: $table.lastId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CatalogImportsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $CatalogImportsTable> {
  $$CatalogImportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get itemCount =>
      $composableBuilder(column: $table.itemCount, builder: (column) => column);

  GeneratedColumn<int> get firstId =>
      $composableBuilder(column: $table.firstId, builder: (column) => column);

  GeneratedColumn<int> get lastId =>
      $composableBuilder(column: $table.lastId, builder: (column) => column);
}

class $$CatalogImportsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $CatalogImportsTable,
          CatalogImportRow,
          $$CatalogImportsTableFilterComposer,
          $$CatalogImportsTableOrderingComposer,
          $$CatalogImportsTableAnnotationComposer,
          $$CatalogImportsTableCreateCompanionBuilder,
          $$CatalogImportsTableUpdateCompanionBuilder,
          (
            CatalogImportRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $CatalogImportsTable,
              CatalogImportRow
            >,
          ),
          CatalogImportRow,
          PrefetchHooks Function()
        > {
  $$CatalogImportsTableTableManager(
    _$ScreenOneDatabase db,
    $CatalogImportsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogImportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogImportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogImportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> source = const Value.absent(),
                Value<CatalogKind> kind = const Value.absent(),
                Value<int> importedAt = const Value.absent(),
                Value<int> itemCount = const Value.absent(),
                Value<int?> firstId = const Value.absent(),
                Value<int?> lastId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogImportsCompanion(
                source: source,
                kind: kind,
                importedAt: importedAt,
                itemCount: itemCount,
                firstId: firstId,
                lastId: lastId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int source,
                required CatalogKind kind,
                required int importedAt,
                required int itemCount,
                Value<int?> firstId = const Value.absent(),
                Value<int?> lastId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogImportsCompanion.insert(
                source: source,
                kind: kind,
                importedAt: importedAt,
                itemCount: itemCount,
                firstId: firstId,
                lastId: lastId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogImportsTable, CatalogImportRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $CatalogImportsTable,
                    CatalogImportRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CatalogImportsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $CatalogImportsTable,
      CatalogImportRow,
      $$CatalogImportsTableFilterComposer,
      $$CatalogImportsTableOrderingComposer,
      $$CatalogImportsTableAnnotationComposer,
      $$CatalogImportsTableCreateCompanionBuilder,
      $$CatalogImportsTableUpdateCompanionBuilder,
      (
        CatalogImportRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $CatalogImportsTable,
          CatalogImportRow
        >,
      ),
      CatalogImportRow,
      PrefetchHooks Function()
    >;
typedef $$GuideChannelsTableCreateCompanionBuilder =
    GuideChannelsCompanion Function({
      required int guide,
      required String channelKey,
      required String channelId,
      required String names,
      Value<String?> logo,
      Value<int> rowid,
    });
typedef $$GuideChannelsTableUpdateCompanionBuilder =
    GuideChannelsCompanion Function({
      Value<int> guide,
      Value<String> channelKey,
      Value<String> channelId,
      Value<String> names,
      Value<String?> logo,
      Value<int> rowid,
    });

class $$GuideChannelsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $GuideChannelsTable> {
  $$GuideChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get guide => $composableBuilder(
    column: $table.guide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channelKey => $composableBuilder(
    column: $table.channelKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get names => $composableBuilder(
    column: $table.names,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GuideChannelsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $GuideChannelsTable> {
  $$GuideChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get guide => $composableBuilder(
    column: $table.guide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channelKey => $composableBuilder(
    column: $table.channelKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get names => $composableBuilder(
    column: $table.names,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GuideChannelsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $GuideChannelsTable> {
  $$GuideChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get guide =>
      $composableBuilder(column: $table.guide, builder: (column) => column);

  GeneratedColumn<String> get channelKey => $composableBuilder(
    column: $table.channelKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<String> get names =>
      $composableBuilder(column: $table.names, builder: (column) => column);

  GeneratedColumn<String> get logo =>
      $composableBuilder(column: $table.logo, builder: (column) => column);
}

class $$GuideChannelsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $GuideChannelsTable,
          GuideChannelRow,
          $$GuideChannelsTableFilterComposer,
          $$GuideChannelsTableOrderingComposer,
          $$GuideChannelsTableAnnotationComposer,
          $$GuideChannelsTableCreateCompanionBuilder,
          $$GuideChannelsTableUpdateCompanionBuilder,
          (
            GuideChannelRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $GuideChannelsTable,
              GuideChannelRow
            >,
          ),
          GuideChannelRow,
          PrefetchHooks Function()
        > {
  $$GuideChannelsTableTableManager(
    _$ScreenOneDatabase db,
    $GuideChannelsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuideChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuideChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuideChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> guide = const Value.absent(),
                Value<String> channelKey = const Value.absent(),
                Value<String> channelId = const Value.absent(),
                Value<String> names = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuideChannelsCompanion(
                guide: guide,
                channelKey: channelKey,
                channelId: channelId,
                names: names,
                logo: logo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int guide,
                required String channelKey,
                required String channelId,
                required String names,
                Value<String?> logo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuideChannelsCompanion.insert(
                guide: guide,
                channelKey: channelKey,
                channelId: channelId,
                names: names,
                logo: logo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuideChannelsTable, GuideChannelRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $GuideChannelsTable,
                    GuideChannelRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GuideChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $GuideChannelsTable,
      GuideChannelRow,
      $$GuideChannelsTableFilterComposer,
      $$GuideChannelsTableOrderingComposer,
      $$GuideChannelsTableAnnotationComposer,
      $$GuideChannelsTableCreateCompanionBuilder,
      $$GuideChannelsTableUpdateCompanionBuilder,
      (
        GuideChannelRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $GuideChannelsTable,
          GuideChannelRow
        >,
      ),
      GuideChannelRow,
      PrefetchHooks Function()
    >;
typedef $$GuideProgramsTableCreateCompanionBuilder =
    GuideProgramsCompanion Function({
      required int guide,
      required String channel,
      required int startsAt,
      Value<int?> endsAt,
      required String title,
      Value<String?> subtitle,
      Value<String?> description,
      Value<String?> categories,
      Value<int?> season,
      Value<int?> episode,
      Value<int?> year,
      Value<String?> rating,
      Value<bool> isNew,
      Value<String?> image,
      Value<int> rowid,
    });
typedef $$GuideProgramsTableUpdateCompanionBuilder =
    GuideProgramsCompanion Function({
      Value<int> guide,
      Value<String> channel,
      Value<int> startsAt,
      Value<int?> endsAt,
      Value<String> title,
      Value<String?> subtitle,
      Value<String?> description,
      Value<String?> categories,
      Value<int?> season,
      Value<int?> episode,
      Value<int?> year,
      Value<String?> rating,
      Value<bool> isNew,
      Value<String?> image,
      Value<int> rowid,
    });

class $$GuideProgramsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $GuideProgramsTable> {
  $$GuideProgramsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get guide => $composableBuilder(
    column: $table.guide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GuideProgramsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $GuideProgramsTable> {
  $$GuideProgramsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get guide => $composableBuilder(
    column: $table.guide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startsAt => $composableBuilder(
    column: $table.startsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endsAt => $composableBuilder(
    column: $table.endsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isNew => $composableBuilder(
    column: $table.isNew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GuideProgramsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $GuideProgramsTable> {
  $$GuideProgramsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get guide =>
      $composableBuilder(column: $table.guide, builder: (column) => column);

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<int> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<int> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => column,
  );

  GeneratedColumn<int> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  GeneratedColumn<int> get episode =>
      $composableBuilder(column: $table.episode, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<bool> get isNew =>
      $composableBuilder(column: $table.isNew, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);
}

class $$GuideProgramsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $GuideProgramsTable,
          GuideProgramRow,
          $$GuideProgramsTableFilterComposer,
          $$GuideProgramsTableOrderingComposer,
          $$GuideProgramsTableAnnotationComposer,
          $$GuideProgramsTableCreateCompanionBuilder,
          $$GuideProgramsTableUpdateCompanionBuilder,
          (
            GuideProgramRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $GuideProgramsTable,
              GuideProgramRow
            >,
          ),
          GuideProgramRow,
          PrefetchHooks Function()
        > {
  $$GuideProgramsTableTableManager(
    _$ScreenOneDatabase db,
    $GuideProgramsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuideProgramsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuideProgramsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuideProgramsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> guide = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<int> startsAt = const Value.absent(),
                Value<int?> endsAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> subtitle = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> categories = const Value.absent(),
                Value<int?> season = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> rating = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuideProgramsCompanion(
                guide: guide,
                channel: channel,
                startsAt: startsAt,
                endsAt: endsAt,
                title: title,
                subtitle: subtitle,
                description: description,
                categories: categories,
                season: season,
                episode: episode,
                year: year,
                rating: rating,
                isNew: isNew,
                image: image,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int guide,
                required String channel,
                required int startsAt,
                Value<int?> endsAt = const Value.absent(),
                required String title,
                Value<String?> subtitle = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> categories = const Value.absent(),
                Value<int?> season = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> rating = const Value.absent(),
                Value<bool> isNew = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GuideProgramsCompanion.insert(
                guide: guide,
                channel: channel,
                startsAt: startsAt,
                endsAt: endsAt,
                title: title,
                subtitle: subtitle,
                description: description,
                categories: categories,
                season: season,
                episode: episode,
                year: year,
                rating: rating,
                isNew: isNew,
                image: image,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuideProgramsTable, GuideProgramRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $GuideProgramsTable,
                    GuideProgramRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GuideProgramsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $GuideProgramsTable,
      GuideProgramRow,
      $$GuideProgramsTableFilterComposer,
      $$GuideProgramsTableOrderingComposer,
      $$GuideProgramsTableAnnotationComposer,
      $$GuideProgramsTableCreateCompanionBuilder,
      $$GuideProgramsTableUpdateCompanionBuilder,
      (
        GuideProgramRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $GuideProgramsTable,
          GuideProgramRow
        >,
      ),
      GuideProgramRow,
      PrefetchHooks Function()
    >;
typedef $$GuideImportsTableCreateCompanionBuilder =
    GuideImportsCompanion Function({
      Value<int> source,
      required int guide,
      required int importedAt,
      required int programCount,
      Value<int?> firstStart,
      Value<int?> lastEnd,
    });
typedef $$GuideImportsTableUpdateCompanionBuilder =
    GuideImportsCompanion Function({
      Value<int> source,
      Value<int> guide,
      Value<int> importedAt,
      Value<int> programCount,
      Value<int?> firstStart,
      Value<int?> lastEnd,
    });

class $$GuideImportsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $GuideImportsTable> {
  $$GuideImportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get guide => $composableBuilder(
    column: $table.guide,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get programCount => $composableBuilder(
    column: $table.programCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstStart => $composableBuilder(
    column: $table.firstStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastEnd => $composableBuilder(
    column: $table.lastEnd,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GuideImportsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $GuideImportsTable> {
  $$GuideImportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get guide => $composableBuilder(
    column: $table.guide,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get programCount => $composableBuilder(
    column: $table.programCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstStart => $composableBuilder(
    column: $table.firstStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastEnd => $composableBuilder(
    column: $table.lastEnd,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GuideImportsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $GuideImportsTable> {
  $$GuideImportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get guide =>
      $composableBuilder(column: $table.guide, builder: (column) => column);

  GeneratedColumn<int> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get programCount => $composableBuilder(
    column: $table.programCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstStart => $composableBuilder(
    column: $table.firstStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastEnd =>
      $composableBuilder(column: $table.lastEnd, builder: (column) => column);
}

class $$GuideImportsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $GuideImportsTable,
          GuideImportRow,
          $$GuideImportsTableFilterComposer,
          $$GuideImportsTableOrderingComposer,
          $$GuideImportsTableAnnotationComposer,
          $$GuideImportsTableCreateCompanionBuilder,
          $$GuideImportsTableUpdateCompanionBuilder,
          (
            GuideImportRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $GuideImportsTable,
              GuideImportRow
            >,
          ),
          GuideImportRow,
          PrefetchHooks Function()
        > {
  $$GuideImportsTableTableManager(
    _$ScreenOneDatabase db,
    $GuideImportsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuideImportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuideImportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuideImportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> source = const Value.absent(),
                Value<int> guide = const Value.absent(),
                Value<int> importedAt = const Value.absent(),
                Value<int> programCount = const Value.absent(),
                Value<int?> firstStart = const Value.absent(),
                Value<int?> lastEnd = const Value.absent(),
              }) => GuideImportsCompanion(
                source: source,
                guide: guide,
                importedAt: importedAt,
                programCount: programCount,
                firstStart: firstStart,
                lastEnd: lastEnd,
              ),
          createCompanionCallback:
              ({
                Value<int> source = const Value.absent(),
                required int guide,
                required int importedAt,
                required int programCount,
                Value<int?> firstStart = const Value.absent(),
                Value<int?> lastEnd = const Value.absent(),
              }) => GuideImportsCompanion.insert(
                source: source,
                guide: guide,
                importedAt: importedAt,
                programCount: programCount,
                firstStart: firstStart,
                lastEnd: lastEnd,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GuideImportsTable, GuideImportRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $GuideImportsTable,
                    GuideImportRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GuideImportsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $GuideImportsTable,
      GuideImportRow,
      $$GuideImportsTableFilterComposer,
      $$GuideImportsTableOrderingComposer,
      $$GuideImportsTableAnnotationComposer,
      $$GuideImportsTableCreateCompanionBuilder,
      $$GuideImportsTableUpdateCompanionBuilder,
      (
        GuideImportRow,
        BaseReferences<_$ScreenOneDatabase, $GuideImportsTable, GuideImportRow>,
      ),
      GuideImportRow,
      PrefetchHooks Function()
    >;
typedef $$SortedChannelsTableCreateCompanionBuilder =
    SortedChannelsCompanion Function({
      required int source,
      required int position,
      required String name,
      required String country,
      required String genre,
      Value<String?> brand,
      Value<String?> subgroup,
      required String versions,
      required String categoryIds,
      required String guideIds,
      Value<int?> tntNumber,
      Value<int?> providerNumber,
      Value<String?> logo,
      Value<String?> eventTitle,
      Value<String?> eventCompetition,
      Value<int?> eventStart,
      Value<int?> eventEnd,
      required bool caribbeanFeed,
      Value<int> rowid,
    });
typedef $$SortedChannelsTableUpdateCompanionBuilder =
    SortedChannelsCompanion Function({
      Value<int> source,
      Value<int> position,
      Value<String> name,
      Value<String> country,
      Value<String> genre,
      Value<String?> brand,
      Value<String?> subgroup,
      Value<String> versions,
      Value<String> categoryIds,
      Value<String> guideIds,
      Value<int?> tntNumber,
      Value<int?> providerNumber,
      Value<String?> logo,
      Value<String?> eventTitle,
      Value<String?> eventCompetition,
      Value<int?> eventStart,
      Value<int?> eventEnd,
      Value<bool> caribbeanFeed,
      Value<int> rowid,
    });

class $$SortedChannelsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $SortedChannelsTable> {
  $$SortedChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subgroup => $composableBuilder(
    column: $table.subgroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versions => $composableBuilder(
    column: $table.versions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryIds => $composableBuilder(
    column: $table.categoryIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get guideIds => $composableBuilder(
    column: $table.guideIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tntNumber => $composableBuilder(
    column: $table.tntNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get providerNumber => $composableBuilder(
    column: $table.providerNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventTitle => $composableBuilder(
    column: $table.eventTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventCompetition => $composableBuilder(
    column: $table.eventCompetition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eventStart => $composableBuilder(
    column: $table.eventStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eventEnd => $composableBuilder(
    column: $table.eventEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get caribbeanFeed => $composableBuilder(
    column: $table.caribbeanFeed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SortedChannelsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $SortedChannelsTable> {
  $$SortedChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subgroup => $composableBuilder(
    column: $table.subgroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versions => $composableBuilder(
    column: $table.versions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryIds => $composableBuilder(
    column: $table.categoryIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guideIds => $composableBuilder(
    column: $table.guideIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tntNumber => $composableBuilder(
    column: $table.tntNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get providerNumber => $composableBuilder(
    column: $table.providerNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logo => $composableBuilder(
    column: $table.logo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventTitle => $composableBuilder(
    column: $table.eventTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventCompetition => $composableBuilder(
    column: $table.eventCompetition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eventStart => $composableBuilder(
    column: $table.eventStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eventEnd => $composableBuilder(
    column: $table.eventEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get caribbeanFeed => $composableBuilder(
    column: $table.caribbeanFeed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SortedChannelsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $SortedChannelsTable> {
  $$SortedChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get subgroup =>
      $composableBuilder(column: $table.subgroup, builder: (column) => column);

  GeneratedColumn<String> get versions =>
      $composableBuilder(column: $table.versions, builder: (column) => column);

  GeneratedColumn<String> get categoryIds => $composableBuilder(
    column: $table.categoryIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get guideIds =>
      $composableBuilder(column: $table.guideIds, builder: (column) => column);

  GeneratedColumn<int> get tntNumber =>
      $composableBuilder(column: $table.tntNumber, builder: (column) => column);

  GeneratedColumn<int> get providerNumber => $composableBuilder(
    column: $table.providerNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get logo =>
      $composableBuilder(column: $table.logo, builder: (column) => column);

  GeneratedColumn<String> get eventTitle => $composableBuilder(
    column: $table.eventTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventCompetition => $composableBuilder(
    column: $table.eventCompetition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eventStart => $composableBuilder(
    column: $table.eventStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eventEnd =>
      $composableBuilder(column: $table.eventEnd, builder: (column) => column);

  GeneratedColumn<bool> get caribbeanFeed => $composableBuilder(
    column: $table.caribbeanFeed,
    builder: (column) => column,
  );
}

class $$SortedChannelsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $SortedChannelsTable,
          SortedChannelRow,
          $$SortedChannelsTableFilterComposer,
          $$SortedChannelsTableOrderingComposer,
          $$SortedChannelsTableAnnotationComposer,
          $$SortedChannelsTableCreateCompanionBuilder,
          $$SortedChannelsTableUpdateCompanionBuilder,
          (
            SortedChannelRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $SortedChannelsTable,
              SortedChannelRow
            >,
          ),
          SortedChannelRow,
          PrefetchHooks Function()
        > {
  $$SortedChannelsTableTableManager(
    _$ScreenOneDatabase db,
    $SortedChannelsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SortedChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SortedChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SortedChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> source = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<String> genre = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> subgroup = const Value.absent(),
                Value<String> versions = const Value.absent(),
                Value<String> categoryIds = const Value.absent(),
                Value<String> guideIds = const Value.absent(),
                Value<int?> tntNumber = const Value.absent(),
                Value<int?> providerNumber = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<String?> eventTitle = const Value.absent(),
                Value<String?> eventCompetition = const Value.absent(),
                Value<int?> eventStart = const Value.absent(),
                Value<int?> eventEnd = const Value.absent(),
                Value<bool> caribbeanFeed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SortedChannelsCompanion(
                source: source,
                position: position,
                name: name,
                country: country,
                genre: genre,
                brand: brand,
                subgroup: subgroup,
                versions: versions,
                categoryIds: categoryIds,
                guideIds: guideIds,
                tntNumber: tntNumber,
                providerNumber: providerNumber,
                logo: logo,
                eventTitle: eventTitle,
                eventCompetition: eventCompetition,
                eventStart: eventStart,
                eventEnd: eventEnd,
                caribbeanFeed: caribbeanFeed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int source,
                required int position,
                required String name,
                required String country,
                required String genre,
                Value<String?> brand = const Value.absent(),
                Value<String?> subgroup = const Value.absent(),
                required String versions,
                required String categoryIds,
                required String guideIds,
                Value<int?> tntNumber = const Value.absent(),
                Value<int?> providerNumber = const Value.absent(),
                Value<String?> logo = const Value.absent(),
                Value<String?> eventTitle = const Value.absent(),
                Value<String?> eventCompetition = const Value.absent(),
                Value<int?> eventStart = const Value.absent(),
                Value<int?> eventEnd = const Value.absent(),
                required bool caribbeanFeed,
                Value<int> rowid = const Value.absent(),
              }) => SortedChannelsCompanion.insert(
                source: source,
                position: position,
                name: name,
                country: country,
                genre: genre,
                brand: brand,
                subgroup: subgroup,
                versions: versions,
                categoryIds: categoryIds,
                guideIds: guideIds,
                tntNumber: tntNumber,
                providerNumber: providerNumber,
                logo: logo,
                eventTitle: eventTitle,
                eventCompetition: eventCompetition,
                eventStart: eventStart,
                eventEnd: eventEnd,
                caribbeanFeed: caribbeanFeed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SortedChannelsTable, SortedChannelRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $SortedChannelsTable,
                    SortedChannelRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SortedChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $SortedChannelsTable,
      SortedChannelRow,
      $$SortedChannelsTableFilterComposer,
      $$SortedChannelsTableOrderingComposer,
      $$SortedChannelsTableAnnotationComposer,
      $$SortedChannelsTableCreateCompanionBuilder,
      $$SortedChannelsTableUpdateCompanionBuilder,
      (
        SortedChannelRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $SortedChannelsTable,
          SortedChannelRow
        >,
      ),
      SortedChannelRow,
      PrefetchHooks Function()
    >;
typedef $$ChannelSortingsTableCreateCompanionBuilder =
    ChannelSortingsCompanion Function({
      Value<int> source,
      required int sortedAt,
      required int entries,
      required int categories,
      required int separators,
      required int junk,
      required int typos,
      Value<String?> examples,
    });
typedef $$ChannelSortingsTableUpdateCompanionBuilder =
    ChannelSortingsCompanion Function({
      Value<int> source,
      Value<int> sortedAt,
      Value<int> entries,
      Value<int> categories,
      Value<int> separators,
      Value<int> junk,
      Value<int> typos,
      Value<String?> examples,
    });

class $$ChannelSortingsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $ChannelSortingsTable> {
  $$ChannelSortingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortedAt => $composableBuilder(
    column: $table.sortedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entries => $composableBuilder(
    column: $table.entries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get separators => $composableBuilder(
    column: $table.separators,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get junk => $composableBuilder(
    column: $table.junk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get typos => $composableBuilder(
    column: $table.typos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examples => $composableBuilder(
    column: $table.examples,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChannelSortingsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $ChannelSortingsTable> {
  $$ChannelSortingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortedAt => $composableBuilder(
    column: $table.sortedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entries => $composableBuilder(
    column: $table.entries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get separators => $composableBuilder(
    column: $table.separators,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get junk => $composableBuilder(
    column: $table.junk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get typos => $composableBuilder(
    column: $table.typos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examples => $composableBuilder(
    column: $table.examples,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChannelSortingsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $ChannelSortingsTable> {
  $$ChannelSortingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get sortedAt =>
      $composableBuilder(column: $table.sortedAt, builder: (column) => column);

  GeneratedColumn<int> get entries =>
      $composableBuilder(column: $table.entries, builder: (column) => column);

  GeneratedColumn<int> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => column,
  );

  GeneratedColumn<int> get separators => $composableBuilder(
    column: $table.separators,
    builder: (column) => column,
  );

  GeneratedColumn<int> get junk =>
      $composableBuilder(column: $table.junk, builder: (column) => column);

  GeneratedColumn<int> get typos =>
      $composableBuilder(column: $table.typos, builder: (column) => column);

  GeneratedColumn<String> get examples =>
      $composableBuilder(column: $table.examples, builder: (column) => column);
}

class $$ChannelSortingsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $ChannelSortingsTable,
          ChannelSortingRow,
          $$ChannelSortingsTableFilterComposer,
          $$ChannelSortingsTableOrderingComposer,
          $$ChannelSortingsTableAnnotationComposer,
          $$ChannelSortingsTableCreateCompanionBuilder,
          $$ChannelSortingsTableUpdateCompanionBuilder,
          (
            ChannelSortingRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $ChannelSortingsTable,
              ChannelSortingRow
            >,
          ),
          ChannelSortingRow,
          PrefetchHooks Function()
        > {
  $$ChannelSortingsTableTableManager(
    _$ScreenOneDatabase db,
    $ChannelSortingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelSortingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelSortingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelSortingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> source = const Value.absent(),
                Value<int> sortedAt = const Value.absent(),
                Value<int> entries = const Value.absent(),
                Value<int> categories = const Value.absent(),
                Value<int> separators = const Value.absent(),
                Value<int> junk = const Value.absent(),
                Value<int> typos = const Value.absent(),
                Value<String?> examples = const Value.absent(),
              }) => ChannelSortingsCompanion(
                source: source,
                sortedAt: sortedAt,
                entries: entries,
                categories: categories,
                separators: separators,
                junk: junk,
                typos: typos,
                examples: examples,
              ),
          createCompanionCallback:
              ({
                Value<int> source = const Value.absent(),
                required int sortedAt,
                required int entries,
                required int categories,
                required int separators,
                required int junk,
                required int typos,
                Value<String?> examples = const Value.absent(),
              }) => ChannelSortingsCompanion.insert(
                source: source,
                sortedAt: sortedAt,
                entries: entries,
                categories: categories,
                separators: separators,
                junk: junk,
                typos: typos,
                examples: examples,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChannelSortingsTable, ChannelSortingRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $ChannelSortingsTable,
                    ChannelSortingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChannelSortingsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $ChannelSortingsTable,
      ChannelSortingRow,
      $$ChannelSortingsTableFilterComposer,
      $$ChannelSortingsTableOrderingComposer,
      $$ChannelSortingsTableAnnotationComposer,
      $$ChannelSortingsTableCreateCompanionBuilder,
      $$ChannelSortingsTableUpdateCompanionBuilder,
      (
        ChannelSortingRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $ChannelSortingsTable,
          ChannelSortingRow
        >,
      ),
      ChannelSortingRow,
      PrefetchHooks Function()
    >;
typedef $$PictureFilesTableCreateCompanionBuilder =
    PictureFilesCompanion Function({
      required String key,
      required String url,
      required int bytes,
      required int usedAt,
      Value<int> rowid,
    });
typedef $$PictureFilesTableUpdateCompanionBuilder =
    PictureFilesCompanion Function({
      Value<String> key,
      Value<String> url,
      Value<int> bytes,
      Value<int> usedAt,
      Value<int> rowid,
    });

class $$PictureFilesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $PictureFilesTable> {
  $$PictureFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PictureFilesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $PictureFilesTable> {
  $$PictureFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PictureFilesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $PictureFilesTable> {
  $$PictureFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<int> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => column);
}

class $$PictureFilesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $PictureFilesTable,
          PictureFileRow,
          $$PictureFilesTableFilterComposer,
          $$PictureFilesTableOrderingComposer,
          $$PictureFilesTableAnnotationComposer,
          $$PictureFilesTableCreateCompanionBuilder,
          $$PictureFilesTableUpdateCompanionBuilder,
          (
            PictureFileRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $PictureFilesTable,
              PictureFileRow
            >,
          ),
          PictureFileRow,
          PrefetchHooks Function()
        > {
  $$PictureFilesTableTableManager(
    _$ScreenOneDatabase db,
    $PictureFilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PictureFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PictureFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PictureFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<int> usedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PictureFilesCompanion(
                key: key,
                url: url,
                bytes: bytes,
                usedAt: usedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String url,
                required int bytes,
                required int usedAt,
                Value<int> rowid = const Value.absent(),
              }) => PictureFilesCompanion.insert(
                key: key,
                url: url,
                bytes: bytes,
                usedAt: usedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PictureFilesTable, PictureFileRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $PictureFilesTable,
                    PictureFileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PictureFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $PictureFilesTable,
      PictureFileRow,
      $$PictureFilesTableFilterComposer,
      $$PictureFilesTableOrderingComposer,
      $$PictureFilesTableAnnotationComposer,
      $$PictureFilesTableCreateCompanionBuilder,
      $$PictureFilesTableUpdateCompanionBuilder,
      (
        PictureFileRow,
        BaseReferences<_$ScreenOneDatabase, $PictureFilesTable, PictureFileRow>,
      ),
      PictureFileRow,
      PrefetchHooks Function()
    >;
typedef $$ShownCountriesTableCreateCompanionBuilder =
    ShownCountriesCompanion Function({
      required String sourceId,
      required String country,
      required bool shown,
      required int modifiedAt,
      Value<int> rowid,
    });
typedef $$ShownCountriesTableUpdateCompanionBuilder =
    ShownCountriesCompanion Function({
      Value<String> sourceId,
      Value<String> country,
      Value<bool> shown,
      Value<int> modifiedAt,
      Value<int> rowid,
    });

class $$ShownCountriesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $ShownCountriesTable> {
  $$ShownCountriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get shown => $composableBuilder(
    column: $table.shown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShownCountriesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $ShownCountriesTable> {
  $$ShownCountriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get shown => $composableBuilder(
    column: $table.shown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShownCountriesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $ShownCountriesTable> {
  $$ShownCountriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<bool> get shown =>
      $composableBuilder(column: $table.shown, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$ShownCountriesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $ShownCountriesTable,
          ShownCountryRow,
          $$ShownCountriesTableFilterComposer,
          $$ShownCountriesTableOrderingComposer,
          $$ShownCountriesTableAnnotationComposer,
          $$ShownCountriesTableCreateCompanionBuilder,
          $$ShownCountriesTableUpdateCompanionBuilder,
          (
            ShownCountryRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $ShownCountriesTable,
              ShownCountryRow
            >,
          ),
          ShownCountryRow,
          PrefetchHooks Function()
        > {
  $$ShownCountriesTableTableManager(
    _$ScreenOneDatabase db,
    $ShownCountriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShownCountriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShownCountriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShownCountriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<bool> shown = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShownCountriesCompanion(
                sourceId: sourceId,
                country: country,
                shown: shown,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String country,
                required bool shown,
                required int modifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => ShownCountriesCompanion.insert(
                sourceId: sourceId,
                country: country,
                shown: shown,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShownCountriesTable, ShownCountryRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $ShownCountriesTable,
                    ShownCountryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShownCountriesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $ShownCountriesTable,
      ShownCountryRow,
      $$ShownCountriesTableFilterComposer,
      $$ShownCountriesTableOrderingComposer,
      $$ShownCountriesTableAnnotationComposer,
      $$ShownCountriesTableCreateCompanionBuilder,
      $$ShownCountriesTableUpdateCompanionBuilder,
      (
        ShownCountryRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $ShownCountriesTable,
          ShownCountryRow
        >,
      ),
      ShownCountryRow,
      PrefetchHooks Function()
    >;
typedef $$MyChannelsTableCreateCompanionBuilder = MyChannelsCompanion Function({
  required String sourceId,
  required String channel,
  Value<int?> number,
  required int modifiedAt,
  Value<int> rowid,
});
typedef $$MyChannelsTableUpdateCompanionBuilder = MyChannelsCompanion Function({
  Value<String> sourceId,
  Value<String> channel,
  Value<int?> number,
  Value<int> modifiedAt,
  Value<int> rowid,
});

class $$MyChannelsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $MyChannelsTable> {
  $$MyChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MyChannelsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $MyChannelsTable> {
  $$MyChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MyChannelsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $MyChannelsTable> {
  $$MyChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$MyChannelsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $MyChannelsTable,
          MyChannelRow,
          $$MyChannelsTableFilterComposer,
          $$MyChannelsTableOrderingComposer,
          $$MyChannelsTableAnnotationComposer,
          $$MyChannelsTableCreateCompanionBuilder,
          $$MyChannelsTableUpdateCompanionBuilder,
          (
            MyChannelRow,
            BaseReferences<_$ScreenOneDatabase, $MyChannelsTable, MyChannelRow>,
          ),
          MyChannelRow,
          PrefetchHooks Function()
        > {
  $$MyChannelsTableTableManager(_$ScreenOneDatabase db, $MyChannelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MyChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MyChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MyChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<int?> number = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MyChannelsCompanion(
                sourceId: sourceId,
                channel: channel,
                number: number,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String channel,
                Value<int?> number = const Value.absent(),
                required int modifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => MyChannelsCompanion.insert(
                sourceId: sourceId,
                channel: channel,
                number: number,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MyChannelsTable, MyChannelRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $MyChannelsTable,
                    MyChannelRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MyChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $MyChannelsTable,
      MyChannelRow,
      $$MyChannelsTableFilterComposer,
      $$MyChannelsTableOrderingComposer,
      $$MyChannelsTableAnnotationComposer,
      $$MyChannelsTableCreateCompanionBuilder,
      $$MyChannelsTableUpdateCompanionBuilder,
      (
        MyChannelRow,
        BaseReferences<_$ScreenOneDatabase, $MyChannelsTable, MyChannelRow>,
      ),
      MyChannelRow,
      PrefetchHooks Function()
    >;
typedef $$RecentChannelsTableCreateCompanionBuilder =
    RecentChannelsCompanion Function({
      required String sourceId,
      required String channel,
      required String list,
      required int modifiedAt,
      Value<int> rowid,
    });
typedef $$RecentChannelsTableUpdateCompanionBuilder =
    RecentChannelsCompanion Function({
      Value<String> sourceId,
      Value<String> channel,
      Value<String> list,
      Value<int> modifiedAt,
      Value<int> rowid,
    });

class $$RecentChannelsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $RecentChannelsTable> {
  $$RecentChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get list => $composableBuilder(
    column: $table.list,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentChannelsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $RecentChannelsTable> {
  $$RecentChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get list => $composableBuilder(
    column: $table.list,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentChannelsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $RecentChannelsTable> {
  $$RecentChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<String> get list =>
      $composableBuilder(column: $table.list, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$RecentChannelsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $RecentChannelsTable,
          RecentChannelRow,
          $$RecentChannelsTableFilterComposer,
          $$RecentChannelsTableOrderingComposer,
          $$RecentChannelsTableAnnotationComposer,
          $$RecentChannelsTableCreateCompanionBuilder,
          $$RecentChannelsTableUpdateCompanionBuilder,
          (
            RecentChannelRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $RecentChannelsTable,
              RecentChannelRow
            >,
          ),
          RecentChannelRow,
          PrefetchHooks Function()
        > {
  $$RecentChannelsTableTableManager(
    _$ScreenOneDatabase db,
    $RecentChannelsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<String> list = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentChannelsCompanion(
                sourceId: sourceId,
                channel: channel,
                list: list,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String channel,
                required String list,
                required int modifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecentChannelsCompanion.insert(
                sourceId: sourceId,
                channel: channel,
                list: list,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentChannelsTable, RecentChannelRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $RecentChannelsTable,
                    RecentChannelRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $RecentChannelsTable,
      RecentChannelRow,
      $$RecentChannelsTableFilterComposer,
      $$RecentChannelsTableOrderingComposer,
      $$RecentChannelsTableAnnotationComposer,
      $$RecentChannelsTableCreateCompanionBuilder,
      $$RecentChannelsTableUpdateCompanionBuilder,
      (
        RecentChannelRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $RecentChannelsTable,
          RecentChannelRow
        >,
      ),
      RecentChannelRow,
      PrefetchHooks Function()
    >;
typedef $$GivenNoticesTableCreateCompanionBuilder =
    GivenNoticesCompanion Function({
      required String sourceId,
      required String notice,
      required int givenAt,
      Value<int> rowid,
    });
typedef $$GivenNoticesTableUpdateCompanionBuilder =
    GivenNoticesCompanion Function({
      Value<String> sourceId,
      Value<String> notice,
      Value<int> givenAt,
      Value<int> rowid,
    });

class $$GivenNoticesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $GivenNoticesTable> {
  $$GivenNoticesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notice => $composableBuilder(
    column: $table.notice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get givenAt => $composableBuilder(
    column: $table.givenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GivenNoticesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $GivenNoticesTable> {
  $$GivenNoticesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notice => $composableBuilder(
    column: $table.notice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get givenAt => $composableBuilder(
    column: $table.givenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GivenNoticesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $GivenNoticesTable> {
  $$GivenNoticesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get notice =>
      $composableBuilder(column: $table.notice, builder: (column) => column);

  GeneratedColumn<int> get givenAt =>
      $composableBuilder(column: $table.givenAt, builder: (column) => column);
}

class $$GivenNoticesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $GivenNoticesTable,
          GivenNoticeRow,
          $$GivenNoticesTableFilterComposer,
          $$GivenNoticesTableOrderingComposer,
          $$GivenNoticesTableAnnotationComposer,
          $$GivenNoticesTableCreateCompanionBuilder,
          $$GivenNoticesTableUpdateCompanionBuilder,
          (
            GivenNoticeRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $GivenNoticesTable,
              GivenNoticeRow
            >,
          ),
          GivenNoticeRow,
          PrefetchHooks Function()
        > {
  $$GivenNoticesTableTableManager(
    _$ScreenOneDatabase db,
    $GivenNoticesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GivenNoticesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GivenNoticesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GivenNoticesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> notice = const Value.absent(),
                Value<int> givenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GivenNoticesCompanion(
                sourceId: sourceId,
                notice: notice,
                givenAt: givenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String notice,
                required int givenAt,
                Value<int> rowid = const Value.absent(),
              }) => GivenNoticesCompanion.insert(
                sourceId: sourceId,
                notice: notice,
                givenAt: givenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GivenNoticesTable, GivenNoticeRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $GivenNoticesTable,
                    GivenNoticeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GivenNoticesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $GivenNoticesTable,
      GivenNoticeRow,
      $$GivenNoticesTableFilterComposer,
      $$GivenNoticesTableOrderingComposer,
      $$GivenNoticesTableAnnotationComposer,
      $$GivenNoticesTableCreateCompanionBuilder,
      $$GivenNoticesTableUpdateCompanionBuilder,
      (
        GivenNoticeRow,
        BaseReferences<_$ScreenOneDatabase, $GivenNoticesTable, GivenNoticeRow>,
      ),
      GivenNoticeRow,
      PrefetchHooks Function()
    >;

class $ScreenOneDatabaseManager {
  final _$ScreenOneDatabase _db;
  $ScreenOneDatabaseManager(this._db);
  $$SourcesTableTableManager get sources =>
      $$SourcesTableTableManager(_db, _db.sources);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$CatalogItemsTableTableManager get catalogItems =>
      $$CatalogItemsTableTableManager(_db, _db.catalogItems);
  $$CatalogImportsTableTableManager get catalogImports =>
      $$CatalogImportsTableTableManager(_db, _db.catalogImports);
  $$GuideChannelsTableTableManager get guideChannels =>
      $$GuideChannelsTableTableManager(_db, _db.guideChannels);
  $$GuideProgramsTableTableManager get guidePrograms =>
      $$GuideProgramsTableTableManager(_db, _db.guidePrograms);
  $$GuideImportsTableTableManager get guideImports =>
      $$GuideImportsTableTableManager(_db, _db.guideImports);
  $$SortedChannelsTableTableManager get sortedChannels =>
      $$SortedChannelsTableTableManager(_db, _db.sortedChannels);
  $$ChannelSortingsTableTableManager get channelSortings =>
      $$ChannelSortingsTableTableManager(_db, _db.channelSortings);
  $$PictureFilesTableTableManager get pictureFiles =>
      $$PictureFilesTableTableManager(_db, _db.pictureFiles);
  $$ShownCountriesTableTableManager get shownCountries =>
      $$ShownCountriesTableTableManager(_db, _db.shownCountries);
  $$MyChannelsTableTableManager get myChannels =>
      $$MyChannelsTableTableManager(_db, _db.myChannels);
  $$RecentChannelsTableTableManager get recentChannels =>
      $$RecentChannelsTableTableManager(_db, _db.recentChannels);
  $$GivenNoticesTableTableManager get givenNotices =>
      $$GivenNoticesTableTableManager(_db, _db.givenNotices);
}
