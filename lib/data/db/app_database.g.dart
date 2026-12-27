// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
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
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _builtInMeta = const VerificationMeta(
    'builtIn',
  );
  @override
  late final GeneratedColumn<String> builtIn = GeneratedColumn<String>(
    'built_in',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Bucket, String> bucket =
      GeneratedColumn<String>(
        'bucket',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Bucket>($CategoriesTable.$converterbucket);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    id,
    name,
    builtIn,
    icon,
    bucket,
    sortOrder,
    archivedAt,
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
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
    }
    if (data.containsKey('built_in')) {
      context.handle(
        _builtInMeta,
        builtIn.isAcceptableOrUnknown(data['built_in']!, _builtInMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      builtIn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}built_in'],
      ),
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      bucket: $CategoriesTable.$converterbucket.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}bucket'],
        )!,
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Bucket, String, String> $converterbucket =
      const EnumNameConverter<Bucket>(Bucket.values);
  @override
  bool get isStrict => true;
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String id;

  /// Null for a built-in category that still uses its translated name.
  final String? name;

  /// Names the translation and the icon of a built-in category.
  final String? builtIn;

  /// Names the icon when it differs from the built-in one.
  final String? icon;
  final Bucket bucket;
  final int sortOrder;
  final int? archivedAt;
  const CategoryRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    this.name,
    this.builtIn,
    this.icon,
    required this.bucket,
    required this.sortOrder,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || builtIn != null) {
      map['built_in'] = Variable<String>(builtIn);
    }
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    {
      map['bucket'] = Variable<String>(
        $CategoriesTable.$converterbucket.toSql(bucket),
      );
    }
    map['sort_order'] = Variable<int>(sortOrder);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      builtIn: builtIn == null && nullToAbsent
          ? const Value.absent()
          : Value(builtIn),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      bucket: Value(bucket),
      sortOrder: Value(sortOrder),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      builtIn: serializer.fromJson<String?>(json['builtIn']),
      icon: serializer.fromJson<String?>(json['icon']),
      bucket: $CategoriesTable.$converterbucket.fromJson(
        serializer.fromJson<String>(json['bucket']),
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      archivedAt: serializer.fromJson<int?>(json['archivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String?>(name),
      'builtIn': serializer.toJson<String?>(builtIn),
      'icon': serializer.toJson<String?>(icon),
      'bucket': serializer.toJson<String>(
        $CategoriesTable.$converterbucket.toJson(bucket),
      ),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'archivedAt': serializer.toJson<int?>(archivedAt),
    };
  }

  CategoryRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? id,
    Value<String?> name = const Value.absent(),
    Value<String?> builtIn = const Value.absent(),
    Value<String?> icon = const Value.absent(),
    Bucket? bucket,
    int? sortOrder,
    Value<int?> archivedAt = const Value.absent(),
  }) => CategoryRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    name: name.present ? name.value : this.name,
    builtIn: builtIn.present ? builtIn.value : this.builtIn,
    icon: icon.present ? icon.value : this.icon,
    bucket: bucket ?? this.bucket,
    sortOrder: sortOrder ?? this.sortOrder,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      builtIn: data.builtIn.present ? data.builtIn.value : this.builtIn,
      icon: data.icon.present ? data.icon.value : this.icon,
      bucket: data.bucket.present ? data.bucket.value : this.bucket,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('builtIn: $builtIn, ')
          ..write('icon: $icon, ')
          ..write('bucket: $bucket, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    deletedAt,
    id,
    name,
    builtIn,
    icon,
    bucket,
    sortOrder,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.name == this.name &&
          other.builtIn == this.builtIn &&
          other.icon == this.icon &&
          other.bucket == this.bucket &&
          other.sortOrder == this.sortOrder &&
          other.archivedAt == this.archivedAt);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> id;
  final Value<String?> name;
  final Value<String?> builtIn;
  final Value<String?> icon;
  final Value<Bucket> bucket;
  final Value<int> sortOrder;
  final Value<int?> archivedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.builtIn = const Value.absent(),
    this.icon = const Value.absent(),
    this.bucket = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String id,
    this.name = const Value.absent(),
    this.builtIn = const Value.absent(),
    this.icon = const Value.absent(),
    required Bucket bucket,
    required int sortOrder,
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bucket = Value(bucket),
       sortOrder = Value(sortOrder);
  static Insertable<CategoryRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? builtIn,
    Expression<String>? icon,
    Expression<String>? bucket,
    Expression<int>? sortOrder,
    Expression<int>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (builtIn != null) 'built_in': builtIn,
      if (icon != null) 'icon': icon,
      if (bucket != null) 'bucket': bucket,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? id,
    Value<String?>? name,
    Value<String?>? builtIn,
    Value<String?>? icon,
    Value<Bucket>? bucket,
    Value<int>? sortOrder,
    Value<int?>? archivedAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      name: name ?? this.name,
      builtIn: builtIn ?? this.builtIn,
      icon: icon ?? this.icon,
      bucket: bucket ?? this.bucket,
      sortOrder: sortOrder ?? this.sortOrder,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (builtIn.present) {
      map['built_in'] = Variable<String>(builtIn.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (bucket.present) {
      map['bucket'] = Variable<String>(
        $CategoriesTable.$converterbucket.toSql(bucket.value),
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('builtIn: $builtIn, ')
          ..write('icon: $icon, ')
          ..write('bucket: $bucket, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetMonthsTable extends BudgetMonths
    with TableInfo<$BudgetMonthsTable, MonthRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetMonthsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> startDay =
      GeneratedColumn<String>(
        'start_day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($BudgetMonthsTable.$converterstartDay);
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> endDay =
      GeneratedColumn<String>(
        'end_day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($BudgetMonthsTable.$converterendDay);
  static const VerificationMeta _salaryOverrideMeta = const VerificationMeta(
    'salaryOverride',
  );
  @override
  late final GeneratedColumn<int> salaryOverride = GeneratedColumn<int>(
    'salary_override',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SalaryState, String> salaryState =
      GeneratedColumn<String>(
        'salary_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('expected'),
      ).withConverter<SalaryState>($BudgetMonthsTable.$convertersalaryState);
  static const VerificationMeta _salaryReceivedAtMeta = const VerificationMeta(
    'salaryReceivedAt',
  );
  @override
  late final GeneratedColumn<int> salaryReceivedAt = GeneratedColumn<int>(
    'salary_received_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSetUpMeta = const VerificationMeta(
    'isSetUp',
  );
  @override
  late final GeneratedColumn<bool> isSetUp = GeneratedColumn<bool>(
    'is_set_up',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_set_up" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _carryInMeta = const VerificationMeta(
    'carryIn',
  );
  @override
  late final GeneratedColumn<int> carryIn = GeneratedColumn<int>(
    'carry_in',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _carryDecidedOnMeta = const VerificationMeta(
    'carryDecidedOn',
  );
  @override
  late final GeneratedColumn<int> carryDecidedOn = GeneratedColumn<int>(
    'carry_decided_on',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    id,
    startDay,
    endDay,
    salaryOverride,
    salaryState,
    salaryReceivedAt,
    isSetUp,
    carryIn,
    carryDecidedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_months';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('salary_override')) {
      context.handle(
        _salaryOverrideMeta,
        salaryOverride.isAcceptableOrUnknown(
          data['salary_override']!,
          _salaryOverrideMeta,
        ),
      );
    }
    if (data.containsKey('salary_received_at')) {
      context.handle(
        _salaryReceivedAtMeta,
        salaryReceivedAt.isAcceptableOrUnknown(
          data['salary_received_at']!,
          _salaryReceivedAtMeta,
        ),
      );
    }
    if (data.containsKey('is_set_up')) {
      context.handle(
        _isSetUpMeta,
        isSetUp.isAcceptableOrUnknown(data['is_set_up']!, _isSetUpMeta),
      );
    }
    if (data.containsKey('carry_in')) {
      context.handle(
        _carryInMeta,
        carryIn.isAcceptableOrUnknown(data['carry_in']!, _carryInMeta),
      );
    }
    if (data.containsKey('carry_decided_on')) {
      context.handle(
        _carryDecidedOnMeta,
        carryDecidedOn.isAcceptableOrUnknown(
          data['carry_decided_on']!,
          _carryDecidedOnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MonthRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startDay: $BudgetMonthsTable.$converterstartDay.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_day'],
        )!,
      ),
      endDay: $BudgetMonthsTable.$converterendDay.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}end_day'],
        )!,
      ),
      salaryOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}salary_override'],
      ),
      salaryState: $BudgetMonthsTable.$convertersalaryState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}salary_state'],
        )!,
      ),
      salaryReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}salary_received_at'],
      ),
      isSetUp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_set_up'],
      )!,
      carryIn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carry_in'],
      )!,
      carryDecidedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carry_decided_on'],
      ),
    );
  }

  @override
  $BudgetMonthsTable createAlias(String alias) {
    return $BudgetMonthsTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterstartDay = const DayConverter();
  static TypeConverter<Day, String> $converterendDay = const DayConverter();
  static JsonTypeConverter2<SalaryState, String, String> $convertersalaryState =
      const EnumNameConverter<SalaryState>(SalaryState.values);
  @override
  bool get isStrict => true;
}

class MonthRow extends DataClass implements Insertable<MonthRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;

  /// `YYYY-MM` of the first day.
  final String id;
  final Day startDay;

  /// The first day of the next month, so not part of this one.
  final Day endDay;

  /// Set when the salary differs in this month only.
  final int? salaryOverride;
  final SalaryState salaryState;

  /// When the salary was marked as received, in UTC milliseconds.
  final int? salaryReceivedAt;

  /// Set once the user has copied last month's list or chosen to start empty.
  final bool isSetUp;

  /// Brought over from the month before. Negative after an overspend.
  final int carryIn;

  /// What the month before had left when the user decided about it. Null while
  /// undecided. A different figure now means that month was changed later.
  final int? carryDecidedOn;
  const MonthRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.startDay,
    required this.endDay,
    this.salaryOverride,
    required this.salaryState,
    this.salaryReceivedAt,
    required this.isSetUp,
    required this.carryIn,
    this.carryDecidedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    {
      map['start_day'] = Variable<String>(
        $BudgetMonthsTable.$converterstartDay.toSql(startDay),
      );
    }
    {
      map['end_day'] = Variable<String>(
        $BudgetMonthsTable.$converterendDay.toSql(endDay),
      );
    }
    if (!nullToAbsent || salaryOverride != null) {
      map['salary_override'] = Variable<int>(salaryOverride);
    }
    {
      map['salary_state'] = Variable<String>(
        $BudgetMonthsTable.$convertersalaryState.toSql(salaryState),
      );
    }
    if (!nullToAbsent || salaryReceivedAt != null) {
      map['salary_received_at'] = Variable<int>(salaryReceivedAt);
    }
    map['is_set_up'] = Variable<bool>(isSetUp);
    map['carry_in'] = Variable<int>(carryIn);
    if (!nullToAbsent || carryDecidedOn != null) {
      map['carry_decided_on'] = Variable<int>(carryDecidedOn);
    }
    return map;
  }

  BudgetMonthsCompanion toCompanion(bool nullToAbsent) {
    return BudgetMonthsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      startDay: Value(startDay),
      endDay: Value(endDay),
      salaryOverride: salaryOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(salaryOverride),
      salaryState: Value(salaryState),
      salaryReceivedAt: salaryReceivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(salaryReceivedAt),
      isSetUp: Value(isSetUp),
      carryIn: Value(carryIn),
      carryDecidedOn: carryDecidedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(carryDecidedOn),
    );
  }

  factory MonthRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      startDay: serializer.fromJson<Day>(json['startDay']),
      endDay: serializer.fromJson<Day>(json['endDay']),
      salaryOverride: serializer.fromJson<int?>(json['salaryOverride']),
      salaryState: $BudgetMonthsTable.$convertersalaryState.fromJson(
        serializer.fromJson<String>(json['salaryState']),
      ),
      salaryReceivedAt: serializer.fromJson<int?>(json['salaryReceivedAt']),
      isSetUp: serializer.fromJson<bool>(json['isSetUp']),
      carryIn: serializer.fromJson<int>(json['carryIn']),
      carryDecidedOn: serializer.fromJson<int?>(json['carryDecidedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'startDay': serializer.toJson<Day>(startDay),
      'endDay': serializer.toJson<Day>(endDay),
      'salaryOverride': serializer.toJson<int?>(salaryOverride),
      'salaryState': serializer.toJson<String>(
        $BudgetMonthsTable.$convertersalaryState.toJson(salaryState),
      ),
      'salaryReceivedAt': serializer.toJson<int?>(salaryReceivedAt),
      'isSetUp': serializer.toJson<bool>(isSetUp),
      'carryIn': serializer.toJson<int>(carryIn),
      'carryDecidedOn': serializer.toJson<int?>(carryDecidedOn),
    };
  }

  MonthRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? id,
    Day? startDay,
    Day? endDay,
    Value<int?> salaryOverride = const Value.absent(),
    SalaryState? salaryState,
    Value<int?> salaryReceivedAt = const Value.absent(),
    bool? isSetUp,
    int? carryIn,
    Value<int?> carryDecidedOn = const Value.absent(),
  }) => MonthRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    startDay: startDay ?? this.startDay,
    endDay: endDay ?? this.endDay,
    salaryOverride: salaryOverride.present
        ? salaryOverride.value
        : this.salaryOverride,
    salaryState: salaryState ?? this.salaryState,
    salaryReceivedAt: salaryReceivedAt.present
        ? salaryReceivedAt.value
        : this.salaryReceivedAt,
    isSetUp: isSetUp ?? this.isSetUp,
    carryIn: carryIn ?? this.carryIn,
    carryDecidedOn: carryDecidedOn.present
        ? carryDecidedOn.value
        : this.carryDecidedOn,
  );
  MonthRow copyWithCompanion(BudgetMonthsCompanion data) {
    return MonthRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      endDay: data.endDay.present ? data.endDay.value : this.endDay,
      salaryOverride: data.salaryOverride.present
          ? data.salaryOverride.value
          : this.salaryOverride,
      salaryState: data.salaryState.present
          ? data.salaryState.value
          : this.salaryState,
      salaryReceivedAt: data.salaryReceivedAt.present
          ? data.salaryReceivedAt.value
          : this.salaryReceivedAt,
      isSetUp: data.isSetUp.present ? data.isSetUp.value : this.isSetUp,
      carryIn: data.carryIn.present ? data.carryIn.value : this.carryIn,
      carryDecidedOn: data.carryDecidedOn.present
          ? data.carryDecidedOn.value
          : this.carryDecidedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('startDay: $startDay, ')
          ..write('endDay: $endDay, ')
          ..write('salaryOverride: $salaryOverride, ')
          ..write('salaryState: $salaryState, ')
          ..write('salaryReceivedAt: $salaryReceivedAt, ')
          ..write('isSetUp: $isSetUp, ')
          ..write('carryIn: $carryIn, ')
          ..write('carryDecidedOn: $carryDecidedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    deletedAt,
    id,
    startDay,
    endDay,
    salaryOverride,
    salaryState,
    salaryReceivedAt,
    isSetUp,
    carryIn,
    carryDecidedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.startDay == this.startDay &&
          other.endDay == this.endDay &&
          other.salaryOverride == this.salaryOverride &&
          other.salaryState == this.salaryState &&
          other.salaryReceivedAt == this.salaryReceivedAt &&
          other.isSetUp == this.isSetUp &&
          other.carryIn == this.carryIn &&
          other.carryDecidedOn == this.carryDecidedOn);
}

