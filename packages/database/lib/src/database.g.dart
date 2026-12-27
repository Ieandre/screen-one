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

class $PlaylistVideosTable extends PlaylistVideos
    with TableInfo<$PlaylistVideosTable, PlaylistVideoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistVideosTable(this.attachedDatabase, [this._alias]);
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
      ).withConverter<CatalogKind>($PlaylistVideosTable.$converterkind);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeMeta = const VerificationMeta('place');
  @override
  late final GeneratedColumn<int> place = GeneratedColumn<int>(
    'place',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<int> seriesId = GeneratedColumn<int>(
    'series_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pictureMeta = const VerificationMeta(
    'picture',
  );
  @override
  late final GeneratedColumn<String> picture = GeneratedColumn<String>(
    'picture',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    source,
    kind,
    itemId,
    place,
    file,
    seriesId,
    season,
    number,
    title,
    picture,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_videos';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistVideoRow> instance, {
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
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('place')) {
      context.handle(
        _placeMeta,
        place.isAcceptableOrUnknown(data['place']!, _placeMeta),
      );
    } else if (isInserting) {
      context.missing(_placeMeta);
    }
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    } else if (isInserting) {
      context.missing(_fileMeta);
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    }
    if (data.containsKey('season')) {
      context.handle(
        _seasonMeta,
        season.isAcceptableOrUnknown(data['season']!, _seasonMeta),
      );
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('picture')) {
      context.handle(
        _pictureMeta,
        picture.isAcceptableOrUnknown(data['picture']!, _pictureMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {source, kind, itemId};
  @override
  PlaylistVideoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistVideoRow(
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source'],
      )!,
      kind: $PlaylistVideosTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      )!,
      place: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}place'],
      )!,
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}series_id'],
      ),
      season: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season'],
      ),
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      picture: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}picture'],
      ),
    );
  }

  @override
  $PlaylistVideosTable createAlias(String alias) {
    return $PlaylistVideosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
  @override
  bool get withoutRowId => true;
}

