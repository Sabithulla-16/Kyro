// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ModelsTable extends Models with TableInfo<$ModelsTable, Model> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repositoryIdMeta = const VerificationMeta(
    'repositoryId',
  );
  @override
  late final GeneratedColumn<String> repositoryId = GeneratedColumn<String>(
    'repository_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelNameMeta = const VerificationMeta(
    'modelName',
  );
  @override
  late final GeneratedColumn<String> modelName = GeneratedColumn<String>(
    'model_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publisherMeta = const VerificationMeta(
    'publisher',
  );
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _architectureMeta = const VerificationMeta(
    'architecture',
  );
  @override
  late final GeneratedColumn<String> architecture = GeneratedColumn<String>(
    'architecture',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _parameterCountMeta = const VerificationMeta(
    'parameterCount',
  );
  @override
  late final GeneratedColumn<String> parameterCount = GeneratedColumn<String>(
    'parameter_count',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Unknown'),
  );
  static const VerificationMeta _modelTypeMeta = const VerificationMeta(
    'modelType',
  );
  @override
  late final GeneratedColumn<String> modelType = GeneratedColumn<String>(
    'model_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('text'),
  );
  static const VerificationMeta _localModelPathMeta = const VerificationMeta(
    'localModelPath',
  );
  @override
  late final GeneratedColumn<String> localModelPath = GeneratedColumn<String>(
    'local_model_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantizationMeta = const VerificationMeta(
    'quantization',
  );
  @override
  late final GeneratedColumn<String> quantization = GeneratedColumn<String>(
    'quantization',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('main'),
  );
  static const VerificationMeta _licenceMeta = const VerificationMeta(
    'licence',
  );
  @override
  late final GeneratedColumn<String> licence = GeneratedColumn<String>(
    'licence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Unknown'),
  );
  static const VerificationMeta _chatTemplateMeta = const VerificationMeta(
    'chatTemplate',
  );
  @override
  late final GeneratedColumn<String> chatTemplate = GeneratedColumn<String>(
    'chat_template',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasVisionProjectorMeta =
      const VerificationMeta('hasVisionProjector');
  @override
  late final GeneratedColumn<bool> hasVisionProjector = GeneratedColumn<bool>(
    'has_vision_projector',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_vision_projector" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<DateTime> installedAt = GeneratedColumn<DateTime>(
    'installed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isInstalledMeta = const VerificationMeta(
    'isInstalled',
  );
  @override
  late final GeneratedColumn<bool> isInstalled = GeneratedColumn<bool>(
    'is_installed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_installed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isLoadedMeta = const VerificationMeta(
    'isLoaded',
  );
  @override
  late final GeneratedColumn<bool> isLoaded = GeneratedColumn<bool>(
    'is_loaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_loaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    repositoryId,
    modelName,
    publisher,
    architecture,
    parameterCount,
    modelType,
    localModelPath,
    quantization,
    revision,
    licence,
    chatTemplate,
    fileSize,
    hasVisionProjector,
    installedAt,
    lastUsedAt,
    isInstalled,
    isLoaded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'models';
  @override
  VerificationContext validateIntegrity(
    Insertable<Model> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('repository_id')) {
      context.handle(
        _repositoryIdMeta,
        repositoryId.isAcceptableOrUnknown(
          data['repository_id']!,
          _repositoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repositoryIdMeta);
    }
    if (data.containsKey('model_name')) {
      context.handle(
        _modelNameMeta,
        modelName.isAcceptableOrUnknown(data['model_name']!, _modelNameMeta),
      );
    } else if (isInserting) {
      context.missing(_modelNameMeta);
    }
    if (data.containsKey('publisher')) {
      context.handle(
        _publisherMeta,
        publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta),
      );
    } else if (isInserting) {
      context.missing(_publisherMeta);
    }
    if (data.containsKey('architecture')) {
      context.handle(
        _architectureMeta,
        architecture.isAcceptableOrUnknown(
          data['architecture']!,
          _architectureMeta,
        ),
      );
    }
    if (data.containsKey('parameter_count')) {
      context.handle(
        _parameterCountMeta,
        parameterCount.isAcceptableOrUnknown(
          data['parameter_count']!,
          _parameterCountMeta,
        ),
      );
    }
    if (data.containsKey('model_type')) {
      context.handle(
        _modelTypeMeta,
        modelType.isAcceptableOrUnknown(data['model_type']!, _modelTypeMeta),
      );
    }
    if (data.containsKey('local_model_path')) {
      context.handle(
        _localModelPathMeta,
        localModelPath.isAcceptableOrUnknown(
          data['local_model_path']!,
          _localModelPathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localModelPathMeta);
    }
    if (data.containsKey('quantization')) {
      context.handle(
        _quantizationMeta,
        quantization.isAcceptableOrUnknown(
          data['quantization']!,
          _quantizationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantizationMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('licence')) {
      context.handle(
        _licenceMeta,
        licence.isAcceptableOrUnknown(data['licence']!, _licenceMeta),
      );
    }
    if (data.containsKey('chat_template')) {
      context.handle(
        _chatTemplateMeta,
        chatTemplate.isAcceptableOrUnknown(
          data['chat_template']!,
          _chatTemplateMeta,
        ),
      );
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('has_vision_projector')) {
      context.handle(
        _hasVisionProjectorMeta,
        hasVisionProjector.isAcceptableOrUnknown(
          data['has_vision_projector']!,
          _hasVisionProjectorMeta,
        ),
      );
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    }
    if (data.containsKey('is_installed')) {
      context.handle(
        _isInstalledMeta,
        isInstalled.isAcceptableOrUnknown(
          data['is_installed']!,
          _isInstalledMeta,
        ),
      );
    }
    if (data.containsKey('is_loaded')) {
      context.handle(
        _isLoadedMeta,
        isLoaded.isAcceptableOrUnknown(data['is_loaded']!, _isLoadedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Model map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Model(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      repositoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repository_id'],
      )!,
      modelName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_name'],
      )!,
      publisher: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publisher'],
      )!,
      architecture: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}architecture'],
      )!,
      parameterCount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parameter_count'],
      )!,
      modelType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_type'],
      )!,
      localModelPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_model_path'],
      )!,
      quantization: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantization'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      )!,
      licence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}licence'],
      )!,
      chatTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_template'],
      ),
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      hasVisionProjector: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_vision_projector'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}installed_at'],
      ),
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      ),
      isInstalled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_installed'],
      )!,
      isLoaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_loaded'],
      )!,
    );
  }

  @override
  $ModelsTable createAlias(String alias) {
    return $ModelsTable(attachedDatabase, alias);
  }
}