class BudgetMonthsCompanion extends UpdateCompanion<MonthRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> id;
  final Value<Day> startDay;
  final Value<Day> endDay;
  final Value<int?> salaryOverride;
  final Value<SalaryState> salaryState;
  final Value<int?> salaryReceivedAt;
  final Value<bool> isSetUp;
  final Value<int> carryIn;
  final Value<int?> carryDecidedOn;
  final Value<int> rowid;
  const BudgetMonthsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.startDay = const Value.absent(),
    this.endDay = const Value.absent(),
    this.salaryOverride = const Value.absent(),
    this.salaryState = const Value.absent(),
    this.salaryReceivedAt = const Value.absent(),
    this.isSetUp = const Value.absent(),
    this.carryIn = const Value.absent(),
    this.carryDecidedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetMonthsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String id,
    required Day startDay,
    required Day endDay,
    this.salaryOverride = const Value.absent(),
    this.salaryState = const Value.absent(),
    this.salaryReceivedAt = const Value.absent(),
    this.isSetUp = const Value.absent(),
    this.carryIn = const Value.absent(),
    this.carryDecidedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startDay = Value(startDay),
       endDay = Value(endDay);
  static Insertable<MonthRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? id,
    Expression<String>? startDay,
    Expression<String>? endDay,
    Expression<int>? salaryOverride,
    Expression<String>? salaryState,
    Expression<int>? salaryReceivedAt,
    Expression<bool>? isSetUp,
    Expression<int>? carryIn,
    Expression<int>? carryDecidedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (startDay != null) 'start_day': startDay,
      if (endDay != null) 'end_day': endDay,
      if (salaryOverride != null) 'salary_override': salaryOverride,
      if (salaryState != null) 'salary_state': salaryState,
      if (salaryReceivedAt != null) 'salary_received_at': salaryReceivedAt,
      if (isSetUp != null) 'is_set_up': isSetUp,
      if (carryIn != null) 'carry_in': carryIn,
      if (carryDecidedOn != null) 'carry_decided_on': carryDecidedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetMonthsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? id,
    Value<Day>? startDay,
    Value<Day>? endDay,
    Value<int?>? salaryOverride,
    Value<SalaryState>? salaryState,
    Value<int?>? salaryReceivedAt,
    Value<bool>? isSetUp,
    Value<int>? carryIn,
    Value<int?>? carryDecidedOn,
    Value<int>? rowid,
  }) {
    return BudgetMonthsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      startDay: startDay ?? this.startDay,
      endDay: endDay ?? this.endDay,
      salaryOverride: salaryOverride ?? this.salaryOverride,
      salaryState: salaryState ?? this.salaryState,
      salaryReceivedAt: salaryReceivedAt ?? this.salaryReceivedAt,
      isSetUp: isSetUp ?? this.isSetUp,
      carryIn: carryIn ?? this.carryIn,
      carryDecidedOn: carryDecidedOn ?? this.carryDecidedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<String>(
        $BudgetMonthsTable.$converterstartDay.toSql(startDay.value),
      );
    }
    if (endDay.present) {
      map['end_day'] = Variable<String>(
        $BudgetMonthsTable.$converterendDay.toSql(endDay.value),
      );
    }
    if (salaryOverride.present) {
      map['salary_override'] = Variable<int>(salaryOverride.value);
    }
    if (salaryState.present) {
      map['salary_state'] = Variable<String>(
        $BudgetMonthsTable.$convertersalaryState.toSql(salaryState.value),
      );
    }
    if (salaryReceivedAt.present) {
      map['salary_received_at'] = Variable<int>(salaryReceivedAt.value);
    }
    if (isSetUp.present) {
      map['is_set_up'] = Variable<bool>(isSetUp.value);
    }
    if (carryIn.present) {
      map['carry_in'] = Variable<int>(carryIn.value);
    }
    if (carryDecidedOn.present) {
      map['carry_decided_on'] = Variable<int>(carryDecidedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetMonthsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('startDay: $startDay, ')
          ..write('endDay: $endDay, ')
          ..write('salaryOverride: $salaryOverride, ')
          ..write('salaryState: $salaryState, ')
          ..write('salaryReceivedAt: $salaryReceivedAt, ')
          ..write('isSetUp: $isSetUp, ')
          ..write('carryIn: $carryIn, ')
          ..write('carryDecidedOn: $carryDecidedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SalaryRatesTable extends SalaryRates
    with TableInfo<$SalaryRatesTable, SalaryRateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalaryRatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fromMonthMeta = const VerificationMeta(
    'fromMonth',
  );
  @override
  late final GeneratedColumn<String> fromMonth = GeneratedColumn<String>(
    'from_month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    fromMonth,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'salary_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<SalaryRateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('from_month')) {
      context.handle(
        _fromMonthMeta,
        fromMonth.isAcceptableOrUnknown(data['from_month']!, _fromMonthMeta),
      );
    } else if (isInserting) {
      context.missing(_fromMonthMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromMonth};
  @override
  SalaryRateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SalaryRateRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      fromMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_month'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $SalaryRatesTable createAlias(String alias) {
    return $SalaryRatesTable(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
}

class SalaryRateRow extends DataClass implements Insertable<SalaryRateRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String fromMonth;
  final int amount;
  const SalaryRateRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.fromMonth,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['from_month'] = Variable<String>(fromMonth);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  SalaryRatesCompanion toCompanion(bool nullToAbsent) {
    return SalaryRatesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      fromMonth: Value(fromMonth),
      amount: Value(amount),
    );
  }

  factory SalaryRateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SalaryRateRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      fromMonth: serializer.fromJson<String>(json['fromMonth']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'fromMonth': serializer.toJson<String>(fromMonth),
      'amount': serializer.toJson<int>(amount),
    };
  }

  SalaryRateRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? fromMonth,
    int? amount,
  }) => SalaryRateRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    fromMonth: fromMonth ?? this.fromMonth,
    amount: amount ?? this.amount,
  );
  SalaryRateRow copyWithCompanion(SalaryRatesCompanion data) {
    return SalaryRateRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      fromMonth: data.fromMonth.present ? data.fromMonth.value : this.fromMonth,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SalaryRateRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('fromMonth: $fromMonth, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(createdAt, updatedAt, deletedAt, fromMonth, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SalaryRateRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.fromMonth == this.fromMonth &&
          other.amount == this.amount);
}

class SalaryRatesCompanion extends UpdateCompanion<SalaryRateRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> fromMonth;
  final Value<int> amount;
  final Value<int> rowid;
  const SalaryRatesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.fromMonth = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalaryRatesCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String fromMonth,
    required int amount,
    this.rowid = const Value.absent(),
  }) : fromMonth = Value(fromMonth),
       amount = Value(amount);
  static Insertable<SalaryRateRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? fromMonth,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (fromMonth != null) 'from_month': fromMonth,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalaryRatesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? fromMonth,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return SalaryRatesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      fromMonth: fromMonth ?? this.fromMonth,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (fromMonth.present) {
      map['from_month'] = Variable<String>(fromMonth.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalaryRatesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('fromMonth: $fromMonth, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FixedSeriesTable extends FixedSeries
    with TableInfo<$FixedSeriesTable, FixedSeriesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FixedSeriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    check: () => ComparableExpr(dueDay).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> lastDay =
      GeneratedColumn<String>(
        'last_day',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($FixedSeriesTable.$converterlastDayn);
  @override
  late final GeneratedColumnWithTypeConverter<BillReminder, String> reminder =
      GeneratedColumn<String>(
        'reminder',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('toPay'),
      ).withConverter<BillReminder>($FixedSeriesTable.$converterreminder);
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    id,
    dueDay,
    lastDay,
    reminder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fixed_series';
  @override
  VerificationContext validateIntegrity(
    Insertable<FixedSeriesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FixedSeriesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FixedSeriesRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      ),
      lastDay: $FixedSeriesTable.$converterlastDayn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}last_day'],
        ),
      ),
      reminder: $FixedSeriesTable.$converterreminder.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reminder'],
        )!,
      ),
    );
  }

  @override
  $FixedSeriesTable createAlias(String alias) {
    return $FixedSeriesTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterlastDay = const DayConverter();
  static TypeConverter<Day?, String?> $converterlastDayn =
      NullAwareTypeConverter.wrap($converterlastDay);
  static JsonTypeConverter2<BillReminder, String, String> $converterreminder =
      const EnumNameConverter<BillReminder>(BillReminder.values);
  @override
  bool get isStrict => true;
}

class FixedSeriesRow extends DataClass implements Insertable<FixedSeriesRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String id;

  /// 1 to 31. Kept as chosen, so the 31st returns after a short month.
  final int? dueDay;

  /// Nothing is due after this day, for loans that end. A date rather than a
  /// month, so that changing the start day cannot move it.
  final Day? lastDay;
  final BillReminder reminder;
  const FixedSeriesRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    this.dueDay,
    this.lastDay,
    required this.reminder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    if (!nullToAbsent || lastDay != null) {
      map['last_day'] = Variable<String>(
        $FixedSeriesTable.$converterlastDayn.toSql(lastDay),
      );
    }
    {
      map['reminder'] = Variable<String>(
        $FixedSeriesTable.$converterreminder.toSql(reminder),
      );
    }
    return map;
  }

  FixedSeriesCompanion toCompanion(bool nullToAbsent) {
    return FixedSeriesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      dueDay: dueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDay),
      lastDay: lastDay == null && nullToAbsent
          ? const Value.absent()
          : Value(lastDay),
      reminder: Value(reminder),
    );
  }

  factory FixedSeriesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FixedSeriesRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      lastDay: serializer.fromJson<Day?>(json['lastDay']),
      reminder: $FixedSeriesTable.$converterreminder.fromJson(
        serializer.fromJson<String>(json['reminder']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'dueDay': serializer.toJson<int?>(dueDay),
      'lastDay': serializer.toJson<Day?>(lastDay),
      'reminder': serializer.toJson<String>(
        $FixedSeriesTable.$converterreminder.toJson(reminder),
      ),
    };
  }

  FixedSeriesRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? id,
    Value<int?> dueDay = const Value.absent(),
    Value<Day?> lastDay = const Value.absent(),
    BillReminder? reminder,
  }) => FixedSeriesRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    lastDay: lastDay.present ? lastDay.value : this.lastDay,
    reminder: reminder ?? this.reminder,
  );
  FixedSeriesRow copyWithCompanion(FixedSeriesCompanion data) {
    return FixedSeriesRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      lastDay: data.lastDay.present ? data.lastDay.value : this.lastDay,
      reminder: data.reminder.present ? data.reminder.value : this.reminder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FixedSeriesRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('dueDay: $dueDay, ')
          ..write('lastDay: $lastDay, ')
          ..write('reminder: $reminder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    deletedAt,
    id,
    dueDay,
    lastDay,
    reminder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FixedSeriesRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.dueDay == this.dueDay &&
          other.lastDay == this.lastDay &&
          other.reminder == this.reminder);
}