class PlaylistVideoRow extends DataClass
    implements Insertable<PlaylistVideoRow> {
  /// The source the video belongs to: its key in [Sources].
  final int source;

  /// The part of the catalog.
  final CatalogKind kind;

  /// The identifier of the channel, the movie or the episode.
  final int itemId;

  /// The number of its place, in the vault.
  final int place;

  /// The name of its file there; empty when the place says it all.
  final String file;

  /// Episodes: the identifier of the series.
  final int? seriesId;

  /// Episodes: the number of the season.
  final int? season;

  /// Episodes: the number in the season.
  final int? number;

  /// Episodes: the title.
  final String? title;

  /// Episodes: a picture.
  final String? picture;
  const PlaylistVideoRow({
    required this.source,
    required this.kind,
    required this.itemId,
    required this.place,
    required this.file,
    this.seriesId,
    this.season,
    this.number,
    this.title,
    this.picture,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source'] = Variable<int>(source);
    {
      map['kind'] = Variable<int>(
        $PlaylistVideosTable.$converterkind.toSql(kind),
      );
    }
    map['item_id'] = Variable<int>(itemId);
    map['place'] = Variable<int>(place);
    map['file'] = Variable<String>(file);
    if (!nullToAbsent || seriesId != null) {
      map['series_id'] = Variable<int>(seriesId);
    }
    if (!nullToAbsent || season != null) {
      map['season'] = Variable<int>(season);
    }
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<int>(number);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || picture != null) {
      map['picture'] = Variable<String>(picture);
    }
    return map;
  }

  PlaylistVideosCompanion toCompanion(bool nullToAbsent) {
    return PlaylistVideosCompanion(
      source: Value(source),
      kind: Value(kind),
      itemId: Value(itemId),
      place: Value(place),
      file: Value(file),
      seriesId: seriesId == null && nullToAbsent
          ? const Value.absent()
          : Value(seriesId),
      season: season == null && nullToAbsent
          ? const Value.absent()
          : Value(season),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      picture: picture == null && nullToAbsent
          ? const Value.absent()
          : Value(picture),
    );
  }

  factory PlaylistVideoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistVideoRow(
      source: serializer.fromJson<int>(json['source']),
      kind: $PlaylistVideosTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      itemId: serializer.fromJson<int>(json['itemId']),
      place: serializer.fromJson<int>(json['place']),
      file: serializer.fromJson<String>(json['file']),
      seriesId: serializer.fromJson<int?>(json['seriesId']),
      season: serializer.fromJson<int?>(json['season']),
      number: serializer.fromJson<int?>(json['number']),
      title: serializer.fromJson<String?>(json['title']),
      picture: serializer.fromJson<String?>(json['picture']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source': serializer.toJson<int>(source),
      'kind': serializer.toJson<int>(
        $PlaylistVideosTable.$converterkind.toJson(kind),
      ),
      'itemId': serializer.toJson<int>(itemId),
      'place': serializer.toJson<int>(place),
      'file': serializer.toJson<String>(file),
      'seriesId': serializer.toJson<int?>(seriesId),
      'season': serializer.toJson<int?>(season),
      'number': serializer.toJson<int?>(number),
      'title': serializer.toJson<String?>(title),
      'picture': serializer.toJson<String?>(picture),
    };
  }

  PlaylistVideoRow copyWith({
    int? source,
    CatalogKind? kind,
    int? itemId,
    int? place,
    String? file,
    Value<int?> seriesId = const Value.absent(),
    Value<int?> season = const Value.absent(),
    Value<int?> number = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> picture = const Value.absent(),
  }) => PlaylistVideoRow(
    source: source ?? this.source,
    kind: kind ?? this.kind,
    itemId: itemId ?? this.itemId,
    place: place ?? this.place,
    file: file ?? this.file,
    seriesId: seriesId.present ? seriesId.value : this.seriesId,
    season: season.present ? season.value : this.season,
    number: number.present ? number.value : this.number,
    title: title.present ? title.value : this.title,
    picture: picture.present ? picture.value : this.picture,
  );
  PlaylistVideoRow copyWithCompanion(PlaylistVideosCompanion data) {
    return PlaylistVideoRow(
      source: data.source.present ? data.source.value : this.source,
      kind: data.kind.present ? data.kind.value : this.kind,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      place: data.place.present ? data.place.value : this.place,
      file: data.file.present ? data.file.value : this.file,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      season: data.season.present ? data.season.value : this.season,
      number: data.number.present ? data.number.value : this.number,
      title: data.title.present ? data.title.value : this.title,
      picture: data.picture.present ? data.picture.value : this.picture,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistVideoRow(')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('itemId: $itemId, ')
          ..write('place: $place, ')
          ..write('file: $file, ')
          ..write('seriesId: $seriesId, ')
          ..write('season: $season, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('picture: $picture')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    source,
    kind,
    itemId,
    place,
    file,
    seriesId,
    season,
    number,
    title,
    picture,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistVideoRow &&
          other.source == this.source &&
          other.kind == this.kind &&
          other.itemId == this.itemId &&
          other.place == this.place &&
          other.file == this.file &&
          other.seriesId == this.seriesId &&
          other.season == this.season &&
          other.number == this.number &&
          other.title == this.title &&
          other.picture == this.picture);
}

class PlaylistVideosCompanion extends UpdateCompanion<PlaylistVideoRow> {
  final Value<int> source;
  final Value<CatalogKind> kind;
  final Value<int> itemId;
  final Value<int> place;
  final Value<String> file;
  final Value<int?> seriesId;
  final Value<int?> season;
  final Value<int?> number;
  final Value<String?> title;
  final Value<String?> picture;
  const PlaylistVideosCompanion({
    this.source = const Value.absent(),
    this.kind = const Value.absent(),
    this.itemId = const Value.absent(),
    this.place = const Value.absent(),
    this.file = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.season = const Value.absent(),
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    this.picture = const Value.absent(),
  });
  PlaylistVideosCompanion.insert({
    required int source,
    required CatalogKind kind,
    required int itemId,
    required int place,
    required String file,
    this.seriesId = const Value.absent(),
    this.season = const Value.absent(),
    this.number = const Value.absent(),
    this.title = const Value.absent(),
    this.picture = const Value.absent(),
  }) : source = Value(source),
       kind = Value(kind),
       itemId = Value(itemId),
       place = Value(place),
       file = Value(file);
  static Insertable<PlaylistVideoRow> custom({
    Expression<int>? source,
    Expression<int>? kind,
    Expression<int>? itemId,
    Expression<int>? place,
    Expression<String>? file,
    Expression<int>? seriesId,
    Expression<int>? season,
    Expression<int>? number,
    Expression<String>? title,
    Expression<String>? picture,
  }) {
    return RawValuesInsertable({
      if (source != null) 'source': source,
      if (kind != null) 'kind': kind,
      if (itemId != null) 'item_id': itemId,
      if (place != null) 'place': place,
      if (file != null) 'file': file,
      if (seriesId != null) 'series_id': seriesId,
      if (season != null) 'season': season,
      if (number != null) 'number': number,
      if (title != null) 'title': title,
      if (picture != null) 'picture': picture,
    });
  }

  PlaylistVideosCompanion copyWith({
    Value<int>? source,
    Value<CatalogKind>? kind,
    Value<int>? itemId,
    Value<int>? place,
    Value<String>? file,
    Value<int?>? seriesId,
    Value<int?>? season,
    Value<int?>? number,
    Value<String?>? title,
    Value<String?>? picture,
  }) {
    return PlaylistVideosCompanion(
      source: source ?? this.source,
      kind: kind ?? this.kind,
      itemId: itemId ?? this.itemId,
      place: place ?? this.place,
      file: file ?? this.file,
      seriesId: seriesId ?? this.seriesId,
      season: season ?? this.season,
      number: number ?? this.number,
      title: title ?? this.title,
      picture: picture ?? this.picture,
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
        $PlaylistVideosTable.$converterkind.toSql(kind.value),
      );
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (place.present) {
      map['place'] = Variable<int>(place.value);
    }
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<int>(seriesId.value);
    }
    if (season.present) {
      map['season'] = Variable<int>(season.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (picture.present) {
      map['picture'] = Variable<String>(picture.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistVideosCompanion(')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('itemId: $itemId, ')
          ..write('place: $place, ')
          ..write('file: $file, ')
          ..write('seriesId: $seriesId, ')
          ..write('season: $season, ')
          ..write('number: $number, ')
          ..write('title: $title, ')
          ..write('picture: $picture')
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
  static const VerificationMeta _countryNumberMeta = const VerificationMeta(
    'countryNumber',
  );
  @override
  late final GeneratedColumn<int> countryNumber = GeneratedColumn<int>(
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
    countryNumber,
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
        _countryNumberMeta,
        countryNumber.isAcceptableOrUnknown(
          data['tnt_number']!,
          _countryNumberMeta,
        ),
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
      countryNumber: attachedDatabase.typeMapping.read(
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

  /// Number in its country (the TNT in France). Its column keeps the name
  /// it had when only France was numbered.
  final int? countryNumber;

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
    this.countryNumber,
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
    if (!nullToAbsent || countryNumber != null) {
      map['tnt_number'] = Variable<int>(countryNumber);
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
      countryNumber: countryNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(countryNumber),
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
      countryNumber: serializer.fromJson<int?>(json['countryNumber']),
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
      'countryNumber': serializer.toJson<int?>(countryNumber),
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
    Value<int?> countryNumber = const Value.absent(),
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
    countryNumber: countryNumber.present
        ? countryNumber.value
        : this.countryNumber,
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
      countryNumber: data.countryNumber.present
          ? data.countryNumber.value
          : this.countryNumber,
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
          ..write('countryNumber: $countryNumber, ')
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
    countryNumber,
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
          other.countryNumber == this.countryNumber &&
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
  final Value<int?> countryNumber;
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
    this.countryNumber = const Value.absent(),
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
    this.countryNumber = const Value.absent(),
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
    Expression<int>? countryNumber,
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
      if (countryNumber != null) 'tnt_number': countryNumber,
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
    Value<int?>? countryNumber,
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
      countryNumber: countryNumber ?? this.countryNumber,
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
    if (countryNumber.present) {
      map['tnt_number'] = Variable<int>(countryNumber.value);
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
          ..write('countryNumber: $countryNumber, ')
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
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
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
  List<GeneratedColumn> get $columns => [
    profileId,
    sourceId,
    channel,
    list,
    modifiedAt,
  ];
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
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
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
  Set<GeneratedColumn> get $primaryKey => {profileId, sourceId, channel};
  @override
  RecentChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentChannelRow(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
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
  /// The profile it belongs to.
  final String profileId;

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
    required this.profileId,
    required this.sourceId,
    required this.channel,
    required this.list,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<String>(profileId);
    map['source_id'] = Variable<String>(sourceId);
    map['channel'] = Variable<String>(channel);
    map['list'] = Variable<String>(list);
    map['modified_at'] = Variable<int>(modifiedAt);
    return map;
  }

  RecentChannelsCompanion toCompanion(bool nullToAbsent) {
    return RecentChannelsCompanion(
      profileId: Value(profileId),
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
      profileId: serializer.fromJson<String>(json['profileId']),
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
      'profileId': serializer.toJson<String>(profileId),
      'sourceId': serializer.toJson<String>(sourceId),
      'channel': serializer.toJson<String>(channel),
      'list': serializer.toJson<String>(list),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
    };
  }

  RecentChannelRow copyWith({
    String? profileId,
    String? sourceId,
    String? channel,
    String? list,
    int? modifiedAt,
  }) => RecentChannelRow(
    profileId: profileId ?? this.profileId,
    sourceId: sourceId ?? this.sourceId,
    channel: channel ?? this.channel,
    list: list ?? this.list,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  RecentChannelRow copyWithCompanion(RecentChannelsCompanion data) {
    return RecentChannelRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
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
          ..write('profileId: $profileId, ')
          ..write('sourceId: $sourceId, ')
          ..write('channel: $channel, ')
          ..write('list: $list, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(profileId, sourceId, channel, list, modifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentChannelRow &&
          other.profileId == this.profileId &&
          other.sourceId == this.sourceId &&
          other.channel == this.channel &&
          other.list == this.list &&
          other.modifiedAt == this.modifiedAt);
}

class RecentChannelsCompanion extends UpdateCompanion<RecentChannelRow> {
  final Value<String> profileId;
  final Value<String> sourceId;
  final Value<String> channel;
  final Value<String> list;
  final Value<int> modifiedAt;
  final Value<int> rowid;
  const RecentChannelsCompanion({
    this.profileId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.channel = const Value.absent(),
    this.list = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentChannelsCompanion.insert({
    required String profileId,
    required String sourceId,
    required String channel,
    required String list,
    required int modifiedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       sourceId = Value(sourceId),
       channel = Value(channel),
       list = Value(list),
       modifiedAt = Value(modifiedAt);
  static Insertable<RecentChannelRow> custom({
    Expression<String>? profileId,
    Expression<String>? sourceId,
    Expression<String>? channel,
    Expression<String>? list,
    Expression<int>? modifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (sourceId != null) 'source_id': sourceId,
      if (channel != null) 'channel': channel,
      if (list != null) 'list': list,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentChannelsCompanion copyWith({
    Value<String>? profileId,
    Value<String>? sourceId,
    Value<String>? channel,
    Value<String>? list,
    Value<int>? modifiedAt,
    Value<int>? rowid,
  }) {
    return RecentChannelsCompanion(
      profileId: profileId ?? this.profileId,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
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
          ..write('profileId: $profileId, ')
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

class $WorksTable extends Works with TableInfo<$WorksTable, WorkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorksTable(this.attachedDatabase, [this._alias]);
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
      ).withConverter<CatalogKind>($WorksTable.$converterkind);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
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
  static const VerificationMeta _titleKeyMeta = const VerificationMeta(
    'titleKey',
  );
  @override
  late final GeneratedColumn<String> titleKey = GeneratedColumn<String>(
    'title_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _posterMeta = const VerificationMeta('poster');
  @override
  late final GeneratedColumn<String> poster = GeneratedColumn<String>(
    'poster',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backdropMeta = const VerificationMeta(
    'backdrop',
  );
  @override
  late final GeneratedColumn<String> backdrop = GeneratedColumn<String>(
    'backdrop',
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
  static const VerificationMeta _languagesMeta = const VerificationMeta(
    'languages',
  );
  @override
  late final GeneratedColumn<String> languages = GeneratedColumn<String>(
    'languages',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genresMeta = const VerificationMeta('genres');
  @override
  late final GeneratedColumn<String> genres = GeneratedColumn<String>(
    'genres',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plotMeta = const VerificationMeta('plot');
  @override
  late final GeneratedColumn<String> plot = GeneratedColumn<String>(
    'plot',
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
  static const VerificationMeta _rankPopularityMeta = const VerificationMeta(
    'rankPopularity',
  );
  @override
  late final GeneratedColumn<int> rankPopularity = GeneratedColumn<int>(
    'rank_popularity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rankRatingMeta = const VerificationMeta(
    'rankRating',
  );
  @override
  late final GeneratedColumn<int> rankRating = GeneratedColumn<int>(
    'rank_rating',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rankReleasedMeta = const VerificationMeta(
    'rankReleased',
  );
  @override
  late final GeneratedColumn<int> rankReleased = GeneratedColumn<int>(
    'rank_released',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aloneMeta = const VerificationMeta('alone');
  @override
  late final GeneratedColumn<String> alone = GeneratedColumn<String>(
    'alone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    kind,
    key,
    title,
    titleKey,
    year,
    releasedAt,
    poster,
    backdrop,
    addedAt,
    languages,
    genres,
    plot,
    versions,
    rankPopularity,
    rankRating,
    rankReleased,
    page,
    alone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'works';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkRow> instance, {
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
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('title_key')) {
      context.handle(
        _titleKeyMeta,
        titleKey.isAcceptableOrUnknown(data['title_key']!, _titleKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_titleKeyMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('released_at')) {
      context.handle(
        _releasedAtMeta,
        releasedAt.isAcceptableOrUnknown(data['released_at']!, _releasedAtMeta),
      );
    }
    if (data.containsKey('poster')) {
      context.handle(
        _posterMeta,
        poster.isAcceptableOrUnknown(data['poster']!, _posterMeta),
      );
    }
    if (data.containsKey('backdrop')) {
      context.handle(
        _backdropMeta,
        backdrop.isAcceptableOrUnknown(data['backdrop']!, _backdropMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    if (data.containsKey('languages')) {
      context.handle(
        _languagesMeta,
        languages.isAcceptableOrUnknown(data['languages']!, _languagesMeta),
      );
    } else if (isInserting) {
      context.missing(_languagesMeta);
    }
    if (data.containsKey('genres')) {
      context.handle(
        _genresMeta,
        genres.isAcceptableOrUnknown(data['genres']!, _genresMeta),
      );
    } else if (isInserting) {
      context.missing(_genresMeta);
    }
    if (data.containsKey('plot')) {
      context.handle(
        _plotMeta,
        plot.isAcceptableOrUnknown(data['plot']!, _plotMeta),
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
    if (data.containsKey('rank_popularity')) {
      context.handle(
        _rankPopularityMeta,
        rankPopularity.isAcceptableOrUnknown(
          data['rank_popularity']!,
          _rankPopularityMeta,
        ),
      );
    }
    if (data.containsKey('rank_rating')) {
      context.handle(
        _rankRatingMeta,
        rankRating.isAcceptableOrUnknown(data['rank_rating']!, _rankRatingMeta),
      );
    }
    if (data.containsKey('rank_released')) {
      context.handle(
        _rankReleasedMeta,
        rankReleased.isAcceptableOrUnknown(
          data['rank_released']!,
          _rankReleasedMeta,
        ),
      );
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    }
    if (data.containsKey('alone')) {
      context.handle(
        _aloneMeta,
        alone.isAcceptableOrUnknown(data['alone']!, _aloneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source'],
      )!,
      kind: $WorksTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      titleKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_key'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      releasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}released_at'],
      ),
      poster: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster'],
      ),
      backdrop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backdrop'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      ),
      languages: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}languages'],
      )!,
      genres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres'],
      )!,
      plot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plot'],
      ),
      versions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}versions'],
      )!,
      rankPopularity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank_popularity'],
      ),
      rankRating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank_rating'],
      ),
      rankReleased: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank_released'],
      ),
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      ),
      alone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alone'],
      ),
    );
  }

  @override
  $WorksTable createAlias(String alias) {
    return $WorksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
}

class WorkRow extends DataClass implements Insertable<WorkRow> {
  /// Row number. It changes at each import.
  final int id;

  /// The source the work belongs to: its key in [Sources].
  final int source;

  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The stable key of the work.
  final String key;

  /// The clean title.
  final String title;

  /// The title reduced to its letters and digits, to compare and sort.
  final String titleKey;

  /// The year, when the provider gives it.
  final int? year;

  /// When it came out, in seconds since 1970, UTC: the provider's date of a
  /// series, else the first day of its year. Null when neither is known.
  final int? releasedAt;

  /// The provider's poster.
  final String? poster;

  /// The provider's backdrop.
  final String? backdrop;

  /// When its last version was added, in seconds since 1970, UTC.
  final int? addedAt;

  /// The languages of the lists that hold it, each between commas
  /// (`,fr,en,`): a language is found with `LIKE '%,fr,%'`.
  final String languages;

  /// The genres the provider gives, by name, each between commas.
  final String genres;

  /// The provider's summary.
  final String? plot;

  /// The versions, as a JSON list of `WorkVersion`.
  final String versions;

  /// The popularity of its match in the metadata source, in thousandths;
  /// null when it has none. Copied from [TitleSummaries], so that a page
  /// in this order reads an index instead of sorting the whole catalog.
  final int? rankPopularity;

  /// Its place in « Mieux notés »: the rating of its match, ahead when
  /// enough people voted, the number of votes breaking ties; null without
  /// a rating. Copied from [TitleSummaries].
  final int? rankRating;

  /// When it came out, in seconds since 1970, UTC: the date of its match,
  /// else [releasedAt]. Copied from [TitleSummaries].
  final int? rankReleased;

  /// The row number of the work whose page shows this one, of the same
  /// title under another name (`WorkPages`); null when it has its own page.
  final int? page;

  /// Its own [languages], [versions] and [addedAt], as a JSON list, when
  /// its page shows other works too: those columns then hold what all of
  /// them have.
  final String? alone;
  const WorkRow({
    required this.id,
    required this.source,
    required this.kind,
    required this.key,
    required this.title,
    required this.titleKey,
    this.year,
    this.releasedAt,
    this.poster,
    this.backdrop,
    this.addedAt,
    required this.languages,
    required this.genres,
    this.plot,
    required this.versions,
    this.rankPopularity,
    this.rankRating,
    this.rankReleased,
    this.page,
    this.alone,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source'] = Variable<int>(source);
    {
      map['kind'] = Variable<int>($WorksTable.$converterkind.toSql(kind));
    }
    map['key'] = Variable<String>(key);
    map['title'] = Variable<String>(title);
    map['title_key'] = Variable<String>(titleKey);
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || releasedAt != null) {
      map['released_at'] = Variable<int>(releasedAt);
    }
    if (!nullToAbsent || poster != null) {
      map['poster'] = Variable<String>(poster);
    }
    if (!nullToAbsent || backdrop != null) {
      map['backdrop'] = Variable<String>(backdrop);
    }
    if (!nullToAbsent || addedAt != null) {
      map['added_at'] = Variable<int>(addedAt);
    }
    map['languages'] = Variable<String>(languages);
    map['genres'] = Variable<String>(genres);
    if (!nullToAbsent || plot != null) {
      map['plot'] = Variable<String>(plot);
    }
    map['versions'] = Variable<String>(versions);
    if (!nullToAbsent || rankPopularity != null) {
      map['rank_popularity'] = Variable<int>(rankPopularity);
    }
    if (!nullToAbsent || rankRating != null) {
      map['rank_rating'] = Variable<int>(rankRating);
    }
    if (!nullToAbsent || rankReleased != null) {
      map['rank_released'] = Variable<int>(rankReleased);
    }
    if (!nullToAbsent || page != null) {
      map['page'] = Variable<int>(page);
    }
    if (!nullToAbsent || alone != null) {
      map['alone'] = Variable<String>(alone);
    }
    return map;
  }

  WorksCompanion toCompanion(bool nullToAbsent) {
    return WorksCompanion(
      id: Value(id),
      source: Value(source),
      kind: Value(kind),
      key: Value(key),
      title: Value(title),
      titleKey: Value(titleKey),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      releasedAt: releasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(releasedAt),
      poster: poster == null && nullToAbsent
          ? const Value.absent()
          : Value(poster),
      backdrop: backdrop == null && nullToAbsent
          ? const Value.absent()
          : Value(backdrop),
      addedAt: addedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(addedAt),
      languages: Value(languages),
      genres: Value(genres),
      plot: plot == null && nullToAbsent ? const Value.absent() : Value(plot),
      versions: Value(versions),
      rankPopularity: rankPopularity == null && nullToAbsent
          ? const Value.absent()
          : Value(rankPopularity),
      rankRating: rankRating == null && nullToAbsent
          ? const Value.absent()
          : Value(rankRating),
      rankReleased: rankReleased == null && nullToAbsent
          ? const Value.absent()
          : Value(rankReleased),
      page: page == null && nullToAbsent ? const Value.absent() : Value(page),
      alone: alone == null && nullToAbsent
          ? const Value.absent()
          : Value(alone),
    );
  }

  factory WorkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkRow(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<int>(json['source']),
      kind: $WorksTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      key: serializer.fromJson<String>(json['key']),
      title: serializer.fromJson<String>(json['title']),
      titleKey: serializer.fromJson<String>(json['titleKey']),
      year: serializer.fromJson<int?>(json['year']),
      releasedAt: serializer.fromJson<int?>(json['releasedAt']),
      poster: serializer.fromJson<String?>(json['poster']),
      backdrop: serializer.fromJson<String?>(json['backdrop']),
      addedAt: serializer.fromJson<int?>(json['addedAt']),
      languages: serializer.fromJson<String>(json['languages']),
      genres: serializer.fromJson<String>(json['genres']),
      plot: serializer.fromJson<String?>(json['plot']),
      versions: serializer.fromJson<String>(json['versions']),
      rankPopularity: serializer.fromJson<int?>(json['rankPopularity']),
      rankRating: serializer.fromJson<int?>(json['rankRating']),
      rankReleased: serializer.fromJson<int?>(json['rankReleased']),
      page: serializer.fromJson<int?>(json['page']),
      alone: serializer.fromJson<String?>(json['alone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<int>(source),
      'kind': serializer.toJson<int>($WorksTable.$converterkind.toJson(kind)),
      'key': serializer.toJson<String>(key),
      'title': serializer.toJson<String>(title),
      'titleKey': serializer.toJson<String>(titleKey),
      'year': serializer.toJson<int?>(year),
      'releasedAt': serializer.toJson<int?>(releasedAt),
      'poster': serializer.toJson<String?>(poster),
      'backdrop': serializer.toJson<String?>(backdrop),
      'addedAt': serializer.toJson<int?>(addedAt),
      'languages': serializer.toJson<String>(languages),
      'genres': serializer.toJson<String>(genres),
      'plot': serializer.toJson<String?>(plot),
      'versions': serializer.toJson<String>(versions),
      'rankPopularity': serializer.toJson<int?>(rankPopularity),
      'rankRating': serializer.toJson<int?>(rankRating),
      'rankReleased': serializer.toJson<int?>(rankReleased),
      'page': serializer.toJson<int?>(page),
      'alone': serializer.toJson<String?>(alone),
    };
  }

  WorkRow copyWith({
    int? id,
    int? source,
    CatalogKind? kind,
    String? key,
    String? title,
    String? titleKey,
    Value<int?> year = const Value.absent(),
    Value<int?> releasedAt = const Value.absent(),
    Value<String?> poster = const Value.absent(),
    Value<String?> backdrop = const Value.absent(),
    Value<int?> addedAt = const Value.absent(),
    String? languages,
    String? genres,
    Value<String?> plot = const Value.absent(),
    String? versions,
    Value<int?> rankPopularity = const Value.absent(),
    Value<int?> rankRating = const Value.absent(),
    Value<int?> rankReleased = const Value.absent(),
    Value<int?> page = const Value.absent(),
    Value<String?> alone = const Value.absent(),
  }) => WorkRow(
    id: id ?? this.id,
    source: source ?? this.source,
    kind: kind ?? this.kind,
    key: key ?? this.key,
    title: title ?? this.title,
    titleKey: titleKey ?? this.titleKey,
    year: year.present ? year.value : this.year,
    releasedAt: releasedAt.present ? releasedAt.value : this.releasedAt,
    poster: poster.present ? poster.value : this.poster,
    backdrop: backdrop.present ? backdrop.value : this.backdrop,
    addedAt: addedAt.present ? addedAt.value : this.addedAt,
    languages: languages ?? this.languages,
    genres: genres ?? this.genres,
    plot: plot.present ? plot.value : this.plot,
    versions: versions ?? this.versions,
    rankPopularity: rankPopularity.present
        ? rankPopularity.value
        : this.rankPopularity,
    rankRating: rankRating.present ? rankRating.value : this.rankRating,
    rankReleased: rankReleased.present ? rankReleased.value : this.rankReleased,
    page: page.present ? page.value : this.page,
    alone: alone.present ? alone.value : this.alone,
  );
  WorkRow copyWithCompanion(WorksCompanion data) {
    return WorkRow(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      kind: data.kind.present ? data.kind.value : this.kind,
      key: data.key.present ? data.key.value : this.key,
      title: data.title.present ? data.title.value : this.title,
      titleKey: data.titleKey.present ? data.titleKey.value : this.titleKey,
      year: data.year.present ? data.year.value : this.year,
      releasedAt: data.releasedAt.present
          ? data.releasedAt.value
          : this.releasedAt,
      poster: data.poster.present ? data.poster.value : this.poster,
      backdrop: data.backdrop.present ? data.backdrop.value : this.backdrop,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      languages: data.languages.present ? data.languages.value : this.languages,
      genres: data.genres.present ? data.genres.value : this.genres,
      plot: data.plot.present ? data.plot.value : this.plot,
      versions: data.versions.present ? data.versions.value : this.versions,
      rankPopularity: data.rankPopularity.present
          ? data.rankPopularity.value
          : this.rankPopularity,
      rankRating: data.rankRating.present
          ? data.rankRating.value
          : this.rankRating,
      rankReleased: data.rankReleased.present
          ? data.rankReleased.value
          : this.rankReleased,
      page: data.page.present ? data.page.value : this.page,
      alone: data.alone.present ? data.alone.value : this.alone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkRow(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('key: $key, ')
          ..write('title: $title, ')
          ..write('titleKey: $titleKey, ')
          ..write('year: $year, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('poster: $poster, ')
          ..write('backdrop: $backdrop, ')
          ..write('addedAt: $addedAt, ')
          ..write('languages: $languages, ')
          ..write('genres: $genres, ')
          ..write('plot: $plot, ')
          ..write('versions: $versions, ')
          ..write('rankPopularity: $rankPopularity, ')
          ..write('rankRating: $rankRating, ')
          ..write('rankReleased: $rankReleased, ')
          ..write('page: $page, ')
          ..write('alone: $alone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    kind,
    key,
    title,
    titleKey,
    year,
    releasedAt,
    poster,
    backdrop,
    addedAt,
    languages,
    genres,
    plot,
    versions,
    rankPopularity,
    rankRating,
    rankReleased,
    page,
    alone,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkRow &&
          other.id == this.id &&
          other.source == this.source &&
          other.kind == this.kind &&
          other.key == this.key &&
          other.title == this.title &&
          other.titleKey == this.titleKey &&
          other.year == this.year &&
          other.releasedAt == this.releasedAt &&
          other.poster == this.poster &&
          other.backdrop == this.backdrop &&
          other.addedAt == this.addedAt &&
          other.languages == this.languages &&
          other.genres == this.genres &&
          other.plot == this.plot &&
          other.versions == this.versions &&
          other.rankPopularity == this.rankPopularity &&
          other.rankRating == this.rankRating &&
          other.rankReleased == this.rankReleased &&
          other.page == this.page &&
          other.alone == this.alone);
}

class WorksCompanion extends UpdateCompanion<WorkRow> {
  final Value<int> id;
  final Value<int> source;
  final Value<CatalogKind> kind;
  final Value<String> key;
  final Value<String> title;
  final Value<String> titleKey;
  final Value<int?> year;
  final Value<int?> releasedAt;
  final Value<String?> poster;
  final Value<String?> backdrop;
  final Value<int?> addedAt;
  final Value<String> languages;
  final Value<String> genres;
  final Value<String?> plot;
  final Value<String> versions;
  final Value<int?> rankPopularity;
  final Value<int?> rankRating;
  final Value<int?> rankReleased;
  final Value<int?> page;
  final Value<String?> alone;
  const WorksCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.kind = const Value.absent(),
    this.key = const Value.absent(),
    this.title = const Value.absent(),
    this.titleKey = const Value.absent(),
    this.year = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.poster = const Value.absent(),
    this.backdrop = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.languages = const Value.absent(),
    this.genres = const Value.absent(),
    this.plot = const Value.absent(),
    this.versions = const Value.absent(),
    this.rankPopularity = const Value.absent(),
    this.rankRating = const Value.absent(),
    this.rankReleased = const Value.absent(),
    this.page = const Value.absent(),
    this.alone = const Value.absent(),
  });
  WorksCompanion.insert({
    this.id = const Value.absent(),
    required int source,
    required CatalogKind kind,
    required String key,
    required String title,
    required String titleKey,
    this.year = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.poster = const Value.absent(),
    this.backdrop = const Value.absent(),
    this.addedAt = const Value.absent(),
    required String languages,
    required String genres,
    this.plot = const Value.absent(),
    required String versions,
    this.rankPopularity = const Value.absent(),
    this.rankRating = const Value.absent(),
    this.rankReleased = const Value.absent(),
    this.page = const Value.absent(),
    this.alone = const Value.absent(),
  }) : source = Value(source),
       kind = Value(kind),
       key = Value(key),
       title = Value(title),
       titleKey = Value(titleKey),
       languages = Value(languages),
       genres = Value(genres),
       versions = Value(versions);
  static Insertable<WorkRow> custom({
    Expression<int>? id,
    Expression<int>? source,
    Expression<int>? kind,
    Expression<String>? key,
    Expression<String>? title,
    Expression<String>? titleKey,
    Expression<int>? year,
    Expression<int>? releasedAt,
    Expression<String>? poster,
    Expression<String>? backdrop,
    Expression<int>? addedAt,
    Expression<String>? languages,
    Expression<String>? genres,
    Expression<String>? plot,
    Expression<String>? versions,
    Expression<int>? rankPopularity,
    Expression<int>? rankRating,
    Expression<int>? rankReleased,
    Expression<int>? page,
    Expression<String>? alone,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (kind != null) 'kind': kind,
      if (key != null) 'key': key,
      if (title != null) 'title': title,
      if (titleKey != null) 'title_key': titleKey,
      if (year != null) 'year': year,
      if (releasedAt != null) 'released_at': releasedAt,
      if (poster != null) 'poster': poster,
      if (backdrop != null) 'backdrop': backdrop,
      if (addedAt != null) 'added_at': addedAt,
      if (languages != null) 'languages': languages,
      if (genres != null) 'genres': genres,
      if (plot != null) 'plot': plot,
      if (versions != null) 'versions': versions,
      if (rankPopularity != null) 'rank_popularity': rankPopularity,
      if (rankRating != null) 'rank_rating': rankRating,
      if (rankReleased != null) 'rank_released': rankReleased,
      if (page != null) 'page': page,
      if (alone != null) 'alone': alone,
    });
  }

  WorksCompanion copyWith({
    Value<int>? id,
    Value<int>? source,
    Value<CatalogKind>? kind,
    Value<String>? key,
    Value<String>? title,
    Value<String>? titleKey,
    Value<int?>? year,
    Value<int?>? releasedAt,
    Value<String?>? poster,
    Value<String?>? backdrop,
    Value<int?>? addedAt,
    Value<String>? languages,
    Value<String>? genres,
    Value<String?>? plot,
    Value<String>? versions,
    Value<int?>? rankPopularity,
    Value<int?>? rankRating,
    Value<int?>? rankReleased,
    Value<int?>? page,
    Value<String?>? alone,
  }) {
    return WorksCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      kind: kind ?? this.kind,
      key: key ?? this.key,
      title: title ?? this.title,
      titleKey: titleKey ?? this.titleKey,
      year: year ?? this.year,
      releasedAt: releasedAt ?? this.releasedAt,
      poster: poster ?? this.poster,
      backdrop: backdrop ?? this.backdrop,
      addedAt: addedAt ?? this.addedAt,
      languages: languages ?? this.languages,
      genres: genres ?? this.genres,
      plot: plot ?? this.plot,
      versions: versions ?? this.versions,
      rankPopularity: rankPopularity ?? this.rankPopularity,
      rankRating: rankRating ?? this.rankRating,
      rankReleased: rankReleased ?? this.rankReleased,
      page: page ?? this.page,
      alone: alone ?? this.alone,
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
      map['kind'] = Variable<int>($WorksTable.$converterkind.toSql(kind.value));
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (titleKey.present) {
      map['title_key'] = Variable<String>(titleKey.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (releasedAt.present) {
      map['released_at'] = Variable<int>(releasedAt.value);
    }
    if (poster.present) {
      map['poster'] = Variable<String>(poster.value);
    }
    if (backdrop.present) {
      map['backdrop'] = Variable<String>(backdrop.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (languages.present) {
      map['languages'] = Variable<String>(languages.value);
    }
    if (genres.present) {
      map['genres'] = Variable<String>(genres.value);
    }
    if (plot.present) {
      map['plot'] = Variable<String>(plot.value);
    }
    if (versions.present) {
      map['versions'] = Variable<String>(versions.value);
    }
    if (rankPopularity.present) {
      map['rank_popularity'] = Variable<int>(rankPopularity.value);
    }
    if (rankRating.present) {
      map['rank_rating'] = Variable<int>(rankRating.value);
    }
    if (rankReleased.present) {
      map['rank_released'] = Variable<int>(rankReleased.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (alone.present) {
      map['alone'] = Variable<String>(alone.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorksCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('key: $key, ')
          ..write('title: $title, ')
          ..write('titleKey: $titleKey, ')
          ..write('year: $year, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('poster: $poster, ')
          ..write('backdrop: $backdrop, ')
          ..write('addedAt: $addedAt, ')
          ..write('languages: $languages, ')
          ..write('genres: $genres, ')
          ..write('plot: $plot, ')
          ..write('versions: $versions, ')
          ..write('rankPopularity: $rankPopularity, ')
          ..write('rankRating: $rankRating, ')
          ..write('rankReleased: $rankReleased, ')
          ..write('page: $page, ')
          ..write('alone: $alone')
          ..write(')'))
        .toString();
  }
}

class $WorkMatchesTable extends WorkMatches
    with TableInfo<$WorkMatchesTable, WorkMatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkMatchesTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($WorkMatchesTable.$converterkind);
  static const VerificationMeta _workMeta = const VerificationMeta('work');
  @override
  late final GeneratedColumn<String> work = GeneratedColumn<String>(
    'work',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metadataIdMeta = const VerificationMeta(
    'metadataId',
  );
  @override
  late final GeneratedColumn<int> metadataId = GeneratedColumn<int>(
    'metadata_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MatchMethod, int> method =
      GeneratedColumn<int>(
        'method',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<MatchMethod>($WorkMatchesTable.$convertermethod);
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchedAtMeta = const VerificationMeta(
    'matchedAt',
  );
  @override
  late final GeneratedColumn<int> matchedAt = GeneratedColumn<int>(
    'matched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    kind,
    work,
    metadataId,
    method,
    confidence,
    matchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'work_matches';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkMatchRow> instance, {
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
    if (data.containsKey('work')) {
      context.handle(
        _workMeta,
        work.isAcceptableOrUnknown(data['work']!, _workMeta),
      );
    } else if (isInserting) {
      context.missing(_workMeta);
    }
    if (data.containsKey('metadata_id')) {
      context.handle(
        _metadataIdMeta,
        metadataId.isAcceptableOrUnknown(data['metadata_id']!, _metadataIdMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('matched_at')) {
      context.handle(
        _matchedAtMeta,
        matchedAt.isAcceptableOrUnknown(data['matched_at']!, _matchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_matchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, kind, work};
  @override
  WorkMatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkMatchRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      kind: $WorkMatchesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      work: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work'],
      )!,
      metadataId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metadata_id'],
      ),
      method: $WorkMatchesTable.$convertermethod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}method'],
        )!,
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      matchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}matched_at'],
      )!,
    );
  }

  @override
  $WorkMatchesTable createAlias(String alias) {
    return $WorkMatchesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
  static JsonTypeConverter2<MatchMethod, int, int> $convertermethod =
      const EnumIndexConverter<MatchMethod>(MatchMethod.values);
}

class WorkMatchRow extends DataClass implements Insertable<WorkMatchRow> {
  /// The identifier of the source.
  final String sourceId;

  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The key of the work.
  final String work;

  /// The identifier in the metadata source; null when nothing was found.
  final int? metadataId;

  /// How it was matched.
  final MatchMethod method;

  /// How sure the match is, from 0 to 1.
  final double confidence;

  /// When it was matched, in seconds since 1970, UTC: when the row was last
  /// modified.
  final int matchedAt;
  const WorkMatchRow({
    required this.sourceId,
    required this.kind,
    required this.work,
    this.metadataId,
    required this.method,
    required this.confidence,
    required this.matchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    {
      map['kind'] = Variable<int>($WorkMatchesTable.$converterkind.toSql(kind));
    }
    map['work'] = Variable<String>(work);
    if (!nullToAbsent || metadataId != null) {
      map['metadata_id'] = Variable<int>(metadataId);
    }
    {
      map['method'] = Variable<int>(
        $WorkMatchesTable.$convertermethod.toSql(method),
      );
    }
    map['confidence'] = Variable<double>(confidence);
    map['matched_at'] = Variable<int>(matchedAt);
    return map;
  }

  WorkMatchesCompanion toCompanion(bool nullToAbsent) {
    return WorkMatchesCompanion(
      sourceId: Value(sourceId),
      kind: Value(kind),
      work: Value(work),
      metadataId: metadataId == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataId),
      method: Value(method),
      confidence: Value(confidence),
      matchedAt: Value(matchedAt),
    );
  }

  factory WorkMatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkMatchRow(
      sourceId: serializer.fromJson<String>(json['sourceId']),
      kind: $WorkMatchesTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      work: serializer.fromJson<String>(json['work']),
      metadataId: serializer.fromJson<int?>(json['metadataId']),
      method: $WorkMatchesTable.$convertermethod.fromJson(
        serializer.fromJson<int>(json['method']),
      ),
      confidence: serializer.fromJson<double>(json['confidence']),
      matchedAt: serializer.fromJson<int>(json['matchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<String>(sourceId),
      'kind': serializer.toJson<int>(
        $WorkMatchesTable.$converterkind.toJson(kind),
      ),
      'work': serializer.toJson<String>(work),
      'metadataId': serializer.toJson<int?>(metadataId),
      'method': serializer.toJson<int>(
        $WorkMatchesTable.$convertermethod.toJson(method),
      ),
      'confidence': serializer.toJson<double>(confidence),
      'matchedAt': serializer.toJson<int>(matchedAt),
    };
  }

  WorkMatchRow copyWith({
    String? sourceId,
    CatalogKind? kind,
    String? work,
    Value<int?> metadataId = const Value.absent(),
    MatchMethod? method,
    double? confidence,
    int? matchedAt,
  }) => WorkMatchRow(
    sourceId: sourceId ?? this.sourceId,
    kind: kind ?? this.kind,
    work: work ?? this.work,
    metadataId: metadataId.present ? metadataId.value : this.metadataId,
    method: method ?? this.method,
    confidence: confidence ?? this.confidence,
    matchedAt: matchedAt ?? this.matchedAt,
  );
  WorkMatchRow copyWithCompanion(WorkMatchesCompanion data) {
    return WorkMatchRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      kind: data.kind.present ? data.kind.value : this.kind,
      work: data.work.present ? data.work.value : this.work,
      metadataId: data.metadataId.present
          ? data.metadataId.value
          : this.metadataId,
      method: data.method.present ? data.method.value : this.method,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      matchedAt: data.matchedAt.present ? data.matchedAt.value : this.matchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkMatchRow(')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('work: $work, ')
          ..write('metadataId: $metadataId, ')
          ..write('method: $method, ')
          ..write('confidence: $confidence, ')
          ..write('matchedAt: $matchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    kind,
    work,
    metadataId,
    method,
    confidence,
    matchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkMatchRow &&
          other.sourceId == this.sourceId &&
          other.kind == this.kind &&
          other.work == this.work &&
          other.metadataId == this.metadataId &&
          other.method == this.method &&
          other.confidence == this.confidence &&
          other.matchedAt == this.matchedAt);
}

class WorkMatchesCompanion extends UpdateCompanion<WorkMatchRow> {
  final Value<String> sourceId;
  final Value<CatalogKind> kind;
  final Value<String> work;
  final Value<int?> metadataId;
  final Value<MatchMethod> method;
  final Value<double> confidence;
  final Value<int> matchedAt;
  final Value<int> rowid;
  const WorkMatchesCompanion({
    this.sourceId = const Value.absent(),
    this.kind = const Value.absent(),
    this.work = const Value.absent(),
    this.metadataId = const Value.absent(),
    this.method = const Value.absent(),
    this.confidence = const Value.absent(),
    this.matchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkMatchesCompanion.insert({
    required String sourceId,
    required CatalogKind kind,
    required String work,
    this.metadataId = const Value.absent(),
    required MatchMethod method,
    required double confidence,
    required int matchedAt,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       kind = Value(kind),
       work = Value(work),
       method = Value(method),
       confidence = Value(confidence),
       matchedAt = Value(matchedAt);
  static Insertable<WorkMatchRow> custom({
    Expression<String>? sourceId,
    Expression<int>? kind,
    Expression<String>? work,
    Expression<int>? metadataId,
    Expression<int>? method,
    Expression<double>? confidence,
    Expression<int>? matchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (kind != null) 'kind': kind,
      if (work != null) 'work': work,
      if (metadataId != null) 'metadata_id': metadataId,
      if (method != null) 'method': method,
      if (confidence != null) 'confidence': confidence,
      if (matchedAt != null) 'matched_at': matchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkMatchesCompanion copyWith({
    Value<String>? sourceId,
    Value<CatalogKind>? kind,
    Value<String>? work,
    Value<int?>? metadataId,
    Value<MatchMethod>? method,
    Value<double>? confidence,
    Value<int>? matchedAt,
    Value<int>? rowid,
  }) {
    return WorkMatchesCompanion(
      sourceId: sourceId ?? this.sourceId,
      kind: kind ?? this.kind,
      work: work ?? this.work,
      metadataId: metadataId ?? this.metadataId,
      method: method ?? this.method,
      confidence: confidence ?? this.confidence,
      matchedAt: matchedAt ?? this.matchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $WorkMatchesTable.$converterkind.toSql(kind.value),
      );
    }
    if (work.present) {
      map['work'] = Variable<String>(work.value);
    }
    if (metadataId.present) {
      map['metadata_id'] = Variable<int>(metadataId.value);
    }
    if (method.present) {
      map['method'] = Variable<int>(
        $WorkMatchesTable.$convertermethod.toSql(method.value),
      );
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (matchedAt.present) {
      map['matched_at'] = Variable<int>(matchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkMatchesCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('work: $work, ')
          ..write('metadataId: $metadataId, ')
          ..write('method: $method, ')
          ..write('confidence: $confidence, ')
          ..write('matchedAt: $matchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TitleSummariesTable extends TitleSummaries
    with TableInfo<$TitleSummariesTable, TitleSummaryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TitleSummariesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($TitleSummariesTable.$converterkind);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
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
  static const VerificationMeta _originalTitleMeta = const VerificationMeta(
    'originalTitle',
  );
  @override
  late final GeneratedColumn<String> originalTitle = GeneratedColumn<String>(
    'original_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalLanguageMeta = const VerificationMeta(
    'originalLanguage',
  );
  @override
  late final GeneratedColumn<String> originalLanguage = GeneratedColumn<String>(
    'original_language',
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
  static const VerificationMeta _overviewMeta = const VerificationMeta(
    'overview',
  );
  @override
  late final GeneratedColumn<String> overview = GeneratedColumn<String>(
    'overview',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genresMeta = const VerificationMeta('genres');
  @override
  late final GeneratedColumn<String> genres = GeneratedColumn<String>(
    'genres',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _voteAverageMeta = const VerificationMeta(
    'voteAverage',
  );
  @override
  late final GeneratedColumn<double> voteAverage = GeneratedColumn<double>(
    'vote_average',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voteCountMeta = const VerificationMeta(
    'voteCount',
  );
  @override
  late final GeneratedColumn<int> voteCount = GeneratedColumn<int>(
    'vote_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _popularityMeta = const VerificationMeta(
    'popularity',
  );
  @override
  late final GeneratedColumn<double> popularity = GeneratedColumn<double>(
    'popularity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _posterMeta = const VerificationMeta('poster');
  @override
  late final GeneratedColumn<String> poster = GeneratedColumn<String>(
    'poster',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backdropMeta = const VerificationMeta(
    'backdrop',
  );
  @override
  late final GeneratedColumn<String> backdrop = GeneratedColumn<String>(
    'backdrop',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<int> savedAt = GeneratedColumn<int>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    id,
    language,
    title,
    originalTitle,
    originalLanguage,
    releasedAt,
    overview,
    genres,
    voteAverage,
    voteCount,
    popularity,
    poster,
    backdrop,
    savedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'title_summaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TitleSummaryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('original_title')) {
      context.handle(
        _originalTitleMeta,
        originalTitle.isAcceptableOrUnknown(
          data['original_title']!,
          _originalTitleMeta,
        ),
      );
    }
    if (data.containsKey('original_language')) {
      context.handle(
        _originalLanguageMeta,
        originalLanguage.isAcceptableOrUnknown(
          data['original_language']!,
          _originalLanguageMeta,
        ),
      );
    }
    if (data.containsKey('released_at')) {
      context.handle(
        _releasedAtMeta,
        releasedAt.isAcceptableOrUnknown(data['released_at']!, _releasedAtMeta),
      );
    }
    if (data.containsKey('overview')) {
      context.handle(
        _overviewMeta,
        overview.isAcceptableOrUnknown(data['overview']!, _overviewMeta),
      );
    }
    if (data.containsKey('genres')) {
      context.handle(
        _genresMeta,
        genres.isAcceptableOrUnknown(data['genres']!, _genresMeta),
      );
    } else if (isInserting) {
      context.missing(_genresMeta);
    }
    if (data.containsKey('vote_average')) {
      context.handle(
        _voteAverageMeta,
        voteAverage.isAcceptableOrUnknown(
          data['vote_average']!,
          _voteAverageMeta,
        ),
      );
    }
    if (data.containsKey('vote_count')) {
      context.handle(
        _voteCountMeta,
        voteCount.isAcceptableOrUnknown(data['vote_count']!, _voteCountMeta),
      );
    } else if (isInserting) {
      context.missing(_voteCountMeta);
    }
    if (data.containsKey('popularity')) {
      context.handle(
        _popularityMeta,
        popularity.isAcceptableOrUnknown(data['popularity']!, _popularityMeta),
      );
    } else if (isInserting) {
      context.missing(_popularityMeta);
    }
    if (data.containsKey('poster')) {
      context.handle(
        _posterMeta,
        poster.isAcceptableOrUnknown(data['poster']!, _posterMeta),
      );
    }
    if (data.containsKey('backdrop')) {
      context.handle(
        _backdropMeta,
        backdrop.isAcceptableOrUnknown(data['backdrop']!, _backdropMeta),
      );
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, id, language};
  @override
  TitleSummaryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TitleSummaryRow(
      kind: $TitleSummariesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      originalTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_title'],
      ),
      originalLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_language'],
      ),
      releasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}released_at'],
      ),
      overview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overview'],
      ),
      genres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres'],
      )!,
      voteAverage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vote_average'],
      ),
      voteCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vote_count'],
      )!,
      popularity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}popularity'],
      )!,
      poster: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster'],
      ),
      backdrop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backdrop'],
      ),
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $TitleSummariesTable createAlias(String alias) {
    return $TitleSummariesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
}

class TitleSummaryRow extends DataClass implements Insertable<TitleSummaryRow> {
  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The identifier in the metadata source.
  final int id;

  /// The language and country asked (`fr-FR`).
  final String language;

  /// The title.
  final String title;

  /// The original title.
  final String? originalTitle;

  /// The original language.
  final String? originalLanguage;

  /// When it came out, in seconds since 1970, UTC.
  final int? releasedAt;

  /// The summary.
  final String? overview;

  /// The genres, by name, each between commas (`,action,drama,`).
  final String genres;

  /// The average rating, out of 10.
  final double? voteAverage;

  /// How many votes make it.
  final int voteCount;

  /// How popular it is.
  final double popularity;

  /// The poster.
  final String? poster;

  /// The backdrop.
  final String? backdrop;

  /// When it was saved, in seconds since 1970, UTC.
  final int savedAt;
  const TitleSummaryRow({
    required this.kind,
    required this.id,
    required this.language,
    required this.title,
    this.originalTitle,
    this.originalLanguage,
    this.releasedAt,
    this.overview,
    required this.genres,
    this.voteAverage,
    required this.voteCount,
    required this.popularity,
    this.poster,
    this.backdrop,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['kind'] = Variable<int>(
        $TitleSummariesTable.$converterkind.toSql(kind),
      );
    }
    map['id'] = Variable<int>(id);
    map['language'] = Variable<String>(language);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || originalTitle != null) {
      map['original_title'] = Variable<String>(originalTitle);
    }
    if (!nullToAbsent || originalLanguage != null) {
      map['original_language'] = Variable<String>(originalLanguage);
    }
    if (!nullToAbsent || releasedAt != null) {
      map['released_at'] = Variable<int>(releasedAt);
    }
    if (!nullToAbsent || overview != null) {
      map['overview'] = Variable<String>(overview);
    }
    map['genres'] = Variable<String>(genres);
    if (!nullToAbsent || voteAverage != null) {
      map['vote_average'] = Variable<double>(voteAverage);
    }
    map['vote_count'] = Variable<int>(voteCount);
    map['popularity'] = Variable<double>(popularity);
    if (!nullToAbsent || poster != null) {
      map['poster'] = Variable<String>(poster);
    }
    if (!nullToAbsent || backdrop != null) {
      map['backdrop'] = Variable<String>(backdrop);
    }
    map['saved_at'] = Variable<int>(savedAt);
    return map;
  }

  TitleSummariesCompanion toCompanion(bool nullToAbsent) {
    return TitleSummariesCompanion(
      kind: Value(kind),
      id: Value(id),
      language: Value(language),
      title: Value(title),
      originalTitle: originalTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(originalTitle),
      originalLanguage: originalLanguage == null && nullToAbsent
          ? const Value.absent()
          : Value(originalLanguage),
      releasedAt: releasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(releasedAt),
      overview: overview == null && nullToAbsent
          ? const Value.absent()
          : Value(overview),
      genres: Value(genres),
      voteAverage: voteAverage == null && nullToAbsent
          ? const Value.absent()
          : Value(voteAverage),
      voteCount: Value(voteCount),
      popularity: Value(popularity),
      poster: poster == null && nullToAbsent
          ? const Value.absent()
          : Value(poster),
      backdrop: backdrop == null && nullToAbsent
          ? const Value.absent()
          : Value(backdrop),
      savedAt: Value(savedAt),
    );
  }

  factory TitleSummaryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TitleSummaryRow(
      kind: $TitleSummariesTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      id: serializer.fromJson<int>(json['id']),
      language: serializer.fromJson<String>(json['language']),
      title: serializer.fromJson<String>(json['title']),
      originalTitle: serializer.fromJson<String?>(json['originalTitle']),
      originalLanguage: serializer.fromJson<String?>(json['originalLanguage']),
      releasedAt: serializer.fromJson<int?>(json['releasedAt']),
      overview: serializer.fromJson<String?>(json['overview']),
      genres: serializer.fromJson<String>(json['genres']),
      voteAverage: serializer.fromJson<double?>(json['voteAverage']),
      voteCount: serializer.fromJson<int>(json['voteCount']),
      popularity: serializer.fromJson<double>(json['popularity']),
      poster: serializer.fromJson<String?>(json['poster']),
      backdrop: serializer.fromJson<String?>(json['backdrop']),
      savedAt: serializer.fromJson<int>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<int>(
        $TitleSummariesTable.$converterkind.toJson(kind),
      ),
      'id': serializer.toJson<int>(id),
      'language': serializer.toJson<String>(language),
      'title': serializer.toJson<String>(title),
      'originalTitle': serializer.toJson<String?>(originalTitle),
      'originalLanguage': serializer.toJson<String?>(originalLanguage),
      'releasedAt': serializer.toJson<int?>(releasedAt),
      'overview': serializer.toJson<String?>(overview),
      'genres': serializer.toJson<String>(genres),
      'voteAverage': serializer.toJson<double?>(voteAverage),
      'voteCount': serializer.toJson<int>(voteCount),
      'popularity': serializer.toJson<double>(popularity),
      'poster': serializer.toJson<String?>(poster),
      'backdrop': serializer.toJson<String?>(backdrop),
      'savedAt': serializer.toJson<int>(savedAt),
    };
  }

  TitleSummaryRow copyWith({
    CatalogKind? kind,
    int? id,
    String? language,
    String? title,
    Value<String?> originalTitle = const Value.absent(),
    Value<String?> originalLanguage = const Value.absent(),
    Value<int?> releasedAt = const Value.absent(),
    Value<String?> overview = const Value.absent(),
    String? genres,
    Value<double?> voteAverage = const Value.absent(),
    int? voteCount,
    double? popularity,
    Value<String?> poster = const Value.absent(),
    Value<String?> backdrop = const Value.absent(),
    int? savedAt,
  }) => TitleSummaryRow(
    kind: kind ?? this.kind,
    id: id ?? this.id,
    language: language ?? this.language,
    title: title ?? this.title,
    originalTitle: originalTitle.present
        ? originalTitle.value
        : this.originalTitle,
    originalLanguage: originalLanguage.present
        ? originalLanguage.value
        : this.originalLanguage,
    releasedAt: releasedAt.present ? releasedAt.value : this.releasedAt,
    overview: overview.present ? overview.value : this.overview,
    genres: genres ?? this.genres,
    voteAverage: voteAverage.present ? voteAverage.value : this.voteAverage,
    voteCount: voteCount ?? this.voteCount,
    popularity: popularity ?? this.popularity,
    poster: poster.present ? poster.value : this.poster,
    backdrop: backdrop.present ? backdrop.value : this.backdrop,
    savedAt: savedAt ?? this.savedAt,
  );
  TitleSummaryRow copyWithCompanion(TitleSummariesCompanion data) {
    return TitleSummaryRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      id: data.id.present ? data.id.value : this.id,
      language: data.language.present ? data.language.value : this.language,
      title: data.title.present ? data.title.value : this.title,
      originalTitle: data.originalTitle.present
          ? data.originalTitle.value
          : this.originalTitle,
      originalLanguage: data.originalLanguage.present
          ? data.originalLanguage.value
          : this.originalLanguage,
      releasedAt: data.releasedAt.present
          ? data.releasedAt.value
          : this.releasedAt,
      overview: data.overview.present ? data.overview.value : this.overview,
      genres: data.genres.present ? data.genres.value : this.genres,
      voteAverage: data.voteAverage.present
          ? data.voteAverage.value
          : this.voteAverage,
      voteCount: data.voteCount.present ? data.voteCount.value : this.voteCount,
      popularity: data.popularity.present
          ? data.popularity.value
          : this.popularity,
      poster: data.poster.present ? data.poster.value : this.poster,
      backdrop: data.backdrop.present ? data.backdrop.value : this.backdrop,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TitleSummaryRow(')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('language: $language, ')
          ..write('title: $title, ')
          ..write('originalTitle: $originalTitle, ')
          ..write('originalLanguage: $originalLanguage, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('overview: $overview, ')
          ..write('genres: $genres, ')
          ..write('voteAverage: $voteAverage, ')
          ..write('voteCount: $voteCount, ')
          ..write('popularity: $popularity, ')
          ..write('poster: $poster, ')
          ..write('backdrop: $backdrop, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    kind,
    id,
    language,
    title,
    originalTitle,
    originalLanguage,
    releasedAt,
    overview,
    genres,
    voteAverage,
    voteCount,
    popularity,
    poster,
    backdrop,
    savedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TitleSummaryRow &&
          other.kind == this.kind &&
          other.id == this.id &&
          other.language == this.language &&
          other.title == this.title &&
          other.originalTitle == this.originalTitle &&
          other.originalLanguage == this.originalLanguage &&
          other.releasedAt == this.releasedAt &&
          other.overview == this.overview &&
          other.genres == this.genres &&
          other.voteAverage == this.voteAverage &&
          other.voteCount == this.voteCount &&
          other.popularity == this.popularity &&
          other.poster == this.poster &&
          other.backdrop == this.backdrop &&
          other.savedAt == this.savedAt);
}

class TitleSummariesCompanion extends UpdateCompanion<TitleSummaryRow> {
  final Value<CatalogKind> kind;
  final Value<int> id;
  final Value<String> language;
  final Value<String> title;
  final Value<String?> originalTitle;
  final Value<String?> originalLanguage;
  final Value<int?> releasedAt;
  final Value<String?> overview;
  final Value<String> genres;
  final Value<double?> voteAverage;
  final Value<int> voteCount;
  final Value<double> popularity;
  final Value<String?> poster;
  final Value<String?> backdrop;
  final Value<int> savedAt;
  final Value<int> rowid;
  const TitleSummariesCompanion({
    this.kind = const Value.absent(),
    this.id = const Value.absent(),
    this.language = const Value.absent(),
    this.title = const Value.absent(),
    this.originalTitle = const Value.absent(),
    this.originalLanguage = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.overview = const Value.absent(),
    this.genres = const Value.absent(),
    this.voteAverage = const Value.absent(),
    this.voteCount = const Value.absent(),
    this.popularity = const Value.absent(),
    this.poster = const Value.absent(),
    this.backdrop = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TitleSummariesCompanion.insert({
    required CatalogKind kind,
    required int id,
    required String language,
    required String title,
    this.originalTitle = const Value.absent(),
    this.originalLanguage = const Value.absent(),
    this.releasedAt = const Value.absent(),
    this.overview = const Value.absent(),
    required String genres,
    this.voteAverage = const Value.absent(),
    required int voteCount,
    required double popularity,
    this.poster = const Value.absent(),
    this.backdrop = const Value.absent(),
    required int savedAt,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       id = Value(id),
       language = Value(language),
       title = Value(title),
       genres = Value(genres),
       voteCount = Value(voteCount),
       popularity = Value(popularity),
       savedAt = Value(savedAt);
  static Insertable<TitleSummaryRow> custom({
    Expression<int>? kind,
    Expression<int>? id,
    Expression<String>? language,
    Expression<String>? title,
    Expression<String>? originalTitle,
    Expression<String>? originalLanguage,
    Expression<int>? releasedAt,
    Expression<String>? overview,
    Expression<String>? genres,
    Expression<double>? voteAverage,
    Expression<int>? voteCount,
    Expression<double>? popularity,
    Expression<String>? poster,
    Expression<String>? backdrop,
    Expression<int>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (id != null) 'id': id,
      if (language != null) 'language': language,
      if (title != null) 'title': title,
      if (originalTitle != null) 'original_title': originalTitle,
      if (originalLanguage != null) 'original_language': originalLanguage,
      if (releasedAt != null) 'released_at': releasedAt,
      if (overview != null) 'overview': overview,
      if (genres != null) 'genres': genres,
      if (voteAverage != null) 'vote_average': voteAverage,
      if (voteCount != null) 'vote_count': voteCount,
      if (popularity != null) 'popularity': popularity,
      if (poster != null) 'poster': poster,
      if (backdrop != null) 'backdrop': backdrop,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TitleSummariesCompanion copyWith({
    Value<CatalogKind>? kind,
    Value<int>? id,
    Value<String>? language,
    Value<String>? title,
    Value<String?>? originalTitle,
    Value<String?>? originalLanguage,
    Value<int?>? releasedAt,
    Value<String?>? overview,
    Value<String>? genres,
    Value<double?>? voteAverage,
    Value<int>? voteCount,
    Value<double>? popularity,
    Value<String?>? poster,
    Value<String?>? backdrop,
    Value<int>? savedAt,
    Value<int>? rowid,
  }) {
    return TitleSummariesCompanion(
      kind: kind ?? this.kind,
      id: id ?? this.id,
      language: language ?? this.language,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      originalLanguage: originalLanguage ?? this.originalLanguage,
      releasedAt: releasedAt ?? this.releasedAt,
      overview: overview ?? this.overview,
      genres: genres ?? this.genres,
      voteAverage: voteAverage ?? this.voteAverage,
      voteCount: voteCount ?? this.voteCount,
      popularity: popularity ?? this.popularity,
      poster: poster ?? this.poster,
      backdrop: backdrop ?? this.backdrop,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<int>(
        $TitleSummariesTable.$converterkind.toSql(kind.value),
      );
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (originalTitle.present) {
      map['original_title'] = Variable<String>(originalTitle.value);
    }
    if (originalLanguage.present) {
      map['original_language'] = Variable<String>(originalLanguage.value);
    }
    if (releasedAt.present) {
      map['released_at'] = Variable<int>(releasedAt.value);
    }
    if (overview.present) {
      map['overview'] = Variable<String>(overview.value);
    }
    if (genres.present) {
      map['genres'] = Variable<String>(genres.value);
    }
    if (voteAverage.present) {
      map['vote_average'] = Variable<double>(voteAverage.value);
    }
    if (voteCount.present) {
      map['vote_count'] = Variable<int>(voteCount.value);
    }
    if (popularity.present) {
      map['popularity'] = Variable<double>(popularity.value);
    }
    if (poster.present) {
      map['poster'] = Variable<String>(poster.value);
    }
    if (backdrop.present) {
      map['backdrop'] = Variable<String>(backdrop.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<int>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TitleSummariesCompanion(')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('language: $language, ')
          ..write('title: $title, ')
          ..write('originalTitle: $originalTitle, ')
          ..write('originalLanguage: $originalLanguage, ')
          ..write('releasedAt: $releasedAt, ')
          ..write('overview: $overview, ')
          ..write('genres: $genres, ')
          ..write('voteAverage: $voteAverage, ')
          ..write('voteCount: $voteCount, ')
          ..write('popularity: $popularity, ')
          ..write('poster: $poster, ')
          ..write('backdrop: $backdrop, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedTextsTable extends CachedTexts
    with TableInfo<$CachedTextsTable, CachedTextRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedTextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<int> savedAt = GeneratedColumn<int>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, body, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_texts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTextRow> instance, {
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
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CachedTextRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTextRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $CachedTextsTable createAlias(String alias) {
    return $CachedTextsTable(attachedDatabase, alias);
  }
}

class CachedTextRow extends DataClass implements Insertable<CachedTextRow> {
  /// The key.
  final String key;

  /// The text.
  final String body;

  /// When it was saved, in seconds since 1970, UTC.
  final int savedAt;
  const CachedTextRow({
    required this.key,
    required this.body,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['body'] = Variable<String>(body);
    map['saved_at'] = Variable<int>(savedAt);
    return map;
  }

  CachedTextsCompanion toCompanion(bool nullToAbsent) {
    return CachedTextsCompanion(
      key: Value(key),
      body: Value(body),
      savedAt: Value(savedAt),
    );
  }

  factory CachedTextRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTextRow(
      key: serializer.fromJson<String>(json['key']),
      body: serializer.fromJson<String>(json['body']),
      savedAt: serializer.fromJson<int>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'body': serializer.toJson<String>(body),
      'savedAt': serializer.toJson<int>(savedAt),
    };
  }

  CachedTextRow copyWith({String? key, String? body, int? savedAt}) =>
      CachedTextRow(
        key: key ?? this.key,
        body: body ?? this.body,
        savedAt: savedAt ?? this.savedAt,
      );
  CachedTextRow copyWithCompanion(CachedTextsCompanion data) {
    return CachedTextRow(
      key: data.key.present ? data.key.value : this.key,
      body: data.body.present ? data.body.value : this.body,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTextRow(')
          ..write('key: $key, ')
          ..write('body: $body, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, body, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTextRow &&
          other.key == this.key &&
          other.body == this.body &&
          other.savedAt == this.savedAt);
}

class CachedTextsCompanion extends UpdateCompanion<CachedTextRow> {
  final Value<String> key;
  final Value<String> body;
  final Value<int> savedAt;
  final Value<int> rowid;
  const CachedTextsCompanion({
    this.key = const Value.absent(),
    this.body = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedTextsCompanion.insert({
    required String key,
    required String body,
    required int savedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       body = Value(body),
       savedAt = Value(savedAt);
  static Insertable<CachedTextRow> custom({
    Expression<String>? key,
    Expression<String>? body,
    Expression<int>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (body != null) 'body': body,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedTextsCompanion copyWith({
    Value<String>? key,
    Value<String>? body,
    Value<int>? savedAt,
    Value<int>? rowid,
  }) {
    return CachedTextsCompanion(
      key: key ?? this.key,
      body: body ?? this.body,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<int>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedTextsCompanion(')
          ..write('key: $key, ')
          ..write('body: $body, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImdbRatingsTable extends ImdbRatings
    with TableInfo<$ImdbRatingsTable, ImdbRatingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImdbRatingsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($ImdbRatingsTable.$converterkind);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imdbMeta = const VerificationMeta('imdb');
  @override
  late final GeneratedColumn<int> imdb = GeneratedColumn<int>(
    'imdb',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _averageMeta = const VerificationMeta(
    'average',
  );
  @override
  late final GeneratedColumn<double> average = GeneratedColumn<double>(
    'average',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _votesMeta = const VerificationMeta('votes');
  @override
  late final GeneratedColumn<int> votes = GeneratedColumn<int>(
    'votes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    id,
    imdb,
    average,
    votes,
    checkedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'imdb_ratings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImdbRatingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('imdb')) {
      context.handle(
        _imdbMeta,
        imdb.isAcceptableOrUnknown(data['imdb']!, _imdbMeta),
      );
    }
    if (data.containsKey('average')) {
      context.handle(
        _averageMeta,
        average.isAcceptableOrUnknown(data['average']!, _averageMeta),
      );
    }
    if (data.containsKey('votes')) {
      context.handle(
        _votesMeta,
        votes.isAcceptableOrUnknown(data['votes']!, _votesMeta),
      );
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, id};
  @override
  ImdbRatingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImdbRatingRow(
      kind: $ImdbRatingsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      imdb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imdb'],
      ),
      average: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}average'],
      ),
      votes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}votes'],
      ),
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_at'],
      )!,
    );
  }

  @override
  $ImdbRatingsTable createAlias(String alias) {
    return $ImdbRatingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
  @override
  bool get withoutRowId => true;
}

class ImdbRatingRow extends DataClass implements Insertable<ImdbRatingRow> {
  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The identifier in the metadata source.
  final int id;

  /// The number on IMDb; null when IMDb does not have the title.
  final int? imdb;

  /// The average rating, out of 10; null when it has none.
  final double? average;

  /// How many votes make it.
  final int? votes;

  /// When the number was looked up, in seconds since 1970, UTC.
  final int checkedAt;
  const ImdbRatingRow({
    required this.kind,
    required this.id,
    this.imdb,
    this.average,
    this.votes,
    required this.checkedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['kind'] = Variable<int>($ImdbRatingsTable.$converterkind.toSql(kind));
    }
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || imdb != null) {
      map['imdb'] = Variable<int>(imdb);
    }
    if (!nullToAbsent || average != null) {
      map['average'] = Variable<double>(average);
    }
    if (!nullToAbsent || votes != null) {
      map['votes'] = Variable<int>(votes);
    }
    map['checked_at'] = Variable<int>(checkedAt);
    return map;
  }

  ImdbRatingsCompanion toCompanion(bool nullToAbsent) {
    return ImdbRatingsCompanion(
      kind: Value(kind),
      id: Value(id),
      imdb: imdb == null && nullToAbsent ? const Value.absent() : Value(imdb),
      average: average == null && nullToAbsent
          ? const Value.absent()
          : Value(average),
      votes: votes == null && nullToAbsent
          ? const Value.absent()
          : Value(votes),
      checkedAt: Value(checkedAt),
    );
  }

  factory ImdbRatingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImdbRatingRow(
      kind: $ImdbRatingsTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      id: serializer.fromJson<int>(json['id']),
      imdb: serializer.fromJson<int?>(json['imdb']),
      average: serializer.fromJson<double?>(json['average']),
      votes: serializer.fromJson<int?>(json['votes']),
      checkedAt: serializer.fromJson<int>(json['checkedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<int>(
        $ImdbRatingsTable.$converterkind.toJson(kind),
      ),
      'id': serializer.toJson<int>(id),
      'imdb': serializer.toJson<int?>(imdb),
      'average': serializer.toJson<double?>(average),
      'votes': serializer.toJson<int?>(votes),
      'checkedAt': serializer.toJson<int>(checkedAt),
    };
  }

  ImdbRatingRow copyWith({
    CatalogKind? kind,
    int? id,
    Value<int?> imdb = const Value.absent(),
    Value<double?> average = const Value.absent(),
    Value<int?> votes = const Value.absent(),
    int? checkedAt,
  }) => ImdbRatingRow(
    kind: kind ?? this.kind,
    id: id ?? this.id,
    imdb: imdb.present ? imdb.value : this.imdb,
    average: average.present ? average.value : this.average,
    votes: votes.present ? votes.value : this.votes,
    checkedAt: checkedAt ?? this.checkedAt,
  );
  ImdbRatingRow copyWithCompanion(ImdbRatingsCompanion data) {
    return ImdbRatingRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      id: data.id.present ? data.id.value : this.id,
      imdb: data.imdb.present ? data.imdb.value : this.imdb,
      average: data.average.present ? data.average.value : this.average,
      votes: data.votes.present ? data.votes.value : this.votes,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImdbRatingRow(')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('imdb: $imdb, ')
          ..write('average: $average, ')
          ..write('votes: $votes, ')
          ..write('checkedAt: $checkedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, id, imdb, average, votes, checkedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImdbRatingRow &&
          other.kind == this.kind &&
          other.id == this.id &&
          other.imdb == this.imdb &&
          other.average == this.average &&
          other.votes == this.votes &&
          other.checkedAt == this.checkedAt);
}

class ImdbRatingsCompanion extends UpdateCompanion<ImdbRatingRow> {
  final Value<CatalogKind> kind;
  final Value<int> id;
  final Value<int?> imdb;
  final Value<double?> average;
  final Value<int?> votes;
  final Value<int> checkedAt;
  const ImdbRatingsCompanion({
    this.kind = const Value.absent(),
    this.id = const Value.absent(),
    this.imdb = const Value.absent(),
    this.average = const Value.absent(),
    this.votes = const Value.absent(),
    this.checkedAt = const Value.absent(),
  });
  ImdbRatingsCompanion.insert({
    required CatalogKind kind,
    required int id,
    this.imdb = const Value.absent(),
    this.average = const Value.absent(),
    this.votes = const Value.absent(),
    required int checkedAt,
  }) : kind = Value(kind),
       id = Value(id),
       checkedAt = Value(checkedAt);
  static Insertable<ImdbRatingRow> custom({
    Expression<int>? kind,
    Expression<int>? id,
    Expression<int>? imdb,
    Expression<double>? average,
    Expression<int>? votes,
    Expression<int>? checkedAt,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (id != null) 'id': id,
      if (imdb != null) 'imdb': imdb,
      if (average != null) 'average': average,
      if (votes != null) 'votes': votes,
      if (checkedAt != null) 'checked_at': checkedAt,
    });
  }

  ImdbRatingsCompanion copyWith({
    Value<CatalogKind>? kind,
    Value<int>? id,
    Value<int?>? imdb,
    Value<double?>? average,
    Value<int?>? votes,
    Value<int>? checkedAt,
  }) {
    return ImdbRatingsCompanion(
      kind: kind ?? this.kind,
      id: id ?? this.id,
      imdb: imdb ?? this.imdb,
      average: average ?? this.average,
      votes: votes ?? this.votes,
      checkedAt: checkedAt ?? this.checkedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<int>(
        $ImdbRatingsTable.$converterkind.toSql(kind.value),
      );
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (imdb.present) {
      map['imdb'] = Variable<int>(imdb.value);
    }
    if (average.present) {
      map['average'] = Variable<double>(average.value);
    }
    if (votes.present) {
      map['votes'] = Variable<int>(votes.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImdbRatingsCompanion(')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('imdb: $imdb, ')
          ..write('average: $average, ')
          ..write('votes: $votes, ')
          ..write('checkedAt: $checkedAt')
          ..write(')'))
        .toString();
  }
}

class $WatchProgressesTable extends WatchProgresses
    with TableInfo<$WatchProgressesTable, WatchProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchProgressesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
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
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($WatchProgressesTable.$converterkind);
  static const VerificationMeta _workMeta = const VerificationMeta('work');
  @override
  late final GeneratedColumn<String> work = GeneratedColumn<String>(
    'work',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seasonMeta = const VerificationMeta('season');
  @override
  late final GeneratedColumn<int> season = GeneratedColumn<int>(
    'season',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _episodeMeta = const VerificationMeta(
    'episode',
  );
  @override
  late final GeneratedColumn<int> episode = GeneratedColumn<int>(
    'episode',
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
  static const VerificationMeta _durationMeta = const VerificationMeta(
    'duration',
  );
  @override
  late final GeneratedColumn<int> duration = GeneratedColumn<int>(
    'duration',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedMeta = const VerificationMeta(
    'finished',
  );
  @override
  late final GeneratedColumn<bool> finished = GeneratedColumn<bool>(
    'finished',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("finished" IN (0, 1))',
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
  List<GeneratedColumn> get $columns => [
    profileId,
    sourceId,
    kind,
    work,
    season,
    episode,
    position,
    duration,
    finished,
    modifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch_progresses';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('work')) {
      context.handle(
        _workMeta,
        work.isAcceptableOrUnknown(data['work']!, _workMeta),
      );
    } else if (isInserting) {
      context.missing(_workMeta);
    }
    if (data.containsKey('season')) {
      context.handle(
        _seasonMeta,
        season.isAcceptableOrUnknown(data['season']!, _seasonMeta),
      );
    } else if (isInserting) {
      context.missing(_seasonMeta);
    }
    if (data.containsKey('episode')) {
      context.handle(
        _episodeMeta,
        episode.isAcceptableOrUnknown(data['episode']!, _episodeMeta),
      );
    } else if (isInserting) {
      context.missing(_episodeMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('duration')) {
      context.handle(
        _durationMeta,
        duration.isAcceptableOrUnknown(data['duration']!, _durationMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMeta);
    }
    if (data.containsKey('finished')) {
      context.handle(
        _finishedMeta,
        finished.isAcceptableOrUnknown(data['finished']!, _finishedMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedMeta);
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
  Set<GeneratedColumn> get $primaryKey => {
    profileId,
    sourceId,
    kind,
    work,
    season,
    episode,
  };
  @override
  WatchProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchProgressRow(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      kind: $WatchProgressesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      work: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work'],
      )!,
      season: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season'],
      )!,
      episode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      duration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration'],
      )!,
      finished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}finished'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $WatchProgressesTable createAlias(String alias) {
    return $WatchProgressesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
}

class WatchProgressRow extends DataClass
    implements Insertable<WatchProgressRow> {
  /// The profile it belongs to.
  final String profileId;

  /// The identifier of the source.
  final String sourceId;

  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The key of the work.
  final String work;

  /// The season of an episode; 0 for a movie.
  final int season;

  /// The number of an episode; 0 for a movie.
  final int episode;

  /// Where the playback stopped, in milliseconds.
  final int position;

  /// How long the video lasts, in milliseconds; 0 when not known.
  final int duration;

  /// Whether it was watched to the end, or marked as watched.
  final bool finished;

  /// When it was last watched or marked, in seconds since 1970, UTC: when
  /// the row was last modified.
  final int modifiedAt;
  const WatchProgressRow({
    required this.profileId,
    required this.sourceId,
    required this.kind,
    required this.work,
    required this.season,
    required this.episode,
    required this.position,
    required this.duration,
    required this.finished,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<String>(profileId);
    map['source_id'] = Variable<String>(sourceId);
    {
      map['kind'] = Variable<int>(
        $WatchProgressesTable.$converterkind.toSql(kind),
      );
    }
    map['work'] = Variable<String>(work);
    map['season'] = Variable<int>(season);
    map['episode'] = Variable<int>(episode);
    map['position'] = Variable<int>(position);
    map['duration'] = Variable<int>(duration);
    map['finished'] = Variable<bool>(finished);
    map['modified_at'] = Variable<int>(modifiedAt);
    return map;
  }

  WatchProgressesCompanion toCompanion(bool nullToAbsent) {
    return WatchProgressesCompanion(
      profileId: Value(profileId),
      sourceId: Value(sourceId),
      kind: Value(kind),
      work: Value(work),
      season: Value(season),
      episode: Value(episode),
      position: Value(position),
      duration: Value(duration),
      finished: Value(finished),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory WatchProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchProgressRow(
      profileId: serializer.fromJson<String>(json['profileId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      kind: $WatchProgressesTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      work: serializer.fromJson<String>(json['work']),
      season: serializer.fromJson<int>(json['season']),
      episode: serializer.fromJson<int>(json['episode']),
      position: serializer.fromJson<int>(json['position']),
      duration: serializer.fromJson<int>(json['duration']),
      finished: serializer.fromJson<bool>(json['finished']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<String>(profileId),
      'sourceId': serializer.toJson<String>(sourceId),
      'kind': serializer.toJson<int>(
        $WatchProgressesTable.$converterkind.toJson(kind),
      ),
      'work': serializer.toJson<String>(work),
      'season': serializer.toJson<int>(season),
      'episode': serializer.toJson<int>(episode),
      'position': serializer.toJson<int>(position),
      'duration': serializer.toJson<int>(duration),
      'finished': serializer.toJson<bool>(finished),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
    };
  }

  WatchProgressRow copyWith({
    String? profileId,
    String? sourceId,
    CatalogKind? kind,
    String? work,
    int? season,
    int? episode,
    int? position,
    int? duration,
    bool? finished,
    int? modifiedAt,
  }) => WatchProgressRow(
    profileId: profileId ?? this.profileId,
    sourceId: sourceId ?? this.sourceId,
    kind: kind ?? this.kind,
    work: work ?? this.work,
    season: season ?? this.season,
    episode: episode ?? this.episode,
    position: position ?? this.position,
    duration: duration ?? this.duration,
    finished: finished ?? this.finished,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  WatchProgressRow copyWithCompanion(WatchProgressesCompanion data) {
    return WatchProgressRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      kind: data.kind.present ? data.kind.value : this.kind,
      work: data.work.present ? data.work.value : this.work,
      season: data.season.present ? data.season.value : this.season,
      episode: data.episode.present ? data.episode.value : this.episode,
      position: data.position.present ? data.position.value : this.position,
      duration: data.duration.present ? data.duration.value : this.duration,
      finished: data.finished.present ? data.finished.value : this.finished,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchProgressRow(')
          ..write('profileId: $profileId, ')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('work: $work, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('position: $position, ')
          ..write('duration: $duration, ')
          ..write('finished: $finished, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    sourceId,
    kind,
    work,
    season,
    episode,
    position,
    duration,
    finished,
    modifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchProgressRow &&
          other.profileId == this.profileId &&
          other.sourceId == this.sourceId &&
          other.kind == this.kind &&
          other.work == this.work &&
          other.season == this.season &&
          other.episode == this.episode &&
          other.position == this.position &&
          other.duration == this.duration &&
          other.finished == this.finished &&
          other.modifiedAt == this.modifiedAt);
}

class WatchProgressesCompanion extends UpdateCompanion<WatchProgressRow> {
  final Value<String> profileId;
  final Value<String> sourceId;
  final Value<CatalogKind> kind;
  final Value<String> work;
  final Value<int> season;
  final Value<int> episode;
  final Value<int> position;
  final Value<int> duration;
  final Value<bool> finished;
  final Value<int> modifiedAt;
  final Value<int> rowid;
  const WatchProgressesCompanion({
    this.profileId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.kind = const Value.absent(),
    this.work = const Value.absent(),
    this.season = const Value.absent(),
    this.episode = const Value.absent(),
    this.position = const Value.absent(),
    this.duration = const Value.absent(),
    this.finished = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchProgressesCompanion.insert({
    required String profileId,
    required String sourceId,
    required CatalogKind kind,
    required String work,
    required int season,
    required int episode,
    required int position,
    required int duration,
    required bool finished,
    required int modifiedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       sourceId = Value(sourceId),
       kind = Value(kind),
       work = Value(work),
       season = Value(season),
       episode = Value(episode),
       position = Value(position),
       duration = Value(duration),
       finished = Value(finished),
       modifiedAt = Value(modifiedAt);
  static Insertable<WatchProgressRow> custom({
    Expression<String>? profileId,
    Expression<String>? sourceId,
    Expression<int>? kind,
    Expression<String>? work,
    Expression<int>? season,
    Expression<int>? episode,
    Expression<int>? position,
    Expression<int>? duration,
    Expression<bool>? finished,
    Expression<int>? modifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (sourceId != null) 'source_id': sourceId,
      if (kind != null) 'kind': kind,
      if (work != null) 'work': work,
      if (season != null) 'season': season,
      if (episode != null) 'episode': episode,
      if (position != null) 'position': position,
      if (duration != null) 'duration': duration,
      if (finished != null) 'finished': finished,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchProgressesCompanion copyWith({
    Value<String>? profileId,
    Value<String>? sourceId,
    Value<CatalogKind>? kind,
    Value<String>? work,
    Value<int>? season,
    Value<int>? episode,
    Value<int>? position,
    Value<int>? duration,
    Value<bool>? finished,
    Value<int>? modifiedAt,
    Value<int>? rowid,
  }) {
    return WatchProgressesCompanion(
      profileId: profileId ?? this.profileId,
      sourceId: sourceId ?? this.sourceId,
      kind: kind ?? this.kind,
      work: work ?? this.work,
      season: season ?? this.season,
      episode: episode ?? this.episode,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      finished: finished ?? this.finished,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $WatchProgressesTable.$converterkind.toSql(kind.value),
      );
    }
    if (work.present) {
      map['work'] = Variable<String>(work.value);
    }
    if (season.present) {
      map['season'] = Variable<int>(season.value);
    }
    if (episode.present) {
      map['episode'] = Variable<int>(episode.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (duration.present) {
      map['duration'] = Variable<int>(duration.value);
    }
    if (finished.present) {
      map['finished'] = Variable<bool>(finished.value);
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
    return (StringBuffer('WatchProgressesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('work: $work, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('position: $position, ')
          ..write('duration: $duration, ')
          ..write('finished: $finished, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MyListEntriesTable extends MyListEntries
    with TableInfo<$MyListEntriesTable, MyListRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MyListEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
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
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($MyListEntriesTable.$converterkind);
  static const VerificationMeta _workMeta = const VerificationMeta('work');
  @override
  late final GeneratedColumn<String> work = GeneratedColumn<String>(
    'work',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _removedMeta = const VerificationMeta(
    'removed',
  );
  @override
  late final GeneratedColumn<bool> removed = GeneratedColumn<bool>(
    'removed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("removed" IN (0, 1))',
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
  List<GeneratedColumn> get $columns => [
    profileId,
    sourceId,
    kind,
    work,
    removed,
    modifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'my_list_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MyListRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('work')) {
      context.handle(
        _workMeta,
        work.isAcceptableOrUnknown(data['work']!, _workMeta),
      );
    } else if (isInserting) {
      context.missing(_workMeta);
    }
    if (data.containsKey('removed')) {
      context.handle(
        _removedMeta,
        removed.isAcceptableOrUnknown(data['removed']!, _removedMeta),
      );
    } else if (isInserting) {
      context.missing(_removedMeta);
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
  Set<GeneratedColumn> get $primaryKey => {profileId, sourceId, kind, work};
  @override
  MyListRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MyListRow(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      kind: $MyListEntriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      work: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work'],
      )!,
      removed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}removed'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $MyListEntriesTable createAlias(String alias) {
    return $MyListEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
}

class MyListRow extends DataClass implements Insertable<MyListRow> {
  /// The profile it belongs to.
  final String profileId;

  /// The identifier of the source.
  final String sourceId;

  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The key of the work.
  final String work;

  /// Whether the work was removed from the list.
  final bool removed;

  /// When it was added, or removed, in seconds since 1970, UTC: when the
  /// row was last modified.
  final int modifiedAt;
  const MyListRow({
    required this.profileId,
    required this.sourceId,
    required this.kind,
    required this.work,
    required this.removed,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<String>(profileId);
    map['source_id'] = Variable<String>(sourceId);
    {
      map['kind'] = Variable<int>(
        $MyListEntriesTable.$converterkind.toSql(kind),
      );
    }
    map['work'] = Variable<String>(work);
    map['removed'] = Variable<bool>(removed);
    map['modified_at'] = Variable<int>(modifiedAt);
    return map;
  }

  MyListEntriesCompanion toCompanion(bool nullToAbsent) {
    return MyListEntriesCompanion(
      profileId: Value(profileId),
      sourceId: Value(sourceId),
      kind: Value(kind),
      work: Value(work),
      removed: Value(removed),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory MyListRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MyListRow(
      profileId: serializer.fromJson<String>(json['profileId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      kind: $MyListEntriesTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      work: serializer.fromJson<String>(json['work']),
      removed: serializer.fromJson<bool>(json['removed']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<String>(profileId),
      'sourceId': serializer.toJson<String>(sourceId),
      'kind': serializer.toJson<int>(
        $MyListEntriesTable.$converterkind.toJson(kind),
      ),
      'work': serializer.toJson<String>(work),
      'removed': serializer.toJson<bool>(removed),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
    };
  }

  MyListRow copyWith({
    String? profileId,
    String? sourceId,
    CatalogKind? kind,
    String? work,
    bool? removed,
    int? modifiedAt,
  }) => MyListRow(
    profileId: profileId ?? this.profileId,
    sourceId: sourceId ?? this.sourceId,
    kind: kind ?? this.kind,
    work: work ?? this.work,
    removed: removed ?? this.removed,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  MyListRow copyWithCompanion(MyListEntriesCompanion data) {
    return MyListRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      kind: data.kind.present ? data.kind.value : this.kind,
      work: data.work.present ? data.work.value : this.work,
      removed: data.removed.present ? data.removed.value : this.removed,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MyListRow(')
          ..write('profileId: $profileId, ')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('work: $work, ')
          ..write('removed: $removed, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(profileId, sourceId, kind, work, removed, modifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MyListRow &&
          other.profileId == this.profileId &&
          other.sourceId == this.sourceId &&
          other.kind == this.kind &&
          other.work == this.work &&
          other.removed == this.removed &&
          other.modifiedAt == this.modifiedAt);
}

class MyListEntriesCompanion extends UpdateCompanion<MyListRow> {
  final Value<String> profileId;
  final Value<String> sourceId;
  final Value<CatalogKind> kind;
  final Value<String> work;
  final Value<bool> removed;
  final Value<int> modifiedAt;
  final Value<int> rowid;
  const MyListEntriesCompanion({
    this.profileId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.kind = const Value.absent(),
    this.work = const Value.absent(),
    this.removed = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MyListEntriesCompanion.insert({
    required String profileId,
    required String sourceId,
    required CatalogKind kind,
    required String work,
    required bool removed,
    required int modifiedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       sourceId = Value(sourceId),
       kind = Value(kind),
       work = Value(work),
       removed = Value(removed),
       modifiedAt = Value(modifiedAt);
  static Insertable<MyListRow> custom({
    Expression<String>? profileId,
    Expression<String>? sourceId,
    Expression<int>? kind,
    Expression<String>? work,
    Expression<bool>? removed,
    Expression<int>? modifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (sourceId != null) 'source_id': sourceId,
      if (kind != null) 'kind': kind,
      if (work != null) 'work': work,
      if (removed != null) 'removed': removed,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MyListEntriesCompanion copyWith({
    Value<String>? profileId,
    Value<String>? sourceId,
    Value<CatalogKind>? kind,
    Value<String>? work,
    Value<bool>? removed,
    Value<int>? modifiedAt,
    Value<int>? rowid,
  }) {
    return MyListEntriesCompanion(
      profileId: profileId ?? this.profileId,
      sourceId: sourceId ?? this.sourceId,
      kind: kind ?? this.kind,
      work: work ?? this.work,
      removed: removed ?? this.removed,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $MyListEntriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (work.present) {
      map['work'] = Variable<String>(work.value);
    }
    if (removed.present) {
      map['removed'] = Variable<bool>(removed.value);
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
    return (StringBuffer('MyListEntriesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('work: $work, ')
          ..write('removed: $removed, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TitleChoicesTable extends TitleChoices
    with TableInfo<$TitleChoicesTable, TitleChoiceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TitleChoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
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
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($TitleChoicesTable.$converterkind);
  static const VerificationMeta _workMeta = const VerificationMeta('work');
  @override
  late final GeneratedColumn<String> work = GeneratedColumn<String>(
    'work',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subtitleDelayMeta = const VerificationMeta(
    'subtitleDelay',
  );
  @override
  late final GeneratedColumn<int> subtitleDelay = GeneratedColumn<int>(
    'subtitle_delay',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onlineLanguageMeta = const VerificationMeta(
    'onlineLanguage',
  );
  @override
  late final GeneratedColumn<String> onlineLanguage = GeneratedColumn<String>(
    'online_language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onlineSubtitleMeta = const VerificationMeta(
    'onlineSubtitle',
  );
  @override
  late final GeneratedColumn<int> onlineSubtitle = GeneratedColumn<int>(
    'online_subtitle',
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
  List<GeneratedColumn> get $columns => [
    profileId,
    sourceId,
    kind,
    work,
    version,
    subtitleDelay,
    onlineLanguage,
    onlineSubtitle,
    modifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'title_choices';
  @override
  VerificationContext validateIntegrity(
    Insertable<TitleChoiceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('work')) {
      context.handle(
        _workMeta,
        work.isAcceptableOrUnknown(data['work']!, _workMeta),
      );
    } else if (isInserting) {
      context.missing(_workMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('subtitle_delay')) {
      context.handle(
        _subtitleDelayMeta,
        subtitleDelay.isAcceptableOrUnknown(
          data['subtitle_delay']!,
          _subtitleDelayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subtitleDelayMeta);
    }
    if (data.containsKey('online_language')) {
      context.handle(
        _onlineLanguageMeta,
        onlineLanguage.isAcceptableOrUnknown(
          data['online_language']!,
          _onlineLanguageMeta,
        ),
      );
    }
    if (data.containsKey('online_subtitle')) {
      context.handle(
        _onlineSubtitleMeta,
        onlineSubtitle.isAcceptableOrUnknown(
          data['online_subtitle']!,
          _onlineSubtitleMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {profileId, sourceId, kind, work};
  @override
  TitleChoiceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TitleChoiceRow(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      kind: $TitleChoicesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      work: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      ),
      subtitleDelay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtitle_delay'],
      )!,
      onlineLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}online_language'],
      ),
      onlineSubtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}online_subtitle'],
      ),
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $TitleChoicesTable createAlias(String alias) {
    return $TitleChoicesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
}

class TitleChoiceRow extends DataClass implements Insertable<TitleChoiceRow> {
  /// The profile it belongs to.
  final String profileId;

  /// The identifier of the source.
  final String sourceId;

  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The key of the work.
  final String work;

  /// The provider's identifier of the version chosen.
  final int? version;

  /// The delay of the subtitles, in milliseconds (negative: earlier).
  final int subtitleDelay;

  /// The language of the subtitles found online that are shown, if any.
  final String? onlineLanguage;

  /// The identifier of these subtitles at their service.
  final int? onlineSubtitle;

  /// When a choice was last made, in seconds since 1970, UTC: when the row
  /// was last modified.
  final int modifiedAt;
  const TitleChoiceRow({
    required this.profileId,
    required this.sourceId,
    required this.kind,
    required this.work,
    this.version,
    required this.subtitleDelay,
    this.onlineLanguage,
    this.onlineSubtitle,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<String>(profileId);
    map['source_id'] = Variable<String>(sourceId);
    {
      map['kind'] = Variable<int>(
        $TitleChoicesTable.$converterkind.toSql(kind),
      );
    }
    map['work'] = Variable<String>(work);
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<int>(version);
    }
    map['subtitle_delay'] = Variable<int>(subtitleDelay);
    if (!nullToAbsent || onlineLanguage != null) {
      map['online_language'] = Variable<String>(onlineLanguage);
    }
    if (!nullToAbsent || onlineSubtitle != null) {
      map['online_subtitle'] = Variable<int>(onlineSubtitle);
    }
    map['modified_at'] = Variable<int>(modifiedAt);
    return map;
  }

  TitleChoicesCompanion toCompanion(bool nullToAbsent) {
    return TitleChoicesCompanion(
      profileId: Value(profileId),
      sourceId: Value(sourceId),
      kind: Value(kind),
      work: Value(work),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      subtitleDelay: Value(subtitleDelay),
      onlineLanguage: onlineLanguage == null && nullToAbsent
          ? const Value.absent()
          : Value(onlineLanguage),
      onlineSubtitle: onlineSubtitle == null && nullToAbsent
          ? const Value.absent()
          : Value(onlineSubtitle),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory TitleChoiceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TitleChoiceRow(
      profileId: serializer.fromJson<String>(json['profileId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      kind: $TitleChoicesTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      work: serializer.fromJson<String>(json['work']),
      version: serializer.fromJson<int?>(json['version']),
      subtitleDelay: serializer.fromJson<int>(json['subtitleDelay']),
      onlineLanguage: serializer.fromJson<String?>(json['onlineLanguage']),
      onlineSubtitle: serializer.fromJson<int?>(json['onlineSubtitle']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<String>(profileId),
      'sourceId': serializer.toJson<String>(sourceId),
      'kind': serializer.toJson<int>(
        $TitleChoicesTable.$converterkind.toJson(kind),
      ),
      'work': serializer.toJson<String>(work),
      'version': serializer.toJson<int?>(version),
      'subtitleDelay': serializer.toJson<int>(subtitleDelay),
      'onlineLanguage': serializer.toJson<String?>(onlineLanguage),
      'onlineSubtitle': serializer.toJson<int?>(onlineSubtitle),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
    };
  }

  TitleChoiceRow copyWith({
    String? profileId,
    String? sourceId,
    CatalogKind? kind,
    String? work,
    Value<int?> version = const Value.absent(),
    int? subtitleDelay,
    Value<String?> onlineLanguage = const Value.absent(),
    Value<int?> onlineSubtitle = const Value.absent(),
    int? modifiedAt,
  }) => TitleChoiceRow(
    profileId: profileId ?? this.profileId,
    sourceId: sourceId ?? this.sourceId,
    kind: kind ?? this.kind,
    work: work ?? this.work,
    version: version.present ? version.value : this.version,
    subtitleDelay: subtitleDelay ?? this.subtitleDelay,
    onlineLanguage: onlineLanguage.present
        ? onlineLanguage.value
        : this.onlineLanguage,
    onlineSubtitle: onlineSubtitle.present
        ? onlineSubtitle.value
        : this.onlineSubtitle,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  TitleChoiceRow copyWithCompanion(TitleChoicesCompanion data) {
    return TitleChoiceRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      kind: data.kind.present ? data.kind.value : this.kind,
      work: data.work.present ? data.work.value : this.work,
      version: data.version.present ? data.version.value : this.version,
      subtitleDelay: data.subtitleDelay.present
          ? data.subtitleDelay.value
          : this.subtitleDelay,
      onlineLanguage: data.onlineLanguage.present
          ? data.onlineLanguage.value
          : this.onlineLanguage,
      onlineSubtitle: data.onlineSubtitle.present
          ? data.onlineSubtitle.value
          : this.onlineSubtitle,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TitleChoiceRow(')
          ..write('profileId: $profileId, ')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('work: $work, ')
          ..write('version: $version, ')
          ..write('subtitleDelay: $subtitleDelay, ')
          ..write('onlineLanguage: $onlineLanguage, ')
          ..write('onlineSubtitle: $onlineSubtitle, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    sourceId,
    kind,
    work,
    version,
    subtitleDelay,
    onlineLanguage,
    onlineSubtitle,
    modifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TitleChoiceRow &&
          other.profileId == this.profileId &&
          other.sourceId == this.sourceId &&
          other.kind == this.kind &&
          other.work == this.work &&
          other.version == this.version &&
          other.subtitleDelay == this.subtitleDelay &&
          other.onlineLanguage == this.onlineLanguage &&
          other.onlineSubtitle == this.onlineSubtitle &&
          other.modifiedAt == this.modifiedAt);
}

class TitleChoicesCompanion extends UpdateCompanion<TitleChoiceRow> {
  final Value<String> profileId;
  final Value<String> sourceId;
  final Value<CatalogKind> kind;
  final Value<String> work;
  final Value<int?> version;
  final Value<int> subtitleDelay;
  final Value<String?> onlineLanguage;
  final Value<int?> onlineSubtitle;
  final Value<int> modifiedAt;
  final Value<int> rowid;
  const TitleChoicesCompanion({
    this.profileId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.kind = const Value.absent(),
    this.work = const Value.absent(),
    this.version = const Value.absent(),
    this.subtitleDelay = const Value.absent(),
    this.onlineLanguage = const Value.absent(),
    this.onlineSubtitle = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TitleChoicesCompanion.insert({
    required String profileId,
    required String sourceId,
    required CatalogKind kind,
    required String work,
    this.version = const Value.absent(),
    required int subtitleDelay,
    this.onlineLanguage = const Value.absent(),
    this.onlineSubtitle = const Value.absent(),
    required int modifiedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       sourceId = Value(sourceId),
       kind = Value(kind),
       work = Value(work),
       subtitleDelay = Value(subtitleDelay),
       modifiedAt = Value(modifiedAt);
  static Insertable<TitleChoiceRow> custom({
    Expression<String>? profileId,
    Expression<String>? sourceId,
    Expression<int>? kind,
    Expression<String>? work,
    Expression<int>? version,
    Expression<int>? subtitleDelay,
    Expression<String>? onlineLanguage,
    Expression<int>? onlineSubtitle,
    Expression<int>? modifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (sourceId != null) 'source_id': sourceId,
      if (kind != null) 'kind': kind,
      if (work != null) 'work': work,
      if (version != null) 'version': version,
      if (subtitleDelay != null) 'subtitle_delay': subtitleDelay,
      if (onlineLanguage != null) 'online_language': onlineLanguage,
      if (onlineSubtitle != null) 'online_subtitle': onlineSubtitle,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TitleChoicesCompanion copyWith({
    Value<String>? profileId,
    Value<String>? sourceId,
    Value<CatalogKind>? kind,
    Value<String>? work,
    Value<int?>? version,
    Value<int>? subtitleDelay,
    Value<String?>? onlineLanguage,
    Value<int?>? onlineSubtitle,
    Value<int>? modifiedAt,
    Value<int>? rowid,
  }) {
    return TitleChoicesCompanion(
      profileId: profileId ?? this.profileId,
      sourceId: sourceId ?? this.sourceId,
      kind: kind ?? this.kind,
      work: work ?? this.work,
      version: version ?? this.version,
      subtitleDelay: subtitleDelay ?? this.subtitleDelay,
      onlineLanguage: onlineLanguage ?? this.onlineLanguage,
      onlineSubtitle: onlineSubtitle ?? this.onlineSubtitle,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $TitleChoicesTable.$converterkind.toSql(kind.value),
      );
    }
    if (work.present) {
      map['work'] = Variable<String>(work.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (subtitleDelay.present) {
      map['subtitle_delay'] = Variable<int>(subtitleDelay.value);
    }
    if (onlineLanguage.present) {
      map['online_language'] = Variable<String>(onlineLanguage.value);
    }
    if (onlineSubtitle.present) {
      map['online_subtitle'] = Variable<int>(onlineSubtitle.value);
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
    return (StringBuffer('TitleChoicesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('sourceId: $sourceId, ')
          ..write('kind: $kind, ')
          ..write('work: $work, ')
          ..write('version: $version, ')
          ..write('subtitleDelay: $subtitleDelay, ')
          ..write('onlineLanguage: $onlineLanguage, ')
          ..write('onlineSubtitle: $onlineSubtitle, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<KidLimit, int> kid =
      GeneratedColumn<int>(
        'kid',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<KidLimit>($ProfilesTable.$converterkid);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _chosenAtMeta = const VerificationMeta(
    'chosenAt',
  );
  @override
  late final GeneratedColumn<int> chosenAt = GeneratedColumn<int>(
    'chosen_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    color,
    kid,
    createdAt,
    modifiedAt,
    chosenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('chosen_at')) {
      context.handle(
        _chosenAtMeta,
        chosenAt.isAcceptableOrUnknown(data['chosen_at']!, _chosenAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      kid: $ProfilesTable.$converterkid.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kid'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
      chosenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chosen_at'],
      ),
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<KidLimit, int, int> $converterkid =
      const EnumIndexConverter<KidLimit>(KidLimit.values);
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  /// Its stable identifier.
  final String id;

  /// Its name.
  final String name;

  /// The index of the color of its avatar.
  final int color;

  /// What it shows, for a child.
  final KidLimit kid;

  /// When it was created, in seconds since 1970, UTC.
  final int createdAt;

  /// When its name, color or limit last changed, in seconds since 1970,
  /// UTC: when the row was last modified.
  final int modifiedAt;

  /// When it was last chosen, in seconds since 1970, UTC.
  final int? chosenAt;
  const ProfileRow({
    required this.id,
    required this.name,
    required this.color,
    required this.kid,
    required this.createdAt,
    required this.modifiedAt,
    this.chosenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<int>(color);
    {
      map['kid'] = Variable<int>($ProfilesTable.$converterkid.toSql(kid));
    }
    map['created_at'] = Variable<int>(createdAt);
    map['modified_at'] = Variable<int>(modifiedAt);
    if (!nullToAbsent || chosenAt != null) {
      map['chosen_at'] = Variable<int>(chosenAt);
    }
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      name: Value(name),
      color: Value(color),
      kid: Value(kid),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      chosenAt: chosenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(chosenAt),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int>(json['color']),
      kid: $ProfilesTable.$converterkid.fromJson(
        serializer.fromJson<int>(json['kid']),
      ),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
      chosenAt: serializer.fromJson<int?>(json['chosenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int>(color),
      'kid': serializer.toJson<int>($ProfilesTable.$converterkid.toJson(kid)),
      'createdAt': serializer.toJson<int>(createdAt),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
      'chosenAt': serializer.toJson<int?>(chosenAt),
    };
  }

  ProfileRow copyWith({
    String? id,
    String? name,
    int? color,
    KidLimit? kid,
    int? createdAt,
    int? modifiedAt,
    Value<int?> chosenAt = const Value.absent(),
  }) => ProfileRow(
    id: id ?? this.id,
    name: name ?? this.name,
    color: color ?? this.color,
    kid: kid ?? this.kid,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    chosenAt: chosenAt.present ? chosenAt.value : this.chosenAt,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      kid: data.kid.present ? data.kid.value : this.kid,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      chosenAt: data.chosenAt.present ? data.chosenAt.value : this.chosenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('kid: $kid, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('chosenAt: $chosenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, color, kid, createdAt, modifiedAt, chosenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.kid == this.kid &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.chosenAt == this.chosenAt);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> color;
  final Value<KidLimit> kid;
  final Value<int> createdAt;
  final Value<int> modifiedAt;
  final Value<int?> chosenAt;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.kid = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.chosenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required String name,
    required int color,
    required KidLimit kid,
    required int createdAt,
    required int modifiedAt,
    this.chosenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       color = Value(color),
       kid = Value(kid),
       createdAt = Value(createdAt),
       modifiedAt = Value(modifiedAt);
  static Insertable<ProfileRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? color,
    Expression<int>? kid,
    Expression<int>? createdAt,
    Expression<int>? modifiedAt,
    Expression<int>? chosenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (kid != null) 'kid': kid,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (chosenAt != null) 'chosen_at': chosenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? color,
    Value<KidLimit>? kid,
    Value<int>? createdAt,
    Value<int>? modifiedAt,
    Value<int?>? chosenAt,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      kid: kid ?? this.kid,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      chosenAt: chosenAt ?? this.chosenAt,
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
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (kid.present) {
      map['kid'] = Variable<int>($ProfilesTable.$converterkid.toSql(kid.value));
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<int>(modifiedAt.value);
    }
    if (chosenAt.present) {
      map['chosen_at'] = Variable<int>(chosenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('kid: $kid, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('chosenAt: $chosenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AgeRatingsTable extends AgeRatings
    with TableInfo<$AgeRatingsTable, AgeRatingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AgeRatingsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<CatalogKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CatalogKind>($AgeRatingsTable.$converterkind);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kind, id, country, age, checkedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'age_ratings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AgeRatingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, id, country};
  @override
  AgeRatingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AgeRatingRow(
      kind: $AgeRatingsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      ),
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_at'],
      )!,
    );
  }

  @override
  $AgeRatingsTable createAlias(String alias) {
    return $AgeRatingsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CatalogKind, int, int> $converterkind =
      const EnumIndexConverter<CatalogKind>(CatalogKind.values);
}

class AgeRatingRow extends DataClass implements Insertable<AgeRatingRow> {
  /// [CatalogKind.movie] or [CatalogKind.series].
  final CatalogKind kind;

  /// The identifier in the metadata source.
  final int id;

  /// The country of the rating (ISO 3166-1, in capitals).
  final String country;

  /// The age from which the title can be watched; null when the metadata
  /// source has no rating for it.
  final int? age;

  /// When it was looked up, in seconds since 1970, UTC.
  final int checkedAt;
  const AgeRatingRow({
    required this.kind,
    required this.id,
    required this.country,
    this.age,
    required this.checkedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['kind'] = Variable<int>($AgeRatingsTable.$converterkind.toSql(kind));
    }
    map['id'] = Variable<int>(id);
    map['country'] = Variable<String>(country);
    if (!nullToAbsent || age != null) {
      map['age'] = Variable<int>(age);
    }
    map['checked_at'] = Variable<int>(checkedAt);
    return map;
  }

  AgeRatingsCompanion toCompanion(bool nullToAbsent) {
    return AgeRatingsCompanion(
      kind: Value(kind),
      id: Value(id),
      country: Value(country),
      age: age == null && nullToAbsent ? const Value.absent() : Value(age),
      checkedAt: Value(checkedAt),
    );
  }

  factory AgeRatingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AgeRatingRow(
      kind: $AgeRatingsTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      id: serializer.fromJson<int>(json['id']),
      country: serializer.fromJson<String>(json['country']),
      age: serializer.fromJson<int?>(json['age']),
      checkedAt: serializer.fromJson<int>(json['checkedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<int>(
        $AgeRatingsTable.$converterkind.toJson(kind),
      ),
      'id': serializer.toJson<int>(id),
      'country': serializer.toJson<String>(country),
      'age': serializer.toJson<int?>(age),
      'checkedAt': serializer.toJson<int>(checkedAt),
    };
  }

  AgeRatingRow copyWith({
    CatalogKind? kind,
    int? id,
    String? country,
    Value<int?> age = const Value.absent(),
    int? checkedAt,
  }) => AgeRatingRow(
    kind: kind ?? this.kind,
    id: id ?? this.id,
    country: country ?? this.country,
    age: age.present ? age.value : this.age,
    checkedAt: checkedAt ?? this.checkedAt,
  );
  AgeRatingRow copyWithCompanion(AgeRatingsCompanion data) {
    return AgeRatingRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      id: data.id.present ? data.id.value : this.id,
      country: data.country.present ? data.country.value : this.country,
      age: data.age.present ? data.age.value : this.age,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AgeRatingRow(')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('country: $country, ')
          ..write('age: $age, ')
          ..write('checkedAt: $checkedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kind, id, country, age, checkedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AgeRatingRow &&
          other.kind == this.kind &&
          other.id == this.id &&
          other.country == this.country &&
          other.age == this.age &&
          other.checkedAt == this.checkedAt);
}

class AgeRatingsCompanion extends UpdateCompanion<AgeRatingRow> {
  final Value<CatalogKind> kind;
  final Value<int> id;
  final Value<String> country;
  final Value<int?> age;
  final Value<int> checkedAt;
  final Value<int> rowid;
  const AgeRatingsCompanion({
    this.kind = const Value.absent(),
    this.id = const Value.absent(),
    this.country = const Value.absent(),
    this.age = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AgeRatingsCompanion.insert({
    required CatalogKind kind,
    required int id,
    required String country,
    this.age = const Value.absent(),
    required int checkedAt,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       id = Value(id),
       country = Value(country),
       checkedAt = Value(checkedAt);
  static Insertable<AgeRatingRow> custom({
    Expression<int>? kind,
    Expression<int>? id,
    Expression<String>? country,
    Expression<int>? age,
    Expression<int>? checkedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (id != null) 'id': id,
      if (country != null) 'country': country,
      if (age != null) 'age': age,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AgeRatingsCompanion copyWith({
    Value<CatalogKind>? kind,
    Value<int>? id,
    Value<String>? country,
    Value<int?>? age,
    Value<int>? checkedAt,
    Value<int>? rowid,
  }) {
    return AgeRatingsCompanion(
      kind: kind ?? this.kind,
      id: id ?? this.id,
      country: country ?? this.country,
      age: age ?? this.age,
      checkedAt: checkedAt ?? this.checkedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<int>(
        $AgeRatingsTable.$converterkind.toSql(kind.value),
      );
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AgeRatingsCompanion(')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('country: $country, ')
          ..write('age: $age, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingValuesTable extends SettingValues
    with TableInfo<$SettingValuesTable, SettingValueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  List<GeneratedColumn> get $columns => [key, value, modifiedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'setting_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingValueRow> instance, {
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
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingValueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingValueRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $SettingValuesTable createAlias(String alias) {
    return $SettingValuesTable(attachedDatabase, alias);
  }
}

class SettingValueRow extends DataClass implements Insertable<SettingValueRow> {
  /// The stable key of the setting, as `playback.quality`.
  final String key;

  /// Its value; null once it went back to its default, to keep when.
  final String? value;

  /// When it was last changed, in seconds since 1970, UTC.
  final int modifiedAt;
  const SettingValueRow({
    required this.key,
    this.value,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    map['modified_at'] = Variable<int>(modifiedAt);
    return map;
  }

  SettingValuesCompanion toCompanion(bool nullToAbsent) {
    return SettingValuesCompanion(
      key: Value(key),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory SettingValueRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingValueRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String?>(json['value']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String?>(value),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
    };
  }

  SettingValueRow copyWith({
    String? key,
    Value<String?> value = const Value.absent(),
    int? modifiedAt,
  }) => SettingValueRow(
    key: key ?? this.key,
    value: value.present ? value.value : this.value,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  SettingValueRow copyWithCompanion(SettingValuesCompanion data) {
    return SettingValueRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingValueRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, modifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingValueRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.modifiedAt == this.modifiedAt);
}

class SettingValuesCompanion extends UpdateCompanion<SettingValueRow> {
  final Value<String> key;
  final Value<String?> value;
  final Value<int> modifiedAt;
  final Value<int> rowid;
  const SettingValuesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingValuesCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    required int modifiedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       modifiedAt = Value(modifiedAt);
  static Insertable<SettingValueRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? modifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingValuesCompanion copyWith({
    Value<String>? key,
    Value<String?>? value,
    Value<int>? modifiedAt,
    Value<int>? rowid,
  }) {
    return SettingValuesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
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
    return (StringBuffer('SettingValuesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentSearchesTable extends RecentSearches
    with TableInfo<$RecentSearchesTable, RecentSearchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentSearchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _searchKeyMeta = const VerificationMeta(
    'searchKey',
  );
  @override
  late final GeneratedColumn<String> searchKey = GeneratedColumn<String>(
    'search_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
    'query',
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
  List<GeneratedColumn> get $columns => [
    profileId,
    searchKey,
    query,
    modifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_searches';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentSearchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('search_key')) {
      context.handle(
        _searchKeyMeta,
        searchKey.isAcceptableOrUnknown(data['search_key']!, _searchKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_searchKeyMeta);
    }
    if (data.containsKey('query')) {
      context.handle(
        _queryMeta,
        query.isAcceptableOrUnknown(data['query']!, _queryMeta),
      );
    } else if (isInserting) {
      context.missing(_queryMeta);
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
  Set<GeneratedColumn> get $primaryKey => {profileId, searchKey};
  @override
  RecentSearchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentSearchRow(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      searchKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_key'],
      )!,
      query: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
    );
  }

  @override
  $RecentSearchesTable createAlias(String alias) {
    return $RecentSearchesTable(attachedDatabase, alias);
  }
}

class RecentSearchRow extends DataClass implements Insertable<RecentSearchRow> {
  /// The profile that made it.
  final String profileId;

  /// What was typed, as the search compares it (`searchKeyOf`): the same
  /// search typed again, accents or case aside, is the same row.
  final String searchKey;

  /// What was typed, as it was typed the last time.
  final String query;

  /// When it was last made, in seconds since 1970, UTC: when the row was
  /// last modified.
  final int modifiedAt;
  const RecentSearchRow({
    required this.profileId,
    required this.searchKey,
    required this.query,
    required this.modifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<String>(profileId);
    map['search_key'] = Variable<String>(searchKey);
    map['query'] = Variable<String>(query);
    map['modified_at'] = Variable<int>(modifiedAt);
    return map;
  }

  RecentSearchesCompanion toCompanion(bool nullToAbsent) {
    return RecentSearchesCompanion(
      profileId: Value(profileId),
      searchKey: Value(searchKey),
      query: Value(query),
      modifiedAt: Value(modifiedAt),
    );
  }

  factory RecentSearchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentSearchRow(
      profileId: serializer.fromJson<String>(json['profileId']),
      searchKey: serializer.fromJson<String>(json['searchKey']),
      query: serializer.fromJson<String>(json['query']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<String>(profileId),
      'searchKey': serializer.toJson<String>(searchKey),
      'query': serializer.toJson<String>(query),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
    };
  }

  RecentSearchRow copyWith({
    String? profileId,
    String? searchKey,
    String? query,
    int? modifiedAt,
  }) => RecentSearchRow(
    profileId: profileId ?? this.profileId,
    searchKey: searchKey ?? this.searchKey,
    query: query ?? this.query,
    modifiedAt: modifiedAt ?? this.modifiedAt,
  );
  RecentSearchRow copyWithCompanion(RecentSearchesCompanion data) {
    return RecentSearchRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      searchKey: data.searchKey.present ? data.searchKey.value : this.searchKey,
      query: data.query.present ? data.query.value : this.query,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentSearchRow(')
          ..write('profileId: $profileId, ')
          ..write('searchKey: $searchKey, ')
          ..write('query: $query, ')
          ..write('modifiedAt: $modifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, searchKey, query, modifiedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentSearchRow &&
          other.profileId == this.profileId &&
          other.searchKey == this.searchKey &&
          other.query == this.query &&
          other.modifiedAt == this.modifiedAt);
}

class RecentSearchesCompanion extends UpdateCompanion<RecentSearchRow> {
  final Value<String> profileId;
  final Value<String> searchKey;
  final Value<String> query;
  final Value<int> modifiedAt;
  final Value<int> rowid;
  const RecentSearchesCompanion({
    this.profileId = const Value.absent(),
    this.searchKey = const Value.absent(),
    this.query = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentSearchesCompanion.insert({
    required String profileId,
    required String searchKey,
    required String query,
    required int modifiedAt,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       searchKey = Value(searchKey),
       query = Value(query),
       modifiedAt = Value(modifiedAt);
  static Insertable<RecentSearchRow> custom({
    Expression<String>? profileId,
    Expression<String>? searchKey,
    Expression<String>? query,
    Expression<int>? modifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (searchKey != null) 'search_key': searchKey,
      if (query != null) 'query': query,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentSearchesCompanion copyWith({
    Value<String>? profileId,
    Value<String>? searchKey,
    Value<String>? query,
    Value<int>? modifiedAt,
    Value<int>? rowid,
  }) {
    return RecentSearchesCompanion(
      profileId: profileId ?? this.profileId,
      searchKey: searchKey ?? this.searchKey,
      query: query ?? this.query,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (searchKey.present) {
      map['search_key'] = Variable<String>(searchKey.value);
    }
    if (query.present) {
      map['query'] = Variable<String>(query.value);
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
    return (StringBuffer('RecentSearchesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('searchKey: $searchKey, ')
          ..write('query: $query, ')
          ..write('modifiedAt: $modifiedAt, ')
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
  late final $PlaylistVideosTable playlistVideos = $PlaylistVideosTable(this);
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
  late final $WorksTable works = $WorksTable(this);
  late final $WorkMatchesTable workMatches = $WorkMatchesTable(this);
  late final $TitleSummariesTable titleSummaries = $TitleSummariesTable(this);
  late final $CachedTextsTable cachedTexts = $CachedTextsTable(this);
  late final $ImdbRatingsTable imdbRatings = $ImdbRatingsTable(this);
  late final $WatchProgressesTable watchProgresses = $WatchProgressesTable(
    this,
  );
  late final $MyListEntriesTable myListEntries = $MyListEntriesTable(this);
  late final $TitleChoicesTable titleChoices = $TitleChoicesTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $AgeRatingsTable ageRatings = $AgeRatingsTable(this);
  late final $SettingValuesTable settingValues = $SettingValuesTable(this);
  late final $RecentSearchesTable recentSearches = $RecentSearchesTable(this);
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
  late final Index playlistVideosSeries = Index(
    'playlist_videos_series',
    'CREATE INDEX playlist_videos_series ON playlist_videos (source, series_id)',
  );
  late final Index sortedChannelsByCountry = Index(
    'sorted_channels_by_country',
    'CREATE INDEX sorted_channels_by_country ON sorted_channels (source, country)',
  );
  late final Index pictureFilesByUse = Index(
    'picture_files_by_use',
    'CREATE INDEX picture_files_by_use ON picture_files (used_at)',
  );
  late final Index worksKey = Index(
    'works_key',
    'CREATE UNIQUE INDEX works_key ON works (source, kind, "key")',
  );
  late final Index worksAdded = Index(
    'works_added',
    'CREATE INDEX works_added ON works (source, kind, added_at)',
  );
  late final Index worksTitle = Index(
    'works_title',
    'CREATE INDEX works_title ON works (source, kind, title_key)',
  );
  late final Index worksPopular = Index(
    'works_popular',
    'CREATE INDEX works_popular ON works (source, kind, rank_popularity, added_at)',
  );
  late final Index worksRating = Index(
    'works_rating',
    'CREATE INDEX works_rating ON works (source, kind, rank_rating)',
  );
  late final Index worksReleased = Index(
    'works_released',
    'CREATE INDEX works_released ON works (source, kind, rank_released)',
  );
  late final Index worksPage = Index(
    'works_page',
    'CREATE INDEX works_page ON works (page) WHERE page IS NOT NULL',
  );
  late final Index workMatchesTitle = Index(
    'work_matches_title',
    'CREATE INDEX work_matches_title ON work_matches (kind, metadata_id) WHERE metadata_id IS NOT NULL',
  );
  late final Index watchProgressesByTime = Index(
    'watch_progresses_by_time',
    'CREATE INDEX watch_progresses_by_time ON watch_progresses (profile_id, source_id, modified_at)',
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
    playlistVideos,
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
    works,
    workMatches,
    titleSummaries,
    cachedTexts,
    imdbRatings,
    watchProgresses,
    myListEntries,
    titleChoices,
    profiles,
    ageRatings,
    settingValues,
    recentSearches,
    catalogItemsKey,
    catalogItemsCategory,
    catalogItemsAdded,
    playlistVideosSeries,
    sortedChannelsByCountry,
    pictureFilesByUse,
    worksKey,
    worksAdded,
    worksTitle,
    worksPopular,
    worksRating,
    worksReleased,
    worksPage,
    workMatchesTitle,
    watchProgressesByTime,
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
typedef $$PlaylistVideosTableCreateCompanionBuilder =
    PlaylistVideosCompanion Function({
      required int source,
      required CatalogKind kind,
      required int itemId,
      required int place,
      required String file,
      Value<int?> seriesId,
      Value<int?> season,
      Value<int?> number,
      Value<String?> title,
      Value<String?> picture,
    });
typedef $$PlaylistVideosTableUpdateCompanionBuilder =
    PlaylistVideosCompanion Function({
      Value<int> source,
      Value<CatalogKind> kind,
      Value<int> itemId,
      Value<int> place,
      Value<String> file,
      Value<int?> seriesId,
      Value<int?> season,
      Value<int?> number,
      Value<String?> title,
      Value<String?> picture,
    });

class $$PlaylistVideosTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $PlaylistVideosTable> {
  $$PlaylistVideosTableFilterComposer({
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

  ColumnFilters<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get season => $composableBuilder(
    column: $table.season,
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

  ColumnFilters<String> get picture => $composableBuilder(
    column: $table.picture,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlaylistVideosTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $PlaylistVideosTable> {
  $$PlaylistVideosTableOrderingComposer({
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

  ColumnOrderings<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get place => $composableBuilder(
    column: $table.place,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seriesId => $composableBuilder(
    column: $table.seriesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get season => $composableBuilder(
    column: $table.season,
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

  ColumnOrderings<String> get picture => $composableBuilder(
    column: $table.picture,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaylistVideosTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $PlaylistVideosTable> {
  $$PlaylistVideosTableAnnotationComposer({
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

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get place =>
      $composableBuilder(column: $table.place, builder: (column) => column);

  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);

  GeneratedColumn<int> get seriesId =>
      $composableBuilder(column: $table.seriesId, builder: (column) => column);

  GeneratedColumn<int> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get picture =>
      $composableBuilder(column: $table.picture, builder: (column) => column);
}

class $$PlaylistVideosTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $PlaylistVideosTable,
          PlaylistVideoRow,
          $$PlaylistVideosTableFilterComposer,
          $$PlaylistVideosTableOrderingComposer,
          $$PlaylistVideosTableAnnotationComposer,
          $$PlaylistVideosTableCreateCompanionBuilder,
          $$PlaylistVideosTableUpdateCompanionBuilder,
          (
            PlaylistVideoRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $PlaylistVideosTable,
              PlaylistVideoRow
            >,
          ),
          PlaylistVideoRow,
          PrefetchHooks Function()
        > {
  $$PlaylistVideosTableTableManager(
    _$ScreenOneDatabase db,
    $PlaylistVideosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistVideosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistVideosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistVideosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> source = const Value.absent(),
                Value<CatalogKind> kind = const Value.absent(),
                Value<int> itemId = const Value.absent(),
                Value<int> place = const Value.absent(),
                Value<String> file = const Value.absent(),
                Value<int?> seriesId = const Value.absent(),
                Value<int?> season = const Value.absent(),
                Value<int?> number = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> picture = const Value.absent(),
              }) => PlaylistVideosCompanion(
                source: source,
                kind: kind,
                itemId: itemId,
                place: place,
                file: file,
                seriesId: seriesId,
                season: season,
                number: number,
                title: title,
                picture: picture,
              ),
          createCompanionCallback:
              ({
                required int source,
                required CatalogKind kind,
                required int itemId,
                required int place,
                required String file,
                Value<int?> seriesId = const Value.absent(),
                Value<int?> season = const Value.absent(),
                Value<int?> number = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> picture = const Value.absent(),
              }) => PlaylistVideosCompanion.insert(
                source: source,
                kind: kind,
                itemId: itemId,
                place: place,
                file: file,
                seriesId: seriesId,
                season: season,
                number: number,
                title: title,
                picture: picture,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistVideosTable, PlaylistVideoRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $PlaylistVideosTable,
                    PlaylistVideoRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaylistVideosTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $PlaylistVideosTable,
      PlaylistVideoRow,
      $$PlaylistVideosTableFilterComposer,
      $$PlaylistVideosTableOrderingComposer,
      $$PlaylistVideosTableAnnotationComposer,
      $$PlaylistVideosTableCreateCompanionBuilder,
      $$PlaylistVideosTableUpdateCompanionBuilder,
      (
        PlaylistVideoRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $PlaylistVideosTable,
          PlaylistVideoRow
        >,
      ),
      PlaylistVideoRow,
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
      Value<int?> countryNumber,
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
      Value<int?> countryNumber,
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

  ColumnFilters<int> get countryNumber => $composableBuilder(
    column: $table.countryNumber,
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

  ColumnOrderings<int> get countryNumber => $composableBuilder(
    column: $table.countryNumber,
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

  GeneratedColumn<int> get countryNumber => $composableBuilder(
    column: $table.countryNumber,
    builder: (column) => column,
  );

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
                Value<int?> countryNumber = const Value.absent(),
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
                countryNumber: countryNumber,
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
                Value<int?> countryNumber = const Value.absent(),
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
                countryNumber: countryNumber,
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
      required String profileId,
      required String sourceId,
      required String channel,
      required String list,
      required int modifiedAt,
      Value<int> rowid,
    });
typedef $$RecentChannelsTableUpdateCompanionBuilder =
    RecentChannelsCompanion Function({
      Value<String> profileId,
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
  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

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
  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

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
  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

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
                Value<String> profileId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<String> list = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentChannelsCompanion(
                profileId: profileId,
                sourceId: sourceId,
                channel: channel,
                list: list,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String profileId,
                required String sourceId,
                required String channel,
                required String list,
                required int modifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecentChannelsCompanion.insert(
                profileId: profileId,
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
typedef $$WorksTableCreateCompanionBuilder = WorksCompanion Function({
  Value<int> id,
  required int source,
  required CatalogKind kind,
  required String key,
  required String title,
  required String titleKey,
  Value<int?> year,
  Value<int?> releasedAt,
  Value<String?> poster,
  Value<String?> backdrop,
  Value<int?> addedAt,
  required String languages,
  required String genres,
  Value<String?> plot,
  required String versions,
  Value<int?> rankPopularity,
  Value<int?> rankRating,
  Value<int?> rankReleased,
  Value<int?> page,
  Value<String?> alone,
});
typedef $$WorksTableUpdateCompanionBuilder = WorksCompanion Function({
  Value<int> id,
  Value<int> source,
  Value<CatalogKind> kind,
  Value<String> key,
  Value<String> title,
  Value<String> titleKey,
  Value<int?> year,
  Value<int?> releasedAt,
  Value<String?> poster,
  Value<String?> backdrop,
  Value<int?> addedAt,
  Value<String> languages,
  Value<String> genres,
  Value<String?> plot,
  Value<String> versions,
  Value<int?> rankPopularity,
  Value<int?> rankRating,
  Value<int?> rankReleased,
  Value<int?> page,
  Value<String?> alone,
});

class $$WorksTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $WorksTable> {
  $$WorksTableFilterComposer({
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

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poster => $composableBuilder(
    column: $table.poster,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backdrop => $composableBuilder(
    column: $table.backdrop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languages => $composableBuilder(
    column: $table.languages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plot => $composableBuilder(
    column: $table.plot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get versions => $composableBuilder(
    column: $table.versions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rankPopularity => $composableBuilder(
    column: $table.rankPopularity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rankRating => $composableBuilder(
    column: $table.rankRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rankReleased => $composableBuilder(
    column: $table.rankReleased,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alone => $composableBuilder(
    column: $table.alone,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorksTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $WorksTable> {
  $$WorksTableOrderingComposer({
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

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleKey => $composableBuilder(
    column: $table.titleKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poster => $composableBuilder(
    column: $table.poster,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backdrop => $composableBuilder(
    column: $table.backdrop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languages => $composableBuilder(
    column: $table.languages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plot => $composableBuilder(
    column: $table.plot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get versions => $composableBuilder(
    column: $table.versions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rankPopularity => $composableBuilder(
    column: $table.rankPopularity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rankRating => $composableBuilder(
    column: $table.rankRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rankReleased => $composableBuilder(
    column: $table.rankReleased,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alone => $composableBuilder(
    column: $table.alone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorksTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $WorksTable> {
  $$WorksTableAnnotationComposer({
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

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get titleKey =>
      $composableBuilder(column: $table.titleKey, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get poster =>
      $composableBuilder(column: $table.poster, builder: (column) => column);

  GeneratedColumn<String> get backdrop =>
      $composableBuilder(column: $table.backdrop, builder: (column) => column);

  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<String> get languages =>
      $composableBuilder(column: $table.languages, builder: (column) => column);

  GeneratedColumn<String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => column);

  GeneratedColumn<String> get plot =>
      $composableBuilder(column: $table.plot, builder: (column) => column);

  GeneratedColumn<String> get versions =>
      $composableBuilder(column: $table.versions, builder: (column) => column);

  GeneratedColumn<int> get rankPopularity => $composableBuilder(
    column: $table.rankPopularity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rankRating => $composableBuilder(
    column: $table.rankRating,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rankReleased => $composableBuilder(
    column: $table.rankReleased,
    builder: (column) => column,
  );

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get alone =>
      $composableBuilder(column: $table.alone, builder: (column) => column);
}

class $$WorksTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $WorksTable,
          WorkRow,
          $$WorksTableFilterComposer,
          $$WorksTableOrderingComposer,
          $$WorksTableAnnotationComposer,
          $$WorksTableCreateCompanionBuilder,
          $$WorksTableUpdateCompanionBuilder,
          (WorkRow, BaseReferences<_$ScreenOneDatabase, $WorksTable, WorkRow>),
          WorkRow,
          PrefetchHooks Function()
        > {
  $$WorksTableTableManager(_$ScreenOneDatabase db, $WorksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> source = const Value.absent(),
                Value<CatalogKind> kind = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> titleKey = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<int?> releasedAt = const Value.absent(),
                Value<String?> poster = const Value.absent(),
                Value<String?> backdrop = const Value.absent(),
                Value<int?> addedAt = const Value.absent(),
                Value<String> languages = const Value.absent(),
                Value<String> genres = const Value.absent(),
                Value<String?> plot = const Value.absent(),
                Value<String> versions = const Value.absent(),
                Value<int?> rankPopularity = const Value.absent(),
                Value<int?> rankRating = const Value.absent(),
                Value<int?> rankReleased = const Value.absent(),
                Value<int?> page = const Value.absent(),
                Value<String?> alone = const Value.absent(),
              }) => WorksCompanion(
                id: id,
                source: source,
                kind: kind,
                key: key,
                title: title,
                titleKey: titleKey,
                year: year,
                releasedAt: releasedAt,
                poster: poster,
                backdrop: backdrop,
                addedAt: addedAt,
                languages: languages,
                genres: genres,
                plot: plot,
                versions: versions,
                rankPopularity: rankPopularity,
                rankRating: rankRating,
                rankReleased: rankReleased,
                page: page,
                alone: alone,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int source,
                required CatalogKind kind,
                required String key,
                required String title,
                required String titleKey,
                Value<int?> year = const Value.absent(),
                Value<int?> releasedAt = const Value.absent(),
                Value<String?> poster = const Value.absent(),
                Value<String?> backdrop = const Value.absent(),
                Value<int?> addedAt = const Value.absent(),
                required String languages,
                required String genres,
                Value<String?> plot = const Value.absent(),
                required String versions,
                Value<int?> rankPopularity = const Value.absent(),
                Value<int?> rankRating = const Value.absent(),
                Value<int?> rankReleased = const Value.absent(),
                Value<int?> page = const Value.absent(),
                Value<String?> alone = const Value.absent(),
              }) => WorksCompanion.insert(
                id: id,
                source: source,
                kind: kind,
                key: key,
                title: title,
                titleKey: titleKey,
                year: year,
                releasedAt: releasedAt,
                poster: poster,
                backdrop: backdrop,
                addedAt: addedAt,
                languages: languages,
                genres: genres,
                plot: plot,
                versions: versions,
                rankPopularity: rankPopularity,
                rankRating: rankRating,
                rankReleased: rankReleased,
                page: page,
                alone: alone,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorksTable, WorkRow>(table),
                  BaseReferences<_$ScreenOneDatabase, $WorksTable, WorkRow>(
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

typedef $$WorksTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $WorksTable,
      WorkRow,
      $$WorksTableFilterComposer,
      $$WorksTableOrderingComposer,
      $$WorksTableAnnotationComposer,
      $$WorksTableCreateCompanionBuilder,
      $$WorksTableUpdateCompanionBuilder,
      (WorkRow, BaseReferences<_$ScreenOneDatabase, $WorksTable, WorkRow>),
      WorkRow,
      PrefetchHooks Function()
    >;
typedef $$WorkMatchesTableCreateCompanionBuilder =
    WorkMatchesCompanion Function({
      required String sourceId,
      required CatalogKind kind,
      required String work,
      Value<int?> metadataId,
      required MatchMethod method,
      required double confidence,
      required int matchedAt,
      Value<int> rowid,
    });
typedef $$WorkMatchesTableUpdateCompanionBuilder =
    WorkMatchesCompanion Function({
      Value<String> sourceId,
      Value<CatalogKind> kind,
      Value<String> work,
      Value<int?> metadataId,
      Value<MatchMethod> method,
      Value<double> confidence,
      Value<int> matchedAt,
      Value<int> rowid,
    });

class $$WorkMatchesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $WorkMatchesTable> {
  $$WorkMatchesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get work => $composableBuilder(
    column: $table.work,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metadataId => $composableBuilder(
    column: $table.metadataId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MatchMethod, MatchMethod, int> get method =>
      $composableBuilder(
        column: $table.method,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchedAt => $composableBuilder(
    column: $table.matchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkMatchesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $WorkMatchesTable> {
  $$WorkMatchesTableOrderingComposer({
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

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get work => $composableBuilder(
    column: $table.work,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metadataId => $composableBuilder(
    column: $table.metadataId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchedAt => $composableBuilder(
    column: $table.matchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkMatchesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $WorkMatchesTable> {
  $$WorkMatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get work =>
      $composableBuilder(column: $table.work, builder: (column) => column);

  GeneratedColumn<int> get metadataId => $composableBuilder(
    column: $table.metadataId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MatchMethod, int> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get matchedAt =>
      $composableBuilder(column: $table.matchedAt, builder: (column) => column);
}

class $$WorkMatchesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $WorkMatchesTable,
          WorkMatchRow,
          $$WorkMatchesTableFilterComposer,
          $$WorkMatchesTableOrderingComposer,
          $$WorkMatchesTableAnnotationComposer,
          $$WorkMatchesTableCreateCompanionBuilder,
          $$WorkMatchesTableUpdateCompanionBuilder,
          (
            WorkMatchRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $WorkMatchesTable,
              WorkMatchRow
            >,
          ),
          WorkMatchRow,
          PrefetchHooks Function()
        > {
  $$WorkMatchesTableTableManager(
    _$ScreenOneDatabase db,
    $WorkMatchesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkMatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkMatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkMatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<CatalogKind> kind = const Value.absent(),
                Value<String> work = const Value.absent(),
                Value<int?> metadataId = const Value.absent(),
                Value<MatchMethod> method = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<int> matchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkMatchesCompanion(
                sourceId: sourceId,
                kind: kind,
                work: work,
                metadataId: metadataId,
                method: method,
                confidence: confidence,
                matchedAt: matchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required CatalogKind kind,
                required String work,
                Value<int?> metadataId = const Value.absent(),
                required MatchMethod method,
                required double confidence,
                required int matchedAt,
                Value<int> rowid = const Value.absent(),
              }) => WorkMatchesCompanion.insert(
                sourceId: sourceId,
                kind: kind,
                work: work,
                metadataId: metadataId,
                method: method,
                confidence: confidence,
                matchedAt: matchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkMatchesTable, WorkMatchRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $WorkMatchesTable,
                    WorkMatchRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkMatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $WorkMatchesTable,
      WorkMatchRow,
      $$WorkMatchesTableFilterComposer,
      $$WorkMatchesTableOrderingComposer,
      $$WorkMatchesTableAnnotationComposer,
      $$WorkMatchesTableCreateCompanionBuilder,
      $$WorkMatchesTableUpdateCompanionBuilder,
      (
        WorkMatchRow,
        BaseReferences<_$ScreenOneDatabase, $WorkMatchesTable, WorkMatchRow>,
      ),
      WorkMatchRow,
      PrefetchHooks Function()
    >;
typedef $$TitleSummariesTableCreateCompanionBuilder =
    TitleSummariesCompanion Function({
      required CatalogKind kind,
      required int id,
      required String language,
      required String title,
      Value<String?> originalTitle,
      Value<String?> originalLanguage,
      Value<int?> releasedAt,
      Value<String?> overview,
      required String genres,
      Value<double?> voteAverage,
      required int voteCount,
      required double popularity,
      Value<String?> poster,
      Value<String?> backdrop,
      required int savedAt,
      Value<int> rowid,
    });
typedef $$TitleSummariesTableUpdateCompanionBuilder =
    TitleSummariesCompanion Function({
      Value<CatalogKind> kind,
      Value<int> id,
      Value<String> language,
      Value<String> title,
      Value<String?> originalTitle,
      Value<String?> originalLanguage,
      Value<int?> releasedAt,
      Value<String?> overview,
      Value<String> genres,
      Value<double?> voteAverage,
      Value<int> voteCount,
      Value<double> popularity,
      Value<String?> poster,
      Value<String?> backdrop,
      Value<int> savedAt,
      Value<int> rowid,
    });

class $$TitleSummariesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $TitleSummariesTable> {
  $$TitleSummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalTitle => $composableBuilder(
    column: $table.originalTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalLanguage => $composableBuilder(
    column: $table.originalLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get voteAverage => $composableBuilder(
    column: $table.voteAverage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get voteCount => $composableBuilder(
    column: $table.voteCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get popularity => $composableBuilder(
    column: $table.popularity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poster => $composableBuilder(
    column: $table.poster,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backdrop => $composableBuilder(
    column: $table.backdrop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TitleSummariesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $TitleSummariesTable> {
  $$TitleSummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalTitle => $composableBuilder(
    column: $table.originalTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalLanguage => $composableBuilder(
    column: $table.originalLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get voteAverage => $composableBuilder(
    column: $table.voteAverage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get voteCount => $composableBuilder(
    column: $table.voteCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get popularity => $composableBuilder(
    column: $table.popularity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poster => $composableBuilder(
    column: $table.poster,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backdrop => $composableBuilder(
    column: $table.backdrop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TitleSummariesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $TitleSummariesTable> {
  $$TitleSummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get originalTitle => $composableBuilder(
    column: $table.originalTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalLanguage => $composableBuilder(
    column: $table.originalLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get releasedAt => $composableBuilder(
    column: $table.releasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get overview =>
      $composableBuilder(column: $table.overview, builder: (column) => column);

  GeneratedColumn<String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => column);

  GeneratedColumn<double> get voteAverage => $composableBuilder(
    column: $table.voteAverage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get voteCount =>
      $composableBuilder(column: $table.voteCount, builder: (column) => column);

  GeneratedColumn<double> get popularity => $composableBuilder(
    column: $table.popularity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get poster =>
      $composableBuilder(column: $table.poster, builder: (column) => column);

  GeneratedColumn<String> get backdrop =>
      $composableBuilder(column: $table.backdrop, builder: (column) => column);

  GeneratedColumn<int> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$TitleSummariesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $TitleSummariesTable,
          TitleSummaryRow,
          $$TitleSummariesTableFilterComposer,
          $$TitleSummariesTableOrderingComposer,
          $$TitleSummariesTableAnnotationComposer,
          $$TitleSummariesTableCreateCompanionBuilder,
          $$TitleSummariesTableUpdateCompanionBuilder,
          (
            TitleSummaryRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $TitleSummariesTable,
              TitleSummaryRow
            >,
          ),
          TitleSummaryRow,
          PrefetchHooks Function()
        > {
  $$TitleSummariesTableTableManager(
    _$ScreenOneDatabase db,
    $TitleSummariesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TitleSummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TitleSummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TitleSummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<CatalogKind> kind = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> originalTitle = const Value.absent(),
                Value<String?> originalLanguage = const Value.absent(),
                Value<int?> releasedAt = const Value.absent(),
                Value<String?> overview = const Value.absent(),
                Value<String> genres = const Value.absent(),
                Value<double?> voteAverage = const Value.absent(),
                Value<int> voteCount = const Value.absent(),
                Value<double> popularity = const Value.absent(),
                Value<String?> poster = const Value.absent(),
                Value<String?> backdrop = const Value.absent(),
                Value<int> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TitleSummariesCompanion(
                kind: kind,
                id: id,
                language: language,
                title: title,
                originalTitle: originalTitle,
                originalLanguage: originalLanguage,
                releasedAt: releasedAt,
                overview: overview,
                genres: genres,
                voteAverage: voteAverage,
                voteCount: voteCount,
                popularity: popularity,
                poster: poster,
                backdrop: backdrop,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required CatalogKind kind,
                required int id,
                required String language,
                required String title,
                Value<String?> originalTitle = const Value.absent(),
                Value<String?> originalLanguage = const Value.absent(),
                Value<int?> releasedAt = const Value.absent(),
                Value<String?> overview = const Value.absent(),
                required String genres,
                Value<double?> voteAverage = const Value.absent(),
                required int voteCount,
                required double popularity,
                Value<String?> poster = const Value.absent(),
                Value<String?> backdrop = const Value.absent(),
                required int savedAt,
                Value<int> rowid = const Value.absent(),
              }) => TitleSummariesCompanion.insert(
                kind: kind,
                id: id,
                language: language,
                title: title,
                originalTitle: originalTitle,
                originalLanguage: originalLanguage,
                releasedAt: releasedAt,
                overview: overview,
                genres: genres,
                voteAverage: voteAverage,
                voteCount: voteCount,
                popularity: popularity,
                poster: poster,
                backdrop: backdrop,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TitleSummariesTable, TitleSummaryRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $TitleSummariesTable,
                    TitleSummaryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TitleSummariesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $TitleSummariesTable,
      TitleSummaryRow,
      $$TitleSummariesTableFilterComposer,
      $$TitleSummariesTableOrderingComposer,
      $$TitleSummariesTableAnnotationComposer,
      $$TitleSummariesTableCreateCompanionBuilder,
      $$TitleSummariesTableUpdateCompanionBuilder,
      (
        TitleSummaryRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $TitleSummariesTable,
          TitleSummaryRow
        >,
      ),
      TitleSummaryRow,
      PrefetchHooks Function()
    >;
typedef $$CachedTextsTableCreateCompanionBuilder =
    CachedTextsCompanion Function({
      required String key,
      required String body,
      required int savedAt,
      Value<int> rowid,
    });
typedef $$CachedTextsTableUpdateCompanionBuilder =
    CachedTextsCompanion Function({
      Value<String> key,
      Value<String> body,
      Value<int> savedAt,
      Value<int> rowid,
    });

class $$CachedTextsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $CachedTextsTable> {
  $$CachedTextsTableFilterComposer({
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

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedTextsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $CachedTextsTable> {
  $$CachedTextsTableOrderingComposer({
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

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedTextsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $CachedTextsTable> {
  $$CachedTextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$CachedTextsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $CachedTextsTable,
          CachedTextRow,
          $$CachedTextsTableFilterComposer,
          $$CachedTextsTableOrderingComposer,
          $$CachedTextsTableAnnotationComposer,
          $$CachedTextsTableCreateCompanionBuilder,
          $$CachedTextsTableUpdateCompanionBuilder,
          (
            CachedTextRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $CachedTextsTable,
              CachedTextRow
            >,
          ),
          CachedTextRow,
          PrefetchHooks Function()
        > {
  $$CachedTextsTableTableManager(
    _$ScreenOneDatabase db,
    $CachedTextsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedTextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedTextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedTextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedTextsCompanion(
                key: key,
                body: body,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String body,
                required int savedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedTextsCompanion.insert(
                key: key,
                body: body,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedTextsTable, CachedTextRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $CachedTextsTable,
                    CachedTextRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedTextsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $CachedTextsTable,
      CachedTextRow,
      $$CachedTextsTableFilterComposer,
      $$CachedTextsTableOrderingComposer,
      $$CachedTextsTableAnnotationComposer,
      $$CachedTextsTableCreateCompanionBuilder,
      $$CachedTextsTableUpdateCompanionBuilder,
      (
        CachedTextRow,
        BaseReferences<_$ScreenOneDatabase, $CachedTextsTable, CachedTextRow>,
      ),
      CachedTextRow,
      PrefetchHooks Function()
    >;
typedef $$ImdbRatingsTableCreateCompanionBuilder =
    ImdbRatingsCompanion Function({
      required CatalogKind kind,
      required int id,
      Value<int?> imdb,
      Value<double?> average,
      Value<int?> votes,
      required int checkedAt,
    });
typedef $$ImdbRatingsTableUpdateCompanionBuilder =
    ImdbRatingsCompanion Function({
      Value<CatalogKind> kind,
      Value<int> id,
      Value<int?> imdb,
      Value<double?> average,
      Value<int?> votes,
      Value<int> checkedAt,
    });

class $$ImdbRatingsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $ImdbRatingsTable> {
  $$ImdbRatingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get imdb => $composableBuilder(
    column: $table.imdb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get average => $composableBuilder(
    column: $table.average,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get votes => $composableBuilder(
    column: $table.votes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImdbRatingsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $ImdbRatingsTable> {
  $$ImdbRatingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get imdb => $composableBuilder(
    column: $table.imdb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get average => $composableBuilder(
    column: $table.average,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get votes => $composableBuilder(
    column: $table.votes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImdbRatingsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $ImdbRatingsTable> {
  $$ImdbRatingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get imdb =>
      $composableBuilder(column: $table.imdb, builder: (column) => column);

  GeneratedColumn<double> get average =>
      $composableBuilder(column: $table.average, builder: (column) => column);

  GeneratedColumn<int> get votes =>
      $composableBuilder(column: $table.votes, builder: (column) => column);

  GeneratedColumn<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);
}

class $$ImdbRatingsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $ImdbRatingsTable,
          ImdbRatingRow,
          $$ImdbRatingsTableFilterComposer,
          $$ImdbRatingsTableOrderingComposer,
          $$ImdbRatingsTableAnnotationComposer,
          $$ImdbRatingsTableCreateCompanionBuilder,
          $$ImdbRatingsTableUpdateCompanionBuilder,
          (
            ImdbRatingRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $ImdbRatingsTable,
              ImdbRatingRow
            >,
          ),
          ImdbRatingRow,
          PrefetchHooks Function()
        > {
  $$ImdbRatingsTableTableManager(
    _$ScreenOneDatabase db,
    $ImdbRatingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImdbRatingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImdbRatingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImdbRatingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<CatalogKind> kind = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<int?> imdb = const Value.absent(),
                Value<double?> average = const Value.absent(),
                Value<int?> votes = const Value.absent(),
                Value<int> checkedAt = const Value.absent(),
              }) => ImdbRatingsCompanion(
                kind: kind,
                id: id,
                imdb: imdb,
                average: average,
                votes: votes,
                checkedAt: checkedAt,
              ),
          createCompanionCallback:
              ({
                required CatalogKind kind,
                required int id,
                Value<int?> imdb = const Value.absent(),
                Value<double?> average = const Value.absent(),
                Value<int?> votes = const Value.absent(),
                required int checkedAt,
              }) => ImdbRatingsCompanion.insert(
                kind: kind,
                id: id,
                imdb: imdb,
                average: average,
                votes: votes,
                checkedAt: checkedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ImdbRatingsTable, ImdbRatingRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $ImdbRatingsTable,
                    ImdbRatingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImdbRatingsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $ImdbRatingsTable,
      ImdbRatingRow,
      $$ImdbRatingsTableFilterComposer,
      $$ImdbRatingsTableOrderingComposer,
      $$ImdbRatingsTableAnnotationComposer,
      $$ImdbRatingsTableCreateCompanionBuilder,
      $$ImdbRatingsTableUpdateCompanionBuilder,
      (
        ImdbRatingRow,
        BaseReferences<_$ScreenOneDatabase, $ImdbRatingsTable, ImdbRatingRow>,
      ),
      ImdbRatingRow,
      PrefetchHooks Function()
    >;
typedef $$WatchProgressesTableCreateCompanionBuilder =
    WatchProgressesCompanion Function({
      required String profileId,
      required String sourceId,
      required CatalogKind kind,
      required String work,
      required int season,
      required int episode,
      required int position,
      required int duration,
      required bool finished,
      required int modifiedAt,
      Value<int> rowid,
    });
typedef $$WatchProgressesTableUpdateCompanionBuilder =
    WatchProgressesCompanion Function({
      Value<String> profileId,
      Value<String> sourceId,
      Value<CatalogKind> kind,
      Value<String> work,
      Value<int> season,
      Value<int> episode,
      Value<int> position,
      Value<int> duration,
      Value<bool> finished,
      Value<int> modifiedAt,
      Value<int> rowid,
    });

class $$WatchProgressesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $WatchProgressesTable> {
  $$WatchProgressesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get work => $composableBuilder(
    column: $table.work,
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchProgressesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $WatchProgressesTable> {
  $$WatchProgressesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get work => $composableBuilder(
    column: $table.work,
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get finished => $composableBuilder(
    column: $table.finished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchProgressesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $WatchProgressesTable> {
  $$WatchProgressesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get work =>
      $composableBuilder(column: $table.work, builder: (column) => column);

  GeneratedColumn<int> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  GeneratedColumn<int> get episode =>
      $composableBuilder(column: $table.episode, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<bool> get finished =>
      $composableBuilder(column: $table.finished, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$WatchProgressesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $WatchProgressesTable,
          WatchProgressRow,
          $$WatchProgressesTableFilterComposer,
          $$WatchProgressesTableOrderingComposer,
          $$WatchProgressesTableAnnotationComposer,
          $$WatchProgressesTableCreateCompanionBuilder,
          $$WatchProgressesTableUpdateCompanionBuilder,
          (
            WatchProgressRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $WatchProgressesTable,
              WatchProgressRow
            >,
          ),
          WatchProgressRow,
          PrefetchHooks Function()
        > {
  $$WatchProgressesTableTableManager(
    _$ScreenOneDatabase db,
    $WatchProgressesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchProgressesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchProgressesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchProgressesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> profileId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<CatalogKind> kind = const Value.absent(),
                Value<String> work = const Value.absent(),
                Value<int> season = const Value.absent(),
                Value<int> episode = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> duration = const Value.absent(),
                Value<bool> finished = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchProgressesCompanion(
                profileId: profileId,
                sourceId: sourceId,
                kind: kind,
                work: work,
                season: season,
                episode: episode,
                position: position,
                duration: duration,
                finished: finished,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String profileId,
                required String sourceId,
                required CatalogKind kind,
                required String work,
                required int season,
                required int episode,
                required int position,
                required int duration,
                required bool finished,
                required int modifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => WatchProgressesCompanion.insert(
                profileId: profileId,
                sourceId: sourceId,
                kind: kind,
                work: work,
                season: season,
                episode: episode,
                position: position,
                duration: duration,
                finished: finished,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchProgressesTable, WatchProgressRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $WatchProgressesTable,
                    WatchProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchProgressesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $WatchProgressesTable,
      WatchProgressRow,
      $$WatchProgressesTableFilterComposer,
      $$WatchProgressesTableOrderingComposer,
      $$WatchProgressesTableAnnotationComposer,
      $$WatchProgressesTableCreateCompanionBuilder,
      $$WatchProgressesTableUpdateCompanionBuilder,
      (
        WatchProgressRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $WatchProgressesTable,
          WatchProgressRow
        >,
      ),
      WatchProgressRow,
      PrefetchHooks Function()
    >;
typedef $$MyListEntriesTableCreateCompanionBuilder =
    MyListEntriesCompanion Function({
      required String profileId,
      required String sourceId,
      required CatalogKind kind,
      required String work,
      required bool removed,
      required int modifiedAt,
      Value<int> rowid,
    });
typedef $$MyListEntriesTableUpdateCompanionBuilder =
    MyListEntriesCompanion Function({
      Value<String> profileId,
      Value<String> sourceId,
      Value<CatalogKind> kind,
      Value<String> work,
      Value<bool> removed,
      Value<int> modifiedAt,
      Value<int> rowid,
    });

class $$MyListEntriesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $MyListEntriesTable> {
  $$MyListEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get work => $composableBuilder(
    column: $table.work,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get removed => $composableBuilder(
    column: $table.removed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MyListEntriesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $MyListEntriesTable> {
  $$MyListEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get work => $composableBuilder(
    column: $table.work,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get removed => $composableBuilder(
    column: $table.removed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MyListEntriesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $MyListEntriesTable> {
  $$MyListEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get work =>
      $composableBuilder(column: $table.work, builder: (column) => column);

  GeneratedColumn<bool> get removed =>
      $composableBuilder(column: $table.removed, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$MyListEntriesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $MyListEntriesTable,
          MyListRow,
          $$MyListEntriesTableFilterComposer,
          $$MyListEntriesTableOrderingComposer,
          $$MyListEntriesTableAnnotationComposer,
          $$MyListEntriesTableCreateCompanionBuilder,
          $$MyListEntriesTableUpdateCompanionBuilder,
          (
            MyListRow,
            BaseReferences<_$ScreenOneDatabase, $MyListEntriesTable, MyListRow>,
          ),
          MyListRow,
          PrefetchHooks Function()
        > {
  $$MyListEntriesTableTableManager(
    _$ScreenOneDatabase db,
    $MyListEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MyListEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MyListEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MyListEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> profileId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<CatalogKind> kind = const Value.absent(),
                Value<String> work = const Value.absent(),
                Value<bool> removed = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MyListEntriesCompanion(
                profileId: profileId,
                sourceId: sourceId,
                kind: kind,
                work: work,
                removed: removed,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String profileId,
                required String sourceId,
                required CatalogKind kind,
                required String work,
                required bool removed,
                required int modifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => MyListEntriesCompanion.insert(
                profileId: profileId,
                sourceId: sourceId,
                kind: kind,
                work: work,
                removed: removed,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MyListEntriesTable, MyListRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $MyListEntriesTable,
                    MyListRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MyListEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $MyListEntriesTable,
      MyListRow,
      $$MyListEntriesTableFilterComposer,
      $$MyListEntriesTableOrderingComposer,
      $$MyListEntriesTableAnnotationComposer,
      $$MyListEntriesTableCreateCompanionBuilder,
      $$MyListEntriesTableUpdateCompanionBuilder,
      (
        MyListRow,
        BaseReferences<_$ScreenOneDatabase, $MyListEntriesTable, MyListRow>,
      ),
      MyListRow,
      PrefetchHooks Function()
    >;
typedef $$TitleChoicesTableCreateCompanionBuilder =
    TitleChoicesCompanion Function({
      required String profileId,
      required String sourceId,
      required CatalogKind kind,
      required String work,
      Value<int?> version,
      required int subtitleDelay,
      Value<String?> onlineLanguage,
      Value<int?> onlineSubtitle,
      required int modifiedAt,
      Value<int> rowid,
    });
typedef $$TitleChoicesTableUpdateCompanionBuilder =
    TitleChoicesCompanion Function({
      Value<String> profileId,
      Value<String> sourceId,
      Value<CatalogKind> kind,
      Value<String> work,
      Value<int?> version,
      Value<int> subtitleDelay,
      Value<String?> onlineLanguage,
      Value<int?> onlineSubtitle,
      Value<int> modifiedAt,
      Value<int> rowid,
    });

class $$TitleChoicesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $TitleChoicesTable> {
  $$TitleChoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get work => $composableBuilder(
    column: $table.work,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtitleDelay => $composableBuilder(
    column: $table.subtitleDelay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get onlineLanguage => $composableBuilder(
    column: $table.onlineLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get onlineSubtitle => $composableBuilder(
    column: $table.onlineSubtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TitleChoicesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $TitleChoicesTable> {
  $$TitleChoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get work => $composableBuilder(
    column: $table.work,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtitleDelay => $composableBuilder(
    column: $table.subtitleDelay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get onlineLanguage => $composableBuilder(
    column: $table.onlineLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get onlineSubtitle => $composableBuilder(
    column: $table.onlineSubtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TitleChoicesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $TitleChoicesTable> {
  $$TitleChoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get work =>
      $composableBuilder(column: $table.work, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get subtitleDelay => $composableBuilder(
    column: $table.subtitleDelay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get onlineLanguage => $composableBuilder(
    column: $table.onlineLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get onlineSubtitle => $composableBuilder(
    column: $table.onlineSubtitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$TitleChoicesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $TitleChoicesTable,
          TitleChoiceRow,
          $$TitleChoicesTableFilterComposer,
          $$TitleChoicesTableOrderingComposer,
          $$TitleChoicesTableAnnotationComposer,
          $$TitleChoicesTableCreateCompanionBuilder,
          $$TitleChoicesTableUpdateCompanionBuilder,
          (
            TitleChoiceRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $TitleChoicesTable,
              TitleChoiceRow
            >,
          ),
          TitleChoiceRow,
          PrefetchHooks Function()
        > {
  $$TitleChoicesTableTableManager(
    _$ScreenOneDatabase db,
    $TitleChoicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TitleChoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TitleChoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TitleChoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> profileId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<CatalogKind> kind = const Value.absent(),
                Value<String> work = const Value.absent(),
                Value<int?> version = const Value.absent(),
                Value<int> subtitleDelay = const Value.absent(),
                Value<String?> onlineLanguage = const Value.absent(),
                Value<int?> onlineSubtitle = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TitleChoicesCompanion(
                profileId: profileId,
                sourceId: sourceId,
                kind: kind,
                work: work,
                version: version,
                subtitleDelay: subtitleDelay,
                onlineLanguage: onlineLanguage,
                onlineSubtitle: onlineSubtitle,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String profileId,
                required String sourceId,
                required CatalogKind kind,
                required String work,
                Value<int?> version = const Value.absent(),
                required int subtitleDelay,
                Value<String?> onlineLanguage = const Value.absent(),
                Value<int?> onlineSubtitle = const Value.absent(),
                required int modifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => TitleChoicesCompanion.insert(
                profileId: profileId,
                sourceId: sourceId,
                kind: kind,
                work: work,
                version: version,
                subtitleDelay: subtitleDelay,
                onlineLanguage: onlineLanguage,
                onlineSubtitle: onlineSubtitle,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TitleChoicesTable, TitleChoiceRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $TitleChoicesTable,
                    TitleChoiceRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TitleChoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $TitleChoicesTable,
      TitleChoiceRow,
      $$TitleChoicesTableFilterComposer,
      $$TitleChoicesTableOrderingComposer,
      $$TitleChoicesTableAnnotationComposer,
      $$TitleChoicesTableCreateCompanionBuilder,
      $$TitleChoicesTableUpdateCompanionBuilder,
      (
        TitleChoiceRow,
        BaseReferences<_$ScreenOneDatabase, $TitleChoicesTable, TitleChoiceRow>,
      ),
      TitleChoiceRow,
      PrefetchHooks Function()
    >;
typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String id,
  required String name,
  required int color,
  required KidLimit kid,
  required int createdAt,
  required int modifiedAt,
  Value<int?> chosenAt,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> color,
  Value<KidLimit> kid,
  Value<int> createdAt,
  Value<int> modifiedAt,
  Value<int?> chosenAt,
  Value<int> rowid,
});

class $$ProfilesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<KidLimit, KidLimit, int> get kid =>
      $composableBuilder(
        column: $table.kid,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chosenAt => $composableBuilder(
    column: $table.chosenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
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

  ColumnOrderings<int> get kid => $composableBuilder(
    column: $table.kid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chosenAt => $composableBuilder(
    column: $table.chosenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<KidLimit, int> get kid =>
      $composableBuilder(column: $table.kid, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chosenAt =>
      $composableBuilder(column: $table.chosenAt, builder: (column) => column);
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $ProfilesTable,
          ProfileRow,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (
            ProfileRow,
            BaseReferences<_$ScreenOneDatabase, $ProfilesTable, ProfileRow>,
          ),
          ProfileRow,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$ScreenOneDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<KidLimit> kid = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int?> chosenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                name: name,
                color: color,
                kid: kid,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                chosenAt: chosenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int color,
                required KidLimit kid,
                required int createdAt,
                required int modifiedAt,
                Value<int?> chosenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                name: name,
                color: color,
                kid: kid,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                chosenAt: chosenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, ProfileRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $ProfilesTable,
                    ProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $ProfilesTable,
      ProfileRow,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (
        ProfileRow,
        BaseReferences<_$ScreenOneDatabase, $ProfilesTable, ProfileRow>,
      ),
      ProfileRow,
      PrefetchHooks Function()
    >;
typedef $$AgeRatingsTableCreateCompanionBuilder = AgeRatingsCompanion Function({
  required CatalogKind kind,
  required int id,
  required String country,
  Value<int?> age,
  required int checkedAt,
  Value<int> rowid,
});
typedef $$AgeRatingsTableUpdateCompanionBuilder = AgeRatingsCompanion Function({
  Value<CatalogKind> kind,
  Value<int> id,
  Value<String> country,
  Value<int?> age,
  Value<int> checkedAt,
  Value<int> rowid,
});

class $$AgeRatingsTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $AgeRatingsTable> {
  $$AgeRatingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<CatalogKind, CatalogKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AgeRatingsTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $AgeRatingsTable> {
  $$AgeRatingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AgeRatingsTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $AgeRatingsTable> {
  $$AgeRatingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<CatalogKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);
}

class $$AgeRatingsTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $AgeRatingsTable,
          AgeRatingRow,
          $$AgeRatingsTableFilterComposer,
          $$AgeRatingsTableOrderingComposer,
          $$AgeRatingsTableAnnotationComposer,
          $$AgeRatingsTableCreateCompanionBuilder,
          $$AgeRatingsTableUpdateCompanionBuilder,
          (
            AgeRatingRow,
            BaseReferences<_$ScreenOneDatabase, $AgeRatingsTable, AgeRatingRow>,
          ),
          AgeRatingRow,
          PrefetchHooks Function()
        > {
  $$AgeRatingsTableTableManager(_$ScreenOneDatabase db, $AgeRatingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AgeRatingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AgeRatingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AgeRatingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<CatalogKind> kind = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<int?> age = const Value.absent(),
                Value<int> checkedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AgeRatingsCompanion(
                kind: kind,
                id: id,
                country: country,
                age: age,
                checkedAt: checkedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required CatalogKind kind,
                required int id,
                required String country,
                Value<int?> age = const Value.absent(),
                required int checkedAt,
                Value<int> rowid = const Value.absent(),
              }) => AgeRatingsCompanion.insert(
                kind: kind,
                id: id,
                country: country,
                age: age,
                checkedAt: checkedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AgeRatingsTable, AgeRatingRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $AgeRatingsTable,
                    AgeRatingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AgeRatingsTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $AgeRatingsTable,
      AgeRatingRow,
      $$AgeRatingsTableFilterComposer,
      $$AgeRatingsTableOrderingComposer,
      $$AgeRatingsTableAnnotationComposer,
      $$AgeRatingsTableCreateCompanionBuilder,
      $$AgeRatingsTableUpdateCompanionBuilder,
      (
        AgeRatingRow,
        BaseReferences<_$ScreenOneDatabase, $AgeRatingsTable, AgeRatingRow>,
      ),
      AgeRatingRow,
      PrefetchHooks Function()
    >;
typedef $$SettingValuesTableCreateCompanionBuilder =
    SettingValuesCompanion Function({
      required String key,
      Value<String?> value,
      required int modifiedAt,
      Value<int> rowid,
    });
typedef $$SettingValuesTableUpdateCompanionBuilder =
    SettingValuesCompanion Function({
      Value<String> key,
      Value<String?> value,
      Value<int> modifiedAt,
      Value<int> rowid,
    });

class $$SettingValuesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $SettingValuesTable> {
  $$SettingValuesTableFilterComposer({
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

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingValuesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $SettingValuesTable> {
  $$SettingValuesTableOrderingComposer({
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

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingValuesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $SettingValuesTable> {
  $$SettingValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$SettingValuesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $SettingValuesTable,
          SettingValueRow,
          $$SettingValuesTableFilterComposer,
          $$SettingValuesTableOrderingComposer,
          $$SettingValuesTableAnnotationComposer,
          $$SettingValuesTableCreateCompanionBuilder,
          $$SettingValuesTableUpdateCompanionBuilder,
          (
            SettingValueRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $SettingValuesTable,
              SettingValueRow
            >,
          ),
          SettingValueRow,
          PrefetchHooks Function()
        > {
  $$SettingValuesTableTableManager(
    _$ScreenOneDatabase db,
    $SettingValuesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String?> value = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingValuesCompanion(
                key: key,
                value: value,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<String?> value = const Value.absent(),
                required int modifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => SettingValuesCompanion.insert(
                key: key,
                value: value,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingValuesTable, SettingValueRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $SettingValuesTable,
                    SettingValueRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $SettingValuesTable,
      SettingValueRow,
      $$SettingValuesTableFilterComposer,
      $$SettingValuesTableOrderingComposer,
      $$SettingValuesTableAnnotationComposer,
      $$SettingValuesTableCreateCompanionBuilder,
      $$SettingValuesTableUpdateCompanionBuilder,
      (
        SettingValueRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $SettingValuesTable,
          SettingValueRow
        >,
      ),
      SettingValueRow,
      PrefetchHooks Function()
    >;
typedef $$RecentSearchesTableCreateCompanionBuilder =
    RecentSearchesCompanion Function({
      required String profileId,
      required String searchKey,
      required String query,
      required int modifiedAt,
      Value<int> rowid,
    });
typedef $$RecentSearchesTableUpdateCompanionBuilder =
    RecentSearchesCompanion Function({
      Value<String> profileId,
      Value<String> searchKey,
      Value<String> query,
      Value<int> modifiedAt,
      Value<int> rowid,
    });

class $$RecentSearchesTableFilterComposer
    extends Composer<_$ScreenOneDatabase, $RecentSearchesTable> {
  $$RecentSearchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchKey => $composableBuilder(
    column: $table.searchKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentSearchesTableOrderingComposer
    extends Composer<_$ScreenOneDatabase, $RecentSearchesTable> {
  $$RecentSearchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchKey => $composableBuilder(
    column: $table.searchKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentSearchesTableAnnotationComposer
    extends Composer<_$ScreenOneDatabase, $RecentSearchesTable> {
  $$RecentSearchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get searchKey =>
      $composableBuilder(column: $table.searchKey, builder: (column) => column);

  GeneratedColumn<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );
}

class $$RecentSearchesTableTableManager
    extends
        RootTableManager<
          _$ScreenOneDatabase,
          $RecentSearchesTable,
          RecentSearchRow,
          $$RecentSearchesTableFilterComposer,
          $$RecentSearchesTableOrderingComposer,
          $$RecentSearchesTableAnnotationComposer,
          $$RecentSearchesTableCreateCompanionBuilder,
          $$RecentSearchesTableUpdateCompanionBuilder,
          (
            RecentSearchRow,
            BaseReferences<
              _$ScreenOneDatabase,
              $RecentSearchesTable,
              RecentSearchRow
            >,
          ),
          RecentSearchRow,
          PrefetchHooks Function()
        > {
  $$RecentSearchesTableTableManager(
    _$ScreenOneDatabase db,
    $RecentSearchesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentSearchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentSearchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentSearchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> profileId = const Value.absent(),
                Value<String> searchKey = const Value.absent(),
                Value<String> query = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentSearchesCompanion(
                profileId: profileId,
                searchKey: searchKey,
                query: query,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String profileId,
                required String searchKey,
                required String query,
                required int modifiedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecentSearchesCompanion.insert(
                profileId: profileId,
                searchKey: searchKey,
                query: query,
                modifiedAt: modifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentSearchesTable, RecentSearchRow>(table),
                  BaseReferences<
                    _$ScreenOneDatabase,
                    $RecentSearchesTable,
                    RecentSearchRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentSearchesTableProcessedTableManager =
    ProcessedTableManager<
      _$ScreenOneDatabase,
      $RecentSearchesTable,
      RecentSearchRow,
      $$RecentSearchesTableFilterComposer,
      $$RecentSearchesTableOrderingComposer,
      $$RecentSearchesTableAnnotationComposer,
      $$RecentSearchesTableCreateCompanionBuilder,
      $$RecentSearchesTableUpdateCompanionBuilder,
      (
        RecentSearchRow,
        BaseReferences<
          _$ScreenOneDatabase,
          $RecentSearchesTable,
          RecentSearchRow
        >,
      ),
      RecentSearchRow,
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
  $$PlaylistVideosTableTableManager get playlistVideos =>
      $$PlaylistVideosTableTableManager(_db, _db.playlistVideos);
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
  $$WorksTableTableManager get works =>
      $$WorksTableTableManager(_db, _db.works);
  $$WorkMatchesTableTableManager get workMatches =>
      $$WorkMatchesTableTableManager(_db, _db.workMatches);
  $$TitleSummariesTableTableManager get titleSummaries =>
      $$TitleSummariesTableTableManager(_db, _db.titleSummaries);
  $$CachedTextsTableTableManager get cachedTexts =>
      $$CachedTextsTableTableManager(_db, _db.cachedTexts);
  $$ImdbRatingsTableTableManager get imdbRatings =>
      $$ImdbRatingsTableTableManager(_db, _db.imdbRatings);
  $$WatchProgressesTableTableManager get watchProgresses =>
      $$WatchProgressesTableTableManager(_db, _db.watchProgresses);
  $$MyListEntriesTableTableManager get myListEntries =>
      $$MyListEntriesTableTableManager(_db, _db.myListEntries);
  $$TitleChoicesTableTableManager get titleChoices =>
      $$TitleChoicesTableTableManager(_db, _db.titleChoices);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$AgeRatingsTableTableManager get ageRatings =>
      $$AgeRatingsTableTableManager(_db, _db.ageRatings);
  $$SettingValuesTableTableManager get settingValues =>
      $$SettingValuesTableTableManager(_db, _db.settingValues);
  $$RecentSearchesTableTableManager get recentSearches =>
      $$RecentSearchesTableTableManager(_db, _db.recentSearches);
}