class Model extends DataClass implements Insertable<Model> {
  final String id;
  final String repositoryId;
  final String modelName;
  final String publisher;
  final String architecture;
  final String parameterCount;
  final String modelType;
  final String localModelPath;
  final String quantization;
  final String revision;
  final String licence;
  final String? chatTemplate;
  final int fileSize;
  final bool hasVisionProjector;
  final DateTime? installedAt;
  final DateTime? lastUsedAt;
  final bool isInstalled;
  final bool isLoaded;
  const Model({
    required this.id,
    required this.repositoryId,
    required this.modelName,
    required this.publisher,
    required this.architecture,
    required this.parameterCount,
    required this.modelType,
    required this.localModelPath,
    required this.quantization,
    required this.revision,
    required this.licence,
    this.chatTemplate,
    required this.fileSize,
    required this.hasVisionProjector,
    this.installedAt,
    this.lastUsedAt,
    required this.isInstalled,
    required this.isLoaded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['repository_id'] = Variable<String>(repositoryId);
    map['model_name'] = Variable<String>(modelName);
    map['publisher'] = Variable<String>(publisher);
    map['architecture'] = Variable<String>(architecture);
    map['parameter_count'] = Variable<String>(parameterCount);
    map['model_type'] = Variable<String>(modelType);
    map['local_model_path'] = Variable<String>(localModelPath);
    map['quantization'] = Variable<String>(quantization);
    map['revision'] = Variable<String>(revision);
    map['licence'] = Variable<String>(licence);
    if (!nullToAbsent || chatTemplate != null) {
      map['chat_template'] = Variable<String>(chatTemplate);
    }
    map['file_size'] = Variable<int>(fileSize);
    map['has_vision_projector'] = Variable<bool>(hasVisionProjector);
    if (!nullToAbsent || installedAt != null) {
      map['installed_at'] = Variable<DateTime>(installedAt);
    }
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    map['is_installed'] = Variable<bool>(isInstalled);
    map['is_loaded'] = Variable<bool>(isLoaded);
    return map;
  }

  ModelsCompanion toCompanion(bool nullToAbsent) {
    return ModelsCompanion(
      id: Value(id),
      repositoryId: Value(repositoryId),
      modelName: Value(modelName),
      publisher: Value(publisher),
      architecture: Value(architecture),
      parameterCount: Value(parameterCount),
      modelType: Value(modelType),
      localModelPath: Value(localModelPath),
      quantization: Value(quantization),
      revision: Value(revision),
      licence: Value(licence),
      chatTemplate: chatTemplate == null && nullToAbsent
          ? const Value.absent()
          : Value(chatTemplate),
      fileSize: Value(fileSize),
      hasVisionProjector: Value(hasVisionProjector),
      installedAt: installedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(installedAt),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
      isInstalled: Value(isInstalled),
      isLoaded: Value(isLoaded),
    );
  }

  factory Model.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Model(
      id: serializer.fromJson<String>(json['id']),
      repositoryId: serializer.fromJson<String>(json['repositoryId']),
      modelName: serializer.fromJson<String>(json['modelName']),
      publisher: serializer.fromJson<String>(json['publisher']),
      architecture: serializer.fromJson<String>(json['architecture']),
      parameterCount: serializer.fromJson<String>(json['parameterCount']),
      modelType: serializer.fromJson<String>(json['modelType']),
      localModelPath: serializer.fromJson<String>(json['localModelPath']),
      quantization: serializer.fromJson<String>(json['quantization']),
      revision: serializer.fromJson<String>(json['revision']),
      licence: serializer.fromJson<String>(json['licence']),
      chatTemplate: serializer.fromJson<String?>(json['chatTemplate']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      hasVisionProjector: serializer.fromJson<bool>(json['hasVisionProjector']),
      installedAt: serializer.fromJson<DateTime?>(json['installedAt']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
      isInstalled: serializer.fromJson<bool>(json['isInstalled']),
      isLoaded: serializer.fromJson<bool>(json['isLoaded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'repositoryId': serializer.toJson<String>(repositoryId),
      'modelName': serializer.toJson<String>(modelName),
      'publisher': serializer.toJson<String>(publisher),
      'architecture': serializer.toJson<String>(architecture),
      'parameterCount': serializer.toJson<String>(parameterCount),
      'modelType': serializer.toJson<String>(modelType),
      'localModelPath': serializer.toJson<String>(localModelPath),
      'quantization': serializer.toJson<String>(quantization),
      'revision': serializer.toJson<String>(revision),
      'licence': serializer.toJson<String>(licence),
      'chatTemplate': serializer.toJson<String?>(chatTemplate),
      'fileSize': serializer.toJson<int>(fileSize),
      'hasVisionProjector': serializer.toJson<bool>(hasVisionProjector),
      'installedAt': serializer.toJson<DateTime?>(installedAt),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
      'isInstalled': serializer.toJson<bool>(isInstalled),
      'isLoaded': serializer.toJson<bool>(isLoaded),
    };
  }

  Model copyWith({
    String? id,
    String? repositoryId,
    String? modelName,
    String? publisher,
    String? architecture,
    String? parameterCount,
    String? modelType,
    String? localModelPath,
    String? quantization,
    String? revision,
    String? licence,
    Value<String?> chatTemplate = const Value.absent(),
    int? fileSize,
    bool? hasVisionProjector,
    Value<DateTime?> installedAt = const Value.absent(),
    Value<DateTime?> lastUsedAt = const Value.absent(),
    bool? isInstalled,
    bool? isLoaded,
  }) => Model(
    id: id ?? this.id,
    repositoryId: repositoryId ?? this.repositoryId,
    modelName: modelName ?? this.modelName,
    publisher: publisher ?? this.publisher,
    architecture: architecture ?? this.architecture,
    parameterCount: parameterCount ?? this.parameterCount,
    modelType: modelType ?? this.modelType,
    localModelPath: localModelPath ?? this.localModelPath,
    quantization: quantization ?? this.quantization,
    revision: revision ?? this.revision,
    licence: licence ?? this.licence,
    chatTemplate: chatTemplate.present ? chatTemplate.value : this.chatTemplate,
    fileSize: fileSize ?? this.fileSize,
    hasVisionProjector: hasVisionProjector ?? this.hasVisionProjector,
    installedAt: installedAt.present ? installedAt.value : this.installedAt,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
    isInstalled: isInstalled ?? this.isInstalled,
    isLoaded: isLoaded ?? this.isLoaded,
  );
  Model copyWithCompanion(ModelsCompanion data) {
    return Model(
      id: data.id.present ? data.id.value : this.id,
      repositoryId: data.repositoryId.present
          ? data.repositoryId.value
          : this.repositoryId,
      modelName: data.modelName.present ? data.modelName.value : this.modelName,
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      architecture: data.architecture.present
          ? data.architecture.value
          : this.architecture,
      parameterCount: data.parameterCount.present
          ? data.parameterCount.value
          : this.parameterCount,
      modelType: data.modelType.present ? data.modelType.value : this.modelType,
      localModelPath: data.localModelPath.present
          ? data.localModelPath.value
          : this.localModelPath,
      quantization: data.quantization.present
          ? data.quantization.value
          : this.quantization,
      revision: data.revision.present ? data.revision.value : this.revision,
      licence: data.licence.present ? data.licence.value : this.licence,
      chatTemplate: data.chatTemplate.present
          ? data.chatTemplate.value
          : this.chatTemplate,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      hasVisionProjector: data.hasVisionProjector.present
          ? data.hasVisionProjector.value
          : this.hasVisionProjector,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      isInstalled: data.isInstalled.present
          ? data.isInstalled.value
          : this.isInstalled,
      isLoaded: data.isLoaded.present ? data.isLoaded.value : this.isLoaded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Model(')
          ..write('id: $id, ')
          ..write('repositoryId: $repositoryId, ')
          ..write('modelName: $modelName, ')
          ..write('publisher: $publisher, ')
          ..write('architecture: $architecture, ')
          ..write('parameterCount: $parameterCount, ')
          ..write('modelType: $modelType, ')
          ..write('localModelPath: $localModelPath, ')
          ..write('quantization: $quantization, ')
          ..write('revision: $revision, ')
          ..write('licence: $licence, ')
          ..write('chatTemplate: $chatTemplate, ')
          ..write('fileSize: $fileSize, ')
          ..write('hasVisionProjector: $hasVisionProjector, ')
          ..write('installedAt: $installedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('isInstalled: $isInstalled, ')
          ..write('isLoaded: $isLoaded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    repositoryId,
    modelName,
    publisher,
    architecture,
    parameterCount,
    modelType,
    localModelPath,
    quantization,
    revision,
    licence,
    chatTemplate,
    fileSize,
    hasVisionProjector,
    installedAt,
    lastUsedAt,
    isInstalled,
    isLoaded,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Model &&
          other.id == this.id &&
          other.repositoryId == this.repositoryId &&
          other.modelName == this.modelName &&
          other.publisher == this.publisher &&
          other.architecture == this.architecture &&
          other.parameterCount == this.parameterCount &&
          other.modelType == this.modelType &&
          other.localModelPath == this.localModelPath &&
          other.quantization == this.quantization &&
          other.revision == this.revision &&
          other.licence == this.licence &&
          other.chatTemplate == this.chatTemplate &&
          other.fileSize == this.fileSize &&
          other.hasVisionProjector == this.hasVisionProjector &&
          other.installedAt == this.installedAt &&
          other.lastUsedAt == this.lastUsedAt &&
          other.isInstalled == this.isInstalled &&
          other.isLoaded == this.isLoaded);
}

class ModelsCompanion extends UpdateCompanion<Model> {
  final Value<String> id;
  final Value<String> repositoryId;
  final Value<String> modelName;
  final Value<String> publisher;
  final Value<String> architecture;
  final Value<String> parameterCount;
  final Value<String> modelType;
  final Value<String> localModelPath;
  final Value<String> quantization;
  final Value<String> revision;
  final Value<String> licence;
  final Value<String?> chatTemplate;
  final Value<int> fileSize;
  final Value<bool> hasVisionProjector;
  final Value<DateTime?> installedAt;
  final Value<DateTime?> lastUsedAt;
  final Value<bool> isInstalled;
  final Value<bool> isLoaded;
  final Value<int> rowid;
  const ModelsCompanion({
    this.id = const Value.absent(),
    this.repositoryId = const Value.absent(),
    this.modelName = const Value.absent(),
    this.publisher = const Value.absent(),
    this.architecture = const Value.absent(),
    this.parameterCount = const Value.absent(),
    this.modelType = const Value.absent(),
    this.localModelPath = const Value.absent(),
    this.quantization = const Value.absent(),
    this.revision = const Value.absent(),
    this.licence = const Value.absent(),
    this.chatTemplate = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.hasVisionProjector = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.isInstalled = const Value.absent(),
    this.isLoaded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModelsCompanion.insert({
    required String id,
    required String repositoryId,
    required String modelName,
    required String publisher,
    this.architecture = const Value.absent(),
    this.parameterCount = const Value.absent(),
    this.modelType = const Value.absent(),
    required String localModelPath,
    required String quantization,
    this.revision = const Value.absent(),
    this.licence = const Value.absent(),
    this.chatTemplate = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.hasVisionProjector = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.isInstalled = const Value.absent(),
    this.isLoaded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       repositoryId = Value(repositoryId),
       modelName = Value(modelName),
       publisher = Value(publisher),
       localModelPath = Value(localModelPath),
       quantization = Value(quantization);
  static Insertable<Model> custom({
    Expression<String>? id,
    Expression<String>? repositoryId,
    Expression<String>? modelName,
    Expression<String>? publisher,
    Expression<String>? architecture,
    Expression<String>? parameterCount,
    Expression<String>? modelType,
    Expression<String>? localModelPath,
    Expression<String>? quantization,
    Expression<String>? revision,
    Expression<String>? licence,
    Expression<String>? chatTemplate,
    Expression<int>? fileSize,
    Expression<bool>? hasVisionProjector,
    Expression<DateTime>? installedAt,
    Expression<DateTime>? lastUsedAt,
    Expression<bool>? isInstalled,
    Expression<bool>? isLoaded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repositoryId != null) 'repository_id': repositoryId,
      if (modelName != null) 'model_name': modelName,
      if (publisher != null) 'publisher': publisher,
      if (architecture != null) 'architecture': architecture,
      if (parameterCount != null) 'parameter_count': parameterCount,
      if (modelType != null) 'model_type': modelType,
      if (localModelPath != null) 'local_model_path': localModelPath,
      if (quantization != null) 'quantization': quantization,
      if (revision != null) 'revision': revision,
      if (licence != null) 'licence': licence,
      if (chatTemplate != null) 'chat_template': chatTemplate,
      if (fileSize != null) 'file_size': fileSize,
      if (hasVisionProjector != null)
        'has_vision_projector': hasVisionProjector,
      if (installedAt != null) 'installed_at': installedAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (isInstalled != null) 'is_installed': isInstalled,
      if (isLoaded != null) 'is_loaded': isLoaded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModelsCompanion copyWith({
    Value<String>? id,
    Value<String>? repositoryId,
    Value<String>? modelName,
    Value<String>? publisher,
    Value<String>? architecture,
    Value<String>? parameterCount,
    Value<String>? modelType,
    Value<String>? localModelPath,
    Value<String>? quantization,
    Value<String>? revision,
    Value<String>? licence,
    Value<String?>? chatTemplate,
    Value<int>? fileSize,
    Value<bool>? hasVisionProjector,
    Value<DateTime?>? installedAt,
    Value<DateTime?>? lastUsedAt,
    Value<bool>? isInstalled,
    Value<bool>? isLoaded,
    Value<int>? rowid,
  }) {
    return ModelsCompanion(
      id: id ?? this.id,
      repositoryId: repositoryId ?? this.repositoryId,
      modelName: modelName ?? this.modelName,
      publisher: publisher ?? this.publisher,
      architecture: architecture ?? this.architecture,
      parameterCount: parameterCount ?? this.parameterCount,
      modelType: modelType ?? this.modelType,
      localModelPath: localModelPath ?? this.localModelPath,
      quantization: quantization ?? this.quantization,
      revision: revision ?? this.revision,
      licence: licence ?? this.licence,
      chatTemplate: chatTemplate ?? this.chatTemplate,
      fileSize: fileSize ?? this.fileSize,
      hasVisionProjector: hasVisionProjector ?? this.hasVisionProjector,
      installedAt: installedAt ?? this.installedAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      isInstalled: isInstalled ?? this.isInstalled,
      isLoaded: isLoaded ?? this.isLoaded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (repositoryId.present) {
      map['repository_id'] = Variable<String>(repositoryId.value);
    }
    if (modelName.present) {
      map['model_name'] = Variable<String>(modelName.value);
    }
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (architecture.present) {
      map['architecture'] = Variable<String>(architecture.value);
    }
    if (parameterCount.present) {
      map['parameter_count'] = Variable<String>(parameterCount.value);
    }
    if (modelType.present) {
      map['model_type'] = Variable<String>(modelType.value);
    }
    if (localModelPath.present) {
      map['local_model_path'] = Variable<String>(localModelPath.value);
    }
    if (quantization.present) {
      map['quantization'] = Variable<String>(quantization.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    if (licence.present) {
      map['licence'] = Variable<String>(licence.value);
    }
    if (chatTemplate.present) {
      map['chat_template'] = Variable<String>(chatTemplate.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (hasVisionProjector.present) {
      map['has_vision_projector'] = Variable<bool>(hasVisionProjector.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<DateTime>(installedAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (isInstalled.present) {
      map['is_installed'] = Variable<bool>(isInstalled.value);
    }
    if (isLoaded.present) {
      map['is_loaded'] = Variable<bool>(isLoaded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelsCompanion(')
          ..write('id: $id, ')
          ..write('repositoryId: $repositoryId, ')
          ..write('modelName: $modelName, ')
          ..write('publisher: $publisher, ')
          ..write('architecture: $architecture, ')
          ..write('parameterCount: $parameterCount, ')
          ..write('modelType: $modelType, ')
          ..write('localModelPath: $localModelPath, ')
          ..write('quantization: $quantization, ')
          ..write('revision: $revision, ')
          ..write('licence: $licence, ')
          ..write('chatTemplate: $chatTemplate, ')
          ..write('fileSize: $fileSize, ')
          ..write('hasVisionProjector: $hasVisionProjector, ')
          ..write('installedAt: $installedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('isInstalled: $isInstalled, ')
          ..write('isLoaded: $isLoaded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ModelFilesTable extends ModelFiles
    with TableInfo<$ModelFilesTable, ModelFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES models (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _filenameMeta = const VerificationMeta(
    'filename',
  );
  @override
  late final GeneratedColumn<String> filename = GeneratedColumn<String>(
    'filename',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileTypeMeta = const VerificationMeta(
    'fileType',
  );
  @override
  late final GeneratedColumn<String> fileType = GeneratedColumn<String>(
    'file_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downloadStatusMeta = const VerificationMeta(
    'downloadStatus',
  );
  @override
  late final GeneratedColumn<String> downloadStatus = GeneratedColumn<String>(
    'download_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    modelId,
    filename,
    filePath,
    fileType,
    fileSize,
    checksum,
    downloadStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModelFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modelIdMeta);
    }
    if (data.containsKey('filename')) {
      context.handle(
        _filenameMeta,
        filename.isAcceptableOrUnknown(data['filename']!, _filenameMeta),
      );
    } else if (isInserting) {
      context.missing(_filenameMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_type')) {
      context.handle(
        _fileTypeMeta,
        fileType.isAcceptableOrUnknown(data['file_type']!, _fileTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_fileTypeMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    }
    if (data.containsKey('download_status')) {
      context.handle(
        _downloadStatusMeta,
        downloadStatus.isAcceptableOrUnknown(
          data['download_status']!,
          _downloadStatusMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModelFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelFile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      )!,
      filename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filename'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      fileType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_type'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      ),
      downloadStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_status'],
      )!,
    );
  }

  @override
  $ModelFilesTable createAlias(String alias) {
    return $ModelFilesTable(attachedDatabase, alias);
  }
}

class ModelFile extends DataClass implements Insertable<ModelFile> {
  final String id;
  final String modelId;
  final String filename;
  final String filePath;
  final String fileType;
  final int fileSize;
  final String? checksum;
  final String downloadStatus;
  const ModelFile({
    required this.id,
    required this.modelId,
    required this.filename,
    required this.filePath,
    required this.fileType,
    required this.fileSize,
    this.checksum,
    required this.downloadStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['model_id'] = Variable<String>(modelId);
    map['filename'] = Variable<String>(filename);
    map['file_path'] = Variable<String>(filePath);
    map['file_type'] = Variable<String>(fileType);
    map['file_size'] = Variable<int>(fileSize);
    if (!nullToAbsent || checksum != null) {
      map['checksum'] = Variable<String>(checksum);
    }
    map['download_status'] = Variable<String>(downloadStatus);
    return map;
  }

  ModelFilesCompanion toCompanion(bool nullToAbsent) {
    return ModelFilesCompanion(
      id: Value(id),
      modelId: Value(modelId),
      filename: Value(filename),
      filePath: Value(filePath),
      fileType: Value(fileType),
      fileSize: Value(fileSize),
      checksum: checksum == null && nullToAbsent
          ? const Value.absent()
          : Value(checksum),
      downloadStatus: Value(downloadStatus),
    );
  }

  factory ModelFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelFile(
      id: serializer.fromJson<String>(json['id']),
      modelId: serializer.fromJson<String>(json['modelId']),
      filename: serializer.fromJson<String>(json['filename']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileType: serializer.fromJson<String>(json['fileType']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      checksum: serializer.fromJson<String?>(json['checksum']),
      downloadStatus: serializer.fromJson<String>(json['downloadStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modelId': serializer.toJson<String>(modelId),
      'filename': serializer.toJson<String>(filename),
      'filePath': serializer.toJson<String>(filePath),
      'fileType': serializer.toJson<String>(fileType),
      'fileSize': serializer.toJson<int>(fileSize),
      'checksum': serializer.toJson<String?>(checksum),
      'downloadStatus': serializer.toJson<String>(downloadStatus),
    };
  }

  ModelFile copyWith({
    String? id,
    String? modelId,
    String? filename,
    String? filePath,
    String? fileType,
    int? fileSize,
    Value<String?> checksum = const Value.absent(),
    String? downloadStatus,
  }) => ModelFile(
    id: id ?? this.id,
    modelId: modelId ?? this.modelId,
    filename: filename ?? this.filename,
    filePath: filePath ?? this.filePath,
    fileType: fileType ?? this.fileType,
    fileSize: fileSize ?? this.fileSize,
    checksum: checksum.present ? checksum.value : this.checksum,
    downloadStatus: downloadStatus ?? this.downloadStatus,
  );
  ModelFile copyWithCompanion(ModelFilesCompanion data) {
    return ModelFile(
      id: data.id.present ? data.id.value : this.id,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      filename: data.filename.present ? data.filename.value : this.filename,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileType: data.fileType.present ? data.fileType.value : this.fileType,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      downloadStatus: data.downloadStatus.present
          ? data.downloadStatus.value
          : this.downloadStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelFile(')
          ..write('id: $id, ')
          ..write('modelId: $modelId, ')
          ..write('filename: $filename, ')
          ..write('filePath: $filePath, ')
          ..write('fileType: $fileType, ')
          ..write('fileSize: $fileSize, ')
          ..write('checksum: $checksum, ')
          ..write('downloadStatus: $downloadStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    modelId,
    filename,
    filePath,
    fileType,
    fileSize,
    checksum,
    downloadStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelFile &&
          other.id == this.id &&
          other.modelId == this.modelId &&
          other.filename == this.filename &&
          other.filePath == this.filePath &&
          other.fileType == this.fileType &&
          other.fileSize == this.fileSize &&
          other.checksum == this.checksum &&
          other.downloadStatus == this.downloadStatus);
}

class ModelFilesCompanion extends UpdateCompanion<ModelFile> {
  final Value<String> id;
  final Value<String> modelId;
  final Value<String> filename;
  final Value<String> filePath;
  final Value<String> fileType;
  final Value<int> fileSize;
  final Value<String?> checksum;
  final Value<String> downloadStatus;
  final Value<int> rowid;
  const ModelFilesCompanion({
    this.id = const Value.absent(),
    this.modelId = const Value.absent(),
    this.filename = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileType = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.checksum = const Value.absent(),
    this.downloadStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModelFilesCompanion.insert({
    required String id,
    required String modelId,
    required String filename,
    required String filePath,
    required String fileType,
    this.fileSize = const Value.absent(),
    this.checksum = const Value.absent(),
    this.downloadStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       modelId = Value(modelId),
       filename = Value(filename),
       filePath = Value(filePath),
       fileType = Value(fileType);
  static Insertable<ModelFile> custom({
    Expression<String>? id,
    Expression<String>? modelId,
    Expression<String>? filename,
    Expression<String>? filePath,
    Expression<String>? fileType,
    Expression<int>? fileSize,
    Expression<String>? checksum,
    Expression<String>? downloadStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modelId != null) 'model_id': modelId,
      if (filename != null) 'filename': filename,
      if (filePath != null) 'file_path': filePath,
      if (fileType != null) 'file_type': fileType,
      if (fileSize != null) 'file_size': fileSize,
      if (checksum != null) 'checksum': checksum,
      if (downloadStatus != null) 'download_status': downloadStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModelFilesCompanion copyWith({
    Value<String>? id,
    Value<String>? modelId,
    Value<String>? filename,
    Value<String>? filePath,
    Value<String>? fileType,
    Value<int>? fileSize,
    Value<String?>? checksum,
    Value<String>? downloadStatus,
    Value<int>? rowid,
  }) {
    return ModelFilesCompanion(
      id: id ?? this.id,
      modelId: modelId ?? this.modelId,
      filename: filename ?? this.filename,
      filePath: filePath ?? this.filePath,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      checksum: checksum ?? this.checksum,
      downloadStatus: downloadStatus ?? this.downloadStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (filename.present) {
      map['filename'] = Variable<String>(filename.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileType.present) {
      map['file_type'] = Variable<String>(fileType.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (downloadStatus.present) {
      map['download_status'] = Variable<String>(downloadStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelFilesCompanion(')
          ..write('id: $id, ')
          ..write('modelId: $modelId, ')
          ..write('filename: $filename, ')
          ..write('filePath: $filePath, ')
          ..write('fileType: $fileType, ')
          ..write('fileSize: $fileSize, ')
          ..write('checksum: $checksum, ')
          ..write('downloadStatus: $downloadStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConversationsTable extends Conversations
    with TableInfo<$ConversationsTable, Conversation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _activeModelIdMeta = const VerificationMeta(
    'activeModelId',
  );
  @override
  late final GeneratedColumn<String> activeModelId = GeneratedColumn<String>(
    'active_model_id',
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
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    activeModelId,
    createdAt,
    updatedAt,
    isPinned,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conversation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('active_model_id')) {
      context.handle(
        _activeModelIdMeta,
        activeModelId.isAcceptableOrUnknown(
          data['active_model_id']!,
          _activeModelIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conversation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conversation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      activeModelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_model_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
    );
  }

  @override
  $ConversationsTable createAlias(String alias) {
    return $ConversationsTable(attachedDatabase, alias);
  }
}

class Conversation extends DataClass implements Insertable<Conversation> {
  final String id;
  final String title;
  final String? activeModelId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPinned;
  const Conversation({
    required this.id,
    required this.title,
    this.activeModelId,
    required this.createdAt,
    required this.updatedAt,
    required this.isPinned,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || activeModelId != null) {
      map['active_model_id'] = Variable<String>(activeModelId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_pinned'] = Variable<bool>(isPinned);
    return map;
  }

  ConversationsCompanion toCompanion(bool nullToAbsent) {
    return ConversationsCompanion(
      id: Value(id),
      title: Value(title),
      activeModelId: activeModelId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeModelId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      isPinned: Value(isPinned),
    );
  }

  factory Conversation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conversation(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      activeModelId: serializer.fromJson<String?>(json['activeModelId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'activeModelId': serializer.toJson<String?>(activeModelId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isPinned': serializer.toJson<bool>(isPinned),
    };
  }

  Conversation copyWith({
    String? id,
    String? title,
    Value<String?> activeModelId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPinned,
  }) => Conversation(
    id: id ?? this.id,
    title: title ?? this.title,
    activeModelId: activeModelId.present
        ? activeModelId.value
        : this.activeModelId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isPinned: isPinned ?? this.isPinned,
  );
  Conversation copyWithCompanion(ConversationsCompanion data) {
    return Conversation(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      activeModelId: data.activeModelId.present
          ? data.activeModelId.value
          : this.activeModelId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conversation(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('activeModelId: $activeModelId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isPinned: $isPinned')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, activeModelId, createdAt, updatedAt, isPinned);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conversation &&
          other.id == this.id &&
          other.title == this.title &&
          other.activeModelId == this.activeModelId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.isPinned == this.isPinned);
}

class ConversationsCompanion extends UpdateCompanion<Conversation> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> activeModelId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> isPinned;
  final Value<int> rowid;
  const ConversationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.activeModelId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConversationsCompanion.insert({
    required String id,
    required String title,
    this.activeModelId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.isPinned = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Conversation> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? activeModelId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isPinned,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (activeModelId != null) 'active_model_id': activeModelId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isPinned != null) 'is_pinned': isPinned,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConversationsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? activeModelId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? isPinned,
    Value<int>? rowid,
  }) {
    return ConversationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      activeModelId: activeModelId ?? this.activeModelId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (activeModelId.present) {
      map['active_model_id'] = Variable<String>(activeModelId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('activeModelId: $activeModelId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isPinned: $isPinned, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages with TableInfo<$MessagesTable, Message> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES conversations (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generationDurationMsMeta =
      const VerificationMeta('generationDurationMs');
  @override
  late final GeneratedColumn<int> generationDurationMs = GeneratedColumn<int>(
    'generation_duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tokenCountMeta = const VerificationMeta(
    'tokenCount',
  );
  @override
  late final GeneratedColumn<int> tokenCount = GeneratedColumn<int>(
    'token_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _modelNameMeta = const VerificationMeta(
    'modelName',
  );
  @override
  late final GeneratedColumn<String> modelName = GeneratedColumn<String>(
    'model_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversationId,
    role,
    content,
    createdAt,
    generationDurationMs,
    tokenCount,
    modelName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Message> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('generation_duration_ms')) {
      context.handle(
        _generationDurationMsMeta,
        generationDurationMs.isAcceptableOrUnknown(
          data['generation_duration_ms']!,
          _generationDurationMsMeta,
        ),
      );
    }
    if (data.containsKey('token_count')) {
      context.handle(
        _tokenCountMeta,
        tokenCount.isAcceptableOrUnknown(data['token_count']!, _tokenCountMeta),
      );
    }
    if (data.containsKey('model_name')) {
      context.handle(
        _modelNameMeta,
        modelName.isAcceptableOrUnknown(data['model_name']!, _modelNameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Message map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Message(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      generationDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation_duration_ms'],
      )!,
      tokenCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}token_count'],
      )!,
      modelName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_name'],
      ),
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }
}

class Message extends DataClass implements Insertable<Message> {
  final String id;
  final String conversationId;
  final String role;
  final String content;
  final DateTime createdAt;
  final int generationDurationMs;
  final int tokenCount;
  final String? modelName;
  const Message({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.createdAt,
    required this.generationDurationMs,
    required this.tokenCount,
    this.modelName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_id'] = Variable<String>(conversationId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['generation_duration_ms'] = Variable<int>(generationDurationMs);
    map['token_count'] = Variable<int>(tokenCount);
    if (!nullToAbsent || modelName != null) {
      map['model_name'] = Variable<String>(modelName);
    }
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      role: Value(role),
      content: Value(content),
      createdAt: Value(createdAt),
      generationDurationMs: Value(generationDurationMs),
      tokenCount: Value(tokenCount),
      modelName: modelName == null && nullToAbsent
          ? const Value.absent()
          : Value(modelName),
    );
  }

  factory Message.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Message(
      id: serializer.fromJson<String>(json['id']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      generationDurationMs: serializer.fromJson<int>(
        json['generationDurationMs'],
      ),
      tokenCount: serializer.fromJson<int>(json['tokenCount']),
      modelName: serializer.fromJson<String?>(json['modelName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationId': serializer.toJson<String>(conversationId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'generationDurationMs': serializer.toJson<int>(generationDurationMs),
      'tokenCount': serializer.toJson<int>(tokenCount),
      'modelName': serializer.toJson<String?>(modelName),
    };
  }

  Message copyWith({
    String? id,
    String? conversationId,
    String? role,
    String? content,
    DateTime? createdAt,
    int? generationDurationMs,
    int? tokenCount,
    Value<String?> modelName = const Value.absent(),
  }) => Message(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    role: role ?? this.role,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
    generationDurationMs: generationDurationMs ?? this.generationDurationMs,
    tokenCount: tokenCount ?? this.tokenCount,
    modelName: modelName.present ? modelName.value : this.modelName,
  );
  Message copyWithCompanion(MessagesCompanion data) {
    return Message(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      generationDurationMs: data.generationDurationMs.present
          ? data.generationDurationMs.value
          : this.generationDurationMs,
      tokenCount: data.tokenCount.present
          ? data.tokenCount.value
          : this.tokenCount,
      modelName: data.modelName.present ? data.modelName.value : this.modelName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Message(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('generationDurationMs: $generationDurationMs, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('modelName: $modelName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversationId,
    role,
    content,
    createdAt,
    generationDurationMs,
    tokenCount,
    modelName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Message &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.role == this.role &&
          other.content == this.content &&
          other.createdAt == this.createdAt &&
          other.generationDurationMs == this.generationDurationMs &&
          other.tokenCount == this.tokenCount &&
          other.modelName == this.modelName);
}

class MessagesCompanion extends UpdateCompanion<Message> {
  final Value<String> id;
  final Value<String> conversationId;
  final Value<String> role;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<int> generationDurationMs;
  final Value<int> tokenCount;
  final Value<String?> modelName;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.generationDurationMs = const Value.absent(),
    this.tokenCount = const Value.absent(),
    this.modelName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    required String conversationId,
    required String role,
    required String content,
    required DateTime createdAt,
    this.generationDurationMs = const Value.absent(),
    this.tokenCount = const Value.absent(),
    this.modelName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationId = Value(conversationId),
       role = Value(role),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<Message> custom({
    Expression<String>? id,
    Expression<String>? conversationId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<int>? generationDurationMs,
    Expression<int>? tokenCount,
    Expression<String>? modelName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (generationDurationMs != null)
        'generation_duration_ms': generationDurationMs,
      if (tokenCount != null) 'token_count': tokenCount,
      if (modelName != null) 'model_name': modelName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationId,
    Value<String>? role,
    Value<String>? content,
    Value<DateTime>? createdAt,
    Value<int>? generationDurationMs,
    Value<int>? tokenCount,
    Value<String?>? modelName,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      generationDurationMs: generationDurationMs ?? this.generationDurationMs,
      tokenCount: tokenCount ?? this.tokenCount,
      modelName: modelName ?? this.modelName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (generationDurationMs.present) {
      map['generation_duration_ms'] = Variable<int>(generationDurationMs.value);
    }
    if (tokenCount.present) {
      map['token_count'] = Variable<int>(tokenCount.value);
    }
    if (modelName.present) {
      map['model_name'] = Variable<String>(modelName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('generationDurationMs: $generationDurationMs, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('modelName: $modelName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filenameMeta = const VerificationMeta(
    'filename',
  );
  @override
  late final GeneratedColumn<String> filename = GeneratedColumn<String>(
    'filename',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    messageId,
    filePath,
    filename,
    mimeType,
    fileSize,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('filename')) {
      context.handle(
        _filenameMeta,
        filename.isAcceptableOrUnknown(data['filename']!, _filenameMeta),
      );
    } else if (isInserting) {
      context.missing(_filenameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      filename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filename'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final String id;
  final String messageId;
  final String filePath;
  final String filename;
  final String mimeType;
  final int fileSize;
  const Attachment({
    required this.id,
    required this.messageId,
    required this.filePath,
    required this.filename,
    required this.mimeType,
    required this.fileSize,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['message_id'] = Variable<String>(messageId);
    map['file_path'] = Variable<String>(filePath);
    map['filename'] = Variable<String>(filename);
    map['mime_type'] = Variable<String>(mimeType);
    map['file_size'] = Variable<int>(fileSize);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      messageId: Value(messageId),
      filePath: Value(filePath),
      filename: Value(filename),
      mimeType: Value(mimeType),
      fileSize: Value(fileSize),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<String>(json['id']),
      messageId: serializer.fromJson<String>(json['messageId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      filename: serializer.fromJson<String>(json['filename']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'messageId': serializer.toJson<String>(messageId),
      'filePath': serializer.toJson<String>(filePath),
      'filename': serializer.toJson<String>(filename),
      'mimeType': serializer.toJson<String>(mimeType),
      'fileSize': serializer.toJson<int>(fileSize),
    };
  }

  Attachment copyWith({
    String? id,
    String? messageId,
    String? filePath,
    String? filename,
    String? mimeType,
    int? fileSize,
  }) => Attachment(
    id: id ?? this.id,
    messageId: messageId ?? this.messageId,
    filePath: filePath ?? this.filePath,
    filename: filename ?? this.filename,
    mimeType: mimeType ?? this.mimeType,
    fileSize: fileSize ?? this.fileSize,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      filename: data.filename.present ? data.filename.value : this.filename,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('messageId: $messageId, ')
          ..write('filePath: $filePath, ')
          ..write('filename: $filename, ')
          ..write('mimeType: $mimeType, ')
          ..write('fileSize: $fileSize')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, messageId, filePath, filename, mimeType, fileSize);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.messageId == this.messageId &&
          other.filePath == this.filePath &&
          other.filename == this.filename &&
          other.mimeType == this.mimeType &&
          other.fileSize == this.fileSize);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<String> id;
  final Value<String> messageId;
  final Value<String> filePath;
  final Value<String> filename;
  final Value<String> mimeType;
  final Value<int> fileSize;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.messageId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.filename = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required String messageId,
    required String filePath,
    required String filename,
    required String mimeType,
    this.fileSize = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       messageId = Value(messageId),
       filePath = Value(filePath),
       filename = Value(filename),
       mimeType = Value(mimeType);
  static Insertable<Attachment> custom({
    Expression<String>? id,
    Expression<String>? messageId,
    Expression<String>? filePath,
    Expression<String>? filename,
    Expression<String>? mimeType,
    Expression<int>? fileSize,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (messageId != null) 'message_id': messageId,
      if (filePath != null) 'file_path': filePath,
      if (filename != null) 'filename': filename,
      if (mimeType != null) 'mime_type': mimeType,
      if (fileSize != null) 'file_size': fileSize,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? messageId,
    Value<String>? filePath,
    Value<String>? filename,
    Value<String>? mimeType,
    Value<int>? fileSize,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      messageId: messageId ?? this.messageId,
      filePath: filePath ?? this.filePath,
      filename: filename ?? this.filename,
      mimeType: mimeType ?? this.mimeType,
      fileSize: fileSize ?? this.fileSize,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (filename.present) {
      map['filename'] = Variable<String>(filename.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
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
          ..write('messageId: $messageId, ')
          ..write('filePath: $filePath, ')
          ..write('filename: $filename, ')
          ..write('mimeType: $mimeType, ')
          ..write('fileSize: $fileSize, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadsTable extends Downloads
    with TableInfo<$DownloadsTable, Download> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repositoryIdMeta = const VerificationMeta(
    'repositoryId',
  );
  @override
  late final GeneratedColumn<String> repositoryId = GeneratedColumn<String>(
    'repository_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelNameMeta = const VerificationMeta(
    'modelName',
  );
  @override
  late final GeneratedColumn<String> modelName = GeneratedColumn<String>(
    'model_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publisherMeta = const VerificationMeta(
    'publisher',
  );
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _quantizationMeta = const VerificationMeta(
    'quantization',
  );
  @override
  late final GeneratedColumn<String> quantization = GeneratedColumn<String>(
    'quantization',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _modelTypeMeta = const VerificationMeta(
    'modelType',
  );
  @override
  late final GeneratedColumn<String> modelType = GeneratedColumn<String>(
    'model_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('text'),
  );
  static const VerificationMeta _fileTypeMeta = const VerificationMeta(
    'fileType',
  );
  @override
  late final GeneratedColumn<String> fileType = GeneratedColumn<String>(
    'file_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('model'),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('main'),
  );
  static const VerificationMeta _filenameMeta = const VerificationMeta(
    'filename',
  );
  @override
  late final GeneratedColumn<String> filename = GeneratedColumn<String>(
    'filename',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadUrlMeta = const VerificationMeta(
    'downloadUrl',
  );
  @override
  late final GeneratedColumn<String> downloadUrl = GeneratedColumn<String>(
    'download_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedSha256Meta = const VerificationMeta(
    'expectedSha256',
  );
  @override
  late final GeneratedColumn<String> expectedSha256 = GeneratedColumn<String>(
    'expected_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temporaryPathMeta = const VerificationMeta(
    'temporaryPath',
  );
  @override
  late final GeneratedColumn<String> temporaryPath = GeneratedColumn<String>(
    'temporary_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finalPathMeta = const VerificationMeta(
    'finalPath',
  );
  @override
  late final GeneratedColumn<String> finalPath = GeneratedColumn<String>(
    'final_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalBytesMeta = const VerificationMeta(
    'totalBytes',
  );
  @override
  late final GeneratedColumn<int> totalBytes = GeneratedColumn<int>(
    'total_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _downloadedBytesMeta = const VerificationMeta(
    'downloadedBytes',
  );
  @override
  late final GeneratedColumn<int> downloadedBytes = GeneratedColumn<int>(
    'downloaded_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('queued'),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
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
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    repositoryId,
    modelId,
    modelName,
    publisher,
    quantization,
    modelType,
    fileType,
    revision,
    filename,
    downloadUrl,
    expectedSha256,
    temporaryPath,
    finalPath,
    totalBytes,
    downloadedBytes,
    status,
    errorMessage,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'downloads';
  @override
  VerificationContext validateIntegrity(
    Insertable<Download> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('repository_id')) {
      context.handle(
        _repositoryIdMeta,
        repositoryId.isAcceptableOrUnknown(
          data['repository_id']!,
          _repositoryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_repositoryIdMeta);
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modelIdMeta);
    }
    if (data.containsKey('model_name')) {
      context.handle(
        _modelNameMeta,
        modelName.isAcceptableOrUnknown(data['model_name']!, _modelNameMeta),
      );
    } else if (isInserting) {
      context.missing(_modelNameMeta);
    }
    if (data.containsKey('publisher')) {
      context.handle(
        _publisherMeta,
        publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta),
      );
    }
    if (data.containsKey('quantization')) {
      context.handle(
        _quantizationMeta,
        quantization.isAcceptableOrUnknown(
          data['quantization']!,
          _quantizationMeta,
        ),
      );
    }
    if (data.containsKey('model_type')) {
      context.handle(
        _modelTypeMeta,
        modelType.isAcceptableOrUnknown(data['model_type']!, _modelTypeMeta),
      );
    }
    if (data.containsKey('file_type')) {
      context.handle(
        _fileTypeMeta,
        fileType.isAcceptableOrUnknown(data['file_type']!, _fileTypeMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('filename')) {
      context.handle(
        _filenameMeta,
        filename.isAcceptableOrUnknown(data['filename']!, _filenameMeta),
      );
    } else if (isInserting) {
      context.missing(_filenameMeta);
    }
    if (data.containsKey('download_url')) {
      context.handle(
        _downloadUrlMeta,
        downloadUrl.isAcceptableOrUnknown(
          data['download_url']!,
          _downloadUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadUrlMeta);
    }
    if (data.containsKey('expected_sha256')) {
      context.handle(
        _expectedSha256Meta,
        expectedSha256.isAcceptableOrUnknown(
          data['expected_sha256']!,
          _expectedSha256Meta,
        ),
      );
    }
    if (data.containsKey('temporary_path')) {
      context.handle(
        _temporaryPathMeta,
        temporaryPath.isAcceptableOrUnknown(
          data['temporary_path']!,
          _temporaryPathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_temporaryPathMeta);
    }
    if (data.containsKey('final_path')) {
      context.handle(
        _finalPathMeta,
        finalPath.isAcceptableOrUnknown(data['final_path']!, _finalPathMeta),
      );
    } else if (isInserting) {
      context.missing(_finalPathMeta);
    }
    if (data.containsKey('total_bytes')) {
      context.handle(
        _totalBytesMeta,
        totalBytes.isAcceptableOrUnknown(data['total_bytes']!, _totalBytesMeta),
      );
    }
    if (data.containsKey('downloaded_bytes')) {
      context.handle(
        _downloadedBytesMeta,
        downloadedBytes.isAcceptableOrUnknown(
          data['downloaded_bytes']!,
          _downloadedBytesMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Download map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Download(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      repositoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repository_id'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      )!,
      modelName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_name'],
      )!,
      publisher: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publisher'],
      )!,
      quantization: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantization'],
      )!,
      modelType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_type'],
      )!,
      fileType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_type'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      )!,
      filename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filename'],
      )!,
      downloadUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}download_url'],
      )!,
      expectedSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected_sha256'],
      ),
      temporaryPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}temporary_path'],
      )!,
      finalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}final_path'],
      )!,
      totalBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_bytes'],
      )!,
      downloadedBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downloaded_bytes'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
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
  $DownloadsTable createAlias(String alias) {
    return $DownloadsTable(attachedDatabase, alias);
  }
}

class Download extends DataClass implements Insertable<Download> {
  final String id;
  final String repositoryId;
  final String modelId;
  final String modelName;
  final String publisher;
  final String quantization;
  final String modelType;
  final String fileType;
  final String revision;
  final String filename;
  final String downloadUrl;
  final String? expectedSha256;
  final String temporaryPath;
  final String finalPath;
  final int totalBytes;
  final int downloadedBytes;
  final String status;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Download({
    required this.id,
    required this.repositoryId,
    required this.modelId,
    required this.modelName,
    required this.publisher,
    required this.quantization,
    required this.modelType,
    required this.fileType,
    required this.revision,
    required this.filename,
    required this.downloadUrl,
    this.expectedSha256,
    required this.temporaryPath,
    required this.finalPath,
    required this.totalBytes,
    required this.downloadedBytes,
    required this.status,
    this.errorMessage,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['repository_id'] = Variable<String>(repositoryId);
    map['model_id'] = Variable<String>(modelId);
    map['model_name'] = Variable<String>(modelName);
    map['publisher'] = Variable<String>(publisher);
    map['quantization'] = Variable<String>(quantization);
    map['model_type'] = Variable<String>(modelType);
    map['file_type'] = Variable<String>(fileType);
    map['revision'] = Variable<String>(revision);
    map['filename'] = Variable<String>(filename);
    map['download_url'] = Variable<String>(downloadUrl);
    if (!nullToAbsent || expectedSha256 != null) {
      map['expected_sha256'] = Variable<String>(expectedSha256);
    }
    map['temporary_path'] = Variable<String>(temporaryPath);
    map['final_path'] = Variable<String>(finalPath);
    map['total_bytes'] = Variable<int>(totalBytes);
    map['downloaded_bytes'] = Variable<int>(downloadedBytes);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DownloadsCompanion toCompanion(bool nullToAbsent) {
    return DownloadsCompanion(
      id: Value(id),
      repositoryId: Value(repositoryId),
      modelId: Value(modelId),
      modelName: Value(modelName),
      publisher: Value(publisher),
      quantization: Value(quantization),
      modelType: Value(modelType),
      fileType: Value(fileType),
      revision: Value(revision),
      filename: Value(filename),
      downloadUrl: Value(downloadUrl),
      expectedSha256: expectedSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedSha256),
      temporaryPath: Value(temporaryPath),
      finalPath: Value(finalPath),
      totalBytes: Value(totalBytes),
      downloadedBytes: Value(downloadedBytes),
      status: Value(status),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Download.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Download(
      id: serializer.fromJson<String>(json['id']),
      repositoryId: serializer.fromJson<String>(json['repositoryId']),
      modelId: serializer.fromJson<String>(json['modelId']),
      modelName: serializer.fromJson<String>(json['modelName']),
      publisher: serializer.fromJson<String>(json['publisher']),
      quantization: serializer.fromJson<String>(json['quantization']),
      modelType: serializer.fromJson<String>(json['modelType']),
      fileType: serializer.fromJson<String>(json['fileType']),
      revision: serializer.fromJson<String>(json['revision']),
      filename: serializer.fromJson<String>(json['filename']),
      downloadUrl: serializer.fromJson<String>(json['downloadUrl']),
      expectedSha256: serializer.fromJson<String?>(json['expectedSha256']),
      temporaryPath: serializer.fromJson<String>(json['temporaryPath']),
      finalPath: serializer.fromJson<String>(json['finalPath']),
      totalBytes: serializer.fromJson<int>(json['totalBytes']),
      downloadedBytes: serializer.fromJson<int>(json['downloadedBytes']),
      status: serializer.fromJson<String>(json['status']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'repositoryId': serializer.toJson<String>(repositoryId),
      'modelId': serializer.toJson<String>(modelId),
      'modelName': serializer.toJson<String>(modelName),
      'publisher': serializer.toJson<String>(publisher),
      'quantization': serializer.toJson<String>(quantization),
      'modelType': serializer.toJson<String>(modelType),
      'fileType': serializer.toJson<String>(fileType),
      'revision': serializer.toJson<String>(revision),
      'filename': serializer.toJson<String>(filename),
      'downloadUrl': serializer.toJson<String>(downloadUrl),
      'expectedSha256': serializer.toJson<String?>(expectedSha256),
      'temporaryPath': serializer.toJson<String>(temporaryPath),
      'finalPath': serializer.toJson<String>(finalPath),
      'totalBytes': serializer.toJson<int>(totalBytes),
      'downloadedBytes': serializer.toJson<int>(downloadedBytes),
      'status': serializer.toJson<String>(status),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Download copyWith({
    String? id,
    String? repositoryId,
    String? modelId,
    String? modelName,
    String? publisher,
    String? quantization,
    String? modelType,
    String? fileType,
    String? revision,
    String? filename,
    String? downloadUrl,
    Value<String?> expectedSha256 = const Value.absent(),
    String? temporaryPath,
    String? finalPath,
    int? totalBytes,
    int? downloadedBytes,
    String? status,
    Value<String?> errorMessage = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Download(
    id: id ?? this.id,
    repositoryId: repositoryId ?? this.repositoryId,
    modelId: modelId ?? this.modelId,
    modelName: modelName ?? this.modelName,
    publisher: publisher ?? this.publisher,
    quantization: quantization ?? this.quantization,
    modelType: modelType ?? this.modelType,
    fileType: fileType ?? this.fileType,
    revision: revision ?? this.revision,
    filename: filename ?? this.filename,
    downloadUrl: downloadUrl ?? this.downloadUrl,
    expectedSha256: expectedSha256.present
        ? expectedSha256.value
        : this.expectedSha256,
    temporaryPath: temporaryPath ?? this.temporaryPath,
    finalPath: finalPath ?? this.finalPath,
    totalBytes: totalBytes ?? this.totalBytes,
    downloadedBytes: downloadedBytes ?? this.downloadedBytes,
    status: status ?? this.status,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Download copyWithCompanion(DownloadsCompanion data) {
    return Download(
      id: data.id.present ? data.id.value : this.id,
      repositoryId: data.repositoryId.present
          ? data.repositoryId.value
          : this.repositoryId,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      modelName: data.modelName.present ? data.modelName.value : this.modelName,
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      quantization: data.quantization.present
          ? data.quantization.value
          : this.quantization,
      modelType: data.modelType.present ? data.modelType.value : this.modelType,
      fileType: data.fileType.present ? data.fileType.value : this.fileType,
      revision: data.revision.present ? data.revision.value : this.revision,
      filename: data.filename.present ? data.filename.value : this.filename,
      downloadUrl: data.downloadUrl.present
          ? data.downloadUrl.value
          : this.downloadUrl,
      expectedSha256: data.expectedSha256.present
          ? data.expectedSha256.value
          : this.expectedSha256,
      temporaryPath: data.temporaryPath.present
          ? data.temporaryPath.value
          : this.temporaryPath,
      finalPath: data.finalPath.present ? data.finalPath.value : this.finalPath,
      totalBytes: data.totalBytes.present
          ? data.totalBytes.value
          : this.totalBytes,
      downloadedBytes: data.downloadedBytes.present
          ? data.downloadedBytes.value
          : this.downloadedBytes,
      status: data.status.present ? data.status.value : this.status,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Download(')
          ..write('id: $id, ')
          ..write('repositoryId: $repositoryId, ')
          ..write('modelId: $modelId, ')
          ..write('modelName: $modelName, ')
          ..write('publisher: $publisher, ')
          ..write('quantization: $quantization, ')
          ..write('modelType: $modelType, ')
          ..write('fileType: $fileType, ')
          ..write('revision: $revision, ')
          ..write('filename: $filename, ')
          ..write('downloadUrl: $downloadUrl, ')
          ..write('expectedSha256: $expectedSha256, ')
          ..write('temporaryPath: $temporaryPath, ')
          ..write('finalPath: $finalPath, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('downloadedBytes: $downloadedBytes, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    repositoryId,
    modelId,
    modelName,
    publisher,
    quantization,
    modelType,
    fileType,
    revision,
    filename,
    downloadUrl,
    expectedSha256,
    temporaryPath,
    finalPath,
    totalBytes,
    downloadedBytes,
    status,
    errorMessage,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Download &&
          other.id == this.id &&
          other.repositoryId == this.repositoryId &&
          other.modelId == this.modelId &&
          other.modelName == this.modelName &&
          other.publisher == this.publisher &&
          other.quantization == this.quantization &&
          other.modelType == this.modelType &&
          other.fileType == this.fileType &&
          other.revision == this.revision &&
          other.filename == this.filename &&
          other.downloadUrl == this.downloadUrl &&
          other.expectedSha256 == this.expectedSha256 &&
          other.temporaryPath == this.temporaryPath &&
          other.finalPath == this.finalPath &&
          other.totalBytes == this.totalBytes &&
          other.downloadedBytes == this.downloadedBytes &&
          other.status == this.status &&
          other.errorMessage == this.errorMessage &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DownloadsCompanion extends UpdateCompanion<Download> {
  final Value<String> id;
  final Value<String> repositoryId;
  final Value<String> modelId;
  final Value<String> modelName;
  final Value<String> publisher;
  final Value<String> quantization;
  final Value<String> modelType;
  final Value<String> fileType;
  final Value<String> revision;
  final Value<String> filename;
  final Value<String> downloadUrl;
  final Value<String?> expectedSha256;
  final Value<String> temporaryPath;
  final Value<String> finalPath;
  final Value<int> totalBytes;
  final Value<int> downloadedBytes;
  final Value<String> status;
  final Value<String?> errorMessage;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DownloadsCompanion({
    this.id = const Value.absent(),
    this.repositoryId = const Value.absent(),
    this.modelId = const Value.absent(),
    this.modelName = const Value.absent(),
    this.publisher = const Value.absent(),
    this.quantization = const Value.absent(),
    this.modelType = const Value.absent(),
    this.fileType = const Value.absent(),
    this.revision = const Value.absent(),
    this.filename = const Value.absent(),
    this.downloadUrl = const Value.absent(),
    this.expectedSha256 = const Value.absent(),
    this.temporaryPath = const Value.absent(),
    this.finalPath = const Value.absent(),
    this.totalBytes = const Value.absent(),
    this.downloadedBytes = const Value.absent(),
    this.status = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadsCompanion.insert({
    required String id,
    required String repositoryId,
    required String modelId,
    required String modelName,
    this.publisher = const Value.absent(),
    this.quantization = const Value.absent(),
    this.modelType = const Value.absent(),
    this.fileType = const Value.absent(),
    this.revision = const Value.absent(),
    required String filename,
    required String downloadUrl,
    this.expectedSha256 = const Value.absent(),
    required String temporaryPath,
    required String finalPath,
    this.totalBytes = const Value.absent(),
    this.downloadedBytes = const Value.absent(),
    this.status = const Value.absent(),
    this.errorMessage = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       repositoryId = Value(repositoryId),
       modelId = Value(modelId),
       modelName = Value(modelName),
       filename = Value(filename),
       downloadUrl = Value(downloadUrl),
       temporaryPath = Value(temporaryPath),
       finalPath = Value(finalPath),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Download> custom({
    Expression<String>? id,
    Expression<String>? repositoryId,
    Expression<String>? modelId,
    Expression<String>? modelName,
    Expression<String>? publisher,
    Expression<String>? quantization,
    Expression<String>? modelType,
    Expression<String>? fileType,
    Expression<String>? revision,
    Expression<String>? filename,
    Expression<String>? downloadUrl,
    Expression<String>? expectedSha256,
    Expression<String>? temporaryPath,
    Expression<String>? finalPath,
    Expression<int>? totalBytes,
    Expression<int>? downloadedBytes,
    Expression<String>? status,
    Expression<String>? errorMessage,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repositoryId != null) 'repository_id': repositoryId,
      if (modelId != null) 'model_id': modelId,
      if (modelName != null) 'model_name': modelName,
      if (publisher != null) 'publisher': publisher,
      if (quantization != null) 'quantization': quantization,
      if (modelType != null) 'model_type': modelType,
      if (fileType != null) 'file_type': fileType,
      if (revision != null) 'revision': revision,
      if (filename != null) 'filename': filename,
      if (downloadUrl != null) 'download_url': downloadUrl,
      if (expectedSha256 != null) 'expected_sha256': expectedSha256,
      if (temporaryPath != null) 'temporary_path': temporaryPath,
      if (finalPath != null) 'final_path': finalPath,
      if (totalBytes != null) 'total_bytes': totalBytes,
      if (downloadedBytes != null) 'downloaded_bytes': downloadedBytes,
      if (status != null) 'status': status,
      if (errorMessage != null) 'error_message': errorMessage,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadsCompanion copyWith({
    Value<String>? id,
    Value<String>? repositoryId,
    Value<String>? modelId,
    Value<String>? modelName,
    Value<String>? publisher,
    Value<String>? quantization,
    Value<String>? modelType,
    Value<String>? fileType,
    Value<String>? revision,
    Value<String>? filename,
    Value<String>? downloadUrl,
    Value<String?>? expectedSha256,
    Value<String>? temporaryPath,
    Value<String>? finalPath,
    Value<int>? totalBytes,
    Value<int>? downloadedBytes,
    Value<String>? status,
    Value<String?>? errorMessage,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DownloadsCompanion(
      id: id ?? this.id,
      repositoryId: repositoryId ?? this.repositoryId,
      modelId: modelId ?? this.modelId,
      modelName: modelName ?? this.modelName,
      publisher: publisher ?? this.publisher,
      quantization: quantization ?? this.quantization,
      modelType: modelType ?? this.modelType,
      fileType: fileType ?? this.fileType,
      revision: revision ?? this.revision,
      filename: filename ?? this.filename,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      expectedSha256: expectedSha256 ?? this.expectedSha256,
      temporaryPath: temporaryPath ?? this.temporaryPath,
      finalPath: finalPath ?? this.finalPath,
      totalBytes: totalBytes ?? this.totalBytes,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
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
    if (repositoryId.present) {
      map['repository_id'] = Variable<String>(repositoryId.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (modelName.present) {
      map['model_name'] = Variable<String>(modelName.value);
    }
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (quantization.present) {
      map['quantization'] = Variable<String>(quantization.value);
    }
    if (modelType.present) {
      map['model_type'] = Variable<String>(modelType.value);
    }
    if (fileType.present) {
      map['file_type'] = Variable<String>(fileType.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    if (filename.present) {
      map['filename'] = Variable<String>(filename.value);
    }
    if (downloadUrl.present) {
      map['download_url'] = Variable<String>(downloadUrl.value);
    }
    if (expectedSha256.present) {
      map['expected_sha256'] = Variable<String>(expectedSha256.value);
    }
    if (temporaryPath.present) {
      map['temporary_path'] = Variable<String>(temporaryPath.value);
    }
    if (finalPath.present) {
      map['final_path'] = Variable<String>(finalPath.value);
    }
    if (totalBytes.present) {
      map['total_bytes'] = Variable<int>(totalBytes.value);
    }
    if (downloadedBytes.present) {
      map['downloaded_bytes'] = Variable<int>(downloadedBytes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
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
    return (StringBuffer('DownloadsCompanion(')
          ..write('id: $id, ')
          ..write('repositoryId: $repositoryId, ')
          ..write('modelId: $modelId, ')
          ..write('modelName: $modelName, ')
          ..write('publisher: $publisher, ')
          ..write('quantization: $quantization, ')
          ..write('modelType: $modelType, ')
          ..write('fileType: $fileType, ')
          ..write('revision: $revision, ')
          ..write('filename: $filename, ')
          ..write('downloadUrl: $downloadUrl, ')
          ..write('expectedSha256: $expectedSha256, ')
          ..write('temporaryPath: $temporaryPath, ')
          ..write('finalPath: $finalPath, ')
          ..write('totalBytes: $totalBytes, ')
          ..write('downloadedBytes: $downloadedBytes, ')
          ..write('status: $status, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const AppSetting({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSetting copyWith({String? key, String? value, DateTime? updatedAt}) =>
      AppSetting(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InferenceSettingsTable extends InferenceSettings
    with TableInfo<$InferenceSettingsTable, InferenceSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InferenceSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cpuThreadsMeta = const VerificationMeta(
    'cpuThreads',
  );
  @override
  late final GeneratedColumn<int> cpuThreads = GeneratedColumn<int>(
    'cpu_threads',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _contextLengthMeta = const VerificationMeta(
    'contextLength',
  );
  @override
  late final GeneratedColumn<int> contextLength = GeneratedColumn<int>(
    'context_length',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4096),
  );
  static const VerificationMeta _temperatureMeta = const VerificationMeta(
    'temperature',
  );
  @override
  late final GeneratedColumn<double> temperature = GeneratedColumn<double>(
    'temperature',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.7),
  );
  static const VerificationMeta _topPMeta = const VerificationMeta('topP');
  @override
  late final GeneratedColumn<double> topP = GeneratedColumn<double>(
    'top_p',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.9),
  );
  static const VerificationMeta _topKMeta = const VerificationMeta('topK');
  @override
  late final GeneratedColumn<int> topK = GeneratedColumn<int>(
    'top_k',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(40),
  );
  static const VerificationMeta _maxTokensMeta = const VerificationMeta(
    'maxTokens',
  );
  @override
  late final GeneratedColumn<int> maxTokens = GeneratedColumn<int>(
    'max_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1024),
  );
  static const VerificationMeta _repetitionPenaltyMeta = const VerificationMeta(
    'repetitionPenalty',
  );
  @override
  late final GeneratedColumn<double> repetitionPenalty =
      GeneratedColumn<double>(
        'repetition_penalty',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(1.1),
      );
  static const VerificationMeta _gpuEnabledMeta = const VerificationMeta(
    'gpuEnabled',
  );
  @override
  late final GeneratedColumn<bool> gpuEnabled = GeneratedColumn<bool>(
    'gpu_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("gpu_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _performancePresetMeta = const VerificationMeta(
    'performancePreset',
  );
  @override
  late final GeneratedColumn<String> performancePreset =
      GeneratedColumn<String>(
        'performance_preset',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('balanced'),
      );
  static const VerificationMeta _keepModelLoadedMeta = const VerificationMeta(
    'keepModelLoaded',
  );
  @override
  late final GeneratedColumn<bool> keepModelLoaded = GeneratedColumn<bool>(
    'keep_model_loaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("keep_model_loaded" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _autoUnloadMinutesMeta = const VerificationMeta(
    'autoUnloadMinutes',
  );
  @override
  late final GeneratedColumn<int> autoUnloadMinutes = GeneratedColumn<int>(
    'auto_unload_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(15),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    modelId,
    cpuThreads,
    contextLength,
    temperature,
    topP,
    topK,
    maxTokens,
    repetitionPenalty,
    gpuEnabled,
    performancePreset,
    keepModelLoaded,
    autoUnloadMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inference_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<InferenceSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    }
    if (data.containsKey('cpu_threads')) {
      context.handle(
        _cpuThreadsMeta,
        cpuThreads.isAcceptableOrUnknown(data['cpu_threads']!, _cpuThreadsMeta),
      );
    }
    if (data.containsKey('context_length')) {
      context.handle(
        _contextLengthMeta,
        contextLength.isAcceptableOrUnknown(
          data['context_length']!,
          _contextLengthMeta,
        ),
      );
    }
    if (data.containsKey('temperature')) {
      context.handle(
        _temperatureMeta,
        temperature.isAcceptableOrUnknown(
          data['temperature']!,
          _temperatureMeta,
        ),
      );
    }
    if (data.containsKey('top_p')) {
      context.handle(
        _topPMeta,
        topP.isAcceptableOrUnknown(data['top_p']!, _topPMeta),
      );
    }
    if (data.containsKey('top_k')) {
      context.handle(
        _topKMeta,
        topK.isAcceptableOrUnknown(data['top_k']!, _topKMeta),
      );
    }
    if (data.containsKey('max_tokens')) {
      context.handle(
        _maxTokensMeta,
        maxTokens.isAcceptableOrUnknown(data['max_tokens']!, _maxTokensMeta),
      );
    }
    if (data.containsKey('repetition_penalty')) {
      context.handle(
        _repetitionPenaltyMeta,
        repetitionPenalty.isAcceptableOrUnknown(
          data['repetition_penalty']!,
          _repetitionPenaltyMeta,
        ),
      );
    }
    if (data.containsKey('gpu_enabled')) {
      context.handle(
        _gpuEnabledMeta,
        gpuEnabled.isAcceptableOrUnknown(data['gpu_enabled']!, _gpuEnabledMeta),
      );
    }
    if (data.containsKey('performance_preset')) {
      context.handle(
        _performancePresetMeta,
        performancePreset.isAcceptableOrUnknown(
          data['performance_preset']!,
          _performancePresetMeta,
        ),
      );
    }
    if (data.containsKey('keep_model_loaded')) {
      context.handle(
        _keepModelLoadedMeta,
        keepModelLoaded.isAcceptableOrUnknown(
          data['keep_model_loaded']!,
          _keepModelLoadedMeta,
        ),
      );
    }
    if (data.containsKey('auto_unload_minutes')) {
      context.handle(
        _autoUnloadMinutesMeta,
        autoUnloadMinutes.isAcceptableOrUnknown(
          data['auto_unload_minutes']!,
          _autoUnloadMinutesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InferenceSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InferenceSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      ),
      cpuThreads: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cpu_threads'],
      )!,
      contextLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}context_length'],
      )!,
      temperature: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature'],
      )!,
      topP: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}top_p'],
      )!,
      topK: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}top_k'],
      )!,
      maxTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_tokens'],
      )!,
      repetitionPenalty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}repetition_penalty'],
      )!,
      gpuEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}gpu_enabled'],
      )!,
      performancePreset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performance_preset'],
      )!,
      keepModelLoaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}keep_model_loaded'],
      )!,
      autoUnloadMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}auto_unload_minutes'],
      )!,
    );
  }

  @override
  $InferenceSettingsTable createAlias(String alias) {
    return $InferenceSettingsTable(attachedDatabase, alias);
  }
}

class InferenceSetting extends DataClass
    implements Insertable<InferenceSetting> {
  final String id;
  final String? modelId;
  final int cpuThreads;
  final int contextLength;
  final double temperature;
  final double topP;
  final int topK;
  final int maxTokens;
  final double repetitionPenalty;
  final bool gpuEnabled;
  final String performancePreset;
  final bool keepModelLoaded;
  final int autoUnloadMinutes;
  const InferenceSetting({
    required this.id,
    this.modelId,
    required this.cpuThreads,
    required this.contextLength,
    required this.temperature,
    required this.topP,
    required this.topK,
    required this.maxTokens,
    required this.repetitionPenalty,
    required this.gpuEnabled,
    required this.performancePreset,
    required this.keepModelLoaded,
    required this.autoUnloadMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || modelId != null) {
      map['model_id'] = Variable<String>(modelId);
    }
    map['cpu_threads'] = Variable<int>(cpuThreads);
    map['context_length'] = Variable<int>(contextLength);
    map['temperature'] = Variable<double>(temperature);
    map['top_p'] = Variable<double>(topP);
    map['top_k'] = Variable<int>(topK);
    map['max_tokens'] = Variable<int>(maxTokens);
    map['repetition_penalty'] = Variable<double>(repetitionPenalty);
    map['gpu_enabled'] = Variable<bool>(gpuEnabled);
    map['performance_preset'] = Variable<String>(performancePreset);
    map['keep_model_loaded'] = Variable<bool>(keepModelLoaded);
    map['auto_unload_minutes'] = Variable<int>(autoUnloadMinutes);
    return map;
  }

  InferenceSettingsCompanion toCompanion(bool nullToAbsent) {
    return InferenceSettingsCompanion(
      id: Value(id),
      modelId: modelId == null && nullToAbsent
          ? const Value.absent()
          : Value(modelId),
      cpuThreads: Value(cpuThreads),
      contextLength: Value(contextLength),
      temperature: Value(temperature),
      topP: Value(topP),
      topK: Value(topK),
      maxTokens: Value(maxTokens),
      repetitionPenalty: Value(repetitionPenalty),
      gpuEnabled: Value(gpuEnabled),
      performancePreset: Value(performancePreset),
      keepModelLoaded: Value(keepModelLoaded),
      autoUnloadMinutes: Value(autoUnloadMinutes),
    );
  }

  factory InferenceSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InferenceSetting(
      id: serializer.fromJson<String>(json['id']),
      modelId: serializer.fromJson<String?>(json['modelId']),
      cpuThreads: serializer.fromJson<int>(json['cpuThreads']),
      contextLength: serializer.fromJson<int>(json['contextLength']),
      temperature: serializer.fromJson<double>(json['temperature']),
      topP: serializer.fromJson<double>(json['topP']),
      topK: serializer.fromJson<int>(json['topK']),
      maxTokens: serializer.fromJson<int>(json['maxTokens']),
      repetitionPenalty: serializer.fromJson<double>(json['repetitionPenalty']),
      gpuEnabled: serializer.fromJson<bool>(json['gpuEnabled']),
      performancePreset: serializer.fromJson<String>(json['performancePreset']),
      keepModelLoaded: serializer.fromJson<bool>(json['keepModelLoaded']),
      autoUnloadMinutes: serializer.fromJson<int>(json['autoUnloadMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modelId': serializer.toJson<String?>(modelId),
      'cpuThreads': serializer.toJson<int>(cpuThreads),
      'contextLength': serializer.toJson<int>(contextLength),
      'temperature': serializer.toJson<double>(temperature),
      'topP': serializer.toJson<double>(topP),
      'topK': serializer.toJson<int>(topK),
      'maxTokens': serializer.toJson<int>(maxTokens),
      'repetitionPenalty': serializer.toJson<double>(repetitionPenalty),
      'gpuEnabled': serializer.toJson<bool>(gpuEnabled),
      'performancePreset': serializer.toJson<String>(performancePreset),
      'keepModelLoaded': serializer.toJson<bool>(keepModelLoaded),
      'autoUnloadMinutes': serializer.toJson<int>(autoUnloadMinutes),
    };
  }

  InferenceSetting copyWith({
    String? id,
    Value<String?> modelId = const Value.absent(),
    int? cpuThreads,
    int? contextLength,
    double? temperature,
    double? topP,
    int? topK,
    int? maxTokens,
    double? repetitionPenalty,
    bool? gpuEnabled,
    String? performancePreset,
    bool? keepModelLoaded,
    int? autoUnloadMinutes,
  }) => InferenceSetting(
    id: id ?? this.id,
    modelId: modelId.present ? modelId.value : this.modelId,
    cpuThreads: cpuThreads ?? this.cpuThreads,
    contextLength: contextLength ?? this.contextLength,
    temperature: temperature ?? this.temperature,
    topP: topP ?? this.topP,
    topK: topK ?? this.topK,
    maxTokens: maxTokens ?? this.maxTokens,
    repetitionPenalty: repetitionPenalty ?? this.repetitionPenalty,
    gpuEnabled: gpuEnabled ?? this.gpuEnabled,
    performancePreset: performancePreset ?? this.performancePreset,
    keepModelLoaded: keepModelLoaded ?? this.keepModelLoaded,
    autoUnloadMinutes: autoUnloadMinutes ?? this.autoUnloadMinutes,
  );
  InferenceSetting copyWithCompanion(InferenceSettingsCompanion data) {
    return InferenceSetting(
      id: data.id.present ? data.id.value : this.id,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      cpuThreads: data.cpuThreads.present
          ? data.cpuThreads.value
          : this.cpuThreads,
      contextLength: data.contextLength.present
          ? data.contextLength.value
          : this.contextLength,
      temperature: data.temperature.present
          ? data.temperature.value
          : this.temperature,
      topP: data.topP.present ? data.topP.value : this.topP,
      topK: data.topK.present ? data.topK.value : this.topK,
      maxTokens: data.maxTokens.present ? data.maxTokens.value : this.maxTokens,
      repetitionPenalty: data.repetitionPenalty.present
          ? data.repetitionPenalty.value
          : this.repetitionPenalty,
      gpuEnabled: data.gpuEnabled.present
          ? data.gpuEnabled.value
          : this.gpuEnabled,
      performancePreset: data.performancePreset.present
          ? data.performancePreset.value
          : this.performancePreset,
      keepModelLoaded: data.keepModelLoaded.present
          ? data.keepModelLoaded.value
          : this.keepModelLoaded,
      autoUnloadMinutes: data.autoUnloadMinutes.present
          ? data.autoUnloadMinutes.value
          : this.autoUnloadMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InferenceSetting(')
          ..write('id: $id, ')
          ..write('modelId: $modelId, ')
          ..write('cpuThreads: $cpuThreads, ')
          ..write('contextLength: $contextLength, ')
          ..write('temperature: $temperature, ')
          ..write('topP: $topP, ')
          ..write('topK: $topK, ')
          ..write('maxTokens: $maxTokens, ')
          ..write('repetitionPenalty: $repetitionPenalty, ')
          ..write('gpuEnabled: $gpuEnabled, ')
          ..write('performancePreset: $performancePreset, ')
          ..write('keepModelLoaded: $keepModelLoaded, ')
          ..write('autoUnloadMinutes: $autoUnloadMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    modelId,
    cpuThreads,
    contextLength,
    temperature,
    topP,
    topK,
    maxTokens,
    repetitionPenalty,
    gpuEnabled,
    performancePreset,
    keepModelLoaded,
    autoUnloadMinutes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InferenceSetting &&
          other.id == this.id &&
          other.modelId == this.modelId &&
          other.cpuThreads == this.cpuThreads &&
          other.contextLength == this.contextLength &&
          other.temperature == this.temperature &&
          other.topP == this.topP &&
          other.topK == this.topK &&
          other.maxTokens == this.maxTokens &&
          other.repetitionPenalty == this.repetitionPenalty &&
          other.gpuEnabled == this.gpuEnabled &&
          other.performancePreset == this.performancePreset &&
          other.keepModelLoaded == this.keepModelLoaded &&
          other.autoUnloadMinutes == this.autoUnloadMinutes);
}

class InferenceSettingsCompanion extends UpdateCompanion<InferenceSetting> {
  final Value<String> id;
  final Value<String?> modelId;
  final Value<int> cpuThreads;
  final Value<int> contextLength;
  final Value<double> temperature;
  final Value<double> topP;
  final Value<int> topK;
  final Value<int> maxTokens;
  final Value<double> repetitionPenalty;
  final Value<bool> gpuEnabled;
  final Value<String> performancePreset;
  final Value<bool> keepModelLoaded;
  final Value<int> autoUnloadMinutes;
  final Value<int> rowid;
  const InferenceSettingsCompanion({
    this.id = const Value.absent(),
    this.modelId = const Value.absent(),
    this.cpuThreads = const Value.absent(),
    this.contextLength = const Value.absent(),
    this.temperature = const Value.absent(),
    this.topP = const Value.absent(),
    this.topK = const Value.absent(),
    this.maxTokens = const Value.absent(),
    this.repetitionPenalty = const Value.absent(),
    this.gpuEnabled = const Value.absent(),
    this.performancePreset = const Value.absent(),
    this.keepModelLoaded = const Value.absent(),
    this.autoUnloadMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InferenceSettingsCompanion.insert({
    required String id,
    this.modelId = const Value.absent(),
    this.cpuThreads = const Value.absent(),
    this.contextLength = const Value.absent(),
    this.temperature = const Value.absent(),
    this.topP = const Value.absent(),
    this.topK = const Value.absent(),
    this.maxTokens = const Value.absent(),
    this.repetitionPenalty = const Value.absent(),
    this.gpuEnabled = const Value.absent(),
    this.performancePreset = const Value.absent(),
    this.keepModelLoaded = const Value.absent(),
    this.autoUnloadMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<InferenceSetting> custom({
    Expression<String>? id,
    Expression<String>? modelId,
    Expression<int>? cpuThreads,
    Expression<int>? contextLength,
    Expression<double>? temperature,
    Expression<double>? topP,
    Expression<int>? topK,
    Expression<int>? maxTokens,
    Expression<double>? repetitionPenalty,
    Expression<bool>? gpuEnabled,
    Expression<String>? performancePreset,
    Expression<bool>? keepModelLoaded,
    Expression<int>? autoUnloadMinutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modelId != null) 'model_id': modelId,
      if (cpuThreads != null) 'cpu_threads': cpuThreads,
      if (contextLength != null) 'context_length': contextLength,
      if (temperature != null) 'temperature': temperature,
      if (topP != null) 'top_p': topP,
      if (topK != null) 'top_k': topK,
      if (maxTokens != null) 'max_tokens': maxTokens,
      if (repetitionPenalty != null) 'repetition_penalty': repetitionPenalty,
      if (gpuEnabled != null) 'gpu_enabled': gpuEnabled,
      if (performancePreset != null) 'performance_preset': performancePreset,
      if (keepModelLoaded != null) 'keep_model_loaded': keepModelLoaded,
      if (autoUnloadMinutes != null) 'auto_unload_minutes': autoUnloadMinutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InferenceSettingsCompanion copyWith({
    Value<String>? id,
    Value<String?>? modelId,
    Value<int>? cpuThreads,
    Value<int>? contextLength,
    Value<double>? temperature,
    Value<double>? topP,
    Value<int>? topK,
    Value<int>? maxTokens,
    Value<double>? repetitionPenalty,
    Value<bool>? gpuEnabled,
    Value<String>? performancePreset,
    Value<bool>? keepModelLoaded,
    Value<int>? autoUnloadMinutes,
    Value<int>? rowid,
  }) {
    return InferenceSettingsCompanion(
      id: id ?? this.id,
      modelId: modelId ?? this.modelId,
      cpuThreads: cpuThreads ?? this.cpuThreads,
      contextLength: contextLength ?? this.contextLength,
      temperature: temperature ?? this.temperature,
      topP: topP ?? this.topP,
      topK: topK ?? this.topK,
      maxTokens: maxTokens ?? this.maxTokens,
      repetitionPenalty: repetitionPenalty ?? this.repetitionPenalty,
      gpuEnabled: gpuEnabled ?? this.gpuEnabled,
      performancePreset: performancePreset ?? this.performancePreset,
      keepModelLoaded: keepModelLoaded ?? this.keepModelLoaded,
      autoUnloadMinutes: autoUnloadMinutes ?? this.autoUnloadMinutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (cpuThreads.present) {
      map['cpu_threads'] = Variable<int>(cpuThreads.value);
    }
    if (contextLength.present) {
      map['context_length'] = Variable<int>(contextLength.value);
    }
    if (temperature.present) {
      map['temperature'] = Variable<double>(temperature.value);
    }
    if (topP.present) {
      map['top_p'] = Variable<double>(topP.value);
    }
    if (topK.present) {
      map['top_k'] = Variable<int>(topK.value);
    }
    if (maxTokens.present) {
      map['max_tokens'] = Variable<int>(maxTokens.value);
    }
    if (repetitionPenalty.present) {
      map['repetition_penalty'] = Variable<double>(repetitionPenalty.value);
    }
    if (gpuEnabled.present) {
      map['gpu_enabled'] = Variable<bool>(gpuEnabled.value);
    }
    if (performancePreset.present) {
      map['performance_preset'] = Variable<String>(performancePreset.value);
    }
    if (keepModelLoaded.present) {
      map['keep_model_loaded'] = Variable<bool>(keepModelLoaded.value);
    }
    if (autoUnloadMinutes.present) {
      map['auto_unload_minutes'] = Variable<int>(autoUnloadMinutes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InferenceSettingsCompanion(')
          ..write('id: $id, ')
          ..write('modelId: $modelId, ')
          ..write('cpuThreads: $cpuThreads, ')
          ..write('contextLength: $contextLength, ')
          ..write('temperature: $temperature, ')
          ..write('topP: $topP, ')
          ..write('topK: $topK, ')
          ..write('maxTokens: $maxTokens, ')
          ..write('repetitionPenalty: $repetitionPenalty, ')
          ..write('gpuEnabled: $gpuEnabled, ')
          ..write('performancePreset: $performancePreset, ')
          ..write('keepModelLoaded: $keepModelLoaded, ')
          ..write('autoUnloadMinutes: $autoUnloadMinutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InstallationManifestsTable extends InstallationManifests
    with TableInfo<$InstallationManifestsTable, InstallationManifest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InstallationManifestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelIdMeta = const VerificationMeta(
    'modelId',
  );
  @override
  late final GeneratedColumn<String> modelId = GeneratedColumn<String>(
    'model_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('main'),
  );
  static const VerificationMeta _filenameMeta = const VerificationMeta(
    'filename',
  );
  @override
  late final GeneratedColumn<String> filename = GeneratedColumn<String>(
    'filename',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileTypeMeta = const VerificationMeta(
    'fileType',
  );
  @override
  late final GeneratedColumn<String> fileType = GeneratedColumn<String>(
    'file_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('model'),
  );
  static const VerificationMeta _expectedSizeMeta = const VerificationMeta(
    'expectedSize',
  );
  @override
  late final GeneratedColumn<int> expectedSize = GeneratedColumn<int>(
    'expected_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _expectedSha256Meta = const VerificationMeta(
    'expectedSha256',
  );
  @override
  late final GeneratedColumn<String> expectedSha256 = GeneratedColumn<String>(
    'expected_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRequiredMeta = const VerificationMeta(
    'isRequired',
  );
  @override
  late final GeneratedColumn<bool> isRequired = GeneratedColumn<bool>(
    'is_required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_required" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    modelId,
    revision,
    filename,
    fileType,
    expectedSize,
    expectedSha256,
    isRequired,
    status,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'installation_manifests';
  @override
  VerificationContext validateIntegrity(
    Insertable<InstallationManifest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('model_id')) {
      context.handle(
        _modelIdMeta,
        modelId.isAcceptableOrUnknown(data['model_id']!, _modelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_modelIdMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('filename')) {
      context.handle(
        _filenameMeta,
        filename.isAcceptableOrUnknown(data['filename']!, _filenameMeta),
      );
    } else if (isInserting) {
      context.missing(_filenameMeta);
    }
    if (data.containsKey('file_type')) {
      context.handle(
        _fileTypeMeta,
        fileType.isAcceptableOrUnknown(data['file_type']!, _fileTypeMeta),
      );
    }
    if (data.containsKey('expected_size')) {
      context.handle(
        _expectedSizeMeta,
        expectedSize.isAcceptableOrUnknown(
          data['expected_size']!,
          _expectedSizeMeta,
        ),
      );
    }
    if (data.containsKey('expected_sha256')) {
      context.handle(
        _expectedSha256Meta,
        expectedSha256.isAcceptableOrUnknown(
          data['expected_sha256']!,
          _expectedSha256Meta,
        ),
      );
    }
    if (data.containsKey('is_required')) {
      context.handle(
        _isRequiredMeta,
        isRequired.isAcceptableOrUnknown(data['is_required']!, _isRequiredMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InstallationManifest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InstallationManifest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      modelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_id'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      )!,
      filename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filename'],
      )!,
      fileType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_type'],
      )!,
      expectedSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_size'],
      )!,
      expectedSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected_sha256'],
      ),
      isRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_required'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InstallationManifestsTable createAlias(String alias) {
    return $InstallationManifestsTable(attachedDatabase, alias);
  }
}

class InstallationManifest extends DataClass
    implements Insertable<InstallationManifest> {
  final String id;
  final String modelId;
  final String revision;
  final String filename;
  final String fileType;
  final int expectedSize;
  final String? expectedSha256;
  final bool isRequired;
  final String status;
  final DateTime updatedAt;
  const InstallationManifest({
    required this.id,
    required this.modelId,
    required this.revision,
    required this.filename,
    required this.fileType,
    required this.expectedSize,
    this.expectedSha256,
    required this.isRequired,
    required this.status,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['model_id'] = Variable<String>(modelId);
    map['revision'] = Variable<String>(revision);
    map['filename'] = Variable<String>(filename);
    map['file_type'] = Variable<String>(fileType);
    map['expected_size'] = Variable<int>(expectedSize);
    if (!nullToAbsent || expectedSha256 != null) {
      map['expected_sha256'] = Variable<String>(expectedSha256);
    }
    map['is_required'] = Variable<bool>(isRequired);
    map['status'] = Variable<String>(status);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  InstallationManifestsCompanion toCompanion(bool nullToAbsent) {
    return InstallationManifestsCompanion(
      id: Value(id),
      modelId: Value(modelId),
      revision: Value(revision),
      filename: Value(filename),
      fileType: Value(fileType),
      expectedSize: Value(expectedSize),
      expectedSha256: expectedSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedSha256),
      isRequired: Value(isRequired),
      status: Value(status),
      updatedAt: Value(updatedAt),
    );
  }

  factory InstallationManifest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InstallationManifest(
      id: serializer.fromJson<String>(json['id']),
      modelId: serializer.fromJson<String>(json['modelId']),
      revision: serializer.fromJson<String>(json['revision']),
      filename: serializer.fromJson<String>(json['filename']),
      fileType: serializer.fromJson<String>(json['fileType']),
      expectedSize: serializer.fromJson<int>(json['expectedSize']),
      expectedSha256: serializer.fromJson<String?>(json['expectedSha256']),
      isRequired: serializer.fromJson<bool>(json['isRequired']),
      status: serializer.fromJson<String>(json['status']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modelId': serializer.toJson<String>(modelId),
      'revision': serializer.toJson<String>(revision),
      'filename': serializer.toJson<String>(filename),
      'fileType': serializer.toJson<String>(fileType),
      'expectedSize': serializer.toJson<int>(expectedSize),
      'expectedSha256': serializer.toJson<String?>(expectedSha256),
      'isRequired': serializer.toJson<bool>(isRequired),
      'status': serializer.toJson<String>(status),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  InstallationManifest copyWith({
    String? id,
    String? modelId,
    String? revision,
    String? filename,
    String? fileType,
    int? expectedSize,
    Value<String?> expectedSha256 = const Value.absent(),
    bool? isRequired,
    String? status,
    DateTime? updatedAt,
  }) => InstallationManifest(
    id: id ?? this.id,
    modelId: modelId ?? this.modelId,
    revision: revision ?? this.revision,
    filename: filename ?? this.filename,
    fileType: fileType ?? this.fileType,
    expectedSize: expectedSize ?? this.expectedSize,
    expectedSha256: expectedSha256.present
        ? expectedSha256.value
        : this.expectedSha256,
    isRequired: isRequired ?? this.isRequired,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InstallationManifest copyWithCompanion(InstallationManifestsCompanion data) {
    return InstallationManifest(
      id: data.id.present ? data.id.value : this.id,
      modelId: data.modelId.present ? data.modelId.value : this.modelId,
      revision: data.revision.present ? data.revision.value : this.revision,
      filename: data.filename.present ? data.filename.value : this.filename,
      fileType: data.fileType.present ? data.fileType.value : this.fileType,
      expectedSize: data.expectedSize.present
          ? data.expectedSize.value
          : this.expectedSize,
      expectedSha256: data.expectedSha256.present
          ? data.expectedSha256.value
          : this.expectedSha256,
      isRequired: data.isRequired.present
          ? data.isRequired.value
          : this.isRequired,
      status: data.status.present ? data.status.value : this.status,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InstallationManifest(')
          ..write('id: $id, ')
          ..write('modelId: $modelId, ')
          ..write('revision: $revision, ')
          ..write('filename: $filename, ')
          ..write('fileType: $fileType, ')
          ..write('expectedSize: $expectedSize, ')
          ..write('expectedSha256: $expectedSha256, ')
          ..write('isRequired: $isRequired, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    modelId,
    revision,
    filename,
    fileType,
    expectedSize,
    expectedSha256,
    isRequired,
    status,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InstallationManifest &&
          other.id == this.id &&
          other.modelId == this.modelId &&
          other.revision == this.revision &&
          other.filename == this.filename &&
          other.fileType == this.fileType &&
          other.expectedSize == this.expectedSize &&
          other.expectedSha256 == this.expectedSha256 &&
          other.isRequired == this.isRequired &&
          other.status == this.status &&
          other.updatedAt == this.updatedAt);
}

class InstallationManifestsCompanion
    extends UpdateCompanion<InstallationManifest> {
  final Value<String> id;
  final Value<String> modelId;
  final Value<String> revision;
  final Value<String> filename;
  final Value<String> fileType;
  final Value<int> expectedSize;
  final Value<String?> expectedSha256;
  final Value<bool> isRequired;
  final Value<String> status;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const InstallationManifestsCompanion({
    this.id = const Value.absent(),
    this.modelId = const Value.absent(),
    this.revision = const Value.absent(),
    this.filename = const Value.absent(),
    this.fileType = const Value.absent(),
    this.expectedSize = const Value.absent(),
    this.expectedSha256 = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.status = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InstallationManifestsCompanion.insert({
    required String id,
    required String modelId,
    this.revision = const Value.absent(),
    required String filename,
    this.fileType = const Value.absent(),
    this.expectedSize = const Value.absent(),
    this.expectedSha256 = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       modelId = Value(modelId),
       filename = Value(filename),
       updatedAt = Value(updatedAt);
  static Insertable<InstallationManifest> custom({
    Expression<String>? id,
    Expression<String>? modelId,
    Expression<String>? revision,
    Expression<String>? filename,
    Expression<String>? fileType,
    Expression<int>? expectedSize,
    Expression<String>? expectedSha256,
    Expression<bool>? isRequired,
    Expression<String>? status,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modelId != null) 'model_id': modelId,
      if (revision != null) 'revision': revision,
      if (filename != null) 'filename': filename,
      if (fileType != null) 'file_type': fileType,
      if (expectedSize != null) 'expected_size': expectedSize,
      if (expectedSha256 != null) 'expected_sha256': expectedSha256,
      if (isRequired != null) 'is_required': isRequired,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InstallationManifestsCompanion copyWith({
    Value<String>? id,
    Value<String>? modelId,
    Value<String>? revision,
    Value<String>? filename,
    Value<String>? fileType,
    Value<int>? expectedSize,
    Value<String?>? expectedSha256,
    Value<bool>? isRequired,
    Value<String>? status,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return InstallationManifestsCompanion(
      id: id ?? this.id,
      modelId: modelId ?? this.modelId,
      revision: revision ?? this.revision,
      filename: filename ?? this.filename,
      fileType: fileType ?? this.fileType,
      expectedSize: expectedSize ?? this.expectedSize,
      expectedSha256: expectedSha256 ?? this.expectedSha256,
      isRequired: isRequired ?? this.isRequired,
      status: status ?? this.status,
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
    if (modelId.present) {
      map['model_id'] = Variable<String>(modelId.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    if (filename.present) {
      map['filename'] = Variable<String>(filename.value);
    }
    if (fileType.present) {
      map['file_type'] = Variable<String>(fileType.value);
    }
    if (expectedSize.present) {
      map['expected_size'] = Variable<int>(expectedSize.value);
    }
    if (expectedSha256.present) {
      map['expected_sha256'] = Variable<String>(expectedSha256.value);
    }
    if (isRequired.present) {
      map['is_required'] = Variable<bool>(isRequired.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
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
    return (StringBuffer('InstallationManifestsCompanion(')
          ..write('id: $id, ')
          ..write('modelId: $modelId, ')
          ..write('revision: $revision, ')
          ..write('filename: $filename, ')
          ..write('fileType: $fileType, ')
          ..write('expectedSize: $expectedSize, ')
          ..write('expectedSha256: $expectedSha256, ')
          ..write('isRequired: $isRequired, ')
          ..write('status: $status, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ModelsTable models = $ModelsTable(this);
  late final $ModelFilesTable modelFiles = $ModelFilesTable(this);
  late final $ConversationsTable conversations = $ConversationsTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $DownloadsTable downloads = $DownloadsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $InferenceSettingsTable inferenceSettings =
      $InferenceSettingsTable(this);
  late final $InstallationManifestsTable installationManifests =
      $InstallationManifestsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    models,
    modelFiles,
    conversations,
    messages,
    attachments,
    downloads,
    appSettings,
    inferenceSettings,
    installationManifests,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'models',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('model_files', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conversations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('messages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'messages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attachments', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ModelsTableCreateCompanionBuilder =
    ModelsCompanion Function({
      required String id,
      required String repositoryId,
      required String modelName,
      required String publisher,
      Value<String> architecture,
      Value<String> parameterCount,
      Value<String> modelType,
      required String localModelPath,
      required String quantization,
      Value<String> revision,
      Value<String> licence,
      Value<String?> chatTemplate,
      Value<int> fileSize,
      Value<bool> hasVisionProjector,
      Value<DateTime?> installedAt,
      Value<DateTime?> lastUsedAt,
      Value<bool> isInstalled,
      Value<bool> isLoaded,
      Value<int> rowid,
    });
typedef $$ModelsTableUpdateCompanionBuilder =
    ModelsCompanion Function({
      Value<String> id,
      Value<String> repositoryId,
      Value<String> modelName,
      Value<String> publisher,
      Value<String> architecture,
      Value<String> parameterCount,
      Value<String> modelType,
      Value<String> localModelPath,
      Value<String> quantization,
      Value<String> revision,
      Value<String> licence,
      Value<String?> chatTemplate,
      Value<int> fileSize,
      Value<bool> hasVisionProjector,
      Value<DateTime?> installedAt,
      Value<DateTime?> lastUsedAt,
      Value<bool> isInstalled,
      Value<bool> isLoaded,
      Value<int> rowid,
    });

final class $$ModelsTableReferences
    extends BaseReferences<_$AppDatabase, $ModelsTable, Model> {
  $$ModelsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ModelFilesTable, List<ModelFile>>
  _modelFilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.modelFiles,
    aliasName: 'models__id__model_files__model_id',
  );

  $$ModelFilesTableProcessedTableManager get modelFilesRefs {
    final manager = $$ModelFilesTableTableManager(
      $_db,
      $_db.modelFiles,
    ).filter((f) => f.modelId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_modelFilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ModelsTableFilterComposer
    extends Composer<_$AppDatabase, $ModelsTable> {
  $$ModelsTableFilterComposer({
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

  ColumnFilters<String> get repositoryId => $composableBuilder(
    column: $table.repositoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get architecture => $composableBuilder(
    column: $table.architecture,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parameterCount => $composableBuilder(
    column: $table.parameterCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelType => $composableBuilder(
    column: $table.modelType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localModelPath => $composableBuilder(
    column: $table.localModelPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantization => $composableBuilder(
    column: $table.quantization,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licence => $composableBuilder(
    column: $table.licence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chatTemplate => $composableBuilder(
    column: $table.chatTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasVisionProjector => $composableBuilder(
    column: $table.hasVisionProjector,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isInstalled => $composableBuilder(
    column: $table.isInstalled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLoaded => $composableBuilder(
    column: $table.isLoaded,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> modelFilesRefs(
    Expression<bool> Function($$ModelFilesTableFilterComposer f) f,
  ) {
    final $$ModelFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.modelFiles,
      getReferencedColumn: (t) => t.modelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModelFilesTableFilterComposer(
            $db: $db,
            $table: $db.modelFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ModelsTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelsTable> {
  $$ModelsTableOrderingComposer({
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

  ColumnOrderings<String> get repositoryId => $composableBuilder(
    column: $table.repositoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get architecture => $composableBuilder(
    column: $table.architecture,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parameterCount => $composableBuilder(
    column: $table.parameterCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelType => $composableBuilder(
    column: $table.modelType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localModelPath => $composableBuilder(
    column: $table.localModelPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantization => $composableBuilder(
    column: $table.quantization,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licence => $composableBuilder(
    column: $table.licence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chatTemplate => $composableBuilder(
    column: $table.chatTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasVisionProjector => $composableBuilder(
    column: $table.hasVisionProjector,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isInstalled => $composableBuilder(
    column: $table.isInstalled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLoaded => $composableBuilder(
    column: $table.isLoaded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelsTable> {
  $$ModelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get repositoryId => $composableBuilder(
    column: $table.repositoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelName =>
      $composableBuilder(column: $table.modelName, builder: (column) => column);

  GeneratedColumn<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get architecture => $composableBuilder(
    column: $table.architecture,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parameterCount => $composableBuilder(
    column: $table.parameterCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelType =>
      $composableBuilder(column: $table.modelType, builder: (column) => column);

  GeneratedColumn<String> get localModelPath => $composableBuilder(
    column: $table.localModelPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quantization => $composableBuilder(
    column: $table.quantization,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get licence =>
      $composableBuilder(column: $table.licence, builder: (column) => column);

  GeneratedColumn<String> get chatTemplate => $composableBuilder(
    column: $table.chatTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<bool> get hasVisionProjector => $composableBuilder(
    column: $table.hasVisionProjector,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isInstalled => $composableBuilder(
    column: $table.isInstalled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLoaded =>
      $composableBuilder(column: $table.isLoaded, builder: (column) => column);

  Expression<T> modelFilesRefs<T extends Object>(
    Expression<T> Function($$ModelFilesTableAnnotationComposer a) f,
  ) {
    final $$ModelFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.modelFiles,
      getReferencedColumn: (t) => t.modelId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModelFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.modelFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ModelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModelsTable,
          Model,
          $$ModelsTableFilterComposer,
          $$ModelsTableOrderingComposer,
          $$ModelsTableAnnotationComposer,
          $$ModelsTableCreateCompanionBuilder,
          $$ModelsTableUpdateCompanionBuilder,
          (Model, $$ModelsTableReferences),
          Model,
          PrefetchHooks Function({bool modelFilesRefs})
        > {
  $$ModelsTableTableManager(_$AppDatabase db, $ModelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> repositoryId = const Value.absent(),
                Value<String> modelName = const Value.absent(),
                Value<String> publisher = const Value.absent(),
                Value<String> architecture = const Value.absent(),
                Value<String> parameterCount = const Value.absent(),
                Value<String> modelType = const Value.absent(),
                Value<String> localModelPath = const Value.absent(),
                Value<String> quantization = const Value.absent(),
                Value<String> revision = const Value.absent(),
                Value<String> licence = const Value.absent(),
                Value<String?> chatTemplate = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<bool> hasVisionProjector = const Value.absent(),
                Value<DateTime?> installedAt = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<bool> isInstalled = const Value.absent(),
                Value<bool> isLoaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelsCompanion(
                id: id,
                repositoryId: repositoryId,
                modelName: modelName,
                publisher: publisher,
                architecture: architecture,
                parameterCount: parameterCount,
                modelType: modelType,
                localModelPath: localModelPath,
                quantization: quantization,
                revision: revision,
                licence: licence,
                chatTemplate: chatTemplate,
                fileSize: fileSize,
                hasVisionProjector: hasVisionProjector,
                installedAt: installedAt,
                lastUsedAt: lastUsedAt,
                isInstalled: isInstalled,
                isLoaded: isLoaded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String repositoryId,
                required String modelName,
                required String publisher,
                Value<String> architecture = const Value.absent(),
                Value<String> parameterCount = const Value.absent(),
                Value<String> modelType = const Value.absent(),
                required String localModelPath,
                required String quantization,
                Value<String> revision = const Value.absent(),
                Value<String> licence = const Value.absent(),
                Value<String?> chatTemplate = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<bool> hasVisionProjector = const Value.absent(),
                Value<DateTime?> installedAt = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<bool> isInstalled = const Value.absent(),
                Value<bool> isLoaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelsCompanion.insert(
                id: id,
                repositoryId: repositoryId,
                modelName: modelName,
                publisher: publisher,
                architecture: architecture,
                parameterCount: parameterCount,
                modelType: modelType,
                localModelPath: localModelPath,
                quantization: quantization,
                revision: revision,
                licence: licence,
                chatTemplate: chatTemplate,
                fileSize: fileSize,
                hasVisionProjector: hasVisionProjector,
                installedAt: installedAt,
                lastUsedAt: lastUsedAt,
                isInstalled: isInstalled,
                isLoaded: isLoaded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$ModelsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({modelFilesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (modelFilesRefs) db.modelFiles],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (modelFilesRefs)
                    await $_getPrefetchedData<Model, $ModelsTable, ModelFile>(
                      currentTable: table,
                      referencedTable: $$ModelsTableReferences
                          ._modelFilesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ModelsTableReferences(db, table, p0).modelFilesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.modelId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ModelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModelsTable,
      Model,
      $$ModelsTableFilterComposer,
      $$ModelsTableOrderingComposer,
      $$ModelsTableAnnotationComposer,
      $$ModelsTableCreateCompanionBuilder,
      $$ModelsTableUpdateCompanionBuilder,
      (Model, $$ModelsTableReferences),
      Model,
      PrefetchHooks Function({bool modelFilesRefs})
    >;
typedef $$ModelFilesTableCreateCompanionBuilder =
    ModelFilesCompanion Function({
      required String id,
      required String modelId,
      required String filename,
      required String filePath,
      required String fileType,
      Value<int> fileSize,
      Value<String?> checksum,
      Value<String> downloadStatus,
      Value<int> rowid,
    });
typedef $$ModelFilesTableUpdateCompanionBuilder =
    ModelFilesCompanion Function({
      Value<String> id,
      Value<String> modelId,
      Value<String> filename,
      Value<String> filePath,
      Value<String> fileType,
      Value<int> fileSize,
      Value<String?> checksum,
      Value<String> downloadStatus,
      Value<int> rowid,
    });

final class $$ModelFilesTableReferences
    extends BaseReferences<_$AppDatabase, $ModelFilesTable, ModelFile> {
  $$ModelFilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ModelsTable _modelIdTable(_$AppDatabase db) =>
      db.models.createAlias('model_files__model_id__models__id');

  $$ModelsTableProcessedTableManager get modelId {
    final $_column = $_itemColumn<String>('model_id')!;

    final manager = $$ModelsTableTableManager(
      $_db,
      $_db.models,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_modelIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ModelFilesTableFilterComposer
    extends Composer<_$AppDatabase, $ModelFilesTable> {
  $$ModelFilesTableFilterComposer({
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

  ColumnFilters<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$ModelsTableFilterComposer get modelId {
    final $$ModelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modelId,
      referencedTable: $db.models,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModelsTableFilterComposer(
            $db: $db,
            $table: $db.models,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ModelFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelFilesTable> {
  $$ModelFilesTableOrderingComposer({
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

  ColumnOrderings<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$ModelsTableOrderingComposer get modelId {
    final $$ModelsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modelId,
      referencedTable: $db.models,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModelsTableOrderingComposer(
            $db: $db,
            $table: $db.models,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ModelFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelFilesTable> {
  $$ModelFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filename =>
      $composableBuilder(column: $table.filename, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get fileType =>
      $composableBuilder(column: $table.fileType, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<String> get downloadStatus => $composableBuilder(
    column: $table.downloadStatus,
    builder: (column) => column,
  );

  $$ModelsTableAnnotationComposer get modelId {
    final $$ModelsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.modelId,
      referencedTable: $db.models,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ModelsTableAnnotationComposer(
            $db: $db,
            $table: $db.models,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ModelFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModelFilesTable,
          ModelFile,
          $$ModelFilesTableFilterComposer,
          $$ModelFilesTableOrderingComposer,
          $$ModelFilesTableAnnotationComposer,
          $$ModelFilesTableCreateCompanionBuilder,
          $$ModelFilesTableUpdateCompanionBuilder,
          (ModelFile, $$ModelFilesTableReferences),
          ModelFile,
          PrefetchHooks Function({bool modelId})
        > {
  $$ModelFilesTableTableManager(_$AppDatabase db, $ModelFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> modelId = const Value.absent(),
                Value<String> filename = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> fileType = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<String?> checksum = const Value.absent(),
                Value<String> downloadStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelFilesCompanion(
                id: id,
                modelId: modelId,
                filename: filename,
                filePath: filePath,
                fileType: fileType,
                fileSize: fileSize,
                checksum: checksum,
                downloadStatus: downloadStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String modelId,
                required String filename,
                required String filePath,
                required String fileType,
                Value<int> fileSize = const Value.absent(),
                Value<String?> checksum = const Value.absent(),
                Value<String> downloadStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelFilesCompanion.insert(
                id: id,
                modelId: modelId,
                filename: filename,
                filePath: filePath,
                fileType: fileType,
                fileSize: fileSize,
                checksum: checksum,
                downloadStatus: downloadStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ModelFilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({modelId = false}) {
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
                    if (modelId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.modelId,
                                referencedTable: $$ModelFilesTableReferences
                                    ._modelIdTable(db),
                                referencedColumn: $$ModelFilesTableReferences
                                    ._modelIdTable(db)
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

typedef $$ModelFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModelFilesTable,
      ModelFile,
      $$ModelFilesTableFilterComposer,
      $$ModelFilesTableOrderingComposer,
      $$ModelFilesTableAnnotationComposer,
      $$ModelFilesTableCreateCompanionBuilder,
      $$ModelFilesTableUpdateCompanionBuilder,
      (ModelFile, $$ModelFilesTableReferences),
      ModelFile,
      PrefetchHooks Function({bool modelId})
    >;
typedef $$ConversationsTableCreateCompanionBuilder =
    ConversationsCompanion Function({
      required String id,
      required String title,
      Value<String?> activeModelId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<bool> isPinned,
      Value<int> rowid,
    });
typedef $$ConversationsTableUpdateCompanionBuilder =
    ConversationsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> activeModelId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> isPinned,
      Value<int> rowid,
    });

final class $$ConversationsTableReferences
    extends BaseReferences<_$AppDatabase, $ConversationsTable, Conversation> {
  $$ConversationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$MessagesTable, List<Message>> _messagesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.messages,
    aliasName: 'conversations__id__messages__conversation_id',
  );

  $$MessagesTableProcessedTableManager get messagesRefs {
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.conversationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_messagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ConversationsTableFilterComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableFilterComposer({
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

  ColumnFilters<String> get activeModelId => $composableBuilder(
    column: $table.activeModelId,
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

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> messagesRefs(
    Expression<bool> Function($$MessagesTableFilterComposer f) f,
  ) {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.conversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConversationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableOrderingComposer({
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

  ColumnOrderings<String> get activeModelId => $composableBuilder(
    column: $table.activeModelId,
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

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConversationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableAnnotationComposer({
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

  GeneratedColumn<String> get activeModelId => $composableBuilder(
    column: $table.activeModelId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  Expression<T> messagesRefs<T extends Object>(
    Expression<T> Function($$MessagesTableAnnotationComposer a) f,
  ) {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.conversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConversationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConversationsTable,
          Conversation,
          $$ConversationsTableFilterComposer,
          $$ConversationsTableOrderingComposer,
          $$ConversationsTableAnnotationComposer,
          $$ConversationsTableCreateCompanionBuilder,
          $$ConversationsTableUpdateCompanionBuilder,
          (Conversation, $$ConversationsTableReferences),
          Conversation,
          PrefetchHooks Function({bool messagesRefs})
        > {
  $$ConversationsTableTableManager(_$AppDatabase db, $ConversationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> activeModelId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion(
                id: id,
                title: title,
                activeModelId: activeModelId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isPinned: isPinned,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> activeModelId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<bool> isPinned = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion.insert(
                id: id,
                title: title,
                activeModelId: activeModelId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isPinned: isPinned,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ConversationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({messagesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (messagesRefs) db.messages],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (messagesRefs)
                    await $_getPrefetchedData<
                      Conversation,
                      $ConversationsTable,
                      Message
                    >(
                      currentTable: table,
                      referencedTable: $$ConversationsTableReferences
                          ._messagesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ConversationsTableReferences(
                            db,
                            table,
                            p0,
                          ).messagesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.conversationId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConversationsTable,
      Conversation,
      $$ConversationsTableFilterComposer,
      $$ConversationsTableOrderingComposer,
      $$ConversationsTableAnnotationComposer,
      $$ConversationsTableCreateCompanionBuilder,
      $$ConversationsTableUpdateCompanionBuilder,
      (Conversation, $$ConversationsTableReferences),
      Conversation,
      PrefetchHooks Function({bool messagesRefs})
    >;
typedef $$MessagesTableCreateCompanionBuilder =
    MessagesCompanion Function({
      required String id,
      required String conversationId,
      required String role,
      required String content,
      required DateTime createdAt,
      Value<int> generationDurationMs,
      Value<int> tokenCount,
      Value<String?> modelName,
      Value<int> rowid,
    });
typedef $$MessagesTableUpdateCompanionBuilder =
    MessagesCompanion Function({
      Value<String> id,
      Value<String> conversationId,
      Value<String> role,
      Value<String> content,
      Value<DateTime> createdAt,
      Value<int> generationDurationMs,
      Value<int> tokenCount,
      Value<String?> modelName,
      Value<int> rowid,
    });

final class $$MessagesTableReferences
    extends BaseReferences<_$AppDatabase, $MessagesTable, Message> {
  $$MessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConversationsTable _conversationIdTable(_$AppDatabase db) => db
      .conversations
      .createAlias('messages__conversation_id__conversations__id');

  $$ConversationsTableProcessedTableManager get conversationId {
    final $_column = $_itemColumn<String>('conversation_id')!;

    final manager = $$ConversationsTableTableManager(
      $_db,
      $_db.conversations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conversationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AttachmentsTable, List<Attachment>>
  _attachmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attachments,
    aliasName: 'messages__id__attachments__message_id',
  );

  $$AttachmentsTableProcessedTableManager get attachmentsRefs {
    final manager = $$AttachmentsTableTableManager(
      $_db,
      $_db.attachments,
    ).filter((f) => f.messageId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_attachmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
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

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generationDurationMs => $composableBuilder(
    column: $table.generationDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnFilters(column),
  );

  $$ConversationsTableFilterComposer get conversationId {
    final $$ConversationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableFilterComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> attachmentsRefs(
    Expression<bool> Function($$AttachmentsTableFilterComposer f) f,
  ) {
    final $$AttachmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.messageId,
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
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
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

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generationDurationMs => $composableBuilder(
    column: $table.generationDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConversationsTableOrderingComposer get conversationId {
    final $$ConversationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableOrderingComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get generationDurationMs => $composableBuilder(
    column: $table.generationDurationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelName =>
      $composableBuilder(column: $table.modelName, builder: (column) => column);

  $$ConversationsTableAnnotationComposer get conversationId {
    final $$ConversationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableAnnotationComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> attachmentsRefs<T extends Object>(
    Expression<T> Function($$AttachmentsTableAnnotationComposer a) f,
  ) {
    final $$AttachmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attachments,
      getReferencedColumn: (t) => t.messageId,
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
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          Message,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (Message, $$MessagesTableReferences),
          Message,
          PrefetchHooks Function({bool conversationId, bool attachmentsRefs})
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> generationDurationMs = const Value.absent(),
                Value<int> tokenCount = const Value.absent(),
                Value<String?> modelName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                conversationId: conversationId,
                role: role,
                content: content,
                createdAt: createdAt,
                generationDurationMs: generationDurationMs,
                tokenCount: tokenCount,
                modelName: modelName,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationId,
                required String role,
                required String content,
                required DateTime createdAt,
                Value<int> generationDurationMs = const Value.absent(),
                Value<int> tokenCount = const Value.absent(),
                Value<String?> modelName = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                conversationId: conversationId,
                role: role,
                content: content,
                createdAt: createdAt,
                generationDurationMs: generationDurationMs,
                tokenCount: tokenCount,
                modelName: modelName,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({conversationId = false, attachmentsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attachmentsRefs) db.attachments,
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
                        if (conversationId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.conversationId,
                                    referencedTable: $$MessagesTableReferences
                                        ._conversationIdTable(db),
                                    referencedColumn: $$MessagesTableReferences
                                        ._conversationIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attachmentsRefs)
                        await $_getPrefetchedData<
                          Message,
                          $MessagesTable,
                          Attachment
                        >(
                          currentTable: table,
                          referencedTable: $$MessagesTableReferences
                              ._attachmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).attachmentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.messageId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      Message,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (Message, $$MessagesTableReferences),
      Message,
      PrefetchHooks Function({bool conversationId, bool attachmentsRefs})
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      required String messageId,
      required String filePath,
      required String filename,
      required String mimeType,
      Value<int> fileSize,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> messageId,
      Value<String> filePath,
      Value<String> filename,
      Value<String> mimeType,
      Value<int> fileSize,
      Value<int> rowid,
    });

final class $$AttachmentsTableReferences
    extends BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment> {
  $$AttachmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MessagesTable _messageIdTable(_$AppDatabase db) =>
      db.messages.createAlias('attachments__message_id__messages__id');

  $$MessagesTableProcessedTableManager get messageId {
    final $_column = $_itemColumn<String>('message_id')!;

    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageIdTable($_db));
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

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  $$MessagesTableFilterComposer get messageId {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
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

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  $$MessagesTableOrderingComposer get messageId {
    final $$MessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableOrderingComposer(
            $db: $db,
            $table: $db.messages,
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

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get filename =>
      $composableBuilder(column: $table.filename, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  $$MessagesTableAnnotationComposer get messageId {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.messageId,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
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
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (Attachment, $$AttachmentsTableReferences),
          Attachment,
          PrefetchHooks Function({bool messageId})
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
                Value<String> messageId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> filename = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                messageId: messageId,
                filePath: filePath,
                filename: filename,
                mimeType: mimeType,
                fileSize: fileSize,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String messageId,
                required String filePath,
                required String filename,
                required String mimeType,
                Value<int> fileSize = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                messageId: messageId,
                filePath: filePath,
                filename: filename,
                mimeType: mimeType,
                fileSize: fileSize,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AttachmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({messageId = false}) {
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
                    if (messageId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.messageId,
                                referencedTable: $$AttachmentsTableReferences
                                    ._messageIdTable(db),
                                referencedColumn: $$AttachmentsTableReferences
                                    ._messageIdTable(db)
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
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (Attachment, $$AttachmentsTableReferences),
      Attachment,
      PrefetchHooks Function({bool messageId})
    >;
typedef $$DownloadsTableCreateCompanionBuilder =
    DownloadsCompanion Function({
      required String id,
      required String repositoryId,
      required String modelId,
      required String modelName,
      Value<String> publisher,
      Value<String> quantization,
      Value<String> modelType,
      Value<String> fileType,
      Value<String> revision,
      required String filename,
      required String downloadUrl,
      Value<String?> expectedSha256,
      required String temporaryPath,
      required String finalPath,
      Value<int> totalBytes,
      Value<int> downloadedBytes,
      Value<String> status,
      Value<String?> errorMessage,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$DownloadsTableUpdateCompanionBuilder =
    DownloadsCompanion Function({
      Value<String> id,
      Value<String> repositoryId,
      Value<String> modelId,
      Value<String> modelName,
      Value<String> publisher,
      Value<String> quantization,
      Value<String> modelType,
      Value<String> fileType,
      Value<String> revision,
      Value<String> filename,
      Value<String> downloadUrl,
      Value<String?> expectedSha256,
      Value<String> temporaryPath,
      Value<String> finalPath,
      Value<int> totalBytes,
      Value<int> downloadedBytes,
      Value<String> status,
      Value<String?> errorMessage,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DownloadsTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadsTable> {
  $$DownloadsTableFilterComposer({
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

  ColumnFilters<String> get repositoryId => $composableBuilder(
    column: $table.repositoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantization => $composableBuilder(
    column: $table.quantization,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelType => $composableBuilder(
    column: $table.modelType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadUrl => $composableBuilder(
    column: $table.downloadUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expectedSha256 => $composableBuilder(
    column: $table.expectedSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get temporaryPath => $composableBuilder(
    column: $table.temporaryPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finalPath => $composableBuilder(
    column: $table.finalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadedBytes => $composableBuilder(
    column: $table.downloadedBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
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
}

class $$DownloadsTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadsTable> {
  $$DownloadsTableOrderingComposer({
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

  ColumnOrderings<String> get repositoryId => $composableBuilder(
    column: $table.repositoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantization => $composableBuilder(
    column: $table.quantization,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelType => $composableBuilder(
    column: $table.modelType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadUrl => $composableBuilder(
    column: $table.downloadUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expectedSha256 => $composableBuilder(
    column: $table.expectedSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get temporaryPath => $composableBuilder(
    column: $table.temporaryPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finalPath => $composableBuilder(
    column: $table.finalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadedBytes => $composableBuilder(
    column: $table.downloadedBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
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

class $$DownloadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadsTable> {
  $$DownloadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get repositoryId => $composableBuilder(
    column: $table.repositoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<String> get modelName =>
      $composableBuilder(column: $table.modelName, builder: (column) => column);

  GeneratedColumn<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get quantization => $composableBuilder(
    column: $table.quantization,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelType =>
      $composableBuilder(column: $table.modelType, builder: (column) => column);

  GeneratedColumn<String> get fileType =>
      $composableBuilder(column: $table.fileType, builder: (column) => column);

  GeneratedColumn<String> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get filename =>
      $composableBuilder(column: $table.filename, builder: (column) => column);

  GeneratedColumn<String> get downloadUrl => $composableBuilder(
    column: $table.downloadUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expectedSha256 => $composableBuilder(
    column: $table.expectedSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get temporaryPath => $composableBuilder(
    column: $table.temporaryPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get finalPath =>
      $composableBuilder(column: $table.finalPath, builder: (column) => column);

  GeneratedColumn<int> get totalBytes => $composableBuilder(
    column: $table.totalBytes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get downloadedBytes => $composableBuilder(
    column: $table.downloadedBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DownloadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadsTable,
          Download,
          $$DownloadsTableFilterComposer,
          $$DownloadsTableOrderingComposer,
          $$DownloadsTableAnnotationComposer,
          $$DownloadsTableCreateCompanionBuilder,
          $$DownloadsTableUpdateCompanionBuilder,
          (Download, BaseReferences<_$AppDatabase, $DownloadsTable, Download>),
          Download,
          PrefetchHooks Function()
        > {
  $$DownloadsTableTableManager(_$AppDatabase db, $DownloadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> repositoryId = const Value.absent(),
                Value<String> modelId = const Value.absent(),
                Value<String> modelName = const Value.absent(),
                Value<String> publisher = const Value.absent(),
                Value<String> quantization = const Value.absent(),
                Value<String> modelType = const Value.absent(),
                Value<String> fileType = const Value.absent(),
                Value<String> revision = const Value.absent(),
                Value<String> filename = const Value.absent(),
                Value<String> downloadUrl = const Value.absent(),
                Value<String?> expectedSha256 = const Value.absent(),
                Value<String> temporaryPath = const Value.absent(),
                Value<String> finalPath = const Value.absent(),
                Value<int> totalBytes = const Value.absent(),
                Value<int> downloadedBytes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadsCompanion(
                id: id,
                repositoryId: repositoryId,
                modelId: modelId,
                modelName: modelName,
                publisher: publisher,
                quantization: quantization,
                modelType: modelType,
                fileType: fileType,
                revision: revision,
                filename: filename,
                downloadUrl: downloadUrl,
                expectedSha256: expectedSha256,
                temporaryPath: temporaryPath,
                finalPath: finalPath,
                totalBytes: totalBytes,
                downloadedBytes: downloadedBytes,
                status: status,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String repositoryId,
                required String modelId,
                required String modelName,
                Value<String> publisher = const Value.absent(),
                Value<String> quantization = const Value.absent(),
                Value<String> modelType = const Value.absent(),
                Value<String> fileType = const Value.absent(),
                Value<String> revision = const Value.absent(),
                required String filename,
                required String downloadUrl,
                Value<String?> expectedSha256 = const Value.absent(),
                required String temporaryPath,
                required String finalPath,
                Value<int> totalBytes = const Value.absent(),
                Value<int> downloadedBytes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DownloadsCompanion.insert(
                id: id,
                repositoryId: repositoryId,
                modelId: modelId,
                modelName: modelName,
                publisher: publisher,
                quantization: quantization,
                modelType: modelType,
                fileType: fileType,
                revision: revision,
                filename: filename,
                downloadUrl: downloadUrl,
                expectedSha256: expectedSha256,
                temporaryPath: temporaryPath,
                finalPath: finalPath,
                totalBytes: totalBytes,
                downloadedBytes: downloadedBytes,
                status: status,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadsTable,
      Download,
      $$DownloadsTableFilterComposer,
      $$DownloadsTableOrderingComposer,
      $$DownloadsTableAnnotationComposer,
      $$DownloadsTableCreateCompanionBuilder,
      $$DownloadsTableUpdateCompanionBuilder,
      (Download, BaseReferences<_$AppDatabase, $DownloadsTable, Download>),
      Download,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$InferenceSettingsTableCreateCompanionBuilder =
    InferenceSettingsCompanion Function({
      required String id,
      Value<String?> modelId,
      Value<int> cpuThreads,
      Value<int> contextLength,
      Value<double> temperature,
      Value<double> topP,
      Value<int> topK,
      Value<int> maxTokens,
      Value<double> repetitionPenalty,
      Value<bool> gpuEnabled,
      Value<String> performancePreset,
      Value<bool> keepModelLoaded,
      Value<int> autoUnloadMinutes,
      Value<int> rowid,
    });
typedef $$InferenceSettingsTableUpdateCompanionBuilder =
    InferenceSettingsCompanion Function({
      Value<String> id,
      Value<String?> modelId,
      Value<int> cpuThreads,
      Value<int> contextLength,
      Value<double> temperature,
      Value<double> topP,
      Value<int> topK,
      Value<int> maxTokens,
      Value<double> repetitionPenalty,
      Value<bool> gpuEnabled,
      Value<String> performancePreset,
      Value<bool> keepModelLoaded,
      Value<int> autoUnloadMinutes,
      Value<int> rowid,
    });

class $$InferenceSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $InferenceSettingsTable> {
  $$InferenceSettingsTableFilterComposer({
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

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cpuThreads => $composableBuilder(
    column: $table.cpuThreads,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contextLength => $composableBuilder(
    column: $table.contextLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get topP => $composableBuilder(
    column: $table.topP,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get topK => $composableBuilder(
    column: $table.topK,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxTokens => $composableBuilder(
    column: $table.maxTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get repetitionPenalty => $composableBuilder(
    column: $table.repetitionPenalty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gpuEnabled => $composableBuilder(
    column: $table.gpuEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get performancePreset => $composableBuilder(
    column: $table.performancePreset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keepModelLoaded => $composableBuilder(
    column: $table.keepModelLoaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get autoUnloadMinutes => $composableBuilder(
    column: $table.autoUnloadMinutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InferenceSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $InferenceSettingsTable> {
  $$InferenceSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cpuThreads => $composableBuilder(
    column: $table.cpuThreads,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contextLength => $composableBuilder(
    column: $table.contextLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get topP => $composableBuilder(
    column: $table.topP,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get topK => $composableBuilder(
    column: $table.topK,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxTokens => $composableBuilder(
    column: $table.maxTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get repetitionPenalty => $composableBuilder(
    column: $table.repetitionPenalty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gpuEnabled => $composableBuilder(
    column: $table.gpuEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get performancePreset => $composableBuilder(
    column: $table.performancePreset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keepModelLoaded => $composableBuilder(
    column: $table.keepModelLoaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get autoUnloadMinutes => $composableBuilder(
    column: $table.autoUnloadMinutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InferenceSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InferenceSettingsTable> {
  $$InferenceSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<int> get cpuThreads => $composableBuilder(
    column: $table.cpuThreads,
    builder: (column) => column,
  );

  GeneratedColumn<int> get contextLength => $composableBuilder(
    column: $table.contextLength,
    builder: (column) => column,
  );

  GeneratedColumn<double> get temperature => $composableBuilder(
    column: $table.temperature,
    builder: (column) => column,
  );

  GeneratedColumn<double> get topP =>
      $composableBuilder(column: $table.topP, builder: (column) => column);

  GeneratedColumn<int> get topK =>
      $composableBuilder(column: $table.topK, builder: (column) => column);

  GeneratedColumn<int> get maxTokens =>
      $composableBuilder(column: $table.maxTokens, builder: (column) => column);

  GeneratedColumn<double> get repetitionPenalty => $composableBuilder(
    column: $table.repetitionPenalty,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get gpuEnabled => $composableBuilder(
    column: $table.gpuEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get performancePreset => $composableBuilder(
    column: $table.performancePreset,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get keepModelLoaded => $composableBuilder(
    column: $table.keepModelLoaded,
    builder: (column) => column,
  );

  GeneratedColumn<int> get autoUnloadMinutes => $composableBuilder(
    column: $table.autoUnloadMinutes,
    builder: (column) => column,
  );
}

class $$InferenceSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InferenceSettingsTable,
          InferenceSetting,
          $$InferenceSettingsTableFilterComposer,
          $$InferenceSettingsTableOrderingComposer,
          $$InferenceSettingsTableAnnotationComposer,
          $$InferenceSettingsTableCreateCompanionBuilder,
          $$InferenceSettingsTableUpdateCompanionBuilder,
          (
            InferenceSetting,
            BaseReferences<
              _$AppDatabase,
              $InferenceSettingsTable,
              InferenceSetting
            >,
          ),
          InferenceSetting,
          PrefetchHooks Function()
        > {
  $$InferenceSettingsTableTableManager(
    _$AppDatabase db,
    $InferenceSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InferenceSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InferenceSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InferenceSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> modelId = const Value.absent(),
                Value<int> cpuThreads = const Value.absent(),
                Value<int> contextLength = const Value.absent(),
                Value<double> temperature = const Value.absent(),
                Value<double> topP = const Value.absent(),
                Value<int> topK = const Value.absent(),
                Value<int> maxTokens = const Value.absent(),
                Value<double> repetitionPenalty = const Value.absent(),
                Value<bool> gpuEnabled = const Value.absent(),
                Value<String> performancePreset = const Value.absent(),
                Value<bool> keepModelLoaded = const Value.absent(),
                Value<int> autoUnloadMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InferenceSettingsCompanion(
                id: id,
                modelId: modelId,
                cpuThreads: cpuThreads,
                contextLength: contextLength,
                temperature: temperature,
                topP: topP,
                topK: topK,
                maxTokens: maxTokens,
                repetitionPenalty: repetitionPenalty,
                gpuEnabled: gpuEnabled,
                performancePreset: performancePreset,
                keepModelLoaded: keepModelLoaded,
                autoUnloadMinutes: autoUnloadMinutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> modelId = const Value.absent(),
                Value<int> cpuThreads = const Value.absent(),
                Value<int> contextLength = const Value.absent(),
                Value<double> temperature = const Value.absent(),
                Value<double> topP = const Value.absent(),
                Value<int> topK = const Value.absent(),
                Value<int> maxTokens = const Value.absent(),
                Value<double> repetitionPenalty = const Value.absent(),
                Value<bool> gpuEnabled = const Value.absent(),
                Value<String> performancePreset = const Value.absent(),
                Value<bool> keepModelLoaded = const Value.absent(),
                Value<int> autoUnloadMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InferenceSettingsCompanion.insert(
                id: id,
                modelId: modelId,
                cpuThreads: cpuThreads,
                contextLength: contextLength,
                temperature: temperature,
                topP: topP,
                topK: topK,
                maxTokens: maxTokens,
                repetitionPenalty: repetitionPenalty,
                gpuEnabled: gpuEnabled,
                performancePreset: performancePreset,
                keepModelLoaded: keepModelLoaded,
                autoUnloadMinutes: autoUnloadMinutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InferenceSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InferenceSettingsTable,
      InferenceSetting,
      $$InferenceSettingsTableFilterComposer,
      $$InferenceSettingsTableOrderingComposer,
      $$InferenceSettingsTableAnnotationComposer,
      $$InferenceSettingsTableCreateCompanionBuilder,
      $$InferenceSettingsTableUpdateCompanionBuilder,
      (
        InferenceSetting,
        BaseReferences<
          _$AppDatabase,
          $InferenceSettingsTable,
          InferenceSetting
        >,
      ),
      InferenceSetting,
      PrefetchHooks Function()
    >;
typedef $$InstallationManifestsTableCreateCompanionBuilder =
    InstallationManifestsCompanion Function({
      required String id,
      required String modelId,
      Value<String> revision,
      required String filename,
      Value<String> fileType,
      Value<int> expectedSize,
      Value<String?> expectedSha256,
      Value<bool> isRequired,
      Value<String> status,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$InstallationManifestsTableUpdateCompanionBuilder =
    InstallationManifestsCompanion Function({
      Value<String> id,
      Value<String> modelId,
      Value<String> revision,
      Value<String> filename,
      Value<String> fileType,
      Value<int> expectedSize,
      Value<String?> expectedSha256,
      Value<bool> isRequired,
      Value<String> status,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$InstallationManifestsTableFilterComposer
    extends Composer<_$AppDatabase, $InstallationManifestsTable> {
  $$InstallationManifestsTableFilterComposer({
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

  ColumnFilters<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedSize => $composableBuilder(
    column: $table.expectedSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expectedSha256 => $composableBuilder(
    column: $table.expectedSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InstallationManifestsTableOrderingComposer
    extends Composer<_$AppDatabase, $InstallationManifestsTable> {
  $$InstallationManifestsTableOrderingComposer({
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

  ColumnOrderings<String> get modelId => $composableBuilder(
    column: $table.modelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filename => $composableBuilder(
    column: $table.filename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedSize => $composableBuilder(
    column: $table.expectedSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expectedSha256 => $composableBuilder(
    column: $table.expectedSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InstallationManifestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InstallationManifestsTable> {
  $$InstallationManifestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get modelId =>
      $composableBuilder(column: $table.modelId, builder: (column) => column);

  GeneratedColumn<String> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<String> get filename =>
      $composableBuilder(column: $table.filename, builder: (column) => column);

  GeneratedColumn<String> get fileType =>
      $composableBuilder(column: $table.fileType, builder: (column) => column);

  GeneratedColumn<int> get expectedSize => $composableBuilder(
    column: $table.expectedSize,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expectedSha256 => $composableBuilder(
    column: $table.expectedSha256,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$InstallationManifestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InstallationManifestsTable,
          InstallationManifest,
          $$InstallationManifestsTableFilterComposer,
          $$InstallationManifestsTableOrderingComposer,
          $$InstallationManifestsTableAnnotationComposer,
          $$InstallationManifestsTableCreateCompanionBuilder,
          $$InstallationManifestsTableUpdateCompanionBuilder,
          (
            InstallationManifest,
            BaseReferences<
              _$AppDatabase,
              $InstallationManifestsTable,
              InstallationManifest
            >,
          ),
          InstallationManifest,
          PrefetchHooks Function()
        > {
  $$InstallationManifestsTableTableManager(
    _$AppDatabase db,
    $InstallationManifestsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InstallationManifestsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$InstallationManifestsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InstallationManifestsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> modelId = const Value.absent(),
                Value<String> revision = const Value.absent(),
                Value<String> filename = const Value.absent(),
                Value<String> fileType = const Value.absent(),
                Value<int> expectedSize = const Value.absent(),
                Value<String?> expectedSha256 = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InstallationManifestsCompanion(
                id: id,
                modelId: modelId,
                revision: revision,
                filename: filename,
                fileType: fileType,
                expectedSize: expectedSize,
                expectedSha256: expectedSha256,
                isRequired: isRequired,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String modelId,
                Value<String> revision = const Value.absent(),
                required String filename,
                Value<String> fileType = const Value.absent(),
                Value<int> expectedSize = const Value.absent(),
                Value<String?> expectedSha256 = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<String> status = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => InstallationManifestsCompanion.insert(
                id: id,
                modelId: modelId,
                revision: revision,
                filename: filename,
                fileType: fileType,
                expectedSize: expectedSize,
                expectedSha256: expectedSha256,
                isRequired: isRequired,
                status: status,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InstallationManifestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InstallationManifestsTable,
      InstallationManifest,
      $$InstallationManifestsTableFilterComposer,
      $$InstallationManifestsTableOrderingComposer,
      $$InstallationManifestsTableAnnotationComposer,
      $$InstallationManifestsTableCreateCompanionBuilder,
      $$InstallationManifestsTableUpdateCompanionBuilder,
      (
        InstallationManifest,
        BaseReferences<
          _$AppDatabase,
          $InstallationManifestsTable,
          InstallationManifest
        >,
      ),
      InstallationManifest,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ModelsTableTableManager get models =>
      $$ModelsTableTableManager(_db, _db.models);
  $$ModelFilesTableTableManager get modelFiles =>
      $$ModelFilesTableTableManager(_db, _db.modelFiles);
  $$ConversationsTableTableManager get conversations =>
      $$ConversationsTableTableManager(_db, _db.conversations);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$DownloadsTableTableManager get downloads =>
      $$DownloadsTableTableManager(_db, _db.downloads);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$InferenceSettingsTableTableManager get inferenceSettings =>
      $$InferenceSettingsTableTableManager(_db, _db.inferenceSettings);
  $$InstallationManifestsTableTableManager get installationManifests =>
      $$InstallationManifestsTableTableManager(_db, _db.installationManifests);
}