class FixedSeriesCompanion extends UpdateCompanion<FixedSeriesRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> id;
  final Value<int?> dueDay;
  final Value<Day?> lastDay;
  final Value<BillReminder> reminder;
  final Value<int> rowid;
  const FixedSeriesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.lastDay = const Value.absent(),
    this.reminder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FixedSeriesCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String id,
    this.dueDay = const Value.absent(),
    this.lastDay = const Value.absent(),
    this.reminder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<FixedSeriesRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? id,
    Expression<int>? dueDay,
    Expression<String>? lastDay,
    Expression<String>? reminder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (dueDay != null) 'due_day': dueDay,
      if (lastDay != null) 'last_day': lastDay,
      if (reminder != null) 'reminder': reminder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FixedSeriesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? id,
    Value<int?>? dueDay,
    Value<Day?>? lastDay,
    Value<BillReminder>? reminder,
    Value<int>? rowid,
  }) {
    return FixedSeriesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      dueDay: dueDay ?? this.dueDay,
      lastDay: lastDay ?? this.lastDay,
      reminder: reminder ?? this.reminder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (lastDay.present) {
      map['last_day'] = Variable<String>(
        $FixedSeriesTable.$converterlastDayn.toSql(lastDay.value),
      );
    }
    if (reminder.present) {
      map['reminder'] = Variable<String>(
        $FixedSeriesTable.$converterreminder.toSql(reminder.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FixedSeriesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('dueDay: $dueDay, ')
          ..write('lastDay: $lastDay, ')
          ..write('reminder: $reminder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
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
  @override
  late final GeneratedColumnWithTypeConverter<GoalType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GoalType>($GoalsTable.$convertertype);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<int> target = GeneratedColumn<int>(
    'target',
    aliasedName,
    false,
    check: () => ComparableExpr(target).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingMeta = const VerificationMeta(
    'opening',
  );
  @override
  late final GeneratedColumn<int> opening = GeneratedColumn<int>(
    'opening',
    aliasedName,
    false,
    check: () => ComparableExpr(opening).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($GoalsTable.$converterdaten);
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlyMeta = const VerificationMeta(
    'monthly',
  );
  @override
  late final GeneratedColumn<int> monthly = GeneratedColumn<int>(
    'monthly',
    aliasedName,
    true,
    check: () => ComparableExpr(monthly).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repeatMonthsMeta = const VerificationMeta(
    'repeatMonths',
  );
  @override
  late final GeneratedColumn<int> repeatMonths = GeneratedColumn<int>(
    'repeat_months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GoalState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('active'),
      ).withConverter<GoalState>($GoalsTable.$converterstate);
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    id,
    name,
    type,
    target,
    opening,
    date,
    dueDay,
    monthly,
    rank,
    repeatMonths,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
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
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('opening')) {
      context.handle(
        _openingMeta,
        opening.isAcceptableOrUnknown(data['opening']!, _openingMeta),
      );
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    }
    if (data.containsKey('monthly')) {
      context.handle(
        _monthlyMeta,
        monthly.isAcceptableOrUnknown(data['monthly']!, _monthlyMeta),
      );
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('repeat_months')) {
      context.handle(
        _repeatMonthsMeta,
        repeatMonths.isAcceptableOrUnknown(
          data['repeat_months']!,
          _repeatMonthsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $GoalsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target'],
      )!,
      opening: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening'],
      )!,
      date: $GoalsTable.$converterdaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        ),
      ),
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      ),
      monthly: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly'],
      ),
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      repeatMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_months'],
      ),
      state: $GoalsTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GoalType, String, String> $convertertype =
      const EnumNameConverter<GoalType>(GoalType.values);
  static TypeConverter<Day, String> $converterdate = const DayConverter();
  static TypeConverter<Day?, String?> $converterdaten =
      NullAwareTypeConverter.wrap($converterdate);
  static JsonTypeConverter2<GoalState, String, String> $converterstate =
      const EnumNameConverter<GoalState>(GoalState.values);
  @override
  bool get isStrict => true;
}

class Goal extends DataClass implements Insertable<Goal> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String id;
  final String name;
  final GoalType type;
  final int target;

  /// Saved before the goal was made. It belongs to no month.
  final int opening;

  /// When the money is needed. A goal has a date, a monthly amount or neither.
  final Day? date;

  /// The day of the month [date] was first set to. A repeat due on the 31st
  /// must not stay on the 28th after February.
  final int? dueDay;
  final int? monthly;

  /// Most important first.
  final int rank;

  /// For costs that come again, such as insurance every 12 months.
  final int? repeatMonths;
  final GoalState state;
  const Goal({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.name,
    required this.type,
    required this.target,
    required this.opening,
    this.date,
    this.dueDay,
    this.monthly,
    required this.rank,
    this.repeatMonths,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<String>($GoalsTable.$convertertype.toSql(type));
    }
    map['target'] = Variable<int>(target);
    map['opening'] = Variable<int>(opening);
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<String>($GoalsTable.$converterdaten.toSql(date));
    }
    if (!nullToAbsent || dueDay != null) {
      map['due_day'] = Variable<int>(dueDay);
    }
    if (!nullToAbsent || monthly != null) {
      map['monthly'] = Variable<int>(monthly);
    }
    map['rank'] = Variable<int>(rank);
    if (!nullToAbsent || repeatMonths != null) {
      map['repeat_months'] = Variable<int>(repeatMonths);
    }
    {
      map['state'] = Variable<String>($GoalsTable.$converterstate.toSql(state));
    }
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      name: Value(name),
      type: Value(type),
      target: Value(target),
      opening: Value(opening),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      dueDay: dueDay == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDay),
      monthly: monthly == null && nullToAbsent
          ? const Value.absent()
          : Value(monthly),
      rank: Value(rank),
      repeatMonths: repeatMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatMonths),
      state: Value(state),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: $GoalsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      target: serializer.fromJson<int>(json['target']),
      opening: serializer.fromJson<int>(json['opening']),
      date: serializer.fromJson<Day?>(json['date']),
      dueDay: serializer.fromJson<int?>(json['dueDay']),
      monthly: serializer.fromJson<int?>(json['monthly']),
      rank: serializer.fromJson<int>(json['rank']),
      repeatMonths: serializer.fromJson<int?>(json['repeatMonths']),
      state: $GoalsTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(
        $GoalsTable.$convertertype.toJson(type),
      ),
      'target': serializer.toJson<int>(target),
      'opening': serializer.toJson<int>(opening),
      'date': serializer.toJson<Day?>(date),
      'dueDay': serializer.toJson<int?>(dueDay),
      'monthly': serializer.toJson<int?>(monthly),
      'rank': serializer.toJson<int>(rank),
      'repeatMonths': serializer.toJson<int?>(repeatMonths),
      'state': serializer.toJson<String>(
        $GoalsTable.$converterstate.toJson(state),
      ),
    };
  }

  Goal copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? id,
    String? name,
    GoalType? type,
    int? target,
    int? opening,
    Value<Day?> date = const Value.absent(),
    Value<int?> dueDay = const Value.absent(),
    Value<int?> monthly = const Value.absent(),
    int? rank,
    Value<int?> repeatMonths = const Value.absent(),
    GoalState? state,
  }) => Goal(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    target: target ?? this.target,
    opening: opening ?? this.opening,
    date: date.present ? date.value : this.date,
    dueDay: dueDay.present ? dueDay.value : this.dueDay,
    monthly: monthly.present ? monthly.value : this.monthly,
    rank: rank ?? this.rank,
    repeatMonths: repeatMonths.present ? repeatMonths.value : this.repeatMonths,
    state: state ?? this.state,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      target: data.target.present ? data.target.value : this.target,
      opening: data.opening.present ? data.opening.value : this.opening,
      date: data.date.present ? data.date.value : this.date,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      monthly: data.monthly.present ? data.monthly.value : this.monthly,
      rank: data.rank.present ? data.rank.value : this.rank,
      repeatMonths: data.repeatMonths.present
          ? data.repeatMonths.value
          : this.repeatMonths,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('target: $target, ')
          ..write('opening: $opening, ')
          ..write('date: $date, ')
          ..write('dueDay: $dueDay, ')
          ..write('monthly: $monthly, ')
          ..write('rank: $rank, ')
          ..write('repeatMonths: $repeatMonths, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    deletedAt,
    id,
    name,
    type,
    target,
    opening,
    date,
    dueDay,
    monthly,
    rank,
    repeatMonths,
    state,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.target == this.target &&
          other.opening == this.opening &&
          other.date == this.date &&
          other.dueDay == this.dueDay &&
          other.monthly == this.monthly &&
          other.rank == this.rank &&
          other.repeatMonths == this.repeatMonths &&
          other.state == this.state);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> id;
  final Value<String> name;
  final Value<GoalType> type;
  final Value<int> target;
  final Value<int> opening;
  final Value<Day?> date;
  final Value<int?> dueDay;
  final Value<int?> monthly;
  final Value<int> rank;
  final Value<int?> repeatMonths;
  final Value<GoalState> state;
  final Value<int> rowid;
  const GoalsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.target = const Value.absent(),
    this.opening = const Value.absent(),
    this.date = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.monthly = const Value.absent(),
    this.rank = const Value.absent(),
    this.repeatMonths = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String id,
    required String name,
    required GoalType type,
    required int target,
    this.opening = const Value.absent(),
    this.date = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.monthly = const Value.absent(),
    required int rank,
    this.repeatMonths = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type),
       target = Value(target),
       rank = Value(rank);
  static Insertable<Goal> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? target,
    Expression<int>? opening,
    Expression<String>? date,
    Expression<int>? dueDay,
    Expression<int>? monthly,
    Expression<int>? rank,
    Expression<int>? repeatMonths,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (target != null) 'target': target,
      if (opening != null) 'opening': opening,
      if (date != null) 'date': date,
      if (dueDay != null) 'due_day': dueDay,
      if (monthly != null) 'monthly': monthly,
      if (rank != null) 'rank': rank,
      if (repeatMonths != null) 'repeat_months': repeatMonths,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? id,
    Value<String>? name,
    Value<GoalType>? type,
    Value<int>? target,
    Value<int>? opening,
    Value<Day?>? date,
    Value<int?>? dueDay,
    Value<int?>? monthly,
    Value<int>? rank,
    Value<int?>? repeatMonths,
    Value<GoalState>? state,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      target: target ?? this.target,
      opening: opening ?? this.opening,
      date: date ?? this.date,
      dueDay: dueDay ?? this.dueDay,
      monthly: monthly ?? this.monthly,
      rank: rank ?? this.rank,
      repeatMonths: repeatMonths ?? this.repeatMonths,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $GoalsTable.$convertertype.toSql(type.value),
      );
    }
    if (target.present) {
      map['target'] = Variable<int>(target.value);
    }
    if (opening.present) {
      map['opening'] = Variable<int>(opening.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        $GoalsTable.$converterdaten.toSql(date.value),
      );
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (monthly.present) {
      map['monthly'] = Variable<int>(monthly.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (repeatMonths.present) {
      map['repeat_months'] = Variable<int>(repeatMonths.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $GoalsTable.$converterstate.toSql(state.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('target: $target, ')
          ..write('opening: $opening, ')
          ..write('date: $date, ')
          ..write('dueDay: $dueDay, ')
          ..write('monthly: $monthly, ')
          ..write('rank: $rank, ')
          ..write('repeatMonths: $repeatMonths, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FixedItemsTable extends FixedItems
    with TableInfo<$FixedItemsTable, FixedItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FixedItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthIdMeta = const VerificationMeta(
    'monthId',
  );
  @override
  late final GeneratedColumn<String> monthId = GeneratedColumn<String>(
    'month_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_months (id)',
    ),
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'series_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fixed_series (id)',
    ),
  );
  static const VerificationMeta _occurrenceMeta = const VerificationMeta(
    'occurrence',
  );
  @override
  late final GeneratedColumn<int> occurrence = GeneratedColumn<int>(
    'occurrence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _plannedMeta = const VerificationMeta(
    'planned',
  );
  @override
  late final GeneratedColumn<int> planned = GeneratedColumn<int>(
    'planned',
    aliasedName,
    false,
    check: () => ComparableExpr(planned).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualMeta = const VerificationMeta('actual');
  @override
  late final GeneratedColumn<int> actual = GeneratedColumn<int>(
    'actual',
    aliasedName,
    true,
    check: () => ComparableExpr(actual).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FixedStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('open'),
      ).withConverter<FixedStatus>($FixedItemsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> dueDate =
      GeneratedColumn<String>(
        'due_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($FixedItemsTable.$converterdueDaten);
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<int> paidAt = GeneratedColumn<int>(
    'paid_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id)',
    ),
  );
  static const VerificationMeta _fromGoalMeta = const VerificationMeta(
    'fromGoal',
  );
  @override
  late final GeneratedColumn<int> fromGoal = GeneratedColumn<int>(
    'from_goal',
    aliasedName,
    false,
    check: () => ComparableExpr(fromGoal).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    id,
    monthId,
    seriesId,
    occurrence,
    name,
    categoryId,
    planned,
    actual,
    status,
    dueDate,
    paidAt,
    goalId,
    fromGoal,
    batchId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fixed_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<FixedItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('month_id')) {
      context.handle(
        _monthIdMeta,
        monthId.isAcceptableOrUnknown(data['month_id']!, _monthIdMeta),
      );
    } else if (isInserting) {
      context.missing(_monthIdMeta);
    }
    if (data.containsKey('series_id')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['series_id']!, _seriesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesIdMeta);
    }
    if (data.containsKey('occurrence')) {
      context.handle(
        _occurrenceMeta,
        occurrence.isAcceptableOrUnknown(data['occurrence']!, _occurrenceMeta),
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
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('planned')) {
      context.handle(
        _plannedMeta,
        planned.isAcceptableOrUnknown(data['planned']!, _plannedMeta),
      );
    } else if (isInserting) {
      context.missing(_plannedMeta);
    }
    if (data.containsKey('actual')) {
      context.handle(
        _actualMeta,
        actual.isAcceptableOrUnknown(data['actual']!, _actualMeta),
      );
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    }
    if (data.containsKey('from_goal')) {
      context.handle(
        _fromGoalMeta,
        fromGoal.isAcceptableOrUnknown(data['from_goal']!, _fromGoalMeta),
      );
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {monthId, seriesId, occurrence},
  ];
  @override
  FixedItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FixedItemRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      monthId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_id'],
      )!,
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}series_id'],
      )!,
      occurrence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurrence'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      planned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned'],
      )!,
      actual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual'],
      ),
      status: $FixedItemsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      dueDate: $FixedItemsTable.$converterdueDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_date'],
        ),
      ),
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_at'],
      ),
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_id'],
      ),
      fromGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_goal'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      ),
    );
  }

  @override
  $FixedItemsTable createAlias(String alias) {
    return $FixedItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FixedStatus, String, String> $converterstatus =
      const EnumNameConverter<FixedStatus>(FixedStatus.values);
  static TypeConverter<Day, String> $converterdueDate = const DayConverter();
  static TypeConverter<Day?, String?> $converterdueDaten =
      NullAwareTypeConverter.wrap($converterdueDate);
  @override
  bool get isStrict => true;
}

class FixedItemRow extends DataClass implements Insertable<FixedItemRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String id;
  final String monthId;
  final String seriesId;

  /// A bill can fall twice in a long month.
  final int occurrence;
  final String name;
  final String categoryId;
  final int planned;
  final int? actual;
  final FixedStatus status;
  final Day? dueDate;

  /// When it was marked as paid, in UTC milliseconds.
  final int? paidAt;

  /// The goal that pays for it, and how much. That money left the month when
  /// it was set aside, so it is not taken out again.
  final String? goalId;
  final int fromGoal;

  /// The bulk copy that added it, so that the copy can be undone as one.
  final String? batchId;
  const FixedItemRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.monthId,
    required this.seriesId,
    required this.occurrence,
    required this.name,
    required this.categoryId,
    required this.planned,
    this.actual,
    required this.status,
    this.dueDate,
    this.paidAt,
    this.goalId,
    required this.fromGoal,
    this.batchId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    map['month_id'] = Variable<String>(monthId);
    map['series_id'] = Variable<String>(seriesId);
    map['occurrence'] = Variable<int>(occurrence);
    map['name'] = Variable<String>(name);
    map['category_id'] = Variable<String>(categoryId);
    map['planned'] = Variable<int>(planned);
    if (!nullToAbsent || actual != null) {
      map['actual'] = Variable<int>(actual);
    }
    {
      map['status'] = Variable<String>(
        $FixedItemsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(
        $FixedItemsTable.$converterdueDaten.toSql(dueDate),
      );
    }
    if (!nullToAbsent || paidAt != null) {
      map['paid_at'] = Variable<int>(paidAt);
    }
    if (!nullToAbsent || goalId != null) {
      map['goal_id'] = Variable<String>(goalId);
    }
    map['from_goal'] = Variable<int>(fromGoal);
    if (!nullToAbsent || batchId != null) {
      map['batch_id'] = Variable<String>(batchId);
    }
    return map;
  }

  FixedItemsCompanion toCompanion(bool nullToAbsent) {
    return FixedItemsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      monthId: Value(monthId),
      seriesId: Value(seriesId),
      occurrence: Value(occurrence),
      name: Value(name),
      categoryId: Value(categoryId),
      planned: Value(planned),
      actual: actual == null && nullToAbsent
          ? const Value.absent()
          : Value(actual),
      status: Value(status),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      paidAt: paidAt == null && nullToAbsent
          ? const Value.absent()
          : Value(paidAt),
      goalId: goalId == null && nullToAbsent
          ? const Value.absent()
          : Value(goalId),
      fromGoal: Value(fromGoal),
      batchId: batchId == null && nullToAbsent
          ? const Value.absent()
          : Value(batchId),
    );
  }

  factory FixedItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FixedItemRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      monthId: serializer.fromJson<String>(json['monthId']),
      seriesId: serializer.fromJson<String>(json['seriesId']),
      occurrence: serializer.fromJson<int>(json['occurrence']),
      name: serializer.fromJson<String>(json['name']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      planned: serializer.fromJson<int>(json['planned']),
      actual: serializer.fromJson<int?>(json['actual']),
      status: $FixedItemsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      dueDate: serializer.fromJson<Day?>(json['dueDate']),
      paidAt: serializer.fromJson<int?>(json['paidAt']),
      goalId: serializer.fromJson<String?>(json['goalId']),
      fromGoal: serializer.fromJson<int>(json['fromGoal']),
      batchId: serializer.fromJson<String?>(json['batchId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'monthId': serializer.toJson<String>(monthId),
      'seriesId': serializer.toJson<String>(seriesId),
      'occurrence': serializer.toJson<int>(occurrence),
      'name': serializer.toJson<String>(name),
      'categoryId': serializer.toJson<String>(categoryId),
      'planned': serializer.toJson<int>(planned),
      'actual': serializer.toJson<int?>(actual),
      'status': serializer.toJson<String>(
        $FixedItemsTable.$converterstatus.toJson(status),
      ),
      'dueDate': serializer.toJson<Day?>(dueDate),
      'paidAt': serializer.toJson<int?>(paidAt),
      'goalId': serializer.toJson<String?>(goalId),
      'fromGoal': serializer.toJson<int>(fromGoal),
      'batchId': serializer.toJson<String?>(batchId),
    };
  }

  FixedItemRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? id,
    String? monthId,
    String? seriesId,
    int? occurrence,
    String? name,
    String? categoryId,
    int? planned,
    Value<int?> actual = const Value.absent(),
    FixedStatus? status,
    Value<Day?> dueDate = const Value.absent(),
    Value<int?> paidAt = const Value.absent(),
    Value<String?> goalId = const Value.absent(),
    int? fromGoal,
    Value<String?> batchId = const Value.absent(),
  }) => FixedItemRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    monthId: monthId ?? this.monthId,
    seriesId: seriesId ?? this.seriesId,
    occurrence: occurrence ?? this.occurrence,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    planned: planned ?? this.planned,
    actual: actual.present ? actual.value : this.actual,
    status: status ?? this.status,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    paidAt: paidAt.present ? paidAt.value : this.paidAt,
    goalId: goalId.present ? goalId.value : this.goalId,
    fromGoal: fromGoal ?? this.fromGoal,
    batchId: batchId.present ? batchId.value : this.batchId,
  );
  FixedItemRow copyWithCompanion(FixedItemsCompanion data) {
    return FixedItemRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      monthId: data.monthId.present ? data.monthId.value : this.monthId,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      occurrence: data.occurrence.present
          ? data.occurrence.value
          : this.occurrence,
      name: data.name.present ? data.name.value : this.name,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      planned: data.planned.present ? data.planned.value : this.planned,
      actual: data.actual.present ? data.actual.value : this.actual,
      status: data.status.present ? data.status.value : this.status,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      fromGoal: data.fromGoal.present ? data.fromGoal.value : this.fromGoal,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FixedItemRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('monthId: $monthId, ')
          ..write('seriesId: $seriesId, ')
          ..write('occurrence: $occurrence, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('planned: $planned, ')
          ..write('actual: $actual, ')
          ..write('status: $status, ')
          ..write('dueDate: $dueDate, ')
          ..write('paidAt: $paidAt, ')
          ..write('goalId: $goalId, ')
          ..write('fromGoal: $fromGoal, ')
          ..write('batchId: $batchId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    deletedAt,
    id,
    monthId,
    seriesId,
    occurrence,
    name,
    categoryId,
    planned,
    actual,
    status,
    dueDate,
    paidAt,
    goalId,
    fromGoal,
    batchId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FixedItemRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.monthId == this.monthId &&
          other.seriesId == this.seriesId &&
          other.occurrence == this.occurrence &&
          other.name == this.name &&
          other.categoryId == this.categoryId &&
          other.planned == this.planned &&
          other.actual == this.actual &&
          other.status == this.status &&
          other.dueDate == this.dueDate &&
          other.paidAt == this.paidAt &&
          other.goalId == this.goalId &&
          other.fromGoal == this.fromGoal &&
          other.batchId == this.batchId);
}

class FixedItemsCompanion extends UpdateCompanion<FixedItemRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> id;
  final Value<String> monthId;
  final Value<String> seriesId;
  final Value<int> occurrence;
  final Value<String> name;
  final Value<String> categoryId;
  final Value<int> planned;
  final Value<int?> actual;
  final Value<FixedStatus> status;
  final Value<Day?> dueDate;
  final Value<int?> paidAt;
  final Value<String?> goalId;
  final Value<int> fromGoal;
  final Value<String?> batchId;
  final Value<int> rowid;
  const FixedItemsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.monthId = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.occurrence = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.planned = const Value.absent(),
    this.actual = const Value.absent(),
    this.status = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.goalId = const Value.absent(),
    this.fromGoal = const Value.absent(),
    this.batchId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FixedItemsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String id,
    required String monthId,
    required String seriesId,
    this.occurrence = const Value.absent(),
    required String name,
    required String categoryId,
    required int planned,
    this.actual = const Value.absent(),
    this.status = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.goalId = const Value.absent(),
    this.fromGoal = const Value.absent(),
    this.batchId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       monthId = Value(monthId),
       seriesId = Value(seriesId),
       name = Value(name),
       categoryId = Value(categoryId),
       planned = Value(planned);
  static Insertable<FixedItemRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? id,
    Expression<String>? monthId,
    Expression<String>? seriesId,
    Expression<int>? occurrence,
    Expression<String>? name,
    Expression<String>? categoryId,
    Expression<int>? planned,
    Expression<int>? actual,
    Expression<String>? status,
    Expression<String>? dueDate,
    Expression<int>? paidAt,
    Expression<String>? goalId,
    Expression<int>? fromGoal,
    Expression<String>? batchId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (monthId != null) 'month_id': monthId,
      if (seriesId != null) 'series_id': seriesId,
      if (occurrence != null) 'occurrence': occurrence,
      if (name != null) 'name': name,
      if (categoryId != null) 'category_id': categoryId,
      if (planned != null) 'planned': planned,
      if (actual != null) 'actual': actual,
      if (status != null) 'status': status,
      if (dueDate != null) 'due_date': dueDate,
      if (paidAt != null) 'paid_at': paidAt,
      if (goalId != null) 'goal_id': goalId,
      if (fromGoal != null) 'from_goal': fromGoal,
      if (batchId != null) 'batch_id': batchId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FixedItemsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? id,
    Value<String>? monthId,
    Value<String>? seriesId,
    Value<int>? occurrence,
    Value<String>? name,
    Value<String>? categoryId,
    Value<int>? planned,
    Value<int?>? actual,
    Value<FixedStatus>? status,
    Value<Day?>? dueDate,
    Value<int?>? paidAt,
    Value<String?>? goalId,
    Value<int>? fromGoal,
    Value<String?>? batchId,
    Value<int>? rowid,
  }) {
    return FixedItemsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      monthId: monthId ?? this.monthId,
      seriesId: seriesId ?? this.seriesId,
      occurrence: occurrence ?? this.occurrence,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      planned: planned ?? this.planned,
      actual: actual ?? this.actual,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      paidAt: paidAt ?? this.paidAt,
      goalId: goalId ?? this.goalId,
      fromGoal: fromGoal ?? this.fromGoal,
      batchId: batchId ?? this.batchId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (monthId.present) {
      map['month_id'] = Variable<String>(monthId.value);
    }
    if (seriesId.present) {
      map['series_id'] = Variable<String>(seriesId.value);
    }
    if (occurrence.present) {
      map['occurrence'] = Variable<int>(occurrence.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (planned.present) {
      map['planned'] = Variable<int>(planned.value);
    }
    if (actual.present) {
      map['actual'] = Variable<int>(actual.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $FixedItemsTable.$converterstatus.toSql(status.value),
      );
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(
        $FixedItemsTable.$converterdueDaten.toSql(dueDate.value),
      );
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<int>(paidAt.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (fromGoal.present) {
      map['from_goal'] = Variable<int>(fromGoal.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FixedItemsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('monthId: $monthId, ')
          ..write('seriesId: $seriesId, ')
          ..write('occurrence: $occurrence, ')
          ..write('name: $name, ')
          ..write('categoryId: $categoryId, ')
          ..write('planned: $planned, ')
          ..write('actual: $actual, ')
          ..write('status: $status, ')
          ..write('dueDate: $dueDate, ')
          ..write('paidAt: $paidAt, ')
          ..write('goalId: $goalId, ')
          ..write('fromGoal: $fromGoal, ')
          ..write('batchId: $batchId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, EntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthIdMeta = const VerificationMeta(
    'monthId',
  );
  @override
  late final GeneratedColumn<String> monthId = GeneratedColumn<String>(
    'month_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_months (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryKind>($EntriesTable.$converterkind);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($EntriesTable.$converterday);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _refersToMeta = const VerificationMeta(
    'refersTo',
  );
  @override
  late final GeneratedColumn<String> refersTo = GeneratedColumn<String>(
    'refers_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES entries (id)',
    ),
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id)',
    ),
  );
  static const VerificationMeta _fromGoalMeta = const VerificationMeta(
    'fromGoal',
  );
  @override
  late final GeneratedColumn<int> fromGoal = GeneratedColumn<int>(
    'from_goal',
    aliasedName,
    false,
    check: () => ComparableExpr(fromGoal).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    id,
    monthId,
    kind,
    amount,
    day,
    categoryId,
    note,
    refersTo,
    goalId,
    fromGoal,
    batchId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('month_id')) {
      context.handle(
        _monthIdMeta,
        monthId.isAcceptableOrUnknown(data['month_id']!, _monthIdMeta),
      );
    } else if (isInserting) {
      context.missing(_monthIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('refers_to')) {
      context.handle(
        _refersToMeta,
        refersTo.isAcceptableOrUnknown(data['refers_to']!, _refersToMeta),
      );
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    }
    if (data.containsKey('from_goal')) {
      context.handle(
        _fromGoalMeta,
        fromGoal.isAcceptableOrUnknown(data['from_goal']!, _fromGoalMeta),
      );
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      monthId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_id'],
      )!,
      kind: $EntriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      day: $EntriesTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      refersTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refers_to'],
      ),
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_id'],
      ),
      fromGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_goal'],
      )!,
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      ),
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntryKind, String, String> $converterkind =
      const EnumNameConverter<EntryKind>(EntryKind.values);
  static TypeConverter<Day, String> $converterday = const DayConverter();
  @override
  bool get isStrict => true;
}

