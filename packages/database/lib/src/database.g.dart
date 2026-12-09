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

abstract class _$ScreenOneDatabase extends GeneratedDatabase {
  _$ScreenOneDatabase(QueryExecutor e) : super(e);
  $ScreenOneDatabaseManager get managers => $ScreenOneDatabaseManager(this);
  late final $SourcesTable sources = $SourcesTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $CatalogItemsTable catalogItems = $CatalogItemsTable(this);
  late final $CatalogImportsTable catalogImports = $CatalogImportsTable(this);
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
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sources,
    categories,
    catalogItems,
    catalogImports,
    catalogItemsKey,
    catalogItemsCategory,
    catalogItemsAdded,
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
}