class EntryRow extends DataClass implements Insertable<EntryRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String id;
  final String monthId;
  final EntryKind kind;
  final int amount;
  final Day day;
  final String? categoryId;
  final String note;

  /// For money back, the expense it belongs to.
  final String? refersTo;

  /// The goal that paid for it, and how much. For money back, the part that
  /// returns to the goal.
  final String? goalId;
  final int fromGoal;

  /// The import that added it, so that the import can be undone as one.
  final String? batchId;
  const EntryRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.monthId,
    required this.kind,
    required this.amount,
    required this.day,
    this.categoryId,
    required this.note,
    this.refersTo,
    this.goalId,
    required this.fromGoal,
    this.batchId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    map['month_id'] = Variable<String>(monthId);
    {
      map['kind'] = Variable<String>($EntriesTable.$converterkind.toSql(kind));
    }
    map['amount'] = Variable<int>(amount);
    {
      map['day'] = Variable<String>($EntriesTable.$converterday.toSql(day));
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || refersTo != null) {
      map['refers_to'] = Variable<String>(refersTo);
    }
    if (!nullToAbsent || goalId != null) {
      map['goal_id'] = Variable<String>(goalId);
    }
    map['from_goal'] = Variable<int>(fromGoal);
    if (!nullToAbsent || batchId != null) {
      map['batch_id'] = Variable<String>(batchId);
    }
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      monthId: Value(monthId),
      kind: Value(kind),
      amount: Value(amount),
      day: Value(day),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      note: Value(note),
      refersTo: refersTo == null && nullToAbsent
          ? const Value.absent()
          : Value(refersTo),
      goalId: goalId == null && nullToAbsent
          ? const Value.absent()
          : Value(goalId),
      fromGoal: Value(fromGoal),
      batchId: batchId == null && nullToAbsent
          ? const Value.absent()
          : Value(batchId),
    );
  }

  factory EntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      monthId: serializer.fromJson<String>(json['monthId']),
      kind: $EntriesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      amount: serializer.fromJson<int>(json['amount']),
      day: serializer.fromJson<Day>(json['day']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      note: serializer.fromJson<String>(json['note']),
      refersTo: serializer.fromJson<String?>(json['refersTo']),
      goalId: serializer.fromJson<String?>(json['goalId']),
      fromGoal: serializer.fromJson<int>(json['fromGoal']),
      batchId: serializer.fromJson<String?>(json['batchId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'monthId': serializer.toJson<String>(monthId),
      'kind': serializer.toJson<String>(
        $EntriesTable.$converterkind.toJson(kind),
      ),
      'amount': serializer.toJson<int>(amount),
      'day': serializer.toJson<Day>(day),
      'categoryId': serializer.toJson<String?>(categoryId),
      'note': serializer.toJson<String>(note),
      'refersTo': serializer.toJson<String?>(refersTo),
      'goalId': serializer.toJson<String?>(goalId),
      'fromGoal': serializer.toJson<int>(fromGoal),
      'batchId': serializer.toJson<String?>(batchId),
    };
  }

  EntryRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? id,
    String? monthId,
    EntryKind? kind,
    int? amount,
    Day? day,
    Value<String?> categoryId = const Value.absent(),
    String? note,
    Value<String?> refersTo = const Value.absent(),
    Value<String?> goalId = const Value.absent(),
    int? fromGoal,
    Value<String?> batchId = const Value.absent(),
  }) => EntryRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    monthId: monthId ?? this.monthId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    day: day ?? this.day,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    note: note ?? this.note,
    refersTo: refersTo.present ? refersTo.value : this.refersTo,
    goalId: goalId.present ? goalId.value : this.goalId,
    fromGoal: fromGoal ?? this.fromGoal,
    batchId: batchId.present ? batchId.value : this.batchId,
  );
  EntryRow copyWithCompanion(EntriesCompanion data) {
    return EntryRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      monthId: data.monthId.present ? data.monthId.value : this.monthId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      day: data.day.present ? data.day.value : this.day,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      note: data.note.present ? data.note.value : this.note,
      refersTo: data.refersTo.present ? data.refersTo.value : this.refersTo,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      fromGoal: data.fromGoal.present ? data.fromGoal.value : this.fromGoal,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('monthId: $monthId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('day: $day, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('refersTo: $refersTo, ')
          ..write('goalId: $goalId, ')
          ..write('fromGoal: $fromGoal, ')
          ..write('batchId: $batchId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    deletedAt,
    id,
    monthId,
    kind,
    amount,
    day,
    categoryId,
    note,
    refersTo,
    goalId,
    fromGoal,
    batchId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.monthId == this.monthId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.day == this.day &&
          other.categoryId == this.categoryId &&
          other.note == this.note &&
          other.refersTo == this.refersTo &&
          other.goalId == this.goalId &&
          other.fromGoal == this.fromGoal &&
          other.batchId == this.batchId);
}

class EntriesCompanion extends UpdateCompanion<EntryRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> id;
  final Value<String> monthId;
  final Value<EntryKind> kind;
  final Value<int> amount;
  final Value<Day> day;
  final Value<String?> categoryId;
  final Value<String> note;
  final Value<String?> refersTo;
  final Value<String?> goalId;
  final Value<int> fromGoal;
  final Value<String?> batchId;
  final Value<int> rowid;
  const EntriesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.monthId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.day = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.note = const Value.absent(),
    this.refersTo = const Value.absent(),
    this.goalId = const Value.absent(),
    this.fromGoal = const Value.absent(),
    this.batchId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntriesCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String id,
    required String monthId,
    required EntryKind kind,
    required int amount,
    required Day day,
    this.categoryId = const Value.absent(),
    this.note = const Value.absent(),
    this.refersTo = const Value.absent(),
    this.goalId = const Value.absent(),
    this.fromGoal = const Value.absent(),
    this.batchId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       monthId = Value(monthId),
       kind = Value(kind),
       amount = Value(amount),
       day = Value(day);
  static Insertable<EntryRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? id,
    Expression<String>? monthId,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<String>? day,
    Expression<String>? categoryId,
    Expression<String>? note,
    Expression<String>? refersTo,
    Expression<String>? goalId,
    Expression<int>? fromGoal,
    Expression<String>? batchId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (monthId != null) 'month_id': monthId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (day != null) 'day': day,
      if (categoryId != null) 'category_id': categoryId,
      if (note != null) 'note': note,
      if (refersTo != null) 'refers_to': refersTo,
      if (goalId != null) 'goal_id': goalId,
      if (fromGoal != null) 'from_goal': fromGoal,
      if (batchId != null) 'batch_id': batchId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntriesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? id,
    Value<String>? monthId,
    Value<EntryKind>? kind,
    Value<int>? amount,
    Value<Day>? day,
    Value<String?>? categoryId,
    Value<String>? note,
    Value<String?>? refersTo,
    Value<String?>? goalId,
    Value<int>? fromGoal,
    Value<String?>? batchId,
    Value<int>? rowid,
  }) {
    return EntriesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      monthId: monthId ?? this.monthId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      day: day ?? this.day,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      refersTo: refersTo ?? this.refersTo,
      goalId: goalId ?? this.goalId,
      fromGoal: fromGoal ?? this.fromGoal,
      batchId: batchId ?? this.batchId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (monthId.present) {
      map['month_id'] = Variable<String>(monthId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $EntriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $EntriesTable.$converterday.toSql(day.value),
      );
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (refersTo.present) {
      map['refers_to'] = Variable<String>(refersTo.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (fromGoal.present) {
      map['from_goal'] = Variable<int>(fromGoal.value);
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('monthId: $monthId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('day: $day, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('refersTo: $refersTo, ')
          ..write('goalId: $goalId, ')
          ..write('fromGoal: $fromGoal, ')
          ..write('batchId: $batchId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BalanceChecksTable extends BalanceChecks
    with TableInfo<$BalanceChecksTable, BalanceCheckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BalanceChecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthIdMeta = const VerificationMeta(
    'monthId',
  );
  @override
  late final GeneratedColumn<String> monthId = GeneratedColumn<String>(
    'month_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_months (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($BalanceChecksTable.$converterday);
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
  static const VerificationMeta _inHandMeta = const VerificationMeta('inHand');
  @override
  late final GeneratedColumn<int> inHand = GeneratedColumn<int>(
    'in_hand',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    id,
    monthId,
    day,
    checkedAt,
    inHand,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'balance_checks';
  @override
  VerificationContext validateIntegrity(
    Insertable<BalanceCheckRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('month_id')) {
      context.handle(
        _monthIdMeta,
        monthId.isAcceptableOrUnknown(data['month_id']!, _monthIdMeta),
      );
    } else if (isInserting) {
      context.missing(_monthIdMeta);
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    if (data.containsKey('in_hand')) {
      context.handle(
        _inHandMeta,
        inHand.isAcceptableOrUnknown(data['in_hand']!, _inHandMeta),
      );
    } else if (isInserting) {
      context.missing(_inHandMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BalanceCheckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BalanceCheckRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      monthId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_id'],
      )!,
      day: $BalanceChecksTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_at'],
      )!,
      inHand: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}in_hand'],
      )!,
    );
  }

  @override
  $BalanceChecksTable createAlias(String alias) {
    return $BalanceChecksTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterday = const DayConverter();
  @override
  bool get isStrict => true;
}

class BalanceCheckRow extends DataClass implements Insertable<BalanceCheckRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String id;
  final String monthId;
  final Day day;
  final int checkedAt;
  final int inHand;
  const BalanceCheckRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.monthId,
    required this.day,
    required this.checkedAt,
    required this.inHand,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    map['month_id'] = Variable<String>(monthId);
    {
      map['day'] = Variable<String>(
        $BalanceChecksTable.$converterday.toSql(day),
      );
    }
    map['checked_at'] = Variable<int>(checkedAt);
    map['in_hand'] = Variable<int>(inHand);
    return map;
  }

  BalanceChecksCompanion toCompanion(bool nullToAbsent) {
    return BalanceChecksCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      monthId: Value(monthId),
      day: Value(day),
      checkedAt: Value(checkedAt),
      inHand: Value(inHand),
    );
  }

  factory BalanceCheckRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BalanceCheckRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      monthId: serializer.fromJson<String>(json['monthId']),
      day: serializer.fromJson<Day>(json['day']),
      checkedAt: serializer.fromJson<int>(json['checkedAt']),
      inHand: serializer.fromJson<int>(json['inHand']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'monthId': serializer.toJson<String>(monthId),
      'day': serializer.toJson<Day>(day),
      'checkedAt': serializer.toJson<int>(checkedAt),
      'inHand': serializer.toJson<int>(inHand),
    };
  }

  BalanceCheckRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? id,
    String? monthId,
    Day? day,
    int? checkedAt,
    int? inHand,
  }) => BalanceCheckRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    monthId: monthId ?? this.monthId,
    day: day ?? this.day,
    checkedAt: checkedAt ?? this.checkedAt,
    inHand: inHand ?? this.inHand,
  );
  BalanceCheckRow copyWithCompanion(BalanceChecksCompanion data) {
    return BalanceCheckRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      monthId: data.monthId.present ? data.monthId.value : this.monthId,
      day: data.day.present ? data.day.value : this.day,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      inHand: data.inHand.present ? data.inHand.value : this.inHand,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BalanceCheckRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('monthId: $monthId, ')
          ..write('day: $day, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('inHand: $inHand')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    deletedAt,
    id,
    monthId,
    day,
    checkedAt,
    inHand,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BalanceCheckRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.monthId == this.monthId &&
          other.day == this.day &&
          other.checkedAt == this.checkedAt &&
          other.inHand == this.inHand);
}

class BalanceChecksCompanion extends UpdateCompanion<BalanceCheckRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> id;
  final Value<String> monthId;
  final Value<Day> day;
  final Value<int> checkedAt;
  final Value<int> inHand;
  final Value<int> rowid;
  const BalanceChecksCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.monthId = const Value.absent(),
    this.day = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.inHand = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BalanceChecksCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String id,
    required String monthId,
    required Day day,
    required int checkedAt,
    required int inHand,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       monthId = Value(monthId),
       day = Value(day),
       checkedAt = Value(checkedAt),
       inHand = Value(inHand);
  static Insertable<BalanceCheckRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? id,
    Expression<String>? monthId,
    Expression<String>? day,
    Expression<int>? checkedAt,
    Expression<int>? inHand,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (monthId != null) 'month_id': monthId,
      if (day != null) 'day': day,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (inHand != null) 'in_hand': inHand,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BalanceChecksCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? id,
    Value<String>? monthId,
    Value<Day>? day,
    Value<int>? checkedAt,
    Value<int>? inHand,
    Value<int>? rowid,
  }) {
    return BalanceChecksCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      monthId: monthId ?? this.monthId,
      day: day ?? this.day,
      checkedAt: checkedAt ?? this.checkedAt,
      inHand: inHand ?? this.inHand,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (monthId.present) {
      map['month_id'] = Variable<String>(monthId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $BalanceChecksTable.$converterday.toSql(day.value),
      );
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    if (inHand.present) {
      map['in_hand'] = Variable<int>(inHand.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BalanceChecksCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('monthId: $monthId, ')
          ..write('day: $day, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('inHand: $inHand, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalMovesTable extends GoalMoves
    with TableInfo<$GoalMovesTable, GoalMoveRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalMovesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id)',
    ),
  );
  static const VerificationMeta _monthIdMeta = const VerificationMeta(
    'monthId',
  );
  @override
  late final GeneratedColumn<String> monthId = GeneratedColumn<String>(
    'month_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_months (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<GoalMoveKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GoalMoveKind>($GoalMovesTable.$converterkind);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($GoalMovesTable.$converterday);
  static const VerificationMeta _batchIdMeta = const VerificationMeta(
    'batchId',
  );
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
    'batch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    id,
    goalId,
    monthId,
    kind,
    amount,
    day,
    batchId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_moves';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalMoveRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('month_id')) {
      context.handle(
        _monthIdMeta,
        monthId.isAcceptableOrUnknown(data['month_id']!, _monthIdMeta),
      );
    } else if (isInserting) {
      context.missing(_monthIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('batch_id')) {
      context.handle(
        _batchIdMeta,
        batchId.isAcceptableOrUnknown(data['batch_id']!, _batchIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalMoveRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalMoveRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_id'],
      )!,
      monthId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_id'],
      )!,
      kind: $GoalMovesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      day: $GoalMovesTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      batchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_id'],
      ),
    );
  }

  @override
  $GoalMovesTable createAlias(String alias) {
    return $GoalMovesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GoalMoveKind, String, String> $converterkind =
      const EnumNameConverter<GoalMoveKind>(GoalMoveKind.values);
  static TypeConverter<Day, String> $converterday = const DayConverter();
  @override
  bool get isStrict => true;
}

class GoalMoveRow extends DataClass implements Insertable<GoalMoveRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String id;
  final String goalId;
  final String monthId;
  final GoalMoveKind kind;
  final int amount;
  final Day day;

  /// Moves that were made together, so that they can be undone as one.
  final String? batchId;
  const GoalMoveRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.id,
    required this.goalId,
    required this.monthId,
    required this.kind,
    required this.amount,
    required this.day,
    this.batchId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    map['goal_id'] = Variable<String>(goalId);
    map['month_id'] = Variable<String>(monthId);
    {
      map['kind'] = Variable<String>(
        $GoalMovesTable.$converterkind.toSql(kind),
      );
    }
    map['amount'] = Variable<int>(amount);
    {
      map['day'] = Variable<String>($GoalMovesTable.$converterday.toSql(day));
    }
    if (!nullToAbsent || batchId != null) {
      map['batch_id'] = Variable<String>(batchId);
    }
    return map;
  }

  GoalMovesCompanion toCompanion(bool nullToAbsent) {
    return GoalMovesCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      goalId: Value(goalId),
      monthId: Value(monthId),
      kind: Value(kind),
      amount: Value(amount),
      day: Value(day),
      batchId: batchId == null && nullToAbsent
          ? const Value.absent()
          : Value(batchId),
    );
  }

  factory GoalMoveRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalMoveRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      goalId: serializer.fromJson<String>(json['goalId']),
      monthId: serializer.fromJson<String>(json['monthId']),
      kind: $GoalMovesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      amount: serializer.fromJson<int>(json['amount']),
      day: serializer.fromJson<Day>(json['day']),
      batchId: serializer.fromJson<String?>(json['batchId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'goalId': serializer.toJson<String>(goalId),
      'monthId': serializer.toJson<String>(monthId),
      'kind': serializer.toJson<String>(
        $GoalMovesTable.$converterkind.toJson(kind),
      ),
      'amount': serializer.toJson<int>(amount),
      'day': serializer.toJson<Day>(day),
      'batchId': serializer.toJson<String?>(batchId),
    };
  }

  GoalMoveRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? id,
    String? goalId,
    String? monthId,
    GoalMoveKind? kind,
    int? amount,
    Day? day,
    Value<String?> batchId = const Value.absent(),
  }) => GoalMoveRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    monthId: monthId ?? this.monthId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    day: day ?? this.day,
    batchId: batchId.present ? batchId.value : this.batchId,
  );
  GoalMoveRow copyWithCompanion(GoalMovesCompanion data) {
    return GoalMoveRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      monthId: data.monthId.present ? data.monthId.value : this.monthId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      day: data.day.present ? data.day.value : this.day,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalMoveRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('monthId: $monthId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('day: $day, ')
          ..write('batchId: $batchId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    deletedAt,
    id,
    goalId,
    monthId,
    kind,
    amount,
    day,
    batchId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalMoveRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.monthId == this.monthId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.day == this.day &&
          other.batchId == this.batchId);
}

class GoalMovesCompanion extends UpdateCompanion<GoalMoveRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> id;
  final Value<String> goalId;
  final Value<String> monthId;
  final Value<GoalMoveKind> kind;
  final Value<int> amount;
  final Value<Day> day;
  final Value<String?> batchId;
  final Value<int> rowid;
  const GoalMovesCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.monthId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.day = const Value.absent(),
    this.batchId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalMovesCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String id,
    required String goalId,
    required String monthId,
    required GoalMoveKind kind,
    required int amount,
    required Day day,
    this.batchId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       goalId = Value(goalId),
       monthId = Value(monthId),
       kind = Value(kind),
       amount = Value(amount),
       day = Value(day);
  static Insertable<GoalMoveRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? id,
    Expression<String>? goalId,
    Expression<String>? monthId,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<String>? day,
    Expression<String>? batchId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (monthId != null) 'month_id': monthId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (day != null) 'day': day,
      if (batchId != null) 'batch_id': batchId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalMovesCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? id,
    Value<String>? goalId,
    Value<String>? monthId,
    Value<GoalMoveKind>? kind,
    Value<int>? amount,
    Value<Day>? day,
    Value<String?>? batchId,
    Value<int>? rowid,
  }) {
    return GoalMovesCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      monthId: monthId ?? this.monthId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      day: day ?? this.day,
      batchId: batchId ?? this.batchId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (monthId.present) {
      map['month_id'] = Variable<String>(monthId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $GoalMovesTable.$converterkind.toSql(kind.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $GoalMovesTable.$converterday.toSql(day.value),
      );
    }
    if (batchId.present) {
      map['batch_id'] = Variable<String>(batchId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalMovesCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('monthId: $monthId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('day: $day, ')
          ..write('batchId: $batchId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalAmountsTable extends GoalAmounts
    with TableInfo<$GoalAmountsTable, GoalAmountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalAmountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fromMonthMeta = const VerificationMeta(
    'fromMonth',
  );
  @override
  late final GeneratedColumn<String> fromMonth = GeneratedColumn<String>(
    'from_month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    fromMonth,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_amounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalAmountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('from_month')) {
      context.handle(
        _fromMonthMeta,
        fromMonth.isAcceptableOrUnknown(data['from_month']!, _fromMonthMeta),
      );
    } else if (isInserting) {
      context.missing(_fromMonthMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromMonth};
  @override
  GoalAmountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalAmountRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      fromMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_month'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $GoalAmountsTable createAlias(String alias) {
    return $GoalAmountsTable(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
}

class GoalAmountRow extends DataClass implements Insertable<GoalAmountRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String fromMonth;
  final int amount;
  const GoalAmountRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.fromMonth,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['from_month'] = Variable<String>(fromMonth);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  GoalAmountsCompanion toCompanion(bool nullToAbsent) {
    return GoalAmountsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      fromMonth: Value(fromMonth),
      amount: Value(amount),
    );
  }

  factory GoalAmountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalAmountRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      fromMonth: serializer.fromJson<String>(json['fromMonth']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'fromMonth': serializer.toJson<String>(fromMonth),
      'amount': serializer.toJson<int>(amount),
    };
  }

  GoalAmountRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? fromMonth,
    int? amount,
  }) => GoalAmountRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    fromMonth: fromMonth ?? this.fromMonth,
    amount: amount ?? this.amount,
  );
  GoalAmountRow copyWithCompanion(GoalAmountsCompanion data) {
    return GoalAmountRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      fromMonth: data.fromMonth.present ? data.fromMonth.value : this.fromMonth,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalAmountRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('fromMonth: $fromMonth, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(createdAt, updatedAt, deletedAt, fromMonth, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalAmountRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.fromMonth == this.fromMonth &&
          other.amount == this.amount);
}

class GoalAmountsCompanion extends UpdateCompanion<GoalAmountRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> fromMonth;
  final Value<int> amount;
  final Value<int> rowid;
  const GoalAmountsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.fromMonth = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalAmountsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String fromMonth,
    required int amount,
    this.rowid = const Value.absent(),
  }) : fromMonth = Value(fromMonth),
       amount = Value(amount);
  static Insertable<GoalAmountRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? fromMonth,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (fromMonth != null) 'from_month': fromMonth,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalAmountsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? fromMonth,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return GoalAmountsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      fromMonth: fromMonth ?? this.fromMonth,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (fromMonth.present) {
      map['from_month'] = Variable<String>(fromMonth.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalAmountsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('fromMonth: $fromMonth, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LimitsTable extends Limits with TableInfo<$LimitsTable, LimitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LimitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    clientDefault: nowMillis,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fromMonthMeta = const VerificationMeta(
    'fromMonth',
  );
  @override
  late final GeneratedColumn<String> fromMonth = GeneratedColumn<String>(
    'from_month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    check: () => ComparableExpr(amount).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    deletedAt,
    fromMonth,
    subject,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'limits';
  @override
  VerificationContext validateIntegrity(
    Insertable<LimitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('from_month')) {
      context.handle(
        _fromMonthMeta,
        fromMonth.isAcceptableOrUnknown(data['from_month']!, _fromMonthMeta),
      );
    } else if (isInserting) {
      context.missing(_fromMonthMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromMonth, subject};
  @override
  LimitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LimitRow(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      fromMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_month'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
    );
  }

  @override
  $LimitsTable createAlias(String alias) {
    return $LimitsTable(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
}

class LimitRow extends DataClass implements Insertable<LimitRow> {
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String fromMonth;

  /// `need`, `want`, or the ID of a category.
  final String subject;

  /// Null when there is no limit from then on.
  final int? amount;
  const LimitRow({
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.fromMonth,
    required this.subject,
    this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['from_month'] = Variable<String>(fromMonth);
    map['subject'] = Variable<String>(subject);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    return map;
  }

  LimitsCompanion toCompanion(bool nullToAbsent) {
    return LimitsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      fromMonth: Value(fromMonth),
      subject: Value(subject),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
    );
  }

  factory LimitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LimitRow(
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      fromMonth: serializer.fromJson<String>(json['fromMonth']),
      subject: serializer.fromJson<String>(json['subject']),
      amount: serializer.fromJson<int?>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'fromMonth': serializer.toJson<String>(fromMonth),
      'subject': serializer.toJson<String>(subject),
      'amount': serializer.toJson<int?>(amount),
    };
  }

  LimitRow copyWith({
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? fromMonth,
    String? subject,
    Value<int?> amount = const Value.absent(),
  }) => LimitRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    fromMonth: fromMonth ?? this.fromMonth,
    subject: subject ?? this.subject,
    amount: amount.present ? amount.value : this.amount,
  );
  LimitRow copyWithCompanion(LimitsCompanion data) {
    return LimitRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      fromMonth: data.fromMonth.present ? data.fromMonth.value : this.fromMonth,
      subject: data.subject.present ? data.subject.value : this.subject,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LimitRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('fromMonth: $fromMonth, ')
          ..write('subject: $subject, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(createdAt, updatedAt, deletedAt, fromMonth, subject, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LimitRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.fromMonth == this.fromMonth &&
          other.subject == this.subject &&
          other.amount == this.amount);
}

class LimitsCompanion extends UpdateCompanion<LimitRow> {
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> fromMonth;
  final Value<String> subject;
  final Value<int?> amount;
  final Value<int> rowid;
  const LimitsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.fromMonth = const Value.absent(),
    this.subject = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LimitsCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String fromMonth,
    required String subject,
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : fromMonth = Value(fromMonth),
       subject = Value(subject);
  static Insertable<LimitRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? fromMonth,
    Expression<String>? subject,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (fromMonth != null) 'from_month': fromMonth,
      if (subject != null) 'subject': subject,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LimitsCompanion copyWith({
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? fromMonth,
    Value<String>? subject,
    Value<int?>? amount,
    Value<int>? rowid,
  }) {
    return LimitsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      fromMonth: fromMonth ?? this.fromMonth,
      subject: subject ?? this.subject,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (fromMonth.present) {
      map['from_month'] = Variable<String>(fromMonth.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LimitsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('fromMonth: $fromMonth, ')
          ..write('subject: $subject, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $BudgetMonthsTable budgetMonths = $BudgetMonthsTable(this);
  late final $SalaryRatesTable salaryRates = $SalaryRatesTable(this);
  late final $FixedSeriesTable fixedSeries = $FixedSeriesTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $FixedItemsTable fixedItems = $FixedItemsTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $BalanceChecksTable balanceChecks = $BalanceChecksTable(this);
  late final $GoalMovesTable goalMoves = $GoalMovesTable(this);
  late final $GoalAmountsTable goalAmounts = $GoalAmountsTable(this);
  late final $LimitsTable limits = $LimitsTable(this);
  late final Index fixedItemsByGoal = Index(
    'fixed_items_by_goal',
    'CREATE INDEX fixed_items_by_goal ON fixed_items (goal_id) WHERE goal_id IS NOT NULL',
  );
  late final Index entriesByMonth = Index(
    'entries_by_month',
    'CREATE INDEX entries_by_month ON entries (month_id, day)',
  );
  late final Index entriesByGoal = Index(
    'entries_by_goal',
    'CREATE INDEX entries_by_goal ON entries (goal_id) WHERE goal_id IS NOT NULL',
  );
  late final Index entriesByExpense = Index(
    'entries_by_expense',
    'CREATE INDEX entries_by_expense ON entries (refers_to) WHERE refers_to IS NOT NULL',
  );
  late final Index goalMovesByGoal = Index(
    'goal_moves_by_goal',
    'CREATE INDEX goal_moves_by_goal ON goal_moves (goal_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settings,
    categories,
    budgetMonths,
    salaryRates,
    fixedSeries,
    goals,
    fixedItems,
    entries,
    balanceChecks,
    goalMoves,
    goalAmounts,
    limits,
    fixedItemsByGoal,
    entriesByMonth,
    entriesByGoal,
    entriesByExpense,
    goalMovesByGoal,
  ];
}

typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  required String id,
  Value<String?> name,
  Value<String?> builtIn,
  Value<String?> icon,
  required Bucket bucket,
  required int sortOrder,
  Value<int?> archivedAt,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<String> id,
  Value<String?> name,
  Value<String?> builtIn,
  Value<String?> icon,
  Value<Bucket> bucket,
  Value<int> sortOrder,
  Value<int?> archivedAt,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRow> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FixedItemsTable, List<FixedItemRow>>
  _fixedItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fixedItems,
    aliasName: 'categories__id__fixed_items__category_id',
  );

  $$FixedItemsTableProcessedTableManager get fixedItemsRefs {
    final manager = $$FixedItemsTableTableManager(
      $_db,
      $_db.fixedItems,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fixedItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<EntryRow>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'categories__id__entries__category_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get builtIn => $composableBuilder(
    column: $table.builtIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Bucket, Bucket, String> get bucket =>
      $composableBuilder(
        column: $table.bucket,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> fixedItemsRefs(
    Expression<bool> Function($$FixedItemsTableFilterComposer f) f,
  ) {
    final $$FixedItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixedItems,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedItemsTableFilterComposer(
            $db: $db,
            $table: $db.fixedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get builtIn => $composableBuilder(
    column: $table.builtIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bucket => $composableBuilder(
    column: $table.bucket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Bucket, String> get bucket =>
      $composableBuilder(column: $table.bucket, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  Expression<T> fixedItemsRefs<T extends Object>(
    Expression<T> Function($$FixedItemsTableAnnotationComposer a) f,
  ) {
    final $$FixedItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixedItems,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.fixedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          CategoryRow,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (CategoryRow, $$CategoriesTableReferences),
          CategoryRow,
          PrefetchHooks Function({bool fixedItemsRefs, bool entriesRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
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
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> builtIn = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<Bucket> bucket = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                name: name,
                builtIn: builtIn,
                icon: icon,
                bucket: bucket,
                sortOrder: sortOrder,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String id,
                Value<String?> name = const Value.absent(),
                Value<String?> builtIn = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                required Bucket bucket,
                required int sortOrder,
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                name: name,
                builtIn: builtIn,
                icon: icon,
                bucket: bucket,
                sortOrder: sortOrder,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryRow>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({fixedItemsRefs = false, entriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (fixedItemsRefs) db.fixedItems,
                    if (entriesRefs) db.entries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (fixedItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTable,
                          FixedItemRow,
                          $FixedItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._fixedItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).fixedItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTable,
                          EntryRow,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      CategoryRow,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (CategoryRow, $$CategoriesTableReferences),
      CategoryRow,
      PrefetchHooks Function({bool fixedItemsRefs, bool entriesRefs})
    >;
typedef $$BudgetMonthsTableCreateCompanionBuilder =
    BudgetMonthsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String id,
      required Day startDay,
      required Day endDay,
      Value<int?> salaryOverride,
      Value<SalaryState> salaryState,
      Value<int?> salaryReceivedAt,
      Value<bool> isSetUp,
      Value<int> carryIn,
      Value<int?> carryDecidedOn,
      Value<int> rowid,
    });
typedef $$BudgetMonthsTableUpdateCompanionBuilder =
    BudgetMonthsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> id,
      Value<Day> startDay,
      Value<Day> endDay,
      Value<int?> salaryOverride,
      Value<SalaryState> salaryState,
      Value<int?> salaryReceivedAt,
      Value<bool> isSetUp,
      Value<int> carryIn,
      Value<int?> carryDecidedOn,
      Value<int> rowid,
    });

final class $$BudgetMonthsTableReferences
    extends BaseReferences<_$AppDatabase, $BudgetMonthsTable, MonthRow> {
  $$BudgetMonthsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FixedItemsTable, List<FixedItemRow>>
  _fixedItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fixedItems,
    aliasName: 'budget_months__id__fixed_items__month_id',
  );

  $$FixedItemsTableProcessedTableManager get fixedItemsRefs {
    final manager = $$FixedItemsTableTableManager(
      $_db,
      $_db.fixedItems,
    ).filter((f) => f.monthId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fixedItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<EntryRow>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'budget_months__id__entries__month_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.monthId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BalanceChecksTable, List<BalanceCheckRow>>
  _balanceChecksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.balanceChecks,
    aliasName: 'budget_months__id__balance_checks__month_id',
  );

  $$BalanceChecksTableProcessedTableManager get balanceChecksRefs {
    final manager = $$BalanceChecksTableTableManager(
      $_db,
      $_db.balanceChecks,
    ).filter((f) => f.monthId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_balanceChecksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GoalMovesTable, List<GoalMoveRow>>
  _goalMovesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.goalMoves,
    aliasName: 'budget_months__id__goal_moves__month_id',
  );

  $$GoalMovesTableProcessedTableManager get goalMovesRefs {
    final manager = $$GoalMovesTableTableManager(
      $_db,
      $_db.goalMoves,
    ).filter((f) => f.monthId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_goalMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BudgetMonthsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetMonthsTable> {
  $$BudgetMonthsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day, Day, String> get startDay =>
      $composableBuilder(
        column: $table.startDay,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day, Day, String> get endDay =>
      $composableBuilder(
        column: $table.endDay,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get salaryOverride => $composableBuilder(
    column: $table.salaryOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SalaryState, SalaryState, String>
  get salaryState => $composableBuilder(
    column: $table.salaryState,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get salaryReceivedAt => $composableBuilder(
    column: $table.salaryReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSetUp => $composableBuilder(
    column: $table.isSetUp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carryIn => $composableBuilder(
    column: $table.carryIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carryDecidedOn => $composableBuilder(
    column: $table.carryDecidedOn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> fixedItemsRefs(
    Expression<bool> Function($$FixedItemsTableFilterComposer f) f,
  ) {
    final $$FixedItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixedItems,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedItemsTableFilterComposer(
            $db: $db,
            $table: $db.fixedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> balanceChecksRefs(
    Expression<bool> Function($$BalanceChecksTableFilterComposer f) f,
  ) {
    final $$BalanceChecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.balanceChecks,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BalanceChecksTableFilterComposer(
            $db: $db,
            $table: $db.balanceChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> goalMovesRefs(
    Expression<bool> Function($$GoalMovesTableFilterComposer f) f,
  ) {
    final $$GoalMovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMoves,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMovesTableFilterComposer(
            $db: $db,
            $table: $db.goalMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BudgetMonthsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetMonthsTable> {
  $$BudgetMonthsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDay => $composableBuilder(
    column: $table.endDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salaryOverride => $composableBuilder(
    column: $table.salaryOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get salaryState => $composableBuilder(
    column: $table.salaryState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salaryReceivedAt => $composableBuilder(
    column: $table.salaryReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSetUp => $composableBuilder(
    column: $table.isSetUp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carryIn => $composableBuilder(
    column: $table.carryIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carryDecidedOn => $composableBuilder(
    column: $table.carryDecidedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetMonthsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetMonthsTable> {
  $$BudgetMonthsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get endDay =>
      $composableBuilder(column: $table.endDay, builder: (column) => column);

  GeneratedColumn<int> get salaryOverride => $composableBuilder(
    column: $table.salaryOverride,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SalaryState, String> get salaryState =>
      $composableBuilder(
        column: $table.salaryState,
        builder: (column) => column,
      );

  GeneratedColumn<int> get salaryReceivedAt => $composableBuilder(
    column: $table.salaryReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSetUp =>
      $composableBuilder(column: $table.isSetUp, builder: (column) => column);

  GeneratedColumn<int> get carryIn =>
      $composableBuilder(column: $table.carryIn, builder: (column) => column);

  GeneratedColumn<int> get carryDecidedOn => $composableBuilder(
    column: $table.carryDecidedOn,
    builder: (column) => column,
  );

  Expression<T> fixedItemsRefs<T extends Object>(
    Expression<T> Function($$FixedItemsTableAnnotationComposer a) f,
  ) {
    final $$FixedItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixedItems,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.fixedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> balanceChecksRefs<T extends Object>(
    Expression<T> Function($$BalanceChecksTableAnnotationComposer a) f,
  ) {
    final $$BalanceChecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.balanceChecks,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BalanceChecksTableAnnotationComposer(
            $db: $db,
            $table: $db.balanceChecks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> goalMovesRefs<T extends Object>(
    Expression<T> Function($$GoalMovesTableAnnotationComposer a) f,
  ) {
    final $$GoalMovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMoves,
      getReferencedColumn: (t) => t.monthId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMovesTableAnnotationComposer(
            $db: $db,
            $table: $db.goalMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BudgetMonthsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetMonthsTable,
          MonthRow,
          $$BudgetMonthsTableFilterComposer,
          $$BudgetMonthsTableOrderingComposer,
          $$BudgetMonthsTableAnnotationComposer,
          $$BudgetMonthsTableCreateCompanionBuilder,
          $$BudgetMonthsTableUpdateCompanionBuilder,
          (MonthRow, $$BudgetMonthsTableReferences),
          MonthRow,
          PrefetchHooks Function({
            bool fixedItemsRefs,
            bool entriesRefs,
            bool balanceChecksRefs,
            bool goalMovesRefs,
          })
        > {
  $$BudgetMonthsTableTableManager(_$AppDatabase db, $BudgetMonthsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetMonthsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetMonthsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetMonthsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<Day> startDay = const Value.absent(),
                Value<Day> endDay = const Value.absent(),
                Value<int?> salaryOverride = const Value.absent(),
                Value<SalaryState> salaryState = const Value.absent(),
                Value<int?> salaryReceivedAt = const Value.absent(),
                Value<bool> isSetUp = const Value.absent(),
                Value<int> carryIn = const Value.absent(),
                Value<int?> carryDecidedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetMonthsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                startDay: startDay,
                endDay: endDay,
                salaryOverride: salaryOverride,
                salaryState: salaryState,
                salaryReceivedAt: salaryReceivedAt,
                isSetUp: isSetUp,
                carryIn: carryIn,
                carryDecidedOn: carryDecidedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String id,
                required Day startDay,
                required Day endDay,
                Value<int?> salaryOverride = const Value.absent(),
                Value<SalaryState> salaryState = const Value.absent(),
                Value<int?> salaryReceivedAt = const Value.absent(),
                Value<bool> isSetUp = const Value.absent(),
                Value<int> carryIn = const Value.absent(),
                Value<int?> carryDecidedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetMonthsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                startDay: startDay,
                endDay: endDay,
                salaryOverride: salaryOverride,
                salaryState: salaryState,
                salaryReceivedAt: salaryReceivedAt,
                isSetUp: isSetUp,
                carryIn: carryIn,
                carryDecidedOn: carryDecidedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetMonthsTable, MonthRow>(table),
                  $$BudgetMonthsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                fixedItemsRefs = false,
                entriesRefs = false,
                balanceChecksRefs = false,
                goalMovesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (fixedItemsRefs) db.fixedItems,
                    if (entriesRefs) db.entries,
                    if (balanceChecksRefs) db.balanceChecks,
                    if (goalMovesRefs) db.goalMoves,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (fixedItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthRow,
                          $BudgetMonthsTable,
                          FixedItemRow,
                          $FixedItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetMonthsTableReferences
                              ._fixedItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetMonthsTableReferences(
                                db,
                                table,
                                p0,
                              ).fixedItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'month_id',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthRow,
                          $BudgetMonthsTable,
                          EntryRow,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetMonthsTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetMonthsTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'month_id',
                          typedResults: items,
                        ),
                      if (balanceChecksRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthRow,
                          $BudgetMonthsTable,
                          BalanceCheckRow,
                          $BalanceChecksTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetMonthsTableReferences
                              ._balanceChecksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetMonthsTableReferences(
                                db,
                                table,
                                p0,
                              ).balanceChecksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'month_id',
                          typedResults: items,
                        ),
                      if (goalMovesRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthRow,
                          $BudgetMonthsTable,
                          GoalMoveRow,
                          $GoalMovesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetMonthsTableReferences
                              ._goalMovesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetMonthsTableReferences(
                                db,
                                table,
                                p0,
                              ).goalMovesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'month_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BudgetMonthsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetMonthsTable,
      MonthRow,
      $$BudgetMonthsTableFilterComposer,
      $$BudgetMonthsTableOrderingComposer,
      $$BudgetMonthsTableAnnotationComposer,
      $$BudgetMonthsTableCreateCompanionBuilder,
      $$BudgetMonthsTableUpdateCompanionBuilder,
      (MonthRow, $$BudgetMonthsTableReferences),
      MonthRow,
      PrefetchHooks Function({
        bool fixedItemsRefs,
        bool entriesRefs,
        bool balanceChecksRefs,
        bool goalMovesRefs,
      })
    >;
typedef $$SalaryRatesTableCreateCompanionBuilder =
    SalaryRatesCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String fromMonth,
      required int amount,
      Value<int> rowid,
    });
typedef $$SalaryRatesTableUpdateCompanionBuilder =
    SalaryRatesCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> fromMonth,
      Value<int> amount,
      Value<int> rowid,
    });

class $$SalaryRatesTableFilterComposer
    extends Composer<_$AppDatabase, $SalaryRatesTable> {
  $$SalaryRatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromMonth => $composableBuilder(
    column: $table.fromMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SalaryRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SalaryRatesTable> {
  $$SalaryRatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromMonth => $composableBuilder(
    column: $table.fromMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SalaryRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SalaryRatesTable> {
  $$SalaryRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get fromMonth =>
      $composableBuilder(column: $table.fromMonth, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$SalaryRatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SalaryRatesTable,
          SalaryRateRow,
          $$SalaryRatesTableFilterComposer,
          $$SalaryRatesTableOrderingComposer,
          $$SalaryRatesTableAnnotationComposer,
          $$SalaryRatesTableCreateCompanionBuilder,
          $$SalaryRatesTableUpdateCompanionBuilder,
          (
            SalaryRateRow,
            BaseReferences<_$AppDatabase, $SalaryRatesTable, SalaryRateRow>,
          ),
          SalaryRateRow,
          PrefetchHooks Function()
        > {
  $$SalaryRatesTableTableManager(_$AppDatabase db, $SalaryRatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalaryRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalaryRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalaryRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> fromMonth = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalaryRatesCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                fromMonth: fromMonth,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String fromMonth,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => SalaryRatesCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                fromMonth: fromMonth,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SalaryRatesTable, SalaryRateRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SalaryRatesTable,
                    SalaryRateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SalaryRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SalaryRatesTable,
      SalaryRateRow,
      $$SalaryRatesTableFilterComposer,
      $$SalaryRatesTableOrderingComposer,
      $$SalaryRatesTableAnnotationComposer,
      $$SalaryRatesTableCreateCompanionBuilder,
      $$SalaryRatesTableUpdateCompanionBuilder,
      (
        SalaryRateRow,
        BaseReferences<_$AppDatabase, $SalaryRatesTable, SalaryRateRow>,
      ),
      SalaryRateRow,
      PrefetchHooks Function()
    >;
typedef $$FixedSeriesTableCreateCompanionBuilder =
    FixedSeriesCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String id,
      Value<int?> dueDay,
      Value<Day?> lastDay,
      Value<BillReminder> reminder,
      Value<int> rowid,
    });
typedef $$FixedSeriesTableUpdateCompanionBuilder =
    FixedSeriesCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> id,
      Value<int?> dueDay,
      Value<Day?> lastDay,
      Value<BillReminder> reminder,
      Value<int> rowid,
    });

final class $$FixedSeriesTableReferences
    extends BaseReferences<_$AppDatabase, $FixedSeriesTable, FixedSeriesRow> {
  $$FixedSeriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FixedItemsTable, List<FixedItemRow>>
  _fixedItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fixedItems,
    aliasName: 'fixed_series__id__fixed_items__series_id',
  );

  $$FixedItemsTableProcessedTableManager get fixedItemsRefs {
    final manager = $$FixedItemsTableTableManager(
      $_db,
      $_db.fixedItems,
    ).filter((f) => f.seriesId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fixedItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FixedSeriesTableFilterComposer
    extends Composer<_$AppDatabase, $FixedSeriesTable> {
  $$FixedSeriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get lastDay =>
      $composableBuilder(
        column: $table.lastDay,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<BillReminder, BillReminder, String>
  get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> fixedItemsRefs(
    Expression<bool> Function($$FixedItemsTableFilterComposer f) f,
  ) {
    final $$FixedItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixedItems,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedItemsTableFilterComposer(
            $db: $db,
            $table: $db.fixedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FixedSeriesTableOrderingComposer
    extends Composer<_$AppDatabase, $FixedSeriesTable> {
  $$FixedSeriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastDay => $composableBuilder(
    column: $table.lastDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminder => $composableBuilder(
    column: $table.reminder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FixedSeriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FixedSeriesTable> {
  $$FixedSeriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get lastDay =>
      $composableBuilder(column: $table.lastDay, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BillReminder, String> get reminder =>
      $composableBuilder(column: $table.reminder, builder: (column) => column);

  Expression<T> fixedItemsRefs<T extends Object>(
    Expression<T> Function($$FixedItemsTableAnnotationComposer a) f,
  ) {
    final $$FixedItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixedItems,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.fixedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FixedSeriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FixedSeriesTable,
          FixedSeriesRow,
          $$FixedSeriesTableFilterComposer,
          $$FixedSeriesTableOrderingComposer,
          $$FixedSeriesTableAnnotationComposer,
          $$FixedSeriesTableCreateCompanionBuilder,
          $$FixedSeriesTableUpdateCompanionBuilder,
          (FixedSeriesRow, $$FixedSeriesTableReferences),
          FixedSeriesRow,
          PrefetchHooks Function({bool fixedItemsRefs})
        > {
  $$FixedSeriesTableTableManager(_$AppDatabase db, $FixedSeriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FixedSeriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FixedSeriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FixedSeriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<Day?> lastDay = const Value.absent(),
                Value<BillReminder> reminder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FixedSeriesCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                dueDay: dueDay,
                lastDay: lastDay,
                reminder: reminder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String id,
                Value<int?> dueDay = const Value.absent(),
                Value<Day?> lastDay = const Value.absent(),
                Value<BillReminder> reminder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FixedSeriesCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                dueDay: dueDay,
                lastDay: lastDay,
                reminder: reminder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FixedSeriesTable, FixedSeriesRow>(table),
                  $$FixedSeriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({fixedItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (fixedItemsRefs) db.fixedItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (fixedItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      FixedSeriesRow,
                      $FixedSeriesTable,
                      FixedItemRow,
                      $FixedItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$FixedSeriesTableReferences
                          ._fixedItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FixedSeriesTableReferences(
                            db,
                            table,
                            p0,
                          ).fixedItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'series_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FixedSeriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FixedSeriesTable,
      FixedSeriesRow,
      $$FixedSeriesTableFilterComposer,
      $$FixedSeriesTableOrderingComposer,
      $$FixedSeriesTableAnnotationComposer,
      $$FixedSeriesTableCreateCompanionBuilder,
      $$FixedSeriesTableUpdateCompanionBuilder,
      (FixedSeriesRow, $$FixedSeriesTableReferences),
      FixedSeriesRow,
      PrefetchHooks Function({bool fixedItemsRefs})
    >;
typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  required String id,
  required String name,
  required GoalType type,
  required int target,
  Value<int> opening,
  Value<Day?> date,
  Value<int?> dueDay,
  Value<int?> monthly,
  required int rank,
  Value<int?> repeatMonths,
  Value<GoalState> state,
  Value<int> rowid,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<String> id,
  Value<String> name,
  Value<GoalType> type,
  Value<int> target,
  Value<int> opening,
  Value<Day?> date,
  Value<int?> dueDay,
  Value<int?> monthly,
  Value<int> rank,
  Value<int?> repeatMonths,
  Value<GoalState> state,
  Value<int> rowid,
});

final class $$GoalsTableReferences
    extends BaseReferences<_$AppDatabase, $GoalsTable, Goal> {
  $$GoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FixedItemsTable, List<FixedItemRow>>
  _fixedItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fixedItems,
    aliasName: 'goals__id__fixed_items__goal_id',
  );

  $$FixedItemsTableProcessedTableManager get fixedItemsRefs {
    final manager = $$FixedItemsTableTableManager(
      $_db,
      $_db.fixedItems,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fixedItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<EntryRow>> _entriesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'goals__id__entries__goal_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GoalMovesTable, List<GoalMoveRow>>
  _goalMovesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.goalMoves,
    aliasName: 'goals__id__goal_moves__goal_id',
  );

  $$GoalMovesTableProcessedTableManager get goalMovesRefs {
    final manager = $$GoalMovesTableTableManager(
      $_db,
      $_db.goalMoves,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_goalMovesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GoalType, GoalType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get date =>
      $composableBuilder(
        column: $table.date,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthly => $composableBuilder(
    column: $table.monthly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatMonths => $composableBuilder(
    column: $table.repeatMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GoalState, GoalState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> fixedItemsRefs(
    Expression<bool> Function($$FixedItemsTableFilterComposer f) f,
  ) {
    final $$FixedItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixedItems,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedItemsTableFilterComposer(
            $db: $db,
            $table: $db.fixedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> goalMovesRefs(
    Expression<bool> Function($$GoalMovesTableFilterComposer f) f,
  ) {
    final $$GoalMovesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMoves,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMovesTableFilterComposer(
            $db: $db,
            $table: $db.goalMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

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

  ColumnOrderings<int> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthly => $composableBuilder(
    column: $table.monthly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatMonths => $composableBuilder(
    column: $table.repeatMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GoalType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get opening =>
      $composableBuilder(column: $table.opening, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<int> get monthly =>
      $composableBuilder(column: $table.monthly, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<int> get repeatMonths => $composableBuilder(
    column: $table.repeatMonths,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<GoalState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  Expression<T> fixedItemsRefs<T extends Object>(
    Expression<T> Function($$FixedItemsTableAnnotationComposer a) f,
  ) {
    final $$FixedItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fixedItems,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.fixedItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> goalMovesRefs<T extends Object>(
    Expression<T> Function($$GoalMovesTableAnnotationComposer a) f,
  ) {
    final $$GoalMovesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goalMoves,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalMovesTableAnnotationComposer(
            $db: $db,
            $table: $db.goalMoves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalsTable,
          Goal,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (Goal, $$GoalsTableReferences),
          Goal,
          PrefetchHooks Function({
            bool fixedItemsRefs,
            bool entriesRefs,
            bool goalMovesRefs,
          })
        > {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<GoalType> type = const Value.absent(),
                Value<int> target = const Value.absent(),
                Value<int> opening = const Value.absent(),
                Value<Day?> date = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int?> monthly = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<int?> repeatMonths = const Value.absent(),
                Value<GoalState> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                name: name,
                type: type,
                target: target,
                opening: opening,
                date: date,
                dueDay: dueDay,
                monthly: monthly,
                rank: rank,
                repeatMonths: repeatMonths,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String id,
                required String name,
                required GoalType type,
                required int target,
                Value<int> opening = const Value.absent(),
                Value<Day?> date = const Value.absent(),
                Value<int?> dueDay = const Value.absent(),
                Value<int?> monthly = const Value.absent(),
                required int rank,
                Value<int?> repeatMonths = const Value.absent(),
                Value<GoalState> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                name: name,
                type: type,
                target: target,
                opening: opening,
                date: date,
                dueDay: dueDay,
                monthly: monthly,
                rank: rank,
                repeatMonths: repeatMonths,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, Goal>(table),
                  $$GoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                fixedItemsRefs = false,
                entriesRefs = false,
                goalMovesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (fixedItemsRefs) db.fixedItems,
                    if (entriesRefs) db.entries,
                    if (goalMovesRefs) db.goalMoves,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (fixedItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Goal,
                          $GoalsTable,
                          FixedItemRow,
                          $FixedItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GoalsTableReferences
                              ._fixedItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GoalsTableReferences(
                                db,
                                table,
                                p0,
                              ).fixedItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'goal_id',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Goal,
                          $GoalsTable,
                          EntryRow,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$GoalsTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GoalsTableReferences(db, table, p0).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'goal_id',
                          typedResults: items,
                        ),
                      if (goalMovesRefs)
                        await $_getPrefetchedDataByColumns<
                          Goal,
                          $GoalsTable,
                          GoalMoveRow,
                          $GoalMovesTable
                        >(
                          currentTable: table,
                          referencedTable: $$GoalsTableReferences
                              ._goalMovesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GoalsTableReferences(
                                db,
                                table,
                                p0,
                              ).goalMovesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'goal_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalsTable,
      Goal,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (Goal, $$GoalsTableReferences),
      Goal,
      PrefetchHooks Function({
        bool fixedItemsRefs,
        bool entriesRefs,
        bool goalMovesRefs,
      })
    >;
typedef $$FixedItemsTableCreateCompanionBuilder = FixedItemsCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  required String id,
  required String monthId,
  required String seriesId,
  Value<int> occurrence,
  required String name,
  required String categoryId,
  required int planned,
  Value<int?> actual,
  Value<FixedStatus> status,
  Value<Day?> dueDate,
  Value<int?> paidAt,
  Value<String?> goalId,
  Value<int> fromGoal,
  Value<String?> batchId,
  Value<int> rowid,
});
typedef $$FixedItemsTableUpdateCompanionBuilder = FixedItemsCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<String> id,
  Value<String> monthId,
  Value<String> seriesId,
  Value<int> occurrence,
  Value<String> name,
  Value<String> categoryId,
  Value<int> planned,
  Value<int?> actual,
  Value<FixedStatus> status,
  Value<Day?> dueDate,
  Value<int?> paidAt,
  Value<String?> goalId,
  Value<int> fromGoal,
  Value<String?> batchId,
  Value<int> rowid,
});

final class $$FixedItemsTableReferences
    extends BaseReferences<_$AppDatabase, $FixedItemsTable, FixedItemRow> {
  $$FixedItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BudgetMonthsTable _monthIdTable(_$AppDatabase db) =>
      db.budgetMonths.createAlias('fixed_items__month_id__budget_months__id');

  $$BudgetMonthsTableProcessedTableManager get monthId {
    final $_column = $_itemColumn<String>('month_id')!;

    final manager = $$BudgetMonthsTableTableManager(
      $_db,
      $_db.budgetMonths,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FixedSeriesTable _seriesIdTable(_$AppDatabase db) =>
      db.fixedSeries.createAlias('fixed_items__series_id__fixed_series__id');

  $$FixedSeriesTableProcessedTableManager get seriesId {
    final $_column = $_itemColumn<String>('series_id')!;

    final manager = $$FixedSeriesTableTableManager(
      $_db,
      $_db.fixedSeries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_seriesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('fixed_items__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GoalsTable _goalIdTable(_$AppDatabase db) =>
      db.goals.createAlias('fixed_items__goal_id__goals__id');

  $$GoalsTableProcessedTableManager? get goalId {
    final $_column = $_itemColumn<String>('goal_id');
    if ($_column == null) return null;
    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FixedItemsTableFilterComposer
    extends Composer<_$AppDatabase, $FixedItemsTable> {
  $$FixedItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurrence => $composableBuilder(
    column: $table.occurrence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actual => $composableBuilder(
    column: $table.actual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FixedStatus, FixedStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day?, Day, String> get dueDate =>
      $composableBuilder(
        column: $table.dueDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromGoal => $composableBuilder(
    column: $table.fromGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  $$BudgetMonthsTableFilterComposer get monthId {
    final $$BudgetMonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableFilterComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FixedSeriesTableFilterComposer get seriesId {
    final $$FixedSeriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.fixedSeries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedSeriesTableFilterComposer(
            $db: $db,
            $table: $db.fixedSeries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FixedItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $FixedItemsTable> {
  $$FixedItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurrence => $composableBuilder(
    column: $table.occurrence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actual => $composableBuilder(
    column: $table.actual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromGoal => $composableBuilder(
    column: $table.fromGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  $$BudgetMonthsTableOrderingComposer get monthId {
    final $$BudgetMonthsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableOrderingComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FixedSeriesTableOrderingComposer get seriesId {
    final $$FixedSeriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.fixedSeries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedSeriesTableOrderingComposer(
            $db: $db,
            $table: $db.fixedSeries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FixedItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FixedItemsTable> {
  $$FixedItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurrence => $composableBuilder(
    column: $table.occurrence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get planned =>
      $composableBuilder(column: $table.planned, builder: (column) => column);

  GeneratedColumn<int> get actual =>
      $composableBuilder(column: $table.actual, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FixedStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<int> get fromGoal =>
      $composableBuilder(column: $table.fromGoal, builder: (column) => column);

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  $$BudgetMonthsTableAnnotationComposer get monthId {
    final $$BudgetMonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FixedSeriesTableAnnotationComposer get seriesId {
    final $$FixedSeriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.fixedSeries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FixedSeriesTableAnnotationComposer(
            $db: $db,
            $table: $db.fixedSeries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FixedItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FixedItemsTable,
          FixedItemRow,
          $$FixedItemsTableFilterComposer,
          $$FixedItemsTableOrderingComposer,
          $$FixedItemsTableAnnotationComposer,
          $$FixedItemsTableCreateCompanionBuilder,
          $$FixedItemsTableUpdateCompanionBuilder,
          (FixedItemRow, $$FixedItemsTableReferences),
          FixedItemRow,
          PrefetchHooks Function({
            bool monthId,
            bool seriesId,
            bool categoryId,
            bool goalId,
          })
        > {
  $$FixedItemsTableTableManager(_$AppDatabase db, $FixedItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FixedItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FixedItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FixedItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> monthId = const Value.absent(),
                Value<String> seriesId = const Value.absent(),
                Value<int> occurrence = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> planned = const Value.absent(),
                Value<int?> actual = const Value.absent(),
                Value<FixedStatus> status = const Value.absent(),
                Value<Day?> dueDate = const Value.absent(),
                Value<int?> paidAt = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                Value<int> fromGoal = const Value.absent(),
                Value<String?> batchId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FixedItemsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                monthId: monthId,
                seriesId: seriesId,
                occurrence: occurrence,
                name: name,
                categoryId: categoryId,
                planned: planned,
                actual: actual,
                status: status,
                dueDate: dueDate,
                paidAt: paidAt,
                goalId: goalId,
                fromGoal: fromGoal,
                batchId: batchId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String id,
                required String monthId,
                required String seriesId,
                Value<int> occurrence = const Value.absent(),
                required String name,
                required String categoryId,
                required int planned,
                Value<int?> actual = const Value.absent(),
                Value<FixedStatus> status = const Value.absent(),
                Value<Day?> dueDate = const Value.absent(),
                Value<int?> paidAt = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                Value<int> fromGoal = const Value.absent(),
                Value<String?> batchId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FixedItemsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                monthId: monthId,
                seriesId: seriesId,
                occurrence: occurrence,
                name: name,
                categoryId: categoryId,
                planned: planned,
                actual: actual,
                status: status,
                dueDate: dueDate,
                paidAt: paidAt,
                goalId: goalId,
                fromGoal: fromGoal,
                batchId: batchId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FixedItemsTable, FixedItemRow>(table),
                  $$FixedItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                monthId = false,
                seriesId = false,
                categoryId = false,
                goalId = false,
              }) {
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
                        if (monthId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.monthId,
                            referencedTable: $$FixedItemsTableReferences
                                ._monthIdTable(db),
                            referencedColumn: $$FixedItemsTableReferences
                                ._monthIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (seriesId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.seriesId,
                            referencedTable: $$FixedItemsTableReferences
                                ._seriesIdTable(db),
                            referencedColumn: $$FixedItemsTableReferences
                                ._seriesIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$FixedItemsTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$FixedItemsTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (goalId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.goalId,
                            referencedTable: $$FixedItemsTableReferences
                                ._goalIdTable(db),
                            referencedColumn: $$FixedItemsTableReferences
                                ._goalIdTable(db)
                                .id,
                          ) as T;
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

typedef $$FixedItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FixedItemsTable,
      FixedItemRow,
      $$FixedItemsTableFilterComposer,
      $$FixedItemsTableOrderingComposer,
      $$FixedItemsTableAnnotationComposer,
      $$FixedItemsTableCreateCompanionBuilder,
      $$FixedItemsTableUpdateCompanionBuilder,
      (FixedItemRow, $$FixedItemsTableReferences),
      FixedItemRow,
      PrefetchHooks Function({
        bool monthId,
        bool seriesId,
        bool categoryId,
        bool goalId,
      })
    >;
typedef $$EntriesTableCreateCompanionBuilder = EntriesCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  required String id,
  required String monthId,
  required EntryKind kind,
  required int amount,
  required Day day,
  Value<String?> categoryId,
  Value<String> note,
  Value<String?> refersTo,
  Value<String?> goalId,
  Value<int> fromGoal,
  Value<String?> batchId,
  Value<int> rowid,
});
typedef $$EntriesTableUpdateCompanionBuilder = EntriesCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<String> id,
  Value<String> monthId,
  Value<EntryKind> kind,
  Value<int> amount,
  Value<Day> day,
  Value<String?> categoryId,
  Value<String> note,
  Value<String?> refersTo,
  Value<String?> goalId,
  Value<int> fromGoal,
  Value<String?> batchId,
  Value<int> rowid,
});

final class $$EntriesTableReferences
    extends BaseReferences<_$AppDatabase, $EntriesTable, EntryRow> {
  $$EntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BudgetMonthsTable _monthIdTable(_$AppDatabase db) =>
      db.budgetMonths.createAlias('entries__month_id__budget_months__id');

  $$BudgetMonthsTableProcessedTableManager get monthId {
    final $_column = $_itemColumn<String>('month_id')!;

    final manager = $$BudgetMonthsTableTableManager(
      $_db,
      $_db.budgetMonths,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('entries__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EntriesTable _refersToTable(_$AppDatabase db) =>
      db.entries.createAlias('entries__refers_to__entries__id');

  $$EntriesTableProcessedTableManager? get refersTo {
    final $_column = $_itemColumn<String>('refers_to');
    if ($_column == null) return null;
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_refersToTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GoalsTable _goalIdTable(_$AppDatabase db) =>
      db.goals.createAlias('entries__goal_id__goals__id');

  $$GoalsTableProcessedTableManager? get goalId {
    final $_column = $_itemColumn<String>('goal_id');
    if ($_column == null) return null;
    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntryKind, EntryKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromGoal => $composableBuilder(
    column: $table.fromGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  $$BudgetMonthsTableFilterComposer get monthId {
    final $$BudgetMonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableFilterComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EntriesTableFilterComposer get refersTo {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refersTo,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromGoal => $composableBuilder(
    column: $table.fromGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  $$BudgetMonthsTableOrderingComposer get monthId {
    final $$BudgetMonthsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableOrderingComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EntriesTableOrderingComposer get refersTo {
    final $$EntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refersTo,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntryKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get fromGoal =>
      $composableBuilder(column: $table.fromGoal, builder: (column) => column);

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  $$BudgetMonthsTableAnnotationComposer get monthId {
    final $$BudgetMonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EntriesTableAnnotationComposer get refersTo {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refersTo,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntriesTable,
          EntryRow,
          $$EntriesTableFilterComposer,
          $$EntriesTableOrderingComposer,
          $$EntriesTableAnnotationComposer,
          $$EntriesTableCreateCompanionBuilder,
          $$EntriesTableUpdateCompanionBuilder,
          (EntryRow, $$EntriesTableReferences),
          EntryRow,
          PrefetchHooks Function({
            bool monthId,
            bool categoryId,
            bool refersTo,
            bool goalId,
          })
        > {
  $$EntriesTableTableManager(_$AppDatabase db, $EntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> monthId = const Value.absent(),
                Value<EntryKind> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> refersTo = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                Value<int> fromGoal = const Value.absent(),
                Value<String?> batchId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                monthId: monthId,
                kind: kind,
                amount: amount,
                day: day,
                categoryId: categoryId,
                note: note,
                refersTo: refersTo,
                goalId: goalId,
                fromGoal: fromGoal,
                batchId: batchId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String id,
                required String monthId,
                required EntryKind kind,
                required int amount,
                required Day day,
                Value<String?> categoryId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> refersTo = const Value.absent(),
                Value<String?> goalId = const Value.absent(),
                Value<int> fromGoal = const Value.absent(),
                Value<String?> batchId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                monthId: monthId,
                kind: kind,
                amount: amount,
                day: day,
                categoryId: categoryId,
                note: note,
                refersTo: refersTo,
                goalId: goalId,
                fromGoal: fromGoal,
                batchId: batchId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntriesTable, EntryRow>(table),
                  $$EntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                monthId = false,
                categoryId = false,
                refersTo = false,
                goalId = false,
              }) {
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
                        if (monthId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.monthId,
                            referencedTable: $$EntriesTableReferences
                                ._monthIdTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._monthIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$EntriesTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (refersTo) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.refersTo,
                            referencedTable: $$EntriesTableReferences
                                ._refersToTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._refersToTable(db)
                                .id,
                          ) as T;
                        }
                        if (goalId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.goalId,
                            referencedTable: $$EntriesTableReferences
                                ._goalIdTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._goalIdTable(db)
                                .id,
                          ) as T;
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

typedef $$EntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntriesTable,
      EntryRow,
      $$EntriesTableFilterComposer,
      $$EntriesTableOrderingComposer,
      $$EntriesTableAnnotationComposer,
      $$EntriesTableCreateCompanionBuilder,
      $$EntriesTableUpdateCompanionBuilder,
      (EntryRow, $$EntriesTableReferences),
      EntryRow,
      PrefetchHooks Function({
        bool monthId,
        bool categoryId,
        bool refersTo,
        bool goalId,
      })
    >;
typedef $$BalanceChecksTableCreateCompanionBuilder =
    BalanceChecksCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String id,
      required String monthId,
      required Day day,
      required int checkedAt,
      required int inHand,
      Value<int> rowid,
    });
typedef $$BalanceChecksTableUpdateCompanionBuilder =
    BalanceChecksCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> id,
      Value<String> monthId,
      Value<Day> day,
      Value<int> checkedAt,
      Value<int> inHand,
      Value<int> rowid,
    });

final class $$BalanceChecksTableReferences
    extends
        BaseReferences<_$AppDatabase, $BalanceChecksTable, BalanceCheckRow> {
  $$BalanceChecksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BudgetMonthsTable _monthIdTable(_$AppDatabase db) => db.budgetMonths
      .createAlias('balance_checks__month_id__budget_months__id');

  $$BudgetMonthsTableProcessedTableManager get monthId {
    final $_column = $_itemColumn<String>('month_id')!;

    final manager = $$BudgetMonthsTableTableManager(
      $_db,
      $_db.budgetMonths,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BalanceChecksTableFilterComposer
    extends Composer<_$AppDatabase, $BalanceChecksTable> {
  $$BalanceChecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inHand => $composableBuilder(
    column: $table.inHand,
    builder: (column) => ColumnFilters(column),
  );

  $$BudgetMonthsTableFilterComposer get monthId {
    final $$BudgetMonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableFilterComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BalanceChecksTableOrderingComposer
    extends Composer<_$AppDatabase, $BalanceChecksTable> {
  $$BalanceChecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inHand => $composableBuilder(
    column: $table.inHand,
    builder: (column) => ColumnOrderings(column),
  );

  $$BudgetMonthsTableOrderingComposer get monthId {
    final $$BudgetMonthsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableOrderingComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BalanceChecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BalanceChecksTable> {
  $$BalanceChecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<int> get inHand =>
      $composableBuilder(column: $table.inHand, builder: (column) => column);

  $$BudgetMonthsTableAnnotationComposer get monthId {
    final $$BudgetMonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BalanceChecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BalanceChecksTable,
          BalanceCheckRow,
          $$BalanceChecksTableFilterComposer,
          $$BalanceChecksTableOrderingComposer,
          $$BalanceChecksTableAnnotationComposer,
          $$BalanceChecksTableCreateCompanionBuilder,
          $$BalanceChecksTableUpdateCompanionBuilder,
          (BalanceCheckRow, $$BalanceChecksTableReferences),
          BalanceCheckRow,
          PrefetchHooks Function({bool monthId})
        > {
  $$BalanceChecksTableTableManager(_$AppDatabase db, $BalanceChecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BalanceChecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BalanceChecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BalanceChecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> monthId = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<int> checkedAt = const Value.absent(),
                Value<int> inHand = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BalanceChecksCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                monthId: monthId,
                day: day,
                checkedAt: checkedAt,
                inHand: inHand,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String id,
                required String monthId,
                required Day day,
                required int checkedAt,
                required int inHand,
                Value<int> rowid = const Value.absent(),
              }) => BalanceChecksCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                monthId: monthId,
                day: day,
                checkedAt: checkedAt,
                inHand: inHand,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BalanceChecksTable, BalanceCheckRow>(table),
                  $$BalanceChecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({monthId = false}) {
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
                    if (monthId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.monthId,
                        referencedTable: $$BalanceChecksTableReferences
                            ._monthIdTable(db),
                        referencedColumn: $$BalanceChecksTableReferences
                            ._monthIdTable(db)
                            .id,
                      ) as T;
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

typedef $$BalanceChecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BalanceChecksTable,
      BalanceCheckRow,
      $$BalanceChecksTableFilterComposer,
      $$BalanceChecksTableOrderingComposer,
      $$BalanceChecksTableAnnotationComposer,
      $$BalanceChecksTableCreateCompanionBuilder,
      $$BalanceChecksTableUpdateCompanionBuilder,
      (BalanceCheckRow, $$BalanceChecksTableReferences),
      BalanceCheckRow,
      PrefetchHooks Function({bool monthId})
    >;
typedef $$GoalMovesTableCreateCompanionBuilder = GoalMovesCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  required String id,
  required String goalId,
  required String monthId,
  required GoalMoveKind kind,
  required int amount,
  required Day day,
  Value<String?> batchId,
  Value<int> rowid,
});
typedef $$GoalMovesTableUpdateCompanionBuilder = GoalMovesCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<String> id,
  Value<String> goalId,
  Value<String> monthId,
  Value<GoalMoveKind> kind,
  Value<int> amount,
  Value<Day> day,
  Value<String?> batchId,
  Value<int> rowid,
});

final class $$GoalMovesTableReferences
    extends BaseReferences<_$AppDatabase, $GoalMovesTable, GoalMoveRow> {
  $$GoalMovesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GoalsTable _goalIdTable(_$AppDatabase db) =>
      db.goals.createAlias('goal_moves__goal_id__goals__id');

  $$GoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<String>('goal_id')!;

    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BudgetMonthsTable _monthIdTable(_$AppDatabase db) =>
      db.budgetMonths.createAlias('goal_moves__month_id__budget_months__id');

  $$BudgetMonthsTableProcessedTableManager get monthId {
    final $_column = $_itemColumn<String>('month_id')!;

    final manager = $$BudgetMonthsTableTableManager(
      $_db,
      $_db.budgetMonths,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_monthIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GoalMovesTableFilterComposer
    extends Composer<_$AppDatabase, $GoalMovesTable> {
  $$GoalMovesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GoalMoveKind, GoalMoveKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnFilters(column),
  );

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BudgetMonthsTableFilterComposer get monthId {
    final $$BudgetMonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableFilterComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMovesTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalMovesTable> {
  $$GoalMovesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchId => $composableBuilder(
    column: $table.batchId,
    builder: (column) => ColumnOrderings(column),
  );

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BudgetMonthsTableOrderingComposer get monthId {
    final $$BudgetMonthsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableOrderingComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMovesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalMovesTable> {
  $$GoalMovesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GoalMoveKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BudgetMonthsTableAnnotationComposer get monthId {
    final $$BudgetMonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.monthId,
      referencedTable: $db.budgetMonths,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetMonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalMovesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalMovesTable,
          GoalMoveRow,
          $$GoalMovesTableFilterComposer,
          $$GoalMovesTableOrderingComposer,
          $$GoalMovesTableAnnotationComposer,
          $$GoalMovesTableCreateCompanionBuilder,
          $$GoalMovesTableUpdateCompanionBuilder,
          (GoalMoveRow, $$GoalMovesTableReferences),
          GoalMoveRow,
          PrefetchHooks Function({bool goalId, bool monthId})
        > {
  $$GoalMovesTableTableManager(_$AppDatabase db, $GoalMovesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalMovesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalMovesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalMovesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> goalId = const Value.absent(),
                Value<String> monthId = const Value.absent(),
                Value<GoalMoveKind> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<String?> batchId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalMovesCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                goalId: goalId,
                monthId: monthId,
                kind: kind,
                amount: amount,
                day: day,
                batchId: batchId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String id,
                required String goalId,
                required String monthId,
                required GoalMoveKind kind,
                required int amount,
                required Day day,
                Value<String?> batchId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalMovesCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                id: id,
                goalId: goalId,
                monthId: monthId,
                kind: kind,
                amount: amount,
                day: day,
                batchId: batchId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalMovesTable, GoalMoveRow>(table),
                  $$GoalMovesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false, monthId = false}) {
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
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$GoalMovesTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$GoalMovesTableReferences
                            ._goalIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (monthId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.monthId,
                        referencedTable: $$GoalMovesTableReferences
                            ._monthIdTable(db),
                        referencedColumn: $$GoalMovesTableReferences
                            ._monthIdTable(db)
                            .id,
                      ) as T;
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

typedef $$GoalMovesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalMovesTable,
      GoalMoveRow,
      $$GoalMovesTableFilterComposer,
      $$GoalMovesTableOrderingComposer,
      $$GoalMovesTableAnnotationComposer,
      $$GoalMovesTableCreateCompanionBuilder,
      $$GoalMovesTableUpdateCompanionBuilder,
      (GoalMoveRow, $$GoalMovesTableReferences),
      GoalMoveRow,
      PrefetchHooks Function({bool goalId, bool monthId})
    >;
typedef $$GoalAmountsTableCreateCompanionBuilder =
    GoalAmountsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      required String fromMonth,
      required int amount,
      Value<int> rowid,
    });
typedef $$GoalAmountsTableUpdateCompanionBuilder =
    GoalAmountsCompanion Function({
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> fromMonth,
      Value<int> amount,
      Value<int> rowid,
    });

class $$GoalAmountsTableFilterComposer
    extends Composer<_$AppDatabase, $GoalAmountsTable> {
  $$GoalAmountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromMonth => $composableBuilder(
    column: $table.fromMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalAmountsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalAmountsTable> {
  $$GoalAmountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromMonth => $composableBuilder(
    column: $table.fromMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalAmountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalAmountsTable> {
  $$GoalAmountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get fromMonth =>
      $composableBuilder(column: $table.fromMonth, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$GoalAmountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalAmountsTable,
          GoalAmountRow,
          $$GoalAmountsTableFilterComposer,
          $$GoalAmountsTableOrderingComposer,
          $$GoalAmountsTableAnnotationComposer,
          $$GoalAmountsTableCreateCompanionBuilder,
          $$GoalAmountsTableUpdateCompanionBuilder,
          (
            GoalAmountRow,
            BaseReferences<_$AppDatabase, $GoalAmountsTable, GoalAmountRow>,
          ),
          GoalAmountRow,
          PrefetchHooks Function()
        > {
  $$GoalAmountsTableTableManager(_$AppDatabase db, $GoalAmountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalAmountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalAmountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalAmountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> fromMonth = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalAmountsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                fromMonth: fromMonth,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String fromMonth,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => GoalAmountsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                fromMonth: fromMonth,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalAmountsTable, GoalAmountRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GoalAmountsTable,
                    GoalAmountRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalAmountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalAmountsTable,
      GoalAmountRow,
      $$GoalAmountsTableFilterComposer,
      $$GoalAmountsTableOrderingComposer,
      $$GoalAmountsTableAnnotationComposer,
      $$GoalAmountsTableCreateCompanionBuilder,
      $$GoalAmountsTableUpdateCompanionBuilder,
      (
        GoalAmountRow,
        BaseReferences<_$AppDatabase, $GoalAmountsTable, GoalAmountRow>,
      ),
      GoalAmountRow,
      PrefetchHooks Function()
    >;
typedef $$LimitsTableCreateCompanionBuilder = LimitsCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  required String fromMonth,
  required String subject,
  Value<int?> amount,
  Value<int> rowid,
});
typedef $$LimitsTableUpdateCompanionBuilder = LimitsCompanion Function({
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<String> fromMonth,
  Value<String> subject,
  Value<int?> amount,
  Value<int> rowid,
});

class $$LimitsTableFilterComposer
    extends Composer<_$AppDatabase, $LimitsTable> {
  $$LimitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromMonth => $composableBuilder(
    column: $table.fromMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LimitsTableOrderingComposer
    extends Composer<_$AppDatabase, $LimitsTable> {
  $$LimitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromMonth => $composableBuilder(
    column: $table.fromMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LimitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LimitsTable> {
  $$LimitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get fromMonth =>
      $composableBuilder(column: $table.fromMonth, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);
}

class $$LimitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LimitsTable,
          LimitRow,
          $$LimitsTableFilterComposer,
          $$LimitsTableOrderingComposer,
          $$LimitsTableAnnotationComposer,
          $$LimitsTableCreateCompanionBuilder,
          $$LimitsTableUpdateCompanionBuilder,
          (LimitRow, BaseReferences<_$AppDatabase, $LimitsTable, LimitRow>),
          LimitRow,
          PrefetchHooks Function()
        > {
  $$LimitsTableTableManager(_$AppDatabase db, $LimitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LimitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LimitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LimitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> fromMonth = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LimitsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                fromMonth: fromMonth,
                subject: subject,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required String fromMonth,
                required String subject,
                Value<int?> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LimitsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                fromMonth: fromMonth,
                subject: subject,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LimitsTable, LimitRow>(table),
                  BaseReferences<_$AppDatabase, $LimitsTable, LimitRow>(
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

typedef $$LimitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LimitsTable,
      LimitRow,
      $$LimitsTableFilterComposer,
      $$LimitsTableOrderingComposer,
      $$LimitsTableAnnotationComposer,
      $$LimitsTableCreateCompanionBuilder,
      $$LimitsTableUpdateCompanionBuilder,
      (LimitRow, BaseReferences<_$AppDatabase, $LimitsTable, LimitRow>),
      LimitRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$BudgetMonthsTableTableManager get budgetMonths =>
      $$BudgetMonthsTableTableManager(_db, _db.budgetMonths);
  $$SalaryRatesTableTableManager get salaryRates =>
      $$SalaryRatesTableTableManager(_db, _db.salaryRates);
  $$FixedSeriesTableTableManager get fixedSeries =>
      $$FixedSeriesTableTableManager(_db, _db.fixedSeries);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$FixedItemsTableTableManager get fixedItems =>
      $$FixedItemsTableTableManager(_db, _db.fixedItems);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$BalanceChecksTableTableManager get balanceChecks =>
      $$BalanceChecksTableTableManager(_db, _db.balanceChecks);
  $$GoalMovesTableTableManager get goalMoves =>
      $$GoalMovesTableTableManager(_db, _db.goalMoves);
  $$GoalAmountsTableTableManager get goalAmounts =>
      $$GoalAmountsTableTableManager(_db, _db.goalAmounts);
  $$LimitsTableTableManager get limits =>
      $$LimitsTableTableManager(_db, _db.limits);
}
