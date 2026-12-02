// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LocalSettingsTable extends LocalSettings
    with TableInfo<$LocalSettingsTable, LocalSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themePreferenceMeta = const VerificationMeta(
    'themePreference',
  );
  @override
  late final GeneratedColumn<String> themePreference = GeneratedColumn<String>(
    'theme_preference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _languagePreferenceMeta =
      const VerificationMeta('languagePreference');
  @override
  late final GeneratedColumn<String> languagePreference =
      GeneratedColumn<String>(
        'language_preference',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('system'),
      );
  static const VerificationMeta _onboardingCompletedAtUtcMeta =
      const VerificationMeta('onboardingCompletedAtUtc');
  @override
  late final GeneratedColumn<DateTime> onboardingCompletedAtUtc =
      GeneratedColumn<DateTime>(
        'onboarding_completed_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _remindersEnabledMeta = const VerificationMeta(
    'remindersEnabled',
  );
  @override
  late final GeneratedColumn<bool> remindersEnabled = GeneratedColumn<bool>(
    'reminders_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminders_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> reminderTimes =
      GeneratedColumn<String>(
        'reminder_times',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      ).withConverter<List<int>>($LocalSettingsTable.$converterreminderTimes);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themePreference,
    languagePreference,
    onboardingCompletedAtUtc,
    remindersEnabled,
    reminderTimes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme_preference')) {
      context.handle(
        _themePreferenceMeta,
        themePreference.isAcceptableOrUnknown(
          data['theme_preference']!,
          _themePreferenceMeta,
        ),
      );
    }
    if (data.containsKey('language_preference')) {
      context.handle(
        _languagePreferenceMeta,
        languagePreference.isAcceptableOrUnknown(
          data['language_preference']!,
          _languagePreferenceMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_completed_at_utc')) {
      context.handle(
        _onboardingCompletedAtUtcMeta,
        onboardingCompletedAtUtc.isAcceptableOrUnknown(
          data['onboarding_completed_at_utc']!,
          _onboardingCompletedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('reminders_enabled')) {
      context.handle(
        _remindersEnabledMeta,
        remindersEnabled.isAcceptableOrUnknown(
          data['reminders_enabled']!,
          _remindersEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themePreference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_preference'],
      )!,
      languagePreference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_preference'],
      )!,
      onboardingCompletedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}onboarding_completed_at_utc'],
      ),
      remindersEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminders_enabled'],
      )!,
      reminderTimes: $LocalSettingsTable.$converterreminderTimes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reminder_times'],
        )!,
      ),
    );
  }

  @override
  $LocalSettingsTable createAlias(String alias) {
    return $LocalSettingsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int>, String> $converterreminderTimes =
      const IntListConverter();
}

class LocalSettingsRow extends DataClass
    implements Insertable<LocalSettingsRow> {
  final int id;

  /// `system`, `light` or `dark`.
  final String themePreference;

  /// `system`, `en` or `pl`.
  final String languagePreference;

  /// When the user finished onboarding; `null` until then.
  final DateTime? onboardingCompletedAtUtc;

  /// Check-in reminders (decision 0016); off by default.
  final bool remindersEnabled;

  /// Reminder times as minutes after local midnight, a JSON array of at
  /// most four values.
  final List<int> reminderTimes;
  const LocalSettingsRow({
    required this.id,
    required this.themePreference,
    required this.languagePreference,
    this.onboardingCompletedAtUtc,
    required this.remindersEnabled,
    required this.reminderTimes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme_preference'] = Variable<String>(themePreference);
    map['language_preference'] = Variable<String>(languagePreference);
    if (!nullToAbsent || onboardingCompletedAtUtc != null) {
      map['onboarding_completed_at_utc'] = Variable<DateTime>(
        onboardingCompletedAtUtc,
      );
    }
    map['reminders_enabled'] = Variable<bool>(remindersEnabled);
    {
      map['reminder_times'] = Variable<String>(
        $LocalSettingsTable.$converterreminderTimes.toSql(reminderTimes),
      );
    }
    return map;
  }

  LocalSettingsCompanion toCompanion(bool nullToAbsent) {
    return LocalSettingsCompanion(
      id: Value(id),
      themePreference: Value(themePreference),
      languagePreference: Value(languagePreference),
      onboardingCompletedAtUtc: onboardingCompletedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(onboardingCompletedAtUtc),
      remindersEnabled: Value(remindersEnabled),
      reminderTimes: Value(reminderTimes),
    );
  }

  factory LocalSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      themePreference: serializer.fromJson<String>(json['themePreference']),
      languagePreference: serializer.fromJson<String>(
        json['languagePreference'],
      ),
      onboardingCompletedAtUtc: serializer.fromJson<DateTime?>(
        json['onboardingCompletedAtUtc'],
      ),
      remindersEnabled: serializer.fromJson<bool>(json['remindersEnabled']),
      reminderTimes: serializer.fromJson<List<int>>(json['reminderTimes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themePreference': serializer.toJson<String>(themePreference),
      'languagePreference': serializer.toJson<String>(languagePreference),
      'onboardingCompletedAtUtc': serializer.toJson<DateTime?>(
        onboardingCompletedAtUtc,
      ),
      'remindersEnabled': serializer.toJson<bool>(remindersEnabled),
      'reminderTimes': serializer.toJson<List<int>>(reminderTimes),
    };
  }

  LocalSettingsRow copyWith({
    int? id,
    String? themePreference,
    String? languagePreference,
    Value<DateTime?> onboardingCompletedAtUtc = const Value.absent(),
    bool? remindersEnabled,
    List<int>? reminderTimes,
  }) => LocalSettingsRow(
    id: id ?? this.id,
    themePreference: themePreference ?? this.themePreference,
    languagePreference: languagePreference ?? this.languagePreference,
    onboardingCompletedAtUtc: onboardingCompletedAtUtc.present
        ? onboardingCompletedAtUtc.value
        : this.onboardingCompletedAtUtc,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    reminderTimes: reminderTimes ?? this.reminderTimes,
  );
  LocalSettingsRow copyWithCompanion(LocalSettingsCompanion data) {
    return LocalSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      themePreference: data.themePreference.present
          ? data.themePreference.value
          : this.themePreference,
      languagePreference: data.languagePreference.present
          ? data.languagePreference.value
          : this.languagePreference,
      onboardingCompletedAtUtc: data.onboardingCompletedAtUtc.present
          ? data.onboardingCompletedAtUtc.value
          : this.onboardingCompletedAtUtc,
      remindersEnabled: data.remindersEnabled.present
          ? data.remindersEnabled.value
          : this.remindersEnabled,
      reminderTimes: data.reminderTimes.present
          ? data.reminderTimes.value
          : this.reminderTimes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSettingsRow(')
          ..write('id: $id, ')
          ..write('themePreference: $themePreference, ')
          ..write('languagePreference: $languagePreference, ')
          ..write('onboardingCompletedAtUtc: $onboardingCompletedAtUtc, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('reminderTimes: $reminderTimes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    themePreference,
    languagePreference,
    onboardingCompletedAtUtc,
    remindersEnabled,
    reminderTimes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSettingsRow &&
          other.id == this.id &&
          other.themePreference == this.themePreference &&
          other.languagePreference == this.languagePreference &&
          other.onboardingCompletedAtUtc == this.onboardingCompletedAtUtc &&
          other.remindersEnabled == this.remindersEnabled &&
          other.reminderTimes == this.reminderTimes);
}

class LocalSettingsCompanion extends UpdateCompanion<LocalSettingsRow> {
  final Value<int> id;
  final Value<String> themePreference;
  final Value<String> languagePreference;
  final Value<DateTime?> onboardingCompletedAtUtc;
  final Value<bool> remindersEnabled;
  final Value<List<int>> reminderTimes;
  const LocalSettingsCompanion({
    this.id = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.languagePreference = const Value.absent(),
    this.onboardingCompletedAtUtc = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.reminderTimes = const Value.absent(),
  });
  LocalSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.languagePreference = const Value.absent(),
    this.onboardingCompletedAtUtc = const Value.absent(),
    this.remindersEnabled = const Value.absent(),
    this.reminderTimes = const Value.absent(),
  });
  static Insertable<LocalSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? themePreference,
    Expression<String>? languagePreference,
    Expression<DateTime>? onboardingCompletedAtUtc,
    Expression<bool>? remindersEnabled,
    Expression<String>? reminderTimes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themePreference != null) 'theme_preference': themePreference,
      if (languagePreference != null) 'language_preference': languagePreference,
      if (onboardingCompletedAtUtc != null)
        'onboarding_completed_at_utc': onboardingCompletedAtUtc,
      if (remindersEnabled != null) 'reminders_enabled': remindersEnabled,
      if (reminderTimes != null) 'reminder_times': reminderTimes,
    });
  }

  LocalSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? themePreference,
    Value<String>? languagePreference,
    Value<DateTime?>? onboardingCompletedAtUtc,
    Value<bool>? remindersEnabled,
    Value<List<int>>? reminderTimes,
  }) {
    return LocalSettingsCompanion(
      id: id ?? this.id,
      themePreference: themePreference ?? this.themePreference,
      languagePreference: languagePreference ?? this.languagePreference,
      onboardingCompletedAtUtc:
          onboardingCompletedAtUtc ?? this.onboardingCompletedAtUtc,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderTimes: reminderTimes ?? this.reminderTimes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themePreference.present) {
      map['theme_preference'] = Variable<String>(themePreference.value);
    }
    if (languagePreference.present) {
      map['language_preference'] = Variable<String>(languagePreference.value);
    }
    if (onboardingCompletedAtUtc.present) {
      map['onboarding_completed_at_utc'] = Variable<DateTime>(
        onboardingCompletedAtUtc.value,
      );
    }
    if (remindersEnabled.present) {
      map['reminders_enabled'] = Variable<bool>(remindersEnabled.value);
    }
    if (reminderTimes.present) {
      map['reminder_times'] = Variable<String>(
        $LocalSettingsTable.$converterreminderTimes.toSql(reminderTimes.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSettingsCompanion(')
          ..write('id: $id, ')
          ..write('themePreference: $themePreference, ')
          ..write('languagePreference: $languagePreference, ')
          ..write('onboardingCompletedAtUtc: $onboardingCompletedAtUtc, ')
          ..write('remindersEnabled: $remindersEnabled, ')
          ..write('reminderTimes: $reminderTimes')
          ..write(')'))
        .toString();
  }
}

class $ConsentDecisionsTable extends ConsentDecisions
    with TableInfo<$ConsentDecisionsTable, ConsentDecisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentDecisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consentTypeMeta = const VerificationMeta(
    'consentType',
  );
  @override
  late final GeneratedColumn<String> consentType = GeneratedColumn<String>(
    'consent_type',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> scopes =
      GeneratedColumn<String>(
        'scopes',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($ConsentDecisionsTable.$converterscopes);
  static const VerificationMeta _policyVersionMeta = const VerificationMeta(
    'policyVersion',
  );
  @override
  late final GeneratedColumn<String> policyVersion = GeneratedColumn<String>(
    'policy_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decidedAtUtcMeta = const VerificationMeta(
    'decidedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> decidedAtUtc = GeneratedColumn<DateTime>(
    'decided_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decidedTimeZoneMeta = const VerificationMeta(
    'decidedTimeZone',
  );
  @override
  late final GeneratedColumn<String> decidedTimeZone = GeneratedColumn<String>(
    'decided_time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decidedUtcOffsetMinutesMeta =
      const VerificationMeta('decidedUtcOffsetMinutes');
  @override
  late final GeneratedColumn<int> decidedUtcOffsetMinutes =
      GeneratedColumn<int>(
        'decided_utc_offset_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deleteCollectedDataMeta =
      const VerificationMeta('deleteCollectedData');
  @override
  late final GeneratedColumn<bool> deleteCollectedData = GeneratedColumn<bool>(
    'delete_collected_data',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("delete_collected_data" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncedAtUtcMeta = const VerificationMeta(
    'syncedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAtUtc = GeneratedColumn<DateTime>(
    'synced_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    consentType,
    sourceId,
    state,
    scopes,
    policyVersion,
    decidedAtUtc,
    decidedTimeZone,
    decidedUtcOffsetMinutes,
    deleteCollectedData,
    syncedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consent_decisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentDecisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('consent_type')) {
      context.handle(
        _consentTypeMeta,
        consentType.isAcceptableOrUnknown(
          data['consent_type']!,
          _consentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consentTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('policy_version')) {
      context.handle(
        _policyVersionMeta,
        policyVersion.isAcceptableOrUnknown(
          data['policy_version']!,
          _policyVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_policyVersionMeta);
    }
    if (data.containsKey('decided_at_utc')) {
      context.handle(
        _decidedAtUtcMeta,
        decidedAtUtc.isAcceptableOrUnknown(
          data['decided_at_utc']!,
          _decidedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_decidedAtUtcMeta);
    }
    if (data.containsKey('decided_time_zone')) {
      context.handle(
        _decidedTimeZoneMeta,
        decidedTimeZone.isAcceptableOrUnknown(
          data['decided_time_zone']!,
          _decidedTimeZoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_decidedTimeZoneMeta);
    }
    if (data.containsKey('decided_utc_offset_minutes')) {
      context.handle(
        _decidedUtcOffsetMinutesMeta,
        decidedUtcOffsetMinutes.isAcceptableOrUnknown(
          data['decided_utc_offset_minutes']!,
          _decidedUtcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_decidedUtcOffsetMinutesMeta);
    }
    if (data.containsKey('delete_collected_data')) {
      context.handle(
        _deleteCollectedDataMeta,
        deleteCollectedData.isAcceptableOrUnknown(
          data['delete_collected_data']!,
          _deleteCollectedDataMeta,
        ),
      );
    }
    if (data.containsKey('synced_at_utc')) {
      context.handle(
        _syncedAtUtcMeta,
        syncedAtUtc.isAcceptableOrUnknown(
          data['synced_at_utc']!,
          _syncedAtUtcMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConsentDecisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentDecisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      consentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_type'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      scopes: $ConsentDecisionsTable.$converterscopes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scopes'],
        )!,
      ),
      policyVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}policy_version'],
      )!,
      decidedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}decided_at_utc'],
      )!,
      decidedTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decided_time_zone'],
      )!,
      decidedUtcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}decided_utc_offset_minutes'],
      )!,
      deleteCollectedData: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}delete_collected_data'],
      )!,
      syncedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at_utc'],
      ),
    );
  }

  @override
  $ConsentDecisionsTable createAlias(String alias) {
    return $ConsentDecisionsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterscopes =
      const StringListConverter();
}

class ConsentDecisionRow extends DataClass
    implements Insertable<ConsentDecisionRow> {
  /// UUID generated on the phone; also the idempotency key of the upload.
  final String id;

  /// `health_data`, `device_usage`, `notifications` or `analytics`.
  final String consentType;

  /// The external source for `health_data`, otherwise `null`.
  final String? sourceId;

  /// `granted` or `revoked`.
  final String state;

  /// Granted scopes as a JSON array; empty for revocations and other types.
  final List<String> scopes;
  final String policyVersion;
  final DateTime decidedAtUtc;
  final String decidedTimeZone;
  final int decidedUtcOffsetMinutes;

  /// A withdrawal that also asks the server to delete the data collected
  /// under the consent (decision 0018, disconnecting Health Connect).
  final bool deleteCollectedData;

  /// When the server confirmed the decision; `null` while only on the phone.
  final DateTime? syncedAtUtc;
  const ConsentDecisionRow({
    required this.id,
    required this.consentType,
    this.sourceId,
    required this.state,
    required this.scopes,
    required this.policyVersion,
    required this.decidedAtUtc,
    required this.decidedTimeZone,
    required this.decidedUtcOffsetMinutes,
    required this.deleteCollectedData,
    this.syncedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['consent_type'] = Variable<String>(consentType);
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    map['state'] = Variable<String>(state);
    {
      map['scopes'] = Variable<String>(
        $ConsentDecisionsTable.$converterscopes.toSql(scopes),
      );
    }
    map['policy_version'] = Variable<String>(policyVersion);
    map['decided_at_utc'] = Variable<DateTime>(decidedAtUtc);
    map['decided_time_zone'] = Variable<String>(decidedTimeZone);
    map['decided_utc_offset_minutes'] = Variable<int>(decidedUtcOffsetMinutes);
    map['delete_collected_data'] = Variable<bool>(deleteCollectedData);
    if (!nullToAbsent || syncedAtUtc != null) {
      map['synced_at_utc'] = Variable<DateTime>(syncedAtUtc);
    }
    return map;
  }

  ConsentDecisionsCompanion toCompanion(bool nullToAbsent) {
    return ConsentDecisionsCompanion(
      id: Value(id),
      consentType: Value(consentType),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      state: Value(state),
      scopes: Value(scopes),
      policyVersion: Value(policyVersion),
      decidedAtUtc: Value(decidedAtUtc),
      decidedTimeZone: Value(decidedTimeZone),
      decidedUtcOffsetMinutes: Value(decidedUtcOffsetMinutes),
      deleteCollectedData: Value(deleteCollectedData),
      syncedAtUtc: syncedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAtUtc),
    );
  }

  factory ConsentDecisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentDecisionRow(
      id: serializer.fromJson<String>(json['id']),
      consentType: serializer.fromJson<String>(json['consentType']),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      state: serializer.fromJson<String>(json['state']),
      scopes: serializer.fromJson<List<String>>(json['scopes']),
      policyVersion: serializer.fromJson<String>(json['policyVersion']),
      decidedAtUtc: serializer.fromJson<DateTime>(json['decidedAtUtc']),
      decidedTimeZone: serializer.fromJson<String>(json['decidedTimeZone']),
      decidedUtcOffsetMinutes: serializer.fromJson<int>(
        json['decidedUtcOffsetMinutes'],
      ),
      deleteCollectedData: serializer.fromJson<bool>(
        json['deleteCollectedData'],
      ),
      syncedAtUtc: serializer.fromJson<DateTime?>(json['syncedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'consentType': serializer.toJson<String>(consentType),
      'sourceId': serializer.toJson<String?>(sourceId),
      'state': serializer.toJson<String>(state),
      'scopes': serializer.toJson<List<String>>(scopes),
      'policyVersion': serializer.toJson<String>(policyVersion),
      'decidedAtUtc': serializer.toJson<DateTime>(decidedAtUtc),
      'decidedTimeZone': serializer.toJson<String>(decidedTimeZone),
      'decidedUtcOffsetMinutes': serializer.toJson<int>(
        decidedUtcOffsetMinutes,
      ),
      'deleteCollectedData': serializer.toJson<bool>(deleteCollectedData),
      'syncedAtUtc': serializer.toJson<DateTime?>(syncedAtUtc),
    };
  }

  ConsentDecisionRow copyWith({
    String? id,
    String? consentType,
    Value<String?> sourceId = const Value.absent(),
    String? state,
    List<String>? scopes,
    String? policyVersion,
    DateTime? decidedAtUtc,
    String? decidedTimeZone,
    int? decidedUtcOffsetMinutes,
    bool? deleteCollectedData,
    Value<DateTime?> syncedAtUtc = const Value.absent(),
  }) => ConsentDecisionRow(
    id: id ?? this.id,
    consentType: consentType ?? this.consentType,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    state: state ?? this.state,
    scopes: scopes ?? this.scopes,
    policyVersion: policyVersion ?? this.policyVersion,
    decidedAtUtc: decidedAtUtc ?? this.decidedAtUtc,
    decidedTimeZone: decidedTimeZone ?? this.decidedTimeZone,
    decidedUtcOffsetMinutes:
        decidedUtcOffsetMinutes ?? this.decidedUtcOffsetMinutes,
    deleteCollectedData: deleteCollectedData ?? this.deleteCollectedData,
    syncedAtUtc: syncedAtUtc.present ? syncedAtUtc.value : this.syncedAtUtc,
  );
  ConsentDecisionRow copyWithCompanion(ConsentDecisionsCompanion data) {
    return ConsentDecisionRow(
      id: data.id.present ? data.id.value : this.id,
      consentType: data.consentType.present
          ? data.consentType.value
          : this.consentType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      state: data.state.present ? data.state.value : this.state,
      scopes: data.scopes.present ? data.scopes.value : this.scopes,
      policyVersion: data.policyVersion.present
          ? data.policyVersion.value
          : this.policyVersion,
      decidedAtUtc: data.decidedAtUtc.present
          ? data.decidedAtUtc.value
          : this.decidedAtUtc,
      decidedTimeZone: data.decidedTimeZone.present
          ? data.decidedTimeZone.value
          : this.decidedTimeZone,
      decidedUtcOffsetMinutes: data.decidedUtcOffsetMinutes.present
          ? data.decidedUtcOffsetMinutes.value
          : this.decidedUtcOffsetMinutes,
      deleteCollectedData: data.deleteCollectedData.present
          ? data.deleteCollectedData.value
          : this.deleteCollectedData,
      syncedAtUtc: data.syncedAtUtc.present
          ? data.syncedAtUtc.value
          : this.syncedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentDecisionRow(')
          ..write('id: $id, ')
          ..write('consentType: $consentType, ')
          ..write('sourceId: $sourceId, ')
          ..write('state: $state, ')
          ..write('scopes: $scopes, ')
          ..write('policyVersion: $policyVersion, ')
          ..write('decidedAtUtc: $decidedAtUtc, ')
          ..write('decidedTimeZone: $decidedTimeZone, ')
          ..write('decidedUtcOffsetMinutes: $decidedUtcOffsetMinutes, ')
          ..write('deleteCollectedData: $deleteCollectedData, ')
          ..write('syncedAtUtc: $syncedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    consentType,
    sourceId,
    state,
    scopes,
    policyVersion,
    decidedAtUtc,
    decidedTimeZone,
    decidedUtcOffsetMinutes,
    deleteCollectedData,
    syncedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentDecisionRow &&
          other.id == this.id &&
          other.consentType == this.consentType &&
          other.sourceId == this.sourceId &&
          other.state == this.state &&
          other.scopes == this.scopes &&
          other.policyVersion == this.policyVersion &&
          other.decidedAtUtc == this.decidedAtUtc &&
          other.decidedTimeZone == this.decidedTimeZone &&
          other.decidedUtcOffsetMinutes == this.decidedUtcOffsetMinutes &&
          other.deleteCollectedData == this.deleteCollectedData &&
          other.syncedAtUtc == this.syncedAtUtc);
}

class ConsentDecisionsCompanion extends UpdateCompanion<ConsentDecisionRow> {
  final Value<String> id;
  final Value<String> consentType;
  final Value<String?> sourceId;
  final Value<String> state;
  final Value<List<String>> scopes;
  final Value<String> policyVersion;
  final Value<DateTime> decidedAtUtc;
  final Value<String> decidedTimeZone;
  final Value<int> decidedUtcOffsetMinutes;
  final Value<bool> deleteCollectedData;
  final Value<DateTime?> syncedAtUtc;
  final Value<int> rowid;
  const ConsentDecisionsCompanion({
    this.id = const Value.absent(),
    this.consentType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.state = const Value.absent(),
    this.scopes = const Value.absent(),
    this.policyVersion = const Value.absent(),
    this.decidedAtUtc = const Value.absent(),
    this.decidedTimeZone = const Value.absent(),
    this.decidedUtcOffsetMinutes = const Value.absent(),
    this.deleteCollectedData = const Value.absent(),
    this.syncedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentDecisionsCompanion.insert({
    required String id,
    required String consentType,
    this.sourceId = const Value.absent(),
    required String state,
    required List<String> scopes,
    required String policyVersion,
    required DateTime decidedAtUtc,
    required String decidedTimeZone,
    required int decidedUtcOffsetMinutes,
    this.deleteCollectedData = const Value.absent(),
    this.syncedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       consentType = Value(consentType),
       state = Value(state),
       scopes = Value(scopes),
       policyVersion = Value(policyVersion),
       decidedAtUtc = Value(decidedAtUtc),
       decidedTimeZone = Value(decidedTimeZone),
       decidedUtcOffsetMinutes = Value(decidedUtcOffsetMinutes);
  static Insertable<ConsentDecisionRow> custom({
    Expression<String>? id,
    Expression<String>? consentType,
    Expression<String>? sourceId,
    Expression<String>? state,
    Expression<String>? scopes,
    Expression<String>? policyVersion,
    Expression<DateTime>? decidedAtUtc,
    Expression<String>? decidedTimeZone,
    Expression<int>? decidedUtcOffsetMinutes,
    Expression<bool>? deleteCollectedData,
    Expression<DateTime>? syncedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (consentType != null) 'consent_type': consentType,
      if (sourceId != null) 'source_id': sourceId,
      if (state != null) 'state': state,
      if (scopes != null) 'scopes': scopes,
      if (policyVersion != null) 'policy_version': policyVersion,
      if (decidedAtUtc != null) 'decided_at_utc': decidedAtUtc,
      if (decidedTimeZone != null) 'decided_time_zone': decidedTimeZone,
      if (decidedUtcOffsetMinutes != null)
        'decided_utc_offset_minutes': decidedUtcOffsetMinutes,
      if (deleteCollectedData != null)
        'delete_collected_data': deleteCollectedData,
      if (syncedAtUtc != null) 'synced_at_utc': syncedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentDecisionsCompanion copyWith({
    Value<String>? id,
    Value<String>? consentType,
    Value<String?>? sourceId,
    Value<String>? state,
    Value<List<String>>? scopes,
    Value<String>? policyVersion,
    Value<DateTime>? decidedAtUtc,
    Value<String>? decidedTimeZone,
    Value<int>? decidedUtcOffsetMinutes,
    Value<bool>? deleteCollectedData,
    Value<DateTime?>? syncedAtUtc,
    Value<int>? rowid,
  }) {
    return ConsentDecisionsCompanion(
      id: id ?? this.id,
      consentType: consentType ?? this.consentType,
      sourceId: sourceId ?? this.sourceId,
      state: state ?? this.state,
      scopes: scopes ?? this.scopes,
      policyVersion: policyVersion ?? this.policyVersion,
      decidedAtUtc: decidedAtUtc ?? this.decidedAtUtc,
      decidedTimeZone: decidedTimeZone ?? this.decidedTimeZone,
      decidedUtcOffsetMinutes:
          decidedUtcOffsetMinutes ?? this.decidedUtcOffsetMinutes,
      deleteCollectedData: deleteCollectedData ?? this.deleteCollectedData,
      syncedAtUtc: syncedAtUtc ?? this.syncedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (consentType.present) {
      map['consent_type'] = Variable<String>(consentType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (scopes.present) {
      map['scopes'] = Variable<String>(
        $ConsentDecisionsTable.$converterscopes.toSql(scopes.value),
      );
    }
    if (policyVersion.present) {
      map['policy_version'] = Variable<String>(policyVersion.value);
    }
    if (decidedAtUtc.present) {
      map['decided_at_utc'] = Variable<DateTime>(decidedAtUtc.value);
    }
    if (decidedTimeZone.present) {
      map['decided_time_zone'] = Variable<String>(decidedTimeZone.value);
    }
    if (decidedUtcOffsetMinutes.present) {
      map['decided_utc_offset_minutes'] = Variable<int>(
        decidedUtcOffsetMinutes.value,
      );
    }
    if (deleteCollectedData.present) {
      map['delete_collected_data'] = Variable<bool>(deleteCollectedData.value);
    }
    if (syncedAtUtc.present) {
      map['synced_at_utc'] = Variable<DateTime>(syncedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentDecisionsCompanion(')
          ..write('id: $id, ')
          ..write('consentType: $consentType, ')
          ..write('sourceId: $sourceId, ')
          ..write('state: $state, ')
          ..write('scopes: $scopes, ')
          ..write('policyVersion: $policyVersion, ')
          ..write('decidedAtUtc: $decidedAtUtc, ')
          ..write('decidedTimeZone: $decidedTimeZone, ')
          ..write('decidedUtcOffsetMinutes: $decidedUtcOffsetMinutes, ')
          ..write('deleteCollectedData: $deleteCollectedData, ')
          ..write('syncedAtUtc: $syncedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxOperationsTable extends OutboxOperations
    with TableInfo<$OutboxOperationsTable, OutboxOperationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> createdAtUtc = GeneratedColumn<DateTime>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtUtcMeta = const VerificationMeta(
    'nextAttemptAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAtUtc =
      GeneratedColumn<DateTime>(
        'next_attempt_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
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
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    payload,
    createdAtUtc,
    attempts,
    nextAttemptAtUtc,
    status,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxOperationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_attempt_at_utc')) {
      context.handle(
        _nextAttemptAtUtcMeta,
        nextAttemptAtUtc.isAcceptableOrUnknown(
          data['next_attempt_at_utc']!,
          _nextAttemptAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nextAttemptAtUtcMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxOperationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxOperationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at_utc'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at_utc'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $OutboxOperationsTable createAlias(String alias) {
    return $OutboxOperationsTable(attachedDatabase, alias);
  }
}

class OutboxOperationRow extends DataClass
    implements Insertable<OutboxOperationRow> {
  /// Operation ID, equal to the ID of the entity it uploads (rule 7).
  final String id;

  /// Which transport sends it, for example `consent_decision`.
  final String kind;

  /// The request body as JSON.
  final String payload;
  final DateTime createdAtUtc;
  final int attempts;
  final DateTime nextAttemptAtUtc;

  /// `pending`; `rejected` when the API refused it for good; `dead_letter`
  /// after too many failed attempts (decision 0021).
  final String status;

  /// Stable failure code of the last attempt, never a server message.
  final String? lastError;
  const OutboxOperationRow({
    required this.id,
    required this.kind,
    required this.payload,
    required this.createdAtUtc,
    required this.attempts,
    required this.nextAttemptAtUtc,
    required this.status,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['payload'] = Variable<String>(payload);
    map['created_at_utc'] = Variable<DateTime>(createdAtUtc);
    map['attempts'] = Variable<int>(attempts);
    map['next_attempt_at_utc'] = Variable<DateTime>(nextAttemptAtUtc);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  OutboxOperationsCompanion toCompanion(bool nullToAbsent) {
    return OutboxOperationsCompanion(
      id: Value(id),
      kind: Value(kind),
      payload: Value(payload),
      createdAtUtc: Value(createdAtUtc),
      attempts: Value(attempts),
      nextAttemptAtUtc: Value(nextAttemptAtUtc),
      status: Value(status),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory OutboxOperationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxOperationRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAtUtc: serializer.fromJson<DateTime>(json['createdAtUtc']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAtUtc: serializer.fromJson<DateTime>(json['nextAttemptAtUtc']),
      status: serializer.fromJson<String>(json['status']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'payload': serializer.toJson<String>(payload),
      'createdAtUtc': serializer.toJson<DateTime>(createdAtUtc),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAtUtc': serializer.toJson<DateTime>(nextAttemptAtUtc),
      'status': serializer.toJson<String>(status),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  OutboxOperationRow copyWith({
    String? id,
    String? kind,
    String? payload,
    DateTime? createdAtUtc,
    int? attempts,
    DateTime? nextAttemptAtUtc,
    String? status,
    Value<String?> lastError = const Value.absent(),
  }) => OutboxOperationRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    payload: payload ?? this.payload,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    attempts: attempts ?? this.attempts,
    nextAttemptAtUtc: nextAttemptAtUtc ?? this.nextAttemptAtUtc,
    status: status ?? this.status,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  OutboxOperationRow copyWithCompanion(OutboxOperationsCompanion data) {
    return OutboxOperationRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAtUtc: data.nextAttemptAtUtc.present
          ? data.nextAttemptAtUtc.value
          : this.nextAttemptAtUtc,
      status: data.status.present ? data.status.value : this.status,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxOperationRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAtUtc: $nextAttemptAtUtc, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    payload,
    createdAtUtc,
    attempts,
    nextAttemptAtUtc,
    status,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxOperationRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.createdAtUtc == this.createdAtUtc &&
          other.attempts == this.attempts &&
          other.nextAttemptAtUtc == this.nextAttemptAtUtc &&
          other.status == this.status &&
          other.lastError == this.lastError);
}

class OutboxOperationsCompanion extends UpdateCompanion<OutboxOperationRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> payload;
  final Value<DateTime> createdAtUtc;
  final Value<int> attempts;
  final Value<DateTime> nextAttemptAtUtc;
  final Value<String> status;
  final Value<String?> lastError;
  final Value<int> rowid;
  const OutboxOperationsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAtUtc = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxOperationsCompanion.insert({
    required String id,
    required String kind,
    required String payload,
    required DateTime createdAtUtc,
    this.attempts = const Value.absent(),
    required DateTime nextAttemptAtUtc,
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       payload = Value(payload),
       createdAtUtc = Value(createdAtUtc),
       nextAttemptAtUtc = Value(nextAttemptAtUtc);
  static Insertable<OutboxOperationRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<DateTime>? createdAtUtc,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAtUtc,
    Expression<String>? status,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAtUtc != null) 'next_attempt_at_utc': nextAttemptAtUtc,
      if (status != null) 'status': status,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxOperationsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? payload,
    Value<DateTime>? createdAtUtc,
    Value<int>? attempts,
    Value<DateTime>? nextAttemptAtUtc,
    Value<String>? status,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return OutboxOperationsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      attempts: attempts ?? this.attempts,
      nextAttemptAtUtc: nextAttemptAtUtc ?? this.nextAttemptAtUtc,
      status: status ?? this.status,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<DateTime>(createdAtUtc.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAtUtc.present) {
      map['next_attempt_at_utc'] = Variable<DateTime>(nextAttemptAtUtc.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxOperationsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAtUtc: $nextAttemptAtUtc, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CheckInsTable extends CheckIns
    with TableInfo<$CheckInsTable, CheckInRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckInsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtUtcMeta = const VerificationMeta(
    'recordedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAtUtc =
      GeneratedColumn<DateTime>(
        'recorded_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _recordedTimeZoneMeta = const VerificationMeta(
    'recordedTimeZone',
  );
  @override
  late final GeneratedColumn<String> recordedTimeZone = GeneratedColumn<String>(
    'recorded_time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedUtcOffsetMinutesMeta =
      const VerificationMeta('recordedUtcOffsetMinutes');
  @override
  late final GeneratedColumn<int> recordedUtcOffsetMinutes =
      GeneratedColumn<int>(
        'recorded_utc_offset_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _changedAtUtcMeta = const VerificationMeta(
    'changedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> changedAtUtc = GeneratedColumn<DateTime>(
    'changed_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedTimeZoneMeta = const VerificationMeta(
    'changedTimeZone',
  );
  @override
  late final GeneratedColumn<String> changedTimeZone = GeneratedColumn<String>(
    'changed_time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedUtcOffsetMinutesMeta =
      const VerificationMeta('changedUtcOffsetMinutes');
  @override
  late final GeneratedColumn<int> changedUtcOffsetMinutes =
      GeneratedColumn<int>(
        'changed_utc_offset_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _energyLevelMeta = const VerificationMeta(
    'energyLevel',
  );
  @override
  late final GeneratedColumn<int> energyLevel = GeneratedColumn<int>(
    'energy_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusLevelMeta = const VerificationMeta(
    'focusLevel',
  );
  @override
  late final GeneratedColumn<int> focusLevel = GeneratedColumn<int>(
    'focus_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _overloadLevelMeta = const VerificationMeta(
    'overloadLevel',
  );
  @override
  late final GeneratedColumn<int> overloadLevel = GeneratedColumn<int>(
    'overload_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodLevelMeta = const VerificationMeta(
    'moodLevel',
  );
  @override
  late final GeneratedColumn<int> moodLevel = GeneratedColumn<int>(
    'mood_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sleepinessLevelMeta = const VerificationMeta(
    'sleepinessLevel',
  );
  @override
  late final GeneratedColumn<int> sleepinessLevel = GeneratedColumn<int>(
    'sleepiness_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stressLevelMeta = const VerificationMeta(
    'stressLevel',
  );
  @override
  late final GeneratedColumn<int> stressLevel = GeneratedColumn<int>(
    'stress_level',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedVersionMeta = const VerificationMeta(
    'syncedVersion',
  );
  @override
  late final GeneratedColumn<int> syncedVersion = GeneratedColumn<int>(
    'synced_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recordedAtUtc,
    recordedTimeZone,
    recordedUtcOffsetMinutes,
    changedAtUtc,
    changedTimeZone,
    changedUtcOffsetMinutes,
    energyLevel,
    focusLevel,
    overloadLevel,
    moodLevel,
    sleepinessLevel,
    stressLevel,
    note,
    version,
    syncedVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_ins';
  @override
  VerificationContext validateIntegrity(
    Insertable<CheckInRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('recorded_at_utc')) {
      context.handle(
        _recordedAtUtcMeta,
        recordedAtUtc.isAcceptableOrUnknown(
          data['recorded_at_utc']!,
          _recordedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedAtUtcMeta);
    }
    if (data.containsKey('recorded_time_zone')) {
      context.handle(
        _recordedTimeZoneMeta,
        recordedTimeZone.isAcceptableOrUnknown(
          data['recorded_time_zone']!,
          _recordedTimeZoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedTimeZoneMeta);
    }
    if (data.containsKey('recorded_utc_offset_minutes')) {
      context.handle(
        _recordedUtcOffsetMinutesMeta,
        recordedUtcOffsetMinutes.isAcceptableOrUnknown(
          data['recorded_utc_offset_minutes']!,
          _recordedUtcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordedUtcOffsetMinutesMeta);
    }
    if (data.containsKey('changed_at_utc')) {
      context.handle(
        _changedAtUtcMeta,
        changedAtUtc.isAcceptableOrUnknown(
          data['changed_at_utc']!,
          _changedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_changedAtUtcMeta);
    }
    if (data.containsKey('changed_time_zone')) {
      context.handle(
        _changedTimeZoneMeta,
        changedTimeZone.isAcceptableOrUnknown(
          data['changed_time_zone']!,
          _changedTimeZoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_changedTimeZoneMeta);
    }
    if (data.containsKey('changed_utc_offset_minutes')) {
      context.handle(
        _changedUtcOffsetMinutesMeta,
        changedUtcOffsetMinutes.isAcceptableOrUnknown(
          data['changed_utc_offset_minutes']!,
          _changedUtcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_changedUtcOffsetMinutesMeta);
    }
    if (data.containsKey('energy_level')) {
      context.handle(
        _energyLevelMeta,
        energyLevel.isAcceptableOrUnknown(
          data['energy_level']!,
          _energyLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_energyLevelMeta);
    }
    if (data.containsKey('focus_level')) {
      context.handle(
        _focusLevelMeta,
        focusLevel.isAcceptableOrUnknown(data['focus_level']!, _focusLevelMeta),
      );
    } else if (isInserting) {
      context.missing(_focusLevelMeta);
    }
    if (data.containsKey('overload_level')) {
      context.handle(
        _overloadLevelMeta,
        overloadLevel.isAcceptableOrUnknown(
          data['overload_level']!,
          _overloadLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_overloadLevelMeta);
    }
    if (data.containsKey('mood_level')) {
      context.handle(
        _moodLevelMeta,
        moodLevel.isAcceptableOrUnknown(data['mood_level']!, _moodLevelMeta),
      );
    }
    if (data.containsKey('sleepiness_level')) {
      context.handle(
        _sleepinessLevelMeta,
        sleepinessLevel.isAcceptableOrUnknown(
          data['sleepiness_level']!,
          _sleepinessLevelMeta,
        ),
      );
    }
    if (data.containsKey('stress_level')) {
      context.handle(
        _stressLevelMeta,
        stressLevel.isAcceptableOrUnknown(
          data['stress_level']!,
          _stressLevelMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('synced_version')) {
      context.handle(
        _syncedVersionMeta,
        syncedVersion.isAcceptableOrUnknown(
          data['synced_version']!,
          _syncedVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CheckInRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckInRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      recordedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at_utc'],
      )!,
      recordedTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_time_zone'],
      )!,
      recordedUtcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_utc_offset_minutes'],
      )!,
      changedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}changed_at_utc'],
      )!,
      changedTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changed_time_zone'],
      )!,
      changedUtcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}changed_utc_offset_minutes'],
      )!,
      energyLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}energy_level'],
      )!,
      focusLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}focus_level'],
      )!,
      overloadLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}overload_level'],
      )!,
      moodLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mood_level'],
      ),
      sleepinessLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleepiness_level'],
      ),
      stressLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stress_level'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_version'],
      ),
    );
  }

  @override
  $CheckInsTable createAlias(String alias) {
    return $CheckInsTable(attachedDatabase, alias);
  }
}

class CheckInRow extends DataClass implements Insertable<CheckInRow> {
  /// UUID generated when the form opens; also the outbox operation ID.
  final String id;

  /// When the check-in was first saved. Never changes.
  final DateTime recordedAtUtc;
  final String recordedTimeZone;
  final int recordedUtcOffsetMinutes;

  /// When the current version was saved; at most 15 minutes after
  /// `recorded_at_utc`.
  final DateTime changedAtUtc;
  final String changedTimeZone;
  final int changedUtcOffsetMinutes;
  final int energyLevel;
  final int focusLevel;
  final int overloadLevel;

  /// Optional values; `null` means the user skipped them.
  final int? moodLevel;
  final int? sleepinessLevel;
  final int? stressLevel;

  /// Trimmed free text, at most 280 characters; never empty.
  final String? note;

  /// 1 when created, plus one for each saved edit.
  final int version;

  /// The highest version the server confirmed; `null` until the first.
  final int? syncedVersion;
  const CheckInRow({
    required this.id,
    required this.recordedAtUtc,
    required this.recordedTimeZone,
    required this.recordedUtcOffsetMinutes,
    required this.changedAtUtc,
    required this.changedTimeZone,
    required this.changedUtcOffsetMinutes,
    required this.energyLevel,
    required this.focusLevel,
    required this.overloadLevel,
    this.moodLevel,
    this.sleepinessLevel,
    this.stressLevel,
    this.note,
    required this.version,
    this.syncedVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['recorded_at_utc'] = Variable<DateTime>(recordedAtUtc);
    map['recorded_time_zone'] = Variable<String>(recordedTimeZone);
    map['recorded_utc_offset_minutes'] = Variable<int>(
      recordedUtcOffsetMinutes,
    );
    map['changed_at_utc'] = Variable<DateTime>(changedAtUtc);
    map['changed_time_zone'] = Variable<String>(changedTimeZone);
    map['changed_utc_offset_minutes'] = Variable<int>(changedUtcOffsetMinutes);
    map['energy_level'] = Variable<int>(energyLevel);
    map['focus_level'] = Variable<int>(focusLevel);
    map['overload_level'] = Variable<int>(overloadLevel);
    if (!nullToAbsent || moodLevel != null) {
      map['mood_level'] = Variable<int>(moodLevel);
    }
    if (!nullToAbsent || sleepinessLevel != null) {
      map['sleepiness_level'] = Variable<int>(sleepinessLevel);
    }
    if (!nullToAbsent || stressLevel != null) {
      map['stress_level'] = Variable<int>(stressLevel);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || syncedVersion != null) {
      map['synced_version'] = Variable<int>(syncedVersion);
    }
    return map;
  }

  CheckInsCompanion toCompanion(bool nullToAbsent) {
    return CheckInsCompanion(
      id: Value(id),
      recordedAtUtc: Value(recordedAtUtc),
      recordedTimeZone: Value(recordedTimeZone),
      recordedUtcOffsetMinutes: Value(recordedUtcOffsetMinutes),
      changedAtUtc: Value(changedAtUtc),
      changedTimeZone: Value(changedTimeZone),
      changedUtcOffsetMinutes: Value(changedUtcOffsetMinutes),
      energyLevel: Value(energyLevel),
      focusLevel: Value(focusLevel),
      overloadLevel: Value(overloadLevel),
      moodLevel: moodLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(moodLevel),
      sleepinessLevel: sleepinessLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(sleepinessLevel),
      stressLevel: stressLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(stressLevel),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      version: Value(version),
      syncedVersion: syncedVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedVersion),
    );
  }

  factory CheckInRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckInRow(
      id: serializer.fromJson<String>(json['id']),
      recordedAtUtc: serializer.fromJson<DateTime>(json['recordedAtUtc']),
      recordedTimeZone: serializer.fromJson<String>(json['recordedTimeZone']),
      recordedUtcOffsetMinutes: serializer.fromJson<int>(
        json['recordedUtcOffsetMinutes'],
      ),
      changedAtUtc: serializer.fromJson<DateTime>(json['changedAtUtc']),
      changedTimeZone: serializer.fromJson<String>(json['changedTimeZone']),
      changedUtcOffsetMinutes: serializer.fromJson<int>(
        json['changedUtcOffsetMinutes'],
      ),
      energyLevel: serializer.fromJson<int>(json['energyLevel']),
      focusLevel: serializer.fromJson<int>(json['focusLevel']),
      overloadLevel: serializer.fromJson<int>(json['overloadLevel']),
      moodLevel: serializer.fromJson<int?>(json['moodLevel']),
      sleepinessLevel: serializer.fromJson<int?>(json['sleepinessLevel']),
      stressLevel: serializer.fromJson<int?>(json['stressLevel']),
      note: serializer.fromJson<String?>(json['note']),
      version: serializer.fromJson<int>(json['version']),
      syncedVersion: serializer.fromJson<int?>(json['syncedVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'recordedAtUtc': serializer.toJson<DateTime>(recordedAtUtc),
      'recordedTimeZone': serializer.toJson<String>(recordedTimeZone),
      'recordedUtcOffsetMinutes': serializer.toJson<int>(
        recordedUtcOffsetMinutes,
      ),
      'changedAtUtc': serializer.toJson<DateTime>(changedAtUtc),
      'changedTimeZone': serializer.toJson<String>(changedTimeZone),
      'changedUtcOffsetMinutes': serializer.toJson<int>(
        changedUtcOffsetMinutes,
      ),
      'energyLevel': serializer.toJson<int>(energyLevel),
      'focusLevel': serializer.toJson<int>(focusLevel),
      'overloadLevel': serializer.toJson<int>(overloadLevel),
      'moodLevel': serializer.toJson<int?>(moodLevel),
      'sleepinessLevel': serializer.toJson<int?>(sleepinessLevel),
      'stressLevel': serializer.toJson<int?>(stressLevel),
      'note': serializer.toJson<String?>(note),
      'version': serializer.toJson<int>(version),
      'syncedVersion': serializer.toJson<int?>(syncedVersion),
    };
  }

  CheckInRow copyWith({
    String? id,
    DateTime? recordedAtUtc,
    String? recordedTimeZone,
    int? recordedUtcOffsetMinutes,
    DateTime? changedAtUtc,
    String? changedTimeZone,
    int? changedUtcOffsetMinutes,
    int? energyLevel,
    int? focusLevel,
    int? overloadLevel,
    Value<int?> moodLevel = const Value.absent(),
    Value<int?> sleepinessLevel = const Value.absent(),
    Value<int?> stressLevel = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? version,
    Value<int?> syncedVersion = const Value.absent(),
  }) => CheckInRow(
    id: id ?? this.id,
    recordedAtUtc: recordedAtUtc ?? this.recordedAtUtc,
    recordedTimeZone: recordedTimeZone ?? this.recordedTimeZone,
    recordedUtcOffsetMinutes:
        recordedUtcOffsetMinutes ?? this.recordedUtcOffsetMinutes,
    changedAtUtc: changedAtUtc ?? this.changedAtUtc,
    changedTimeZone: changedTimeZone ?? this.changedTimeZone,
    changedUtcOffsetMinutes:
        changedUtcOffsetMinutes ?? this.changedUtcOffsetMinutes,
    energyLevel: energyLevel ?? this.energyLevel,
    focusLevel: focusLevel ?? this.focusLevel,
    overloadLevel: overloadLevel ?? this.overloadLevel,
    moodLevel: moodLevel.present ? moodLevel.value : this.moodLevel,
    sleepinessLevel: sleepinessLevel.present
        ? sleepinessLevel.value
        : this.sleepinessLevel,
    stressLevel: stressLevel.present ? stressLevel.value : this.stressLevel,
    note: note.present ? note.value : this.note,
    version: version ?? this.version,
    syncedVersion: syncedVersion.present
        ? syncedVersion.value
        : this.syncedVersion,
  );
  CheckInRow copyWithCompanion(CheckInsCompanion data) {
    return CheckInRow(
      id: data.id.present ? data.id.value : this.id,
      recordedAtUtc: data.recordedAtUtc.present
          ? data.recordedAtUtc.value
          : this.recordedAtUtc,
      recordedTimeZone: data.recordedTimeZone.present
          ? data.recordedTimeZone.value
          : this.recordedTimeZone,
      recordedUtcOffsetMinutes: data.recordedUtcOffsetMinutes.present
          ? data.recordedUtcOffsetMinutes.value
          : this.recordedUtcOffsetMinutes,
      changedAtUtc: data.changedAtUtc.present
          ? data.changedAtUtc.value
          : this.changedAtUtc,
      changedTimeZone: data.changedTimeZone.present
          ? data.changedTimeZone.value
          : this.changedTimeZone,
      changedUtcOffsetMinutes: data.changedUtcOffsetMinutes.present
          ? data.changedUtcOffsetMinutes.value
          : this.changedUtcOffsetMinutes,
      energyLevel: data.energyLevel.present
          ? data.energyLevel.value
          : this.energyLevel,
      focusLevel: data.focusLevel.present
          ? data.focusLevel.value
          : this.focusLevel,
      overloadLevel: data.overloadLevel.present
          ? data.overloadLevel.value
          : this.overloadLevel,
      moodLevel: data.moodLevel.present ? data.moodLevel.value : this.moodLevel,
      sleepinessLevel: data.sleepinessLevel.present
          ? data.sleepinessLevel.value
          : this.sleepinessLevel,
      stressLevel: data.stressLevel.present
          ? data.stressLevel.value
          : this.stressLevel,
      note: data.note.present ? data.note.value : this.note,
      version: data.version.present ? data.version.value : this.version,
      syncedVersion: data.syncedVersion.present
          ? data.syncedVersion.value
          : this.syncedVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckInRow(')
          ..write('id: $id, ')
          ..write('recordedAtUtc: $recordedAtUtc, ')
          ..write('recordedTimeZone: $recordedTimeZone, ')
          ..write('recordedUtcOffsetMinutes: $recordedUtcOffsetMinutes, ')
          ..write('changedAtUtc: $changedAtUtc, ')
          ..write('changedTimeZone: $changedTimeZone, ')
          ..write('changedUtcOffsetMinutes: $changedUtcOffsetMinutes, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('focusLevel: $focusLevel, ')
          ..write('overloadLevel: $overloadLevel, ')
          ..write('moodLevel: $moodLevel, ')
          ..write('sleepinessLevel: $sleepinessLevel, ')
          ..write('stressLevel: $stressLevel, ')
          ..write('note: $note, ')
          ..write('version: $version, ')
          ..write('syncedVersion: $syncedVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recordedAtUtc,
    recordedTimeZone,
    recordedUtcOffsetMinutes,
    changedAtUtc,
    changedTimeZone,
    changedUtcOffsetMinutes,
    energyLevel,
    focusLevel,
    overloadLevel,
    moodLevel,
    sleepinessLevel,
    stressLevel,
    note,
    version,
    syncedVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckInRow &&
          other.id == this.id &&
          other.recordedAtUtc == this.recordedAtUtc &&
          other.recordedTimeZone == this.recordedTimeZone &&
          other.recordedUtcOffsetMinutes == this.recordedUtcOffsetMinutes &&
          other.changedAtUtc == this.changedAtUtc &&
          other.changedTimeZone == this.changedTimeZone &&
          other.changedUtcOffsetMinutes == this.changedUtcOffsetMinutes &&
          other.energyLevel == this.energyLevel &&
          other.focusLevel == this.focusLevel &&
          other.overloadLevel == this.overloadLevel &&
          other.moodLevel == this.moodLevel &&
          other.sleepinessLevel == this.sleepinessLevel &&
          other.stressLevel == this.stressLevel &&
          other.note == this.note &&
          other.version == this.version &&
          other.syncedVersion == this.syncedVersion);
}

class CheckInsCompanion extends UpdateCompanion<CheckInRow> {
  final Value<String> id;
  final Value<DateTime> recordedAtUtc;
  final Value<String> recordedTimeZone;
  final Value<int> recordedUtcOffsetMinutes;
  final Value<DateTime> changedAtUtc;
  final Value<String> changedTimeZone;
  final Value<int> changedUtcOffsetMinutes;
  final Value<int> energyLevel;
  final Value<int> focusLevel;
  final Value<int> overloadLevel;
  final Value<int?> moodLevel;
  final Value<int?> sleepinessLevel;
  final Value<int?> stressLevel;
  final Value<String?> note;
  final Value<int> version;
  final Value<int?> syncedVersion;
  final Value<int> rowid;
  const CheckInsCompanion({
    this.id = const Value.absent(),
    this.recordedAtUtc = const Value.absent(),
    this.recordedTimeZone = const Value.absent(),
    this.recordedUtcOffsetMinutes = const Value.absent(),
    this.changedAtUtc = const Value.absent(),
    this.changedTimeZone = const Value.absent(),
    this.changedUtcOffsetMinutes = const Value.absent(),
    this.energyLevel = const Value.absent(),
    this.focusLevel = const Value.absent(),
    this.overloadLevel = const Value.absent(),
    this.moodLevel = const Value.absent(),
    this.sleepinessLevel = const Value.absent(),
    this.stressLevel = const Value.absent(),
    this.note = const Value.absent(),
    this.version = const Value.absent(),
    this.syncedVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckInsCompanion.insert({
    required String id,
    required DateTime recordedAtUtc,
    required String recordedTimeZone,
    required int recordedUtcOffsetMinutes,
    required DateTime changedAtUtc,
    required String changedTimeZone,
    required int changedUtcOffsetMinutes,
    required int energyLevel,
    required int focusLevel,
    required int overloadLevel,
    this.moodLevel = const Value.absent(),
    this.sleepinessLevel = const Value.absent(),
    this.stressLevel = const Value.absent(),
    this.note = const Value.absent(),
    required int version,
    this.syncedVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       recordedAtUtc = Value(recordedAtUtc),
       recordedTimeZone = Value(recordedTimeZone),
       recordedUtcOffsetMinutes = Value(recordedUtcOffsetMinutes),
       changedAtUtc = Value(changedAtUtc),
       changedTimeZone = Value(changedTimeZone),
       changedUtcOffsetMinutes = Value(changedUtcOffsetMinutes),
       energyLevel = Value(energyLevel),
       focusLevel = Value(focusLevel),
       overloadLevel = Value(overloadLevel),
       version = Value(version);
  static Insertable<CheckInRow> custom({
    Expression<String>? id,
    Expression<DateTime>? recordedAtUtc,
    Expression<String>? recordedTimeZone,
    Expression<int>? recordedUtcOffsetMinutes,
    Expression<DateTime>? changedAtUtc,
    Expression<String>? changedTimeZone,
    Expression<int>? changedUtcOffsetMinutes,
    Expression<int>? energyLevel,
    Expression<int>? focusLevel,
    Expression<int>? overloadLevel,
    Expression<int>? moodLevel,
    Expression<int>? sleepinessLevel,
    Expression<int>? stressLevel,
    Expression<String>? note,
    Expression<int>? version,
    Expression<int>? syncedVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recordedAtUtc != null) 'recorded_at_utc': recordedAtUtc,
      if (recordedTimeZone != null) 'recorded_time_zone': recordedTimeZone,
      if (recordedUtcOffsetMinutes != null)
        'recorded_utc_offset_minutes': recordedUtcOffsetMinutes,
      if (changedAtUtc != null) 'changed_at_utc': changedAtUtc,
      if (changedTimeZone != null) 'changed_time_zone': changedTimeZone,
      if (changedUtcOffsetMinutes != null)
        'changed_utc_offset_minutes': changedUtcOffsetMinutes,
      if (energyLevel != null) 'energy_level': energyLevel,
      if (focusLevel != null) 'focus_level': focusLevel,
      if (overloadLevel != null) 'overload_level': overloadLevel,
      if (moodLevel != null) 'mood_level': moodLevel,
      if (sleepinessLevel != null) 'sleepiness_level': sleepinessLevel,
      if (stressLevel != null) 'stress_level': stressLevel,
      if (note != null) 'note': note,
      if (version != null) 'version': version,
      if (syncedVersion != null) 'synced_version': syncedVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckInsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? recordedAtUtc,
    Value<String>? recordedTimeZone,
    Value<int>? recordedUtcOffsetMinutes,
    Value<DateTime>? changedAtUtc,
    Value<String>? changedTimeZone,
    Value<int>? changedUtcOffsetMinutes,
    Value<int>? energyLevel,
    Value<int>? focusLevel,
    Value<int>? overloadLevel,
    Value<int?>? moodLevel,
    Value<int?>? sleepinessLevel,
    Value<int?>? stressLevel,
    Value<String?>? note,
    Value<int>? version,
    Value<int?>? syncedVersion,
    Value<int>? rowid,
  }) {
    return CheckInsCompanion(
      id: id ?? this.id,
      recordedAtUtc: recordedAtUtc ?? this.recordedAtUtc,
      recordedTimeZone: recordedTimeZone ?? this.recordedTimeZone,
      recordedUtcOffsetMinutes:
          recordedUtcOffsetMinutes ?? this.recordedUtcOffsetMinutes,
      changedAtUtc: changedAtUtc ?? this.changedAtUtc,
      changedTimeZone: changedTimeZone ?? this.changedTimeZone,
      changedUtcOffsetMinutes:
          changedUtcOffsetMinutes ?? this.changedUtcOffsetMinutes,
      energyLevel: energyLevel ?? this.energyLevel,
      focusLevel: focusLevel ?? this.focusLevel,
      overloadLevel: overloadLevel ?? this.overloadLevel,
      moodLevel: moodLevel ?? this.moodLevel,
      sleepinessLevel: sleepinessLevel ?? this.sleepinessLevel,
      stressLevel: stressLevel ?? this.stressLevel,
      note: note ?? this.note,
      version: version ?? this.version,
      syncedVersion: syncedVersion ?? this.syncedVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (recordedAtUtc.present) {
      map['recorded_at_utc'] = Variable<DateTime>(recordedAtUtc.value);
    }
    if (recordedTimeZone.present) {
      map['recorded_time_zone'] = Variable<String>(recordedTimeZone.value);
    }
    if (recordedUtcOffsetMinutes.present) {
      map['recorded_utc_offset_minutes'] = Variable<int>(
        recordedUtcOffsetMinutes.value,
      );
    }
    if (changedAtUtc.present) {
      map['changed_at_utc'] = Variable<DateTime>(changedAtUtc.value);
    }
    if (changedTimeZone.present) {
      map['changed_time_zone'] = Variable<String>(changedTimeZone.value);
    }
    if (changedUtcOffsetMinutes.present) {
      map['changed_utc_offset_minutes'] = Variable<int>(
        changedUtcOffsetMinutes.value,
      );
    }
    if (energyLevel.present) {
      map['energy_level'] = Variable<int>(energyLevel.value);
    }
    if (focusLevel.present) {
      map['focus_level'] = Variable<int>(focusLevel.value);
    }
    if (overloadLevel.present) {
      map['overload_level'] = Variable<int>(overloadLevel.value);
    }
    if (moodLevel.present) {
      map['mood_level'] = Variable<int>(moodLevel.value);
    }
    if (sleepinessLevel.present) {
      map['sleepiness_level'] = Variable<int>(sleepinessLevel.value);
    }
    if (stressLevel.present) {
      map['stress_level'] = Variable<int>(stressLevel.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncedVersion.present) {
      map['synced_version'] = Variable<int>(syncedVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckInsCompanion(')
          ..write('id: $id, ')
          ..write('recordedAtUtc: $recordedAtUtc, ')
          ..write('recordedTimeZone: $recordedTimeZone, ')
          ..write('recordedUtcOffsetMinutes: $recordedUtcOffsetMinutes, ')
          ..write('changedAtUtc: $changedAtUtc, ')
          ..write('changedTimeZone: $changedTimeZone, ')
          ..write('changedUtcOffsetMinutes: $changedUtcOffsetMinutes, ')
          ..write('energyLevel: $energyLevel, ')
          ..write('focusLevel: $focusLevel, ')
          ..write('overloadLevel: $overloadLevel, ')
          ..write('moodLevel: $moodLevel, ')
          ..write('sleepinessLevel: $sleepinessLevel, ')
          ..write('stressLevel: $stressLevel, ')
          ..write('note: $note, ')
          ..write('version: $version, ')
          ..write('syncedVersion: $syncedVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LifeEventsTable extends LifeEvents
    with TableInfo<$LifeEventsTable, LifeEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LifeEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _choiceMeta = const VerificationMeta('choice');
  @override
  late final GeneratedColumn<String> choice = GeneratedColumn<String>(
    'choice',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startAtUtcMeta = const VerificationMeta(
    'startAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> startAtUtc = GeneratedColumn<DateTime>(
    'start_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeZoneMeta = const VerificationMeta(
    'startTimeZone',
  );
  @override
  late final GeneratedColumn<String> startTimeZone = GeneratedColumn<String>(
    'start_time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startUtcOffsetMinutesMeta =
      const VerificationMeta('startUtcOffsetMinutes');
  @override
  late final GeneratedColumn<int> startUtcOffsetMinutes = GeneratedColumn<int>(
    'start_utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtUtcMeta = const VerificationMeta(
    'endAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> endAtUtc = GeneratedColumn<DateTime>(
    'end_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endTimeZoneMeta = const VerificationMeta(
    'endTimeZone',
  );
  @override
  late final GeneratedColumn<String> endTimeZone = GeneratedColumn<String>(
    'end_time_zone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endUtcOffsetMinutesMeta =
      const VerificationMeta('endUtcOffsetMinutes');
  @override
  late final GeneratedColumn<int> endUtcOffsetMinutes = GeneratedColumn<int>(
    'end_utc_offset_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedVersionMeta = const VerificationMeta(
    'syncedVersion',
  );
  @override
  late final GeneratedColumn<int> syncedVersion = GeneratedColumn<int>(
    'synced_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    choice,
    amount,
    startAtUtc,
    startTimeZone,
    startUtcOffsetMinutes,
    endAtUtc,
    endTimeZone,
    endUtcOffsetMinutes,
    note,
    deleted,
    version,
    syncedVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'life_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<LifeEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('choice')) {
      context.handle(
        _choiceMeta,
        choice.isAcceptableOrUnknown(data['choice']!, _choiceMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('start_at_utc')) {
      context.handle(
        _startAtUtcMeta,
        startAtUtc.isAcceptableOrUnknown(
          data['start_at_utc']!,
          _startAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startAtUtcMeta);
    }
    if (data.containsKey('start_time_zone')) {
      context.handle(
        _startTimeZoneMeta,
        startTimeZone.isAcceptableOrUnknown(
          data['start_time_zone']!,
          _startTimeZoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startTimeZoneMeta);
    }
    if (data.containsKey('start_utc_offset_minutes')) {
      context.handle(
        _startUtcOffsetMinutesMeta,
        startUtcOffsetMinutes.isAcceptableOrUnknown(
          data['start_utc_offset_minutes']!,
          _startUtcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startUtcOffsetMinutesMeta);
    }
    if (data.containsKey('end_at_utc')) {
      context.handle(
        _endAtUtcMeta,
        endAtUtc.isAcceptableOrUnknown(data['end_at_utc']!, _endAtUtcMeta),
      );
    }
    if (data.containsKey('end_time_zone')) {
      context.handle(
        _endTimeZoneMeta,
        endTimeZone.isAcceptableOrUnknown(
          data['end_time_zone']!,
          _endTimeZoneMeta,
        ),
      );
    }
    if (data.containsKey('end_utc_offset_minutes')) {
      context.handle(
        _endUtcOffsetMinutesMeta,
        endUtcOffsetMinutes.isAcceptableOrUnknown(
          data['end_utc_offset_minutes']!,
          _endUtcOffsetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('synced_version')) {
      context.handle(
        _syncedVersionMeta,
        syncedVersion.isAcceptableOrUnknown(
          data['synced_version']!,
          _syncedVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LifeEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LifeEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      choice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}choice'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount'],
      ),
      startAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_at_utc'],
      )!,
      startTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time_zone'],
      )!,
      startUtcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc_offset_minutes'],
      )!,
      endAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_at_utc'],
      ),
      endTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time_zone'],
      ),
      endUtcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_utc_offset_minutes'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_version'],
      ),
    );
  }

  @override
  $LifeEventsTable createAlias(String alias) {
    return $LifeEventsTable(attachedDatabase, alias);
  }
}

class LifeEventRow extends DataClass implements Insertable<LifeEventRow> {
  /// UUID generated when the event is logged; also the outbox operation ID.
  final String id;

  /// `meal`, `caffeine`, `exercise`, `rest`, `focus` or `sleep`. Never
  /// changes.
  final String type;

  /// Meal size, drink, exercise intensity or kind of rest; `null` for focus
  /// and sleep.
  final String? choice;

  /// Caffeine only; `null` when left out.
  final String? amount;

  /// When it happened, or started.
  final DateTime startAtUtc;
  final String startTimeZone;
  final int startUtcOffsetMinutes;

  /// End of exercise, rest, sleep and a stopped focus session.
  final DateTime? endAtUtc;
  final String? endTimeZone;
  final int? endUtcOffsetMinutes;

  /// Trimmed free text, at most 280 characters; never empty.
  final String? note;

  /// Kept until the server has the deletion, so undo and sync work offline.
  final bool deleted;

  /// 1 when logged, plus one for each saved change.
  final int version;

  /// The highest version the server confirmed; `null` until the first.
  final int? syncedVersion;
  const LifeEventRow({
    required this.id,
    required this.type,
    this.choice,
    this.amount,
    required this.startAtUtc,
    required this.startTimeZone,
    required this.startUtcOffsetMinutes,
    this.endAtUtc,
    this.endTimeZone,
    this.endUtcOffsetMinutes,
    this.note,
    required this.deleted,
    required this.version,
    this.syncedVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || choice != null) {
      map['choice'] = Variable<String>(choice);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<String>(amount);
    }
    map['start_at_utc'] = Variable<DateTime>(startAtUtc);
    map['start_time_zone'] = Variable<String>(startTimeZone);
    map['start_utc_offset_minutes'] = Variable<int>(startUtcOffsetMinutes);
    if (!nullToAbsent || endAtUtc != null) {
      map['end_at_utc'] = Variable<DateTime>(endAtUtc);
    }
    if (!nullToAbsent || endTimeZone != null) {
      map['end_time_zone'] = Variable<String>(endTimeZone);
    }
    if (!nullToAbsent || endUtcOffsetMinutes != null) {
      map['end_utc_offset_minutes'] = Variable<int>(endUtcOffsetMinutes);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['deleted'] = Variable<bool>(deleted);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || syncedVersion != null) {
      map['synced_version'] = Variable<int>(syncedVersion);
    }
    return map;
  }

  LifeEventsCompanion toCompanion(bool nullToAbsent) {
    return LifeEventsCompanion(
      id: Value(id),
      type: Value(type),
      choice: choice == null && nullToAbsent
          ? const Value.absent()
          : Value(choice),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      startAtUtc: Value(startAtUtc),
      startTimeZone: Value(startTimeZone),
      startUtcOffsetMinutes: Value(startUtcOffsetMinutes),
      endAtUtc: endAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(endAtUtc),
      endTimeZone: endTimeZone == null && nullToAbsent
          ? const Value.absent()
          : Value(endTimeZone),
      endUtcOffsetMinutes: endUtcOffsetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(endUtcOffsetMinutes),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      deleted: Value(deleted),
      version: Value(version),
      syncedVersion: syncedVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedVersion),
    );
  }

  factory LifeEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LifeEventRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      choice: serializer.fromJson<String?>(json['choice']),
      amount: serializer.fromJson<String?>(json['amount']),
      startAtUtc: serializer.fromJson<DateTime>(json['startAtUtc']),
      startTimeZone: serializer.fromJson<String>(json['startTimeZone']),
      startUtcOffsetMinutes: serializer.fromJson<int>(
        json['startUtcOffsetMinutes'],
      ),
      endAtUtc: serializer.fromJson<DateTime?>(json['endAtUtc']),
      endTimeZone: serializer.fromJson<String?>(json['endTimeZone']),
      endUtcOffsetMinutes: serializer.fromJson<int?>(
        json['endUtcOffsetMinutes'],
      ),
      note: serializer.fromJson<String?>(json['note']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      version: serializer.fromJson<int>(json['version']),
      syncedVersion: serializer.fromJson<int?>(json['syncedVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'choice': serializer.toJson<String?>(choice),
      'amount': serializer.toJson<String?>(amount),
      'startAtUtc': serializer.toJson<DateTime>(startAtUtc),
      'startTimeZone': serializer.toJson<String>(startTimeZone),
      'startUtcOffsetMinutes': serializer.toJson<int>(startUtcOffsetMinutes),
      'endAtUtc': serializer.toJson<DateTime?>(endAtUtc),
      'endTimeZone': serializer.toJson<String?>(endTimeZone),
      'endUtcOffsetMinutes': serializer.toJson<int?>(endUtcOffsetMinutes),
      'note': serializer.toJson<String?>(note),
      'deleted': serializer.toJson<bool>(deleted),
      'version': serializer.toJson<int>(version),
      'syncedVersion': serializer.toJson<int?>(syncedVersion),
    };
  }

  LifeEventRow copyWith({
    String? id,
    String? type,
    Value<String?> choice = const Value.absent(),
    Value<String?> amount = const Value.absent(),
    DateTime? startAtUtc,
    String? startTimeZone,
    int? startUtcOffsetMinutes,
    Value<DateTime?> endAtUtc = const Value.absent(),
    Value<String?> endTimeZone = const Value.absent(),
    Value<int?> endUtcOffsetMinutes = const Value.absent(),
    Value<String?> note = const Value.absent(),
    bool? deleted,
    int? version,
    Value<int?> syncedVersion = const Value.absent(),
  }) => LifeEventRow(
    id: id ?? this.id,
    type: type ?? this.type,
    choice: choice.present ? choice.value : this.choice,
    amount: amount.present ? amount.value : this.amount,
    startAtUtc: startAtUtc ?? this.startAtUtc,
    startTimeZone: startTimeZone ?? this.startTimeZone,
    startUtcOffsetMinutes: startUtcOffsetMinutes ?? this.startUtcOffsetMinutes,
    endAtUtc: endAtUtc.present ? endAtUtc.value : this.endAtUtc,
    endTimeZone: endTimeZone.present ? endTimeZone.value : this.endTimeZone,
    endUtcOffsetMinutes: endUtcOffsetMinutes.present
        ? endUtcOffsetMinutes.value
        : this.endUtcOffsetMinutes,
    note: note.present ? note.value : this.note,
    deleted: deleted ?? this.deleted,
    version: version ?? this.version,
    syncedVersion: syncedVersion.present
        ? syncedVersion.value
        : this.syncedVersion,
  );
  LifeEventRow copyWithCompanion(LifeEventsCompanion data) {
    return LifeEventRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      choice: data.choice.present ? data.choice.value : this.choice,
      amount: data.amount.present ? data.amount.value : this.amount,
      startAtUtc: data.startAtUtc.present
          ? data.startAtUtc.value
          : this.startAtUtc,
      startTimeZone: data.startTimeZone.present
          ? data.startTimeZone.value
          : this.startTimeZone,
      startUtcOffsetMinutes: data.startUtcOffsetMinutes.present
          ? data.startUtcOffsetMinutes.value
          : this.startUtcOffsetMinutes,
      endAtUtc: data.endAtUtc.present ? data.endAtUtc.value : this.endAtUtc,
      endTimeZone: data.endTimeZone.present
          ? data.endTimeZone.value
          : this.endTimeZone,
      endUtcOffsetMinutes: data.endUtcOffsetMinutes.present
          ? data.endUtcOffsetMinutes.value
          : this.endUtcOffsetMinutes,
      note: data.note.present ? data.note.value : this.note,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      version: data.version.present ? data.version.value : this.version,
      syncedVersion: data.syncedVersion.present
          ? data.syncedVersion.value
          : this.syncedVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LifeEventRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('choice: $choice, ')
          ..write('amount: $amount, ')
          ..write('startAtUtc: $startAtUtc, ')
          ..write('startTimeZone: $startTimeZone, ')
          ..write('startUtcOffsetMinutes: $startUtcOffsetMinutes, ')
          ..write('endAtUtc: $endAtUtc, ')
          ..write('endTimeZone: $endTimeZone, ')
          ..write('endUtcOffsetMinutes: $endUtcOffsetMinutes, ')
          ..write('note: $note, ')
          ..write('deleted: $deleted, ')
          ..write('version: $version, ')
          ..write('syncedVersion: $syncedVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    choice,
    amount,
    startAtUtc,
    startTimeZone,
    startUtcOffsetMinutes,
    endAtUtc,
    endTimeZone,
    endUtcOffsetMinutes,
    note,
    deleted,
    version,
    syncedVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LifeEventRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.choice == this.choice &&
          other.amount == this.amount &&
          other.startAtUtc == this.startAtUtc &&
          other.startTimeZone == this.startTimeZone &&
          other.startUtcOffsetMinutes == this.startUtcOffsetMinutes &&
          other.endAtUtc == this.endAtUtc &&
          other.endTimeZone == this.endTimeZone &&
          other.endUtcOffsetMinutes == this.endUtcOffsetMinutes &&
          other.note == this.note &&
          other.deleted == this.deleted &&
          other.version == this.version &&
          other.syncedVersion == this.syncedVersion);
}

class LifeEventsCompanion extends UpdateCompanion<LifeEventRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<String?> choice;
  final Value<String?> amount;
  final Value<DateTime> startAtUtc;
  final Value<String> startTimeZone;
  final Value<int> startUtcOffsetMinutes;
  final Value<DateTime?> endAtUtc;
  final Value<String?> endTimeZone;
  final Value<int?> endUtcOffsetMinutes;
  final Value<String?> note;
  final Value<bool> deleted;
  final Value<int> version;
  final Value<int?> syncedVersion;
  final Value<int> rowid;
  const LifeEventsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.choice = const Value.absent(),
    this.amount = const Value.absent(),
    this.startAtUtc = const Value.absent(),
    this.startTimeZone = const Value.absent(),
    this.startUtcOffsetMinutes = const Value.absent(),
    this.endAtUtc = const Value.absent(),
    this.endTimeZone = const Value.absent(),
    this.endUtcOffsetMinutes = const Value.absent(),
    this.note = const Value.absent(),
    this.deleted = const Value.absent(),
    this.version = const Value.absent(),
    this.syncedVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LifeEventsCompanion.insert({
    required String id,
    required String type,
    this.choice = const Value.absent(),
    this.amount = const Value.absent(),
    required DateTime startAtUtc,
    required String startTimeZone,
    required int startUtcOffsetMinutes,
    this.endAtUtc = const Value.absent(),
    this.endTimeZone = const Value.absent(),
    this.endUtcOffsetMinutes = const Value.absent(),
    this.note = const Value.absent(),
    this.deleted = const Value.absent(),
    required int version,
    this.syncedVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       startAtUtc = Value(startAtUtc),
       startTimeZone = Value(startTimeZone),
       startUtcOffsetMinutes = Value(startUtcOffsetMinutes),
       version = Value(version);
  static Insertable<LifeEventRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? choice,
    Expression<String>? amount,
    Expression<DateTime>? startAtUtc,
    Expression<String>? startTimeZone,
    Expression<int>? startUtcOffsetMinutes,
    Expression<DateTime>? endAtUtc,
    Expression<String>? endTimeZone,
    Expression<int>? endUtcOffsetMinutes,
    Expression<String>? note,
    Expression<bool>? deleted,
    Expression<int>? version,
    Expression<int>? syncedVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (choice != null) 'choice': choice,
      if (amount != null) 'amount': amount,
      if (startAtUtc != null) 'start_at_utc': startAtUtc,
      if (startTimeZone != null) 'start_time_zone': startTimeZone,
      if (startUtcOffsetMinutes != null)
        'start_utc_offset_minutes': startUtcOffsetMinutes,
      if (endAtUtc != null) 'end_at_utc': endAtUtc,
      if (endTimeZone != null) 'end_time_zone': endTimeZone,
      if (endUtcOffsetMinutes != null)
        'end_utc_offset_minutes': endUtcOffsetMinutes,
      if (note != null) 'note': note,
      if (deleted != null) 'deleted': deleted,
      if (version != null) 'version': version,
      if (syncedVersion != null) 'synced_version': syncedVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LifeEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String?>? choice,
    Value<String?>? amount,
    Value<DateTime>? startAtUtc,
    Value<String>? startTimeZone,
    Value<int>? startUtcOffsetMinutes,
    Value<DateTime?>? endAtUtc,
    Value<String?>? endTimeZone,
    Value<int?>? endUtcOffsetMinutes,
    Value<String?>? note,
    Value<bool>? deleted,
    Value<int>? version,
    Value<int?>? syncedVersion,
    Value<int>? rowid,
  }) {
    return LifeEventsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      choice: choice ?? this.choice,
      amount: amount ?? this.amount,
      startAtUtc: startAtUtc ?? this.startAtUtc,
      startTimeZone: startTimeZone ?? this.startTimeZone,
      startUtcOffsetMinutes:
          startUtcOffsetMinutes ?? this.startUtcOffsetMinutes,
      endAtUtc: endAtUtc ?? this.endAtUtc,
      endTimeZone: endTimeZone ?? this.endTimeZone,
      endUtcOffsetMinutes: endUtcOffsetMinutes ?? this.endUtcOffsetMinutes,
      note: note ?? this.note,
      deleted: deleted ?? this.deleted,
      version: version ?? this.version,
      syncedVersion: syncedVersion ?? this.syncedVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (choice.present) {
      map['choice'] = Variable<String>(choice.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (startAtUtc.present) {
      map['start_at_utc'] = Variable<DateTime>(startAtUtc.value);
    }
    if (startTimeZone.present) {
      map['start_time_zone'] = Variable<String>(startTimeZone.value);
    }
    if (startUtcOffsetMinutes.present) {
      map['start_utc_offset_minutes'] = Variable<int>(
        startUtcOffsetMinutes.value,
      );
    }
    if (endAtUtc.present) {
      map['end_at_utc'] = Variable<DateTime>(endAtUtc.value);
    }
    if (endTimeZone.present) {
      map['end_time_zone'] = Variable<String>(endTimeZone.value);
    }
    if (endUtcOffsetMinutes.present) {
      map['end_utc_offset_minutes'] = Variable<int>(endUtcOffsetMinutes.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncedVersion.present) {
      map['synced_version'] = Variable<int>(syncedVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LifeEventsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('choice: $choice, ')
          ..write('amount: $amount, ')
          ..write('startAtUtc: $startAtUtc, ')
          ..write('startTimeZone: $startTimeZone, ')
          ..write('startUtcOffsetMinutes: $startUtcOffsetMinutes, ')
          ..write('endAtUtc: $endAtUtc, ')
          ..write('endTimeZone: $endTimeZone, ')
          ..write('endUtcOffsetMinutes: $endUtcOffsetMinutes, ')
          ..write('note: $note, ')
          ..write('deleted: $deleted, ')
          ..write('version: $version, ')
          ..write('syncedVersion: $syncedVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthRecordsTable extends HealthRecords
    with TableInfo<$HealthRecordsTable, HealthRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta(
    'sourceKey',
  );
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceRecordIdMeta = const VerificationMeta(
    'sourceRecordId',
  );
  @override
  late final GeneratedColumn<String> sourceRecordId = GeneratedColumn<String>(
    'source_record_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceUpdatedAtUtcMeta =
      const VerificationMeta('sourceUpdatedAtUtc');
  @override
  late final GeneratedColumn<DateTime> sourceUpdatedAtUtc =
      GeneratedColumn<DateTime>(
        'source_updated_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startAtUtcMeta = const VerificationMeta(
    'startAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> startAtUtc = GeneratedColumn<DateTime>(
    'start_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeZoneMeta = const VerificationMeta(
    'startTimeZone',
  );
  @override
  late final GeneratedColumn<String> startTimeZone = GeneratedColumn<String>(
    'start_time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startUtcOffsetMinutesMeta =
      const VerificationMeta('startUtcOffsetMinutes');
  @override
  late final GeneratedColumn<int> startUtcOffsetMinutes = GeneratedColumn<int>(
    'start_utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAtUtcMeta = const VerificationMeta(
    'endAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> endAtUtc = GeneratedColumn<DateTime>(
    'end_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeZoneMeta = const VerificationMeta(
    'endTimeZone',
  );
  @override
  late final GeneratedColumn<String> endTimeZone = GeneratedColumn<String>(
    'end_time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endUtcOffsetMinutesMeta =
      const VerificationMeta('endUtcOffsetMinutes');
  @override
  late final GeneratedColumn<int> endUtcOffsetMinutes = GeneratedColumn<int>(
    'end_utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepCountMeta = const VerificationMeta(
    'stepCount',
  );
  @override
  late final GeneratedColumn<int> stepCount = GeneratedColumn<int>(
    'step_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minBpmMeta = const VerificationMeta('minBpm');
  @override
  late final GeneratedColumn<double> minBpm = GeneratedColumn<double>(
    'min_bpm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avgBpmMeta = const VerificationMeta('avgBpm');
  @override
  late final GeneratedColumn<double> avgBpm = GeneratedColumn<double>(
    'avg_bpm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxBpmMeta = const VerificationMeta('maxBpm');
  @override
  late final GeneratedColumn<double> maxBpm = GeneratedColumn<double>(
    'max_bpm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleCountMeta = const VerificationMeta(
    'sampleCount',
  );
  @override
  late final GeneratedColumn<int> sampleCount = GeneratedColumn<int>(
    'sample_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bpmMeta = const VerificationMeta('bpm');
  @override
  late final GeneratedColumn<double> bpm = GeneratedColumn<double>(
    'bpm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  dataOrigins = GeneratedColumn<String>(
    'data_origins',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  ).withConverter<List<String>>($HealthRecordsTable.$converterdataOrigins);
  static const VerificationMeta _deepMinutesMeta = const VerificationMeta(
    'deepMinutes',
  );
  @override
  late final GeneratedColumn<int> deepMinutes = GeneratedColumn<int>(
    'deep_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lightMinutesMeta = const VerificationMeta(
    'lightMinutes',
  );
  @override
  late final GeneratedColumn<int> lightMinutes = GeneratedColumn<int>(
    'light_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remMinutesMeta = const VerificationMeta(
    'remMinutes',
  );
  @override
  late final GeneratedColumn<int> remMinutes = GeneratedColumn<int>(
    'rem_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _awakeMinutesMeta = const VerificationMeta(
    'awakeMinutes',
  );
  @override
  late final GeneratedColumn<int> awakeMinutes = GeneratedColumn<int>(
    'awake_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stagesMissingReasonMeta =
      const VerificationMeta('stagesMissingReason');
  @override
  late final GeneratedColumn<String> stagesMissingReason =
      GeneratedColumn<String>(
        'stages_missing_reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _activityTypeMeta = const VerificationMeta(
    'activityType',
  );
  @override
  late final GeneratedColumn<String> activityType = GeneratedColumn<String>(
    'activity_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedVersionMeta = const VerificationMeta(
    'syncedVersion',
  );
  @override
  late final GeneratedColumn<int> syncedVersion = GeneratedColumn<int>(
    'synced_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rejectedVersionMeta = const VerificationMeta(
    'rejectedVersion',
  );
  @override
  late final GeneratedColumn<int> rejectedVersion = GeneratedColumn<int>(
    'rejected_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rejectedCodeMeta = const VerificationMeta(
    'rejectedCode',
  );
  @override
  late final GeneratedColumn<String> rejectedCode = GeneratedColumn<String>(
    'rejected_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    key,
    kind,
    sourceKey,
    sourceRecordId,
    sourceUpdatedAtUtc,
    deleted,
    startAtUtc,
    startTimeZone,
    startUtcOffsetMinutes,
    endAtUtc,
    endTimeZone,
    endUtcOffsetMinutes,
    stepCount,
    minBpm,
    avgBpm,
    maxBpm,
    sampleCount,
    bpm,
    dataOrigins,
    deepMinutes,
    lightMinutes,
    remMinutes,
    awakeMinutes,
    stagesMissingReason,
    activityType,
    version,
    syncedVersion,
    rejectedVersion,
    rejectedCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthRecordRow> instance, {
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
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('source_key')) {
      context.handle(
        _sourceKeyMeta,
        sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKeyMeta);
    }
    if (data.containsKey('source_record_id')) {
      context.handle(
        _sourceRecordIdMeta,
        sourceRecordId.isAcceptableOrUnknown(
          data['source_record_id']!,
          _sourceRecordIdMeta,
        ),
      );
    }
    if (data.containsKey('source_updated_at_utc')) {
      context.handle(
        _sourceUpdatedAtUtcMeta,
        sourceUpdatedAtUtc.isAcceptableOrUnknown(
          data['source_updated_at_utc']!,
          _sourceUpdatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceUpdatedAtUtcMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('start_at_utc')) {
      context.handle(
        _startAtUtcMeta,
        startAtUtc.isAcceptableOrUnknown(
          data['start_at_utc']!,
          _startAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startAtUtcMeta);
    }
    if (data.containsKey('start_time_zone')) {
      context.handle(
        _startTimeZoneMeta,
        startTimeZone.isAcceptableOrUnknown(
          data['start_time_zone']!,
          _startTimeZoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startTimeZoneMeta);
    }
    if (data.containsKey('start_utc_offset_minutes')) {
      context.handle(
        _startUtcOffsetMinutesMeta,
        startUtcOffsetMinutes.isAcceptableOrUnknown(
          data['start_utc_offset_minutes']!,
          _startUtcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startUtcOffsetMinutesMeta);
    }
    if (data.containsKey('end_at_utc')) {
      context.handle(
        _endAtUtcMeta,
        endAtUtc.isAcceptableOrUnknown(data['end_at_utc']!, _endAtUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_endAtUtcMeta);
    }
    if (data.containsKey('end_time_zone')) {
      context.handle(
        _endTimeZoneMeta,
        endTimeZone.isAcceptableOrUnknown(
          data['end_time_zone']!,
          _endTimeZoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endTimeZoneMeta);
    }
    if (data.containsKey('end_utc_offset_minutes')) {
      context.handle(
        _endUtcOffsetMinutesMeta,
        endUtcOffsetMinutes.isAcceptableOrUnknown(
          data['end_utc_offset_minutes']!,
          _endUtcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endUtcOffsetMinutesMeta);
    }
    if (data.containsKey('step_count')) {
      context.handle(
        _stepCountMeta,
        stepCount.isAcceptableOrUnknown(data['step_count']!, _stepCountMeta),
      );
    }
    if (data.containsKey('min_bpm')) {
      context.handle(
        _minBpmMeta,
        minBpm.isAcceptableOrUnknown(data['min_bpm']!, _minBpmMeta),
      );
    }
    if (data.containsKey('avg_bpm')) {
      context.handle(
        _avgBpmMeta,
        avgBpm.isAcceptableOrUnknown(data['avg_bpm']!, _avgBpmMeta),
      );
    }
    if (data.containsKey('max_bpm')) {
      context.handle(
        _maxBpmMeta,
        maxBpm.isAcceptableOrUnknown(data['max_bpm']!, _maxBpmMeta),
      );
    }
    if (data.containsKey('sample_count')) {
      context.handle(
        _sampleCountMeta,
        sampleCount.isAcceptableOrUnknown(
          data['sample_count']!,
          _sampleCountMeta,
        ),
      );
    }
    if (data.containsKey('bpm')) {
      context.handle(
        _bpmMeta,
        bpm.isAcceptableOrUnknown(data['bpm']!, _bpmMeta),
      );
    }
    if (data.containsKey('deep_minutes')) {
      context.handle(
        _deepMinutesMeta,
        deepMinutes.isAcceptableOrUnknown(
          data['deep_minutes']!,
          _deepMinutesMeta,
        ),
      );
    }
    if (data.containsKey('light_minutes')) {
      context.handle(
        _lightMinutesMeta,
        lightMinutes.isAcceptableOrUnknown(
          data['light_minutes']!,
          _lightMinutesMeta,
        ),
      );
    }
    if (data.containsKey('rem_minutes')) {
      context.handle(
        _remMinutesMeta,
        remMinutes.isAcceptableOrUnknown(data['rem_minutes']!, _remMinutesMeta),
      );
    }
    if (data.containsKey('awake_minutes')) {
      context.handle(
        _awakeMinutesMeta,
        awakeMinutes.isAcceptableOrUnknown(
          data['awake_minutes']!,
          _awakeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('stages_missing_reason')) {
      context.handle(
        _stagesMissingReasonMeta,
        stagesMissingReason.isAcceptableOrUnknown(
          data['stages_missing_reason']!,
          _stagesMissingReasonMeta,
        ),
      );
    }
    if (data.containsKey('activity_type')) {
      context.handle(
        _activityTypeMeta,
        activityType.isAcceptableOrUnknown(
          data['activity_type']!,
          _activityTypeMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('synced_version')) {
      context.handle(
        _syncedVersionMeta,
        syncedVersion.isAcceptableOrUnknown(
          data['synced_version']!,
          _syncedVersionMeta,
        ),
      );
    }
    if (data.containsKey('rejected_version')) {
      context.handle(
        _rejectedVersionMeta,
        rejectedVersion.isAcceptableOrUnknown(
          data['rejected_version']!,
          _rejectedVersionMeta,
        ),
      );
    }
    if (data.containsKey('rejected_code')) {
      context.handle(
        _rejectedCodeMeta,
        rejectedCode.isAcceptableOrUnknown(
          data['rejected_code']!,
          _rejectedCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  HealthRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthRecordRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      sourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_key'],
      )!,
      sourceRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_record_id'],
      ),
      sourceUpdatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}source_updated_at_utc'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      startAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_at_utc'],
      )!,
      startTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_time_zone'],
      )!,
      startUtcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_utc_offset_minutes'],
      )!,
      endAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_at_utc'],
      )!,
      endTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_time_zone'],
      )!,
      endUtcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_utc_offset_minutes'],
      )!,
      stepCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_count'],
      ),
      minBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_bpm'],
      ),
      avgBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_bpm'],
      ),
      maxBpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_bpm'],
      ),
      sampleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_count'],
      ),
      bpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bpm'],
      ),
      dataOrigins: $HealthRecordsTable.$converterdataOrigins.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}data_origins'],
        )!,
      ),
      deepMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deep_minutes'],
      ),
      lightMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}light_minutes'],
      ),
      remMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rem_minutes'],
      ),
      awakeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}awake_minutes'],
      ),
      stagesMissingReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stages_missing_reason'],
      ),
      activityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_type'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_version'],
      ),
      rejectedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rejected_version'],
      ),
      rejectedCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rejected_code'],
      ),
    );
  }

  @override
  $HealthRecordsTable createAlias(String alias) {
    return $HealthRecordsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterdataOrigins =
      const StringListConverter();
}

class HealthRecordRow extends DataClass implements Insertable<HealthRecordRow> {
  /// The upload's idempotency key: `hc:<kind>:<bucket start>` for buckets,
  /// `hc:<kind>:<record ID>` for records.
  final String key;

  /// `steps`, `heart_rate`, `resting_heart_rate`, `sleep_session` or
  /// `exercise_session`.
  final String kind;

  /// `health_connect:aggregate` for buckets, otherwise
  /// `health_connect:<package of the app that wrote it>`.
  final String sourceKey;

  /// Health Connect record ID; `null` for buckets. Never shown or logged.
  final String? sourceRecordId;

  /// When the source last changed the record, or when a bucket was
  /// aggregated; orders versions on the server.
  final DateTime sourceUpdatedAtUtc;

  /// Deleted in Health Connect; kept until the server has the deletion.
  final bool deleted;

  /// Start of the bucket or session, or the time of a resting heart rate.
  final DateTime startAtUtc;
  final String startTimeZone;
  final int startUtcOffsetMinutes;

  /// End of the bucket or session; equal to the start for resting heart
  /// rate.
  final DateTime endAtUtc;
  final String endTimeZone;
  final int endUtcOffsetMinutes;

  /// Steps in the hour (0 is a measured value).
  final int? stepCount;

  /// Heart rate in the 5 minutes, pooled over every app.
  final double? minBpm;
  final double? avgBpm;
  final double? maxBpm;
  final int? sampleCount;

  /// Resting heart rate.
  final double? bpm;

  /// Packages that contributed to a bucket, as a JSON array.
  final List<String> dataOrigins;

  /// Sleep stages in whole minutes; `null` when the stage was not recorded.
  final int? deepMinutes;
  final int? lightMinutes;
  final int? remMinutes;
  final int? awakeMinutes;

  /// Set when a sleep session has no detailed stages (`source_unavailable`).
  final String? stagesMissingReason;

  /// Exercise type mapped to FlowWave's activity types.
  final String? activityType;

  /// 1 when imported, plus one for each change.
  final int version;

  /// The highest version the server confirmed; `null` until the first.
  final int? syncedVersion;

  /// The version the server refused for good and its stable error code;
  /// not uploaded again until the record changes.
  final int? rejectedVersion;
  final String? rejectedCode;
  const HealthRecordRow({
    required this.key,
    required this.kind,
    required this.sourceKey,
    this.sourceRecordId,
    required this.sourceUpdatedAtUtc,
    required this.deleted,
    required this.startAtUtc,
    required this.startTimeZone,
    required this.startUtcOffsetMinutes,
    required this.endAtUtc,
    required this.endTimeZone,
    required this.endUtcOffsetMinutes,
    this.stepCount,
    this.minBpm,
    this.avgBpm,
    this.maxBpm,
    this.sampleCount,
    this.bpm,
    required this.dataOrigins,
    this.deepMinutes,
    this.lightMinutes,
    this.remMinutes,
    this.awakeMinutes,
    this.stagesMissingReason,
    this.activityType,
    required this.version,
    this.syncedVersion,
    this.rejectedVersion,
    this.rejectedCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['kind'] = Variable<String>(kind);
    map['source_key'] = Variable<String>(sourceKey);
    if (!nullToAbsent || sourceRecordId != null) {
      map['source_record_id'] = Variable<String>(sourceRecordId);
    }
    map['source_updated_at_utc'] = Variable<DateTime>(sourceUpdatedAtUtc);
    map['deleted'] = Variable<bool>(deleted);
    map['start_at_utc'] = Variable<DateTime>(startAtUtc);
    map['start_time_zone'] = Variable<String>(startTimeZone);
    map['start_utc_offset_minutes'] = Variable<int>(startUtcOffsetMinutes);
    map['end_at_utc'] = Variable<DateTime>(endAtUtc);
    map['end_time_zone'] = Variable<String>(endTimeZone);
    map['end_utc_offset_minutes'] = Variable<int>(endUtcOffsetMinutes);
    if (!nullToAbsent || stepCount != null) {
      map['step_count'] = Variable<int>(stepCount);
    }
    if (!nullToAbsent || minBpm != null) {
      map['min_bpm'] = Variable<double>(minBpm);
    }
    if (!nullToAbsent || avgBpm != null) {
      map['avg_bpm'] = Variable<double>(avgBpm);
    }
    if (!nullToAbsent || maxBpm != null) {
      map['max_bpm'] = Variable<double>(maxBpm);
    }
    if (!nullToAbsent || sampleCount != null) {
      map['sample_count'] = Variable<int>(sampleCount);
    }
    if (!nullToAbsent || bpm != null) {
      map['bpm'] = Variable<double>(bpm);
    }
    {
      map['data_origins'] = Variable<String>(
        $HealthRecordsTable.$converterdataOrigins.toSql(dataOrigins),
      );
    }
    if (!nullToAbsent || deepMinutes != null) {
      map['deep_minutes'] = Variable<int>(deepMinutes);
    }
    if (!nullToAbsent || lightMinutes != null) {
      map['light_minutes'] = Variable<int>(lightMinutes);
    }
    if (!nullToAbsent || remMinutes != null) {
      map['rem_minutes'] = Variable<int>(remMinutes);
    }
    if (!nullToAbsent || awakeMinutes != null) {
      map['awake_minutes'] = Variable<int>(awakeMinutes);
    }
    if (!nullToAbsent || stagesMissingReason != null) {
      map['stages_missing_reason'] = Variable<String>(stagesMissingReason);
    }
    if (!nullToAbsent || activityType != null) {
      map['activity_type'] = Variable<String>(activityType);
    }
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || syncedVersion != null) {
      map['synced_version'] = Variable<int>(syncedVersion);
    }
    if (!nullToAbsent || rejectedVersion != null) {
      map['rejected_version'] = Variable<int>(rejectedVersion);
    }
    if (!nullToAbsent || rejectedCode != null) {
      map['rejected_code'] = Variable<String>(rejectedCode);
    }
    return map;
  }

  HealthRecordsCompanion toCompanion(bool nullToAbsent) {
    return HealthRecordsCompanion(
      key: Value(key),
      kind: Value(kind),
      sourceKey: Value(sourceKey),
      sourceRecordId: sourceRecordId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRecordId),
      sourceUpdatedAtUtc: Value(sourceUpdatedAtUtc),
      deleted: Value(deleted),
      startAtUtc: Value(startAtUtc),
      startTimeZone: Value(startTimeZone),
      startUtcOffsetMinutes: Value(startUtcOffsetMinutes),
      endAtUtc: Value(endAtUtc),
      endTimeZone: Value(endTimeZone),
      endUtcOffsetMinutes: Value(endUtcOffsetMinutes),
      stepCount: stepCount == null && nullToAbsent
          ? const Value.absent()
          : Value(stepCount),
      minBpm: minBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(minBpm),
      avgBpm: avgBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(avgBpm),
      maxBpm: maxBpm == null && nullToAbsent
          ? const Value.absent()
          : Value(maxBpm),
      sampleCount: sampleCount == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleCount),
      bpm: bpm == null && nullToAbsent ? const Value.absent() : Value(bpm),
      dataOrigins: Value(dataOrigins),
      deepMinutes: deepMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(deepMinutes),
      lightMinutes: lightMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(lightMinutes),
      remMinutes: remMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(remMinutes),
      awakeMinutes: awakeMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(awakeMinutes),
      stagesMissingReason: stagesMissingReason == null && nullToAbsent
          ? const Value.absent()
          : Value(stagesMissingReason),
      activityType: activityType == null && nullToAbsent
          ? const Value.absent()
          : Value(activityType),
      version: Value(version),
      syncedVersion: syncedVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedVersion),
      rejectedVersion: rejectedVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectedVersion),
      rejectedCode: rejectedCode == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectedCode),
    );
  }

  factory HealthRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthRecordRow(
      key: serializer.fromJson<String>(json['key']),
      kind: serializer.fromJson<String>(json['kind']),
      sourceKey: serializer.fromJson<String>(json['sourceKey']),
      sourceRecordId: serializer.fromJson<String?>(json['sourceRecordId']),
      sourceUpdatedAtUtc: serializer.fromJson<DateTime>(
        json['sourceUpdatedAtUtc'],
      ),
      deleted: serializer.fromJson<bool>(json['deleted']),
      startAtUtc: serializer.fromJson<DateTime>(json['startAtUtc']),
      startTimeZone: serializer.fromJson<String>(json['startTimeZone']),
      startUtcOffsetMinutes: serializer.fromJson<int>(
        json['startUtcOffsetMinutes'],
      ),
      endAtUtc: serializer.fromJson<DateTime>(json['endAtUtc']),
      endTimeZone: serializer.fromJson<String>(json['endTimeZone']),
      endUtcOffsetMinutes: serializer.fromJson<int>(
        json['endUtcOffsetMinutes'],
      ),
      stepCount: serializer.fromJson<int?>(json['stepCount']),
      minBpm: serializer.fromJson<double?>(json['minBpm']),
      avgBpm: serializer.fromJson<double?>(json['avgBpm']),
      maxBpm: serializer.fromJson<double?>(json['maxBpm']),
      sampleCount: serializer.fromJson<int?>(json['sampleCount']),
      bpm: serializer.fromJson<double?>(json['bpm']),
      dataOrigins: serializer.fromJson<List<String>>(json['dataOrigins']),
      deepMinutes: serializer.fromJson<int?>(json['deepMinutes']),
      lightMinutes: serializer.fromJson<int?>(json['lightMinutes']),
      remMinutes: serializer.fromJson<int?>(json['remMinutes']),
      awakeMinutes: serializer.fromJson<int?>(json['awakeMinutes']),
      stagesMissingReason: serializer.fromJson<String?>(
        json['stagesMissingReason'],
      ),
      activityType: serializer.fromJson<String?>(json['activityType']),
      version: serializer.fromJson<int>(json['version']),
      syncedVersion: serializer.fromJson<int?>(json['syncedVersion']),
      rejectedVersion: serializer.fromJson<int?>(json['rejectedVersion']),
      rejectedCode: serializer.fromJson<String?>(json['rejectedCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'kind': serializer.toJson<String>(kind),
      'sourceKey': serializer.toJson<String>(sourceKey),
      'sourceRecordId': serializer.toJson<String?>(sourceRecordId),
      'sourceUpdatedAtUtc': serializer.toJson<DateTime>(sourceUpdatedAtUtc),
      'deleted': serializer.toJson<bool>(deleted),
      'startAtUtc': serializer.toJson<DateTime>(startAtUtc),
      'startTimeZone': serializer.toJson<String>(startTimeZone),
      'startUtcOffsetMinutes': serializer.toJson<int>(startUtcOffsetMinutes),
      'endAtUtc': serializer.toJson<DateTime>(endAtUtc),
      'endTimeZone': serializer.toJson<String>(endTimeZone),
      'endUtcOffsetMinutes': serializer.toJson<int>(endUtcOffsetMinutes),
      'stepCount': serializer.toJson<int?>(stepCount),
      'minBpm': serializer.toJson<double?>(minBpm),
      'avgBpm': serializer.toJson<double?>(avgBpm),
      'maxBpm': serializer.toJson<double?>(maxBpm),
      'sampleCount': serializer.toJson<int?>(sampleCount),
      'bpm': serializer.toJson<double?>(bpm),
      'dataOrigins': serializer.toJson<List<String>>(dataOrigins),
      'deepMinutes': serializer.toJson<int?>(deepMinutes),
      'lightMinutes': serializer.toJson<int?>(lightMinutes),
      'remMinutes': serializer.toJson<int?>(remMinutes),
      'awakeMinutes': serializer.toJson<int?>(awakeMinutes),
      'stagesMissingReason': serializer.toJson<String?>(stagesMissingReason),
      'activityType': serializer.toJson<String?>(activityType),
      'version': serializer.toJson<int>(version),
      'syncedVersion': serializer.toJson<int?>(syncedVersion),
      'rejectedVersion': serializer.toJson<int?>(rejectedVersion),
      'rejectedCode': serializer.toJson<String?>(rejectedCode),
    };
  }

  HealthRecordRow copyWith({
    String? key,
    String? kind,
    String? sourceKey,
    Value<String?> sourceRecordId = const Value.absent(),
    DateTime? sourceUpdatedAtUtc,
    bool? deleted,
    DateTime? startAtUtc,
    String? startTimeZone,
    int? startUtcOffsetMinutes,
    DateTime? endAtUtc,
    String? endTimeZone,
    int? endUtcOffsetMinutes,
    Value<int?> stepCount = const Value.absent(),
    Value<double?> minBpm = const Value.absent(),
    Value<double?> avgBpm = const Value.absent(),
    Value<double?> maxBpm = const Value.absent(),
    Value<int?> sampleCount = const Value.absent(),
    Value<double?> bpm = const Value.absent(),
    List<String>? dataOrigins,
    Value<int?> deepMinutes = const Value.absent(),
    Value<int?> lightMinutes = const Value.absent(),
    Value<int?> remMinutes = const Value.absent(),
    Value<int?> awakeMinutes = const Value.absent(),
    Value<String?> stagesMissingReason = const Value.absent(),
    Value<String?> activityType = const Value.absent(),
    int? version,
    Value<int?> syncedVersion = const Value.absent(),
    Value<int?> rejectedVersion = const Value.absent(),
    Value<String?> rejectedCode = const Value.absent(),
  }) => HealthRecordRow(
    key: key ?? this.key,
    kind: kind ?? this.kind,
    sourceKey: sourceKey ?? this.sourceKey,
    sourceRecordId: sourceRecordId.present
        ? sourceRecordId.value
        : this.sourceRecordId,
    sourceUpdatedAtUtc: sourceUpdatedAtUtc ?? this.sourceUpdatedAtUtc,
    deleted: deleted ?? this.deleted,
    startAtUtc: startAtUtc ?? this.startAtUtc,
    startTimeZone: startTimeZone ?? this.startTimeZone,
    startUtcOffsetMinutes: startUtcOffsetMinutes ?? this.startUtcOffsetMinutes,
    endAtUtc: endAtUtc ?? this.endAtUtc,
    endTimeZone: endTimeZone ?? this.endTimeZone,
    endUtcOffsetMinutes: endUtcOffsetMinutes ?? this.endUtcOffsetMinutes,
    stepCount: stepCount.present ? stepCount.value : this.stepCount,
    minBpm: minBpm.present ? minBpm.value : this.minBpm,
    avgBpm: avgBpm.present ? avgBpm.value : this.avgBpm,
    maxBpm: maxBpm.present ? maxBpm.value : this.maxBpm,
    sampleCount: sampleCount.present ? sampleCount.value : this.sampleCount,
    bpm: bpm.present ? bpm.value : this.bpm,
    dataOrigins: dataOrigins ?? this.dataOrigins,
    deepMinutes: deepMinutes.present ? deepMinutes.value : this.deepMinutes,
    lightMinutes: lightMinutes.present ? lightMinutes.value : this.lightMinutes,
    remMinutes: remMinutes.present ? remMinutes.value : this.remMinutes,
    awakeMinutes: awakeMinutes.present ? awakeMinutes.value : this.awakeMinutes,
    stagesMissingReason: stagesMissingReason.present
        ? stagesMissingReason.value
        : this.stagesMissingReason,
    activityType: activityType.present ? activityType.value : this.activityType,
    version: version ?? this.version,
    syncedVersion: syncedVersion.present
        ? syncedVersion.value
        : this.syncedVersion,
    rejectedVersion: rejectedVersion.present
        ? rejectedVersion.value
        : this.rejectedVersion,
    rejectedCode: rejectedCode.present ? rejectedCode.value : this.rejectedCode,
  );
  HealthRecordRow copyWithCompanion(HealthRecordsCompanion data) {
    return HealthRecordRow(
      key: data.key.present ? data.key.value : this.key,
      kind: data.kind.present ? data.kind.value : this.kind,
      sourceKey: data.sourceKey.present ? data.sourceKey.value : this.sourceKey,
      sourceRecordId: data.sourceRecordId.present
          ? data.sourceRecordId.value
          : this.sourceRecordId,
      sourceUpdatedAtUtc: data.sourceUpdatedAtUtc.present
          ? data.sourceUpdatedAtUtc.value
          : this.sourceUpdatedAtUtc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      startAtUtc: data.startAtUtc.present
          ? data.startAtUtc.value
          : this.startAtUtc,
      startTimeZone: data.startTimeZone.present
          ? data.startTimeZone.value
          : this.startTimeZone,
      startUtcOffsetMinutes: data.startUtcOffsetMinutes.present
          ? data.startUtcOffsetMinutes.value
          : this.startUtcOffsetMinutes,
      endAtUtc: data.endAtUtc.present ? data.endAtUtc.value : this.endAtUtc,
      endTimeZone: data.endTimeZone.present
          ? data.endTimeZone.value
          : this.endTimeZone,
      endUtcOffsetMinutes: data.endUtcOffsetMinutes.present
          ? data.endUtcOffsetMinutes.value
          : this.endUtcOffsetMinutes,
      stepCount: data.stepCount.present ? data.stepCount.value : this.stepCount,
      minBpm: data.minBpm.present ? data.minBpm.value : this.minBpm,
      avgBpm: data.avgBpm.present ? data.avgBpm.value : this.avgBpm,
      maxBpm: data.maxBpm.present ? data.maxBpm.value : this.maxBpm,
      sampleCount: data.sampleCount.present
          ? data.sampleCount.value
          : this.sampleCount,
      bpm: data.bpm.present ? data.bpm.value : this.bpm,
      dataOrigins: data.dataOrigins.present
          ? data.dataOrigins.value
          : this.dataOrigins,
      deepMinutes: data.deepMinutes.present
          ? data.deepMinutes.value
          : this.deepMinutes,
      lightMinutes: data.lightMinutes.present
          ? data.lightMinutes.value
          : this.lightMinutes,
      remMinutes: data.remMinutes.present
          ? data.remMinutes.value
          : this.remMinutes,
      awakeMinutes: data.awakeMinutes.present
          ? data.awakeMinutes.value
          : this.awakeMinutes,
      stagesMissingReason: data.stagesMissingReason.present
          ? data.stagesMissingReason.value
          : this.stagesMissingReason,
      activityType: data.activityType.present
          ? data.activityType.value
          : this.activityType,
      version: data.version.present ? data.version.value : this.version,
      syncedVersion: data.syncedVersion.present
          ? data.syncedVersion.value
          : this.syncedVersion,
      rejectedVersion: data.rejectedVersion.present
          ? data.rejectedVersion.value
          : this.rejectedVersion,
      rejectedCode: data.rejectedCode.present
          ? data.rejectedCode.value
          : this.rejectedCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthRecordRow(')
          ..write('key: $key, ')
          ..write('kind: $kind, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('sourceRecordId: $sourceRecordId, ')
          ..write('sourceUpdatedAtUtc: $sourceUpdatedAtUtc, ')
          ..write('deleted: $deleted, ')
          ..write('startAtUtc: $startAtUtc, ')
          ..write('startTimeZone: $startTimeZone, ')
          ..write('startUtcOffsetMinutes: $startUtcOffsetMinutes, ')
          ..write('endAtUtc: $endAtUtc, ')
          ..write('endTimeZone: $endTimeZone, ')
          ..write('endUtcOffsetMinutes: $endUtcOffsetMinutes, ')
          ..write('stepCount: $stepCount, ')
          ..write('minBpm: $minBpm, ')
          ..write('avgBpm: $avgBpm, ')
          ..write('maxBpm: $maxBpm, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('bpm: $bpm, ')
          ..write('dataOrigins: $dataOrigins, ')
          ..write('deepMinutes: $deepMinutes, ')
          ..write('lightMinutes: $lightMinutes, ')
          ..write('remMinutes: $remMinutes, ')
          ..write('awakeMinutes: $awakeMinutes, ')
          ..write('stagesMissingReason: $stagesMissingReason, ')
          ..write('activityType: $activityType, ')
          ..write('version: $version, ')
          ..write('syncedVersion: $syncedVersion, ')
          ..write('rejectedVersion: $rejectedVersion, ')
          ..write('rejectedCode: $rejectedCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    key,
    kind,
    sourceKey,
    sourceRecordId,
    sourceUpdatedAtUtc,
    deleted,
    startAtUtc,
    startTimeZone,
    startUtcOffsetMinutes,
    endAtUtc,
    endTimeZone,
    endUtcOffsetMinutes,
    stepCount,
    minBpm,
    avgBpm,
    maxBpm,
    sampleCount,
    bpm,
    dataOrigins,
    deepMinutes,
    lightMinutes,
    remMinutes,
    awakeMinutes,
    stagesMissingReason,
    activityType,
    version,
    syncedVersion,
    rejectedVersion,
    rejectedCode,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthRecordRow &&
          other.key == this.key &&
          other.kind == this.kind &&
          other.sourceKey == this.sourceKey &&
          other.sourceRecordId == this.sourceRecordId &&
          other.sourceUpdatedAtUtc == this.sourceUpdatedAtUtc &&
          other.deleted == this.deleted &&
          other.startAtUtc == this.startAtUtc &&
          other.startTimeZone == this.startTimeZone &&
          other.startUtcOffsetMinutes == this.startUtcOffsetMinutes &&
          other.endAtUtc == this.endAtUtc &&
          other.endTimeZone == this.endTimeZone &&
          other.endUtcOffsetMinutes == this.endUtcOffsetMinutes &&
          other.stepCount == this.stepCount &&
          other.minBpm == this.minBpm &&
          other.avgBpm == this.avgBpm &&
          other.maxBpm == this.maxBpm &&
          other.sampleCount == this.sampleCount &&
          other.bpm == this.bpm &&
          other.dataOrigins == this.dataOrigins &&
          other.deepMinutes == this.deepMinutes &&
          other.lightMinutes == this.lightMinutes &&
          other.remMinutes == this.remMinutes &&
          other.awakeMinutes == this.awakeMinutes &&
          other.stagesMissingReason == this.stagesMissingReason &&
          other.activityType == this.activityType &&
          other.version == this.version &&
          other.syncedVersion == this.syncedVersion &&
          other.rejectedVersion == this.rejectedVersion &&
          other.rejectedCode == this.rejectedCode);
}

class HealthRecordsCompanion extends UpdateCompanion<HealthRecordRow> {
  final Value<String> key;
  final Value<String> kind;
  final Value<String> sourceKey;
  final Value<String?> sourceRecordId;
  final Value<DateTime> sourceUpdatedAtUtc;
  final Value<bool> deleted;
  final Value<DateTime> startAtUtc;
  final Value<String> startTimeZone;
  final Value<int> startUtcOffsetMinutes;
  final Value<DateTime> endAtUtc;
  final Value<String> endTimeZone;
  final Value<int> endUtcOffsetMinutes;
  final Value<int?> stepCount;
  final Value<double?> minBpm;
  final Value<double?> avgBpm;
  final Value<double?> maxBpm;
  final Value<int?> sampleCount;
  final Value<double?> bpm;
  final Value<List<String>> dataOrigins;
  final Value<int?> deepMinutes;
  final Value<int?> lightMinutes;
  final Value<int?> remMinutes;
  final Value<int?> awakeMinutes;
  final Value<String?> stagesMissingReason;
  final Value<String?> activityType;
  final Value<int> version;
  final Value<int?> syncedVersion;
  final Value<int?> rejectedVersion;
  final Value<String?> rejectedCode;
  final Value<int> rowid;
  const HealthRecordsCompanion({
    this.key = const Value.absent(),
    this.kind = const Value.absent(),
    this.sourceKey = const Value.absent(),
    this.sourceRecordId = const Value.absent(),
    this.sourceUpdatedAtUtc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.startAtUtc = const Value.absent(),
    this.startTimeZone = const Value.absent(),
    this.startUtcOffsetMinutes = const Value.absent(),
    this.endAtUtc = const Value.absent(),
    this.endTimeZone = const Value.absent(),
    this.endUtcOffsetMinutes = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.minBpm = const Value.absent(),
    this.avgBpm = const Value.absent(),
    this.maxBpm = const Value.absent(),
    this.sampleCount = const Value.absent(),
    this.bpm = const Value.absent(),
    this.dataOrigins = const Value.absent(),
    this.deepMinutes = const Value.absent(),
    this.lightMinutes = const Value.absent(),
    this.remMinutes = const Value.absent(),
    this.awakeMinutes = const Value.absent(),
    this.stagesMissingReason = const Value.absent(),
    this.activityType = const Value.absent(),
    this.version = const Value.absent(),
    this.syncedVersion = const Value.absent(),
    this.rejectedVersion = const Value.absent(),
    this.rejectedCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthRecordsCompanion.insert({
    required String key,
    required String kind,
    required String sourceKey,
    this.sourceRecordId = const Value.absent(),
    required DateTime sourceUpdatedAtUtc,
    this.deleted = const Value.absent(),
    required DateTime startAtUtc,
    required String startTimeZone,
    required int startUtcOffsetMinutes,
    required DateTime endAtUtc,
    required String endTimeZone,
    required int endUtcOffsetMinutes,
    this.stepCount = const Value.absent(),
    this.minBpm = const Value.absent(),
    this.avgBpm = const Value.absent(),
    this.maxBpm = const Value.absent(),
    this.sampleCount = const Value.absent(),
    this.bpm = const Value.absent(),
    this.dataOrigins = const Value.absent(),
    this.deepMinutes = const Value.absent(),
    this.lightMinutes = const Value.absent(),
    this.remMinutes = const Value.absent(),
    this.awakeMinutes = const Value.absent(),
    this.stagesMissingReason = const Value.absent(),
    this.activityType = const Value.absent(),
    required int version,
    this.syncedVersion = const Value.absent(),
    this.rejectedVersion = const Value.absent(),
    this.rejectedCode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       kind = Value(kind),
       sourceKey = Value(sourceKey),
       sourceUpdatedAtUtc = Value(sourceUpdatedAtUtc),
       startAtUtc = Value(startAtUtc),
       startTimeZone = Value(startTimeZone),
       startUtcOffsetMinutes = Value(startUtcOffsetMinutes),
       endAtUtc = Value(endAtUtc),
       endTimeZone = Value(endTimeZone),
       endUtcOffsetMinutes = Value(endUtcOffsetMinutes),
       version = Value(version);
  static Insertable<HealthRecordRow> custom({
    Expression<String>? key,
    Expression<String>? kind,
    Expression<String>? sourceKey,
    Expression<String>? sourceRecordId,
    Expression<DateTime>? sourceUpdatedAtUtc,
    Expression<bool>? deleted,
    Expression<DateTime>? startAtUtc,
    Expression<String>? startTimeZone,
    Expression<int>? startUtcOffsetMinutes,
    Expression<DateTime>? endAtUtc,
    Expression<String>? endTimeZone,
    Expression<int>? endUtcOffsetMinutes,
    Expression<int>? stepCount,
    Expression<double>? minBpm,
    Expression<double>? avgBpm,
    Expression<double>? maxBpm,
    Expression<int>? sampleCount,
    Expression<double>? bpm,
    Expression<String>? dataOrigins,
    Expression<int>? deepMinutes,
    Expression<int>? lightMinutes,
    Expression<int>? remMinutes,
    Expression<int>? awakeMinutes,
    Expression<String>? stagesMissingReason,
    Expression<String>? activityType,
    Expression<int>? version,
    Expression<int>? syncedVersion,
    Expression<int>? rejectedVersion,
    Expression<String>? rejectedCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (kind != null) 'kind': kind,
      if (sourceKey != null) 'source_key': sourceKey,
      if (sourceRecordId != null) 'source_record_id': sourceRecordId,
      if (sourceUpdatedAtUtc != null)
        'source_updated_at_utc': sourceUpdatedAtUtc,
      if (deleted != null) 'deleted': deleted,
      if (startAtUtc != null) 'start_at_utc': startAtUtc,
      if (startTimeZone != null) 'start_time_zone': startTimeZone,
      if (startUtcOffsetMinutes != null)
        'start_utc_offset_minutes': startUtcOffsetMinutes,
      if (endAtUtc != null) 'end_at_utc': endAtUtc,
      if (endTimeZone != null) 'end_time_zone': endTimeZone,
      if (endUtcOffsetMinutes != null)
        'end_utc_offset_minutes': endUtcOffsetMinutes,
      if (stepCount != null) 'step_count': stepCount,
      if (minBpm != null) 'min_bpm': minBpm,
      if (avgBpm != null) 'avg_bpm': avgBpm,
      if (maxBpm != null) 'max_bpm': maxBpm,
      if (sampleCount != null) 'sample_count': sampleCount,
      if (bpm != null) 'bpm': bpm,
      if (dataOrigins != null) 'data_origins': dataOrigins,
      if (deepMinutes != null) 'deep_minutes': deepMinutes,
      if (lightMinutes != null) 'light_minutes': lightMinutes,
      if (remMinutes != null) 'rem_minutes': remMinutes,
      if (awakeMinutes != null) 'awake_minutes': awakeMinutes,
      if (stagesMissingReason != null)
        'stages_missing_reason': stagesMissingReason,
      if (activityType != null) 'activity_type': activityType,
      if (version != null) 'version': version,
      if (syncedVersion != null) 'synced_version': syncedVersion,
      if (rejectedVersion != null) 'rejected_version': rejectedVersion,
      if (rejectedCode != null) 'rejected_code': rejectedCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthRecordsCompanion copyWith({
    Value<String>? key,
    Value<String>? kind,
    Value<String>? sourceKey,
    Value<String?>? sourceRecordId,
    Value<DateTime>? sourceUpdatedAtUtc,
    Value<bool>? deleted,
    Value<DateTime>? startAtUtc,
    Value<String>? startTimeZone,
    Value<int>? startUtcOffsetMinutes,
    Value<DateTime>? endAtUtc,
    Value<String>? endTimeZone,
    Value<int>? endUtcOffsetMinutes,
    Value<int?>? stepCount,
    Value<double?>? minBpm,
    Value<double?>? avgBpm,
    Value<double?>? maxBpm,
    Value<int?>? sampleCount,
    Value<double?>? bpm,
    Value<List<String>>? dataOrigins,
    Value<int?>? deepMinutes,
    Value<int?>? lightMinutes,
    Value<int?>? remMinutes,
    Value<int?>? awakeMinutes,
    Value<String?>? stagesMissingReason,
    Value<String?>? activityType,
    Value<int>? version,
    Value<int?>? syncedVersion,
    Value<int?>? rejectedVersion,
    Value<String?>? rejectedCode,
    Value<int>? rowid,
  }) {
    return HealthRecordsCompanion(
      key: key ?? this.key,
      kind: kind ?? this.kind,
      sourceKey: sourceKey ?? this.sourceKey,
      sourceRecordId: sourceRecordId ?? this.sourceRecordId,
      sourceUpdatedAtUtc: sourceUpdatedAtUtc ?? this.sourceUpdatedAtUtc,
      deleted: deleted ?? this.deleted,
      startAtUtc: startAtUtc ?? this.startAtUtc,
      startTimeZone: startTimeZone ?? this.startTimeZone,
      startUtcOffsetMinutes:
          startUtcOffsetMinutes ?? this.startUtcOffsetMinutes,
      endAtUtc: endAtUtc ?? this.endAtUtc,
      endTimeZone: endTimeZone ?? this.endTimeZone,
      endUtcOffsetMinutes: endUtcOffsetMinutes ?? this.endUtcOffsetMinutes,
      stepCount: stepCount ?? this.stepCount,
      minBpm: minBpm ?? this.minBpm,
      avgBpm: avgBpm ?? this.avgBpm,
      maxBpm: maxBpm ?? this.maxBpm,
      sampleCount: sampleCount ?? this.sampleCount,
      bpm: bpm ?? this.bpm,
      dataOrigins: dataOrigins ?? this.dataOrigins,
      deepMinutes: deepMinutes ?? this.deepMinutes,
      lightMinutes: lightMinutes ?? this.lightMinutes,
      remMinutes: remMinutes ?? this.remMinutes,
      awakeMinutes: awakeMinutes ?? this.awakeMinutes,
      stagesMissingReason: stagesMissingReason ?? this.stagesMissingReason,
      activityType: activityType ?? this.activityType,
      version: version ?? this.version,
      syncedVersion: syncedVersion ?? this.syncedVersion,
      rejectedVersion: rejectedVersion ?? this.rejectedVersion,
      rejectedCode: rejectedCode ?? this.rejectedCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    if (sourceRecordId.present) {
      map['source_record_id'] = Variable<String>(sourceRecordId.value);
    }
    if (sourceUpdatedAtUtc.present) {
      map['source_updated_at_utc'] = Variable<DateTime>(
        sourceUpdatedAtUtc.value,
      );
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (startAtUtc.present) {
      map['start_at_utc'] = Variable<DateTime>(startAtUtc.value);
    }
    if (startTimeZone.present) {
      map['start_time_zone'] = Variable<String>(startTimeZone.value);
    }
    if (startUtcOffsetMinutes.present) {
      map['start_utc_offset_minutes'] = Variable<int>(
        startUtcOffsetMinutes.value,
      );
    }
    if (endAtUtc.present) {
      map['end_at_utc'] = Variable<DateTime>(endAtUtc.value);
    }
    if (endTimeZone.present) {
      map['end_time_zone'] = Variable<String>(endTimeZone.value);
    }
    if (endUtcOffsetMinutes.present) {
      map['end_utc_offset_minutes'] = Variable<int>(endUtcOffsetMinutes.value);
    }
    if (stepCount.present) {
      map['step_count'] = Variable<int>(stepCount.value);
    }
    if (minBpm.present) {
      map['min_bpm'] = Variable<double>(minBpm.value);
    }
    if (avgBpm.present) {
      map['avg_bpm'] = Variable<double>(avgBpm.value);
    }
    if (maxBpm.present) {
      map['max_bpm'] = Variable<double>(maxBpm.value);
    }
    if (sampleCount.present) {
      map['sample_count'] = Variable<int>(sampleCount.value);
    }
    if (bpm.present) {
      map['bpm'] = Variable<double>(bpm.value);
    }
    if (dataOrigins.present) {
      map['data_origins'] = Variable<String>(
        $HealthRecordsTable.$converterdataOrigins.toSql(dataOrigins.value),
      );
    }
    if (deepMinutes.present) {
      map['deep_minutes'] = Variable<int>(deepMinutes.value);
    }
    if (lightMinutes.present) {
      map['light_minutes'] = Variable<int>(lightMinutes.value);
    }
    if (remMinutes.present) {
      map['rem_minutes'] = Variable<int>(remMinutes.value);
    }
    if (awakeMinutes.present) {
      map['awake_minutes'] = Variable<int>(awakeMinutes.value);
    }
    if (stagesMissingReason.present) {
      map['stages_missing_reason'] = Variable<String>(
        stagesMissingReason.value,
      );
    }
    if (activityType.present) {
      map['activity_type'] = Variable<String>(activityType.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncedVersion.present) {
      map['synced_version'] = Variable<int>(syncedVersion.value);
    }
    if (rejectedVersion.present) {
      map['rejected_version'] = Variable<int>(rejectedVersion.value);
    }
    if (rejectedCode.present) {
      map['rejected_code'] = Variable<String>(rejectedCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthRecordsCompanion(')
          ..write('key: $key, ')
          ..write('kind: $kind, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('sourceRecordId: $sourceRecordId, ')
          ..write('sourceUpdatedAtUtc: $sourceUpdatedAtUtc, ')
          ..write('deleted: $deleted, ')
          ..write('startAtUtc: $startAtUtc, ')
          ..write('startTimeZone: $startTimeZone, ')
          ..write('startUtcOffsetMinutes: $startUtcOffsetMinutes, ')
          ..write('endAtUtc: $endAtUtc, ')
          ..write('endTimeZone: $endTimeZone, ')
          ..write('endUtcOffsetMinutes: $endUtcOffsetMinutes, ')
          ..write('stepCount: $stepCount, ')
          ..write('minBpm: $minBpm, ')
          ..write('avgBpm: $avgBpm, ')
          ..write('maxBpm: $maxBpm, ')
          ..write('sampleCount: $sampleCount, ')
          ..write('bpm: $bpm, ')
          ..write('dataOrigins: $dataOrigins, ')
          ..write('deepMinutes: $deepMinutes, ')
          ..write('lightMinutes: $lightMinutes, ')
          ..write('remMinutes: $remMinutes, ')
          ..write('awakeMinutes: $awakeMinutes, ')
          ..write('stagesMissingReason: $stagesMissingReason, ')
          ..write('activityType: $activityType, ')
          ..write('version: $version, ')
          ..write('syncedVersion: $syncedVersion, ')
          ..write('rejectedVersion: $rejectedVersion, ')
          ..write('rejectedCode: $rejectedCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthSyncStatesTable extends HealthSyncStates
    with TableInfo<$HealthSyncStatesTable, HealthSyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthSyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _metricMeta = const VerificationMeta('metric');
  @override
  late final GeneratedColumn<String> metric = GeneratedColumn<String>(
    'metric',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changesTokenMeta = const VerificationMeta(
    'changesToken',
  );
  @override
  late final GeneratedColumn<String> changesToken = GeneratedColumn<String>(
    'changes_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oldestImportedAtUtcMeta =
      const VerificationMeta('oldestImportedAtUtc');
  @override
  late final GeneratedColumn<DateTime> oldestImportedAtUtc =
      GeneratedColumn<DateTime>(
        'oldest_imported_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastAttemptAtUtcMeta = const VerificationMeta(
    'lastAttemptAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAtUtc =
      GeneratedColumn<DateTime>(
        'last_attempt_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSuccessAtUtcMeta = const VerificationMeta(
    'lastSuccessAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastSuccessAtUtc =
      GeneratedColumn<DateTime>(
        'last_success_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skippedCountMeta = const VerificationMeta(
    'skippedCount',
  );
  @override
  late final GeneratedColumn<int> skippedCount = GeneratedColumn<int>(
    'skipped_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    metric,
    changesToken,
    oldestImportedAtUtc,
    lastAttemptAtUtc,
    lastSuccessAtUtc,
    lastErrorCode,
    skippedCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthSyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('metric')) {
      context.handle(
        _metricMeta,
        metric.isAcceptableOrUnknown(data['metric']!, _metricMeta),
      );
    } else if (isInserting) {
      context.missing(_metricMeta);
    }
    if (data.containsKey('changes_token')) {
      context.handle(
        _changesTokenMeta,
        changesToken.isAcceptableOrUnknown(
          data['changes_token']!,
          _changesTokenMeta,
        ),
      );
    }
    if (data.containsKey('oldest_imported_at_utc')) {
      context.handle(
        _oldestImportedAtUtcMeta,
        oldestImportedAtUtc.isAcceptableOrUnknown(
          data['oldest_imported_at_utc']!,
          _oldestImportedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_attempt_at_utc')) {
      context.handle(
        _lastAttemptAtUtcMeta,
        lastAttemptAtUtc.isAcceptableOrUnknown(
          data['last_attempt_at_utc']!,
          _lastAttemptAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_success_at_utc')) {
      context.handle(
        _lastSuccessAtUtcMeta,
        lastSuccessAtUtc.isAcceptableOrUnknown(
          data['last_success_at_utc']!,
          _lastSuccessAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('skipped_count')) {
      context.handle(
        _skippedCountMeta,
        skippedCount.isAcceptableOrUnknown(
          data['skipped_count']!,
          _skippedCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {metric};
  @override
  HealthSyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthSyncStateRow(
      metric: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric'],
      )!,
      changesToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changes_token'],
      ),
      oldestImportedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}oldest_imported_at_utc'],
      ),
      lastAttemptAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at_utc'],
      ),
      lastSuccessAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_success_at_utc'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      skippedCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skipped_count'],
      )!,
    );
  }

  @override
  $HealthSyncStatesTable createAlias(String alias) {
    return $HealthSyncStatesTable(attachedDatabase, alias);
  }
}

class HealthSyncStateRow extends DataClass
    implements Insertable<HealthSyncStateRow> {
  /// `steps`, `heart_rate`, `resting_heart_rate`, `sleep` or `exercise`.
  final String metric;

  /// Health Connect changes token; never shown or logged.
  final String? changesToken;

  /// The earliest time read so far.
  final DateTime? oldestImportedAtUtc;
  final DateTime? lastAttemptAtUtc;
  final DateTime? lastSuccessAtUtc;

  /// Stable code of the last failure; `null` after a success.
  final String? lastErrorCode;

  /// Values outside the allowed ranges skipped by the last import.
  final int skippedCount;
  const HealthSyncStateRow({
    required this.metric,
    this.changesToken,
    this.oldestImportedAtUtc,
    this.lastAttemptAtUtc,
    this.lastSuccessAtUtc,
    this.lastErrorCode,
    required this.skippedCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['metric'] = Variable<String>(metric);
    if (!nullToAbsent || changesToken != null) {
      map['changes_token'] = Variable<String>(changesToken);
    }
    if (!nullToAbsent || oldestImportedAtUtc != null) {
      map['oldest_imported_at_utc'] = Variable<DateTime>(oldestImportedAtUtc);
    }
    if (!nullToAbsent || lastAttemptAtUtc != null) {
      map['last_attempt_at_utc'] = Variable<DateTime>(lastAttemptAtUtc);
    }
    if (!nullToAbsent || lastSuccessAtUtc != null) {
      map['last_success_at_utc'] = Variable<DateTime>(lastSuccessAtUtc);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    map['skipped_count'] = Variable<int>(skippedCount);
    return map;
  }

  HealthSyncStatesCompanion toCompanion(bool nullToAbsent) {
    return HealthSyncStatesCompanion(
      metric: Value(metric),
      changesToken: changesToken == null && nullToAbsent
          ? const Value.absent()
          : Value(changesToken),
      oldestImportedAtUtc: oldestImportedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(oldestImportedAtUtc),
      lastAttemptAtUtc: lastAttemptAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAtUtc),
      lastSuccessAtUtc: lastSuccessAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessAtUtc),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      skippedCount: Value(skippedCount),
    );
  }

  factory HealthSyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthSyncStateRow(
      metric: serializer.fromJson<String>(json['metric']),
      changesToken: serializer.fromJson<String?>(json['changesToken']),
      oldestImportedAtUtc: serializer.fromJson<DateTime?>(
        json['oldestImportedAtUtc'],
      ),
      lastAttemptAtUtc: serializer.fromJson<DateTime?>(
        json['lastAttemptAtUtc'],
      ),
      lastSuccessAtUtc: serializer.fromJson<DateTime?>(
        json['lastSuccessAtUtc'],
      ),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      skippedCount: serializer.fromJson<int>(json['skippedCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'metric': serializer.toJson<String>(metric),
      'changesToken': serializer.toJson<String?>(changesToken),
      'oldestImportedAtUtc': serializer.toJson<DateTime?>(oldestImportedAtUtc),
      'lastAttemptAtUtc': serializer.toJson<DateTime?>(lastAttemptAtUtc),
      'lastSuccessAtUtc': serializer.toJson<DateTime?>(lastSuccessAtUtc),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'skippedCount': serializer.toJson<int>(skippedCount),
    };
  }

  HealthSyncStateRow copyWith({
    String? metric,
    Value<String?> changesToken = const Value.absent(),
    Value<DateTime?> oldestImportedAtUtc = const Value.absent(),
    Value<DateTime?> lastAttemptAtUtc = const Value.absent(),
    Value<DateTime?> lastSuccessAtUtc = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    int? skippedCount,
  }) => HealthSyncStateRow(
    metric: metric ?? this.metric,
    changesToken: changesToken.present ? changesToken.value : this.changesToken,
    oldestImportedAtUtc: oldestImportedAtUtc.present
        ? oldestImportedAtUtc.value
        : this.oldestImportedAtUtc,
    lastAttemptAtUtc: lastAttemptAtUtc.present
        ? lastAttemptAtUtc.value
        : this.lastAttemptAtUtc,
    lastSuccessAtUtc: lastSuccessAtUtc.present
        ? lastSuccessAtUtc.value
        : this.lastSuccessAtUtc,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    skippedCount: skippedCount ?? this.skippedCount,
  );
  HealthSyncStateRow copyWithCompanion(HealthSyncStatesCompanion data) {
    return HealthSyncStateRow(
      metric: data.metric.present ? data.metric.value : this.metric,
      changesToken: data.changesToken.present
          ? data.changesToken.value
          : this.changesToken,
      oldestImportedAtUtc: data.oldestImportedAtUtc.present
          ? data.oldestImportedAtUtc.value
          : this.oldestImportedAtUtc,
      lastAttemptAtUtc: data.lastAttemptAtUtc.present
          ? data.lastAttemptAtUtc.value
          : this.lastAttemptAtUtc,
      lastSuccessAtUtc: data.lastSuccessAtUtc.present
          ? data.lastSuccessAtUtc.value
          : this.lastSuccessAtUtc,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      skippedCount: data.skippedCount.present
          ? data.skippedCount.value
          : this.skippedCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthSyncStateRow(')
          ..write('metric: $metric, ')
          ..write('changesToken: $changesToken, ')
          ..write('oldestImportedAtUtc: $oldestImportedAtUtc, ')
          ..write('lastAttemptAtUtc: $lastAttemptAtUtc, ')
          ..write('lastSuccessAtUtc: $lastSuccessAtUtc, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('skippedCount: $skippedCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    metric,
    changesToken,
    oldestImportedAtUtc,
    lastAttemptAtUtc,
    lastSuccessAtUtc,
    lastErrorCode,
    skippedCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthSyncStateRow &&
          other.metric == this.metric &&
          other.changesToken == this.changesToken &&
          other.oldestImportedAtUtc == this.oldestImportedAtUtc &&
          other.lastAttemptAtUtc == this.lastAttemptAtUtc &&
          other.lastSuccessAtUtc == this.lastSuccessAtUtc &&
          other.lastErrorCode == this.lastErrorCode &&
          other.skippedCount == this.skippedCount);
}

class HealthSyncStatesCompanion extends UpdateCompanion<HealthSyncStateRow> {
  final Value<String> metric;
  final Value<String?> changesToken;
  final Value<DateTime?> oldestImportedAtUtc;
  final Value<DateTime?> lastAttemptAtUtc;
  final Value<DateTime?> lastSuccessAtUtc;
  final Value<String?> lastErrorCode;
  final Value<int> skippedCount;
  final Value<int> rowid;
  const HealthSyncStatesCompanion({
    this.metric = const Value.absent(),
    this.changesToken = const Value.absent(),
    this.oldestImportedAtUtc = const Value.absent(),
    this.lastAttemptAtUtc = const Value.absent(),
    this.lastSuccessAtUtc = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.skippedCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthSyncStatesCompanion.insert({
    required String metric,
    this.changesToken = const Value.absent(),
    this.oldestImportedAtUtc = const Value.absent(),
    this.lastAttemptAtUtc = const Value.absent(),
    this.lastSuccessAtUtc = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.skippedCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : metric = Value(metric);
  static Insertable<HealthSyncStateRow> custom({
    Expression<String>? metric,
    Expression<String>? changesToken,
    Expression<DateTime>? oldestImportedAtUtc,
    Expression<DateTime>? lastAttemptAtUtc,
    Expression<DateTime>? lastSuccessAtUtc,
    Expression<String>? lastErrorCode,
    Expression<int>? skippedCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (metric != null) 'metric': metric,
      if (changesToken != null) 'changes_token': changesToken,
      if (oldestImportedAtUtc != null)
        'oldest_imported_at_utc': oldestImportedAtUtc,
      if (lastAttemptAtUtc != null) 'last_attempt_at_utc': lastAttemptAtUtc,
      if (lastSuccessAtUtc != null) 'last_success_at_utc': lastSuccessAtUtc,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (skippedCount != null) 'skipped_count': skippedCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthSyncStatesCompanion copyWith({
    Value<String>? metric,
    Value<String?>? changesToken,
    Value<DateTime?>? oldestImportedAtUtc,
    Value<DateTime?>? lastAttemptAtUtc,
    Value<DateTime?>? lastSuccessAtUtc,
    Value<String?>? lastErrorCode,
    Value<int>? skippedCount,
    Value<int>? rowid,
  }) {
    return HealthSyncStatesCompanion(
      metric: metric ?? this.metric,
      changesToken: changesToken ?? this.changesToken,
      oldestImportedAtUtc: oldestImportedAtUtc ?? this.oldestImportedAtUtc,
      lastAttemptAtUtc: lastAttemptAtUtc ?? this.lastAttemptAtUtc,
      lastSuccessAtUtc: lastSuccessAtUtc ?? this.lastSuccessAtUtc,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      skippedCount: skippedCount ?? this.skippedCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (metric.present) {
      map['metric'] = Variable<String>(metric.value);
    }
    if (changesToken.present) {
      map['changes_token'] = Variable<String>(changesToken.value);
    }
    if (oldestImportedAtUtc.present) {
      map['oldest_imported_at_utc'] = Variable<DateTime>(
        oldestImportedAtUtc.value,
      );
    }
    if (lastAttemptAtUtc.present) {
      map['last_attempt_at_utc'] = Variable<DateTime>(lastAttemptAtUtc.value);
    }
    if (lastSuccessAtUtc.present) {
      map['last_success_at_utc'] = Variable<DateTime>(lastSuccessAtUtc.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (skippedCount.present) {
      map['skipped_count'] = Variable<int>(skippedCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthSyncStatesCompanion(')
          ..write('metric: $metric, ')
          ..write('changesToken: $changesToken, ')
          ..write('oldestImportedAtUtc: $oldestImportedAtUtc, ')
          ..write('lastAttemptAtUtc: $lastAttemptAtUtc, ')
          ..write('lastSuccessAtUtc: $lastSuccessAtUtc, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('skippedCount: $skippedCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeviceUsageBucketsTable extends DeviceUsageBuckets
    with TableInfo<$DeviceUsageBucketsTable, DeviceUsageBucketRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceUsageBucketsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bucketStartUtcMeta = const VerificationMeta(
    'bucketStartUtc',
  );
  @override
  late final GeneratedColumn<DateTime> bucketStartUtc =
      GeneratedColumn<DateTime>(
        'bucket_start_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _bucketStartTimeZoneMeta =
      const VerificationMeta('bucketStartTimeZone');
  @override
  late final GeneratedColumn<String> bucketStartTimeZone =
      GeneratedColumn<String>(
        'bucket_start_time_zone',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _bucketStartUtcOffsetMinutesMeta =
      const VerificationMeta('bucketStartUtcOffsetMinutes');
  @override
  late final GeneratedColumn<int> bucketStartUtcOffsetMinutes =
      GeneratedColumn<int>(
        'bucket_start_utc_offset_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _missingReasonMeta = const VerificationMeta(
    'missingReason',
  );
  @override
  late final GeneratedColumn<String> missingReason = GeneratedColumn<String>(
    'missing_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _screenOnSecondsMeta = const VerificationMeta(
    'screenOnSeconds',
  );
  @override
  late final GeneratedColumn<int> screenOnSeconds = GeneratedColumn<int>(
    'screen_on_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unlockCountMeta = const VerificationMeta(
    'unlockCount',
  );
  @override
  late final GeneratedColumn<int> unlockCount = GeneratedColumn<int>(
    'unlock_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appSwitchCountMeta = const VerificationMeta(
    'appSwitchCount',
  );
  @override
  late final GeneratedColumn<int> appSwitchCount = GeneratedColumn<int>(
    'app_switch_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workSecondsMeta = const VerificationMeta(
    'workSeconds',
  );
  @override
  late final GeneratedColumn<int> workSeconds = GeneratedColumn<int>(
    'work_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _communicationSecondsMeta =
      const VerificationMeta('communicationSeconds');
  @override
  late final GeneratedColumn<int> communicationSeconds = GeneratedColumn<int>(
    'communication_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _socialSecondsMeta = const VerificationMeta(
    'socialSeconds',
  );
  @override
  late final GeneratedColumn<int> socialSeconds = GeneratedColumn<int>(
    'social_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _videoSecondsMeta = const VerificationMeta(
    'videoSeconds',
  );
  @override
  late final GeneratedColumn<int> videoSeconds = GeneratedColumn<int>(
    'video_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gamesSecondsMeta = const VerificationMeta(
    'gamesSeconds',
  );
  @override
  late final GeneratedColumn<int> gamesSeconds = GeneratedColumn<int>(
    'games_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _browserSecondsMeta = const VerificationMeta(
    'browserSeconds',
  );
  @override
  late final GeneratedColumn<int> browserSeconds = GeneratedColumn<int>(
    'browser_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productivitySecondsMeta =
      const VerificationMeta('productivitySeconds');
  @override
  late final GeneratedColumn<int> productivitySeconds = GeneratedColumn<int>(
    'productivity_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthSecondsMeta = const VerificationMeta(
    'healthSeconds',
  );
  @override
  late final GeneratedColumn<int> healthSeconds = GeneratedColumn<int>(
    'health_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _navigationSecondsMeta = const VerificationMeta(
    'navigationSeconds',
  );
  @override
  late final GeneratedColumn<int> navigationSeconds = GeneratedColumn<int>(
    'navigation_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _otherSecondsMeta = const VerificationMeta(
    'otherSeconds',
  );
  @override
  late final GeneratedColumn<int> otherSeconds = GeneratedColumn<int>(
    'other_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _computedAtUtcMeta = const VerificationMeta(
    'computedAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> computedAtUtc =
      GeneratedColumn<DateTime>(
        'computed_at_utc',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedVersionMeta = const VerificationMeta(
    'syncedVersion',
  );
  @override
  late final GeneratedColumn<int> syncedVersion = GeneratedColumn<int>(
    'synced_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rejectedVersionMeta = const VerificationMeta(
    'rejectedVersion',
  );
  @override
  late final GeneratedColumn<int> rejectedVersion = GeneratedColumn<int>(
    'rejected_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rejectedCodeMeta = const VerificationMeta(
    'rejectedCode',
  );
  @override
  late final GeneratedColumn<String> rejectedCode = GeneratedColumn<String>(
    'rejected_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    bucketStartUtc,
    bucketStartTimeZone,
    bucketStartUtcOffsetMinutes,
    missingReason,
    screenOnSeconds,
    unlockCount,
    appSwitchCount,
    workSeconds,
    communicationSeconds,
    socialSeconds,
    videoSeconds,
    gamesSeconds,
    browserSeconds,
    productivitySeconds,
    healthSeconds,
    navigationSeconds,
    otherSeconds,
    computedAtUtc,
    version,
    syncedVersion,
    rejectedVersion,
    rejectedCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_usage_buckets';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceUsageBucketRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bucket_start_utc')) {
      context.handle(
        _bucketStartUtcMeta,
        bucketStartUtc.isAcceptableOrUnknown(
          data['bucket_start_utc']!,
          _bucketStartUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bucketStartUtcMeta);
    }
    if (data.containsKey('bucket_start_time_zone')) {
      context.handle(
        _bucketStartTimeZoneMeta,
        bucketStartTimeZone.isAcceptableOrUnknown(
          data['bucket_start_time_zone']!,
          _bucketStartTimeZoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bucketStartTimeZoneMeta);
    }
    if (data.containsKey('bucket_start_utc_offset_minutes')) {
      context.handle(
        _bucketStartUtcOffsetMinutesMeta,
        bucketStartUtcOffsetMinutes.isAcceptableOrUnknown(
          data['bucket_start_utc_offset_minutes']!,
          _bucketStartUtcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bucketStartUtcOffsetMinutesMeta);
    }
    if (data.containsKey('missing_reason')) {
      context.handle(
        _missingReasonMeta,
        missingReason.isAcceptableOrUnknown(
          data['missing_reason']!,
          _missingReasonMeta,
        ),
      );
    }
    if (data.containsKey('screen_on_seconds')) {
      context.handle(
        _screenOnSecondsMeta,
        screenOnSeconds.isAcceptableOrUnknown(
          data['screen_on_seconds']!,
          _screenOnSecondsMeta,
        ),
      );
    }
    if (data.containsKey('unlock_count')) {
      context.handle(
        _unlockCountMeta,
        unlockCount.isAcceptableOrUnknown(
          data['unlock_count']!,
          _unlockCountMeta,
        ),
      );
    }
    if (data.containsKey('app_switch_count')) {
      context.handle(
        _appSwitchCountMeta,
        appSwitchCount.isAcceptableOrUnknown(
          data['app_switch_count']!,
          _appSwitchCountMeta,
        ),
      );
    }
    if (data.containsKey('work_seconds')) {
      context.handle(
        _workSecondsMeta,
        workSeconds.isAcceptableOrUnknown(
          data['work_seconds']!,
          _workSecondsMeta,
        ),
      );
    }
    if (data.containsKey('communication_seconds')) {
      context.handle(
        _communicationSecondsMeta,
        communicationSeconds.isAcceptableOrUnknown(
          data['communication_seconds']!,
          _communicationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('social_seconds')) {
      context.handle(
        _socialSecondsMeta,
        socialSeconds.isAcceptableOrUnknown(
          data['social_seconds']!,
          _socialSecondsMeta,
        ),
      );
    }
    if (data.containsKey('video_seconds')) {
      context.handle(
        _videoSecondsMeta,
        videoSeconds.isAcceptableOrUnknown(
          data['video_seconds']!,
          _videoSecondsMeta,
        ),
      );
    }
    if (data.containsKey('games_seconds')) {
      context.handle(
        _gamesSecondsMeta,
        gamesSeconds.isAcceptableOrUnknown(
          data['games_seconds']!,
          _gamesSecondsMeta,
        ),
      );
    }
    if (data.containsKey('browser_seconds')) {
      context.handle(
        _browserSecondsMeta,
        browserSeconds.isAcceptableOrUnknown(
          data['browser_seconds']!,
          _browserSecondsMeta,
        ),
      );
    }
    if (data.containsKey('productivity_seconds')) {
      context.handle(
        _productivitySecondsMeta,
        productivitySeconds.isAcceptableOrUnknown(
          data['productivity_seconds']!,
          _productivitySecondsMeta,
        ),
      );
    }
    if (data.containsKey('health_seconds')) {
      context.handle(
        _healthSecondsMeta,
        healthSeconds.isAcceptableOrUnknown(
          data['health_seconds']!,
          _healthSecondsMeta,
        ),
      );
    }
    if (data.containsKey('navigation_seconds')) {
      context.handle(
        _navigationSecondsMeta,
        navigationSeconds.isAcceptableOrUnknown(
          data['navigation_seconds']!,
          _navigationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('other_seconds')) {
      context.handle(
        _otherSecondsMeta,
        otherSeconds.isAcceptableOrUnknown(
          data['other_seconds']!,
          _otherSecondsMeta,
        ),
      );
    }
    if (data.containsKey('computed_at_utc')) {
      context.handle(
        _computedAtUtcMeta,
        computedAtUtc.isAcceptableOrUnknown(
          data['computed_at_utc']!,
          _computedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_computedAtUtcMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('synced_version')) {
      context.handle(
        _syncedVersionMeta,
        syncedVersion.isAcceptableOrUnknown(
          data['synced_version']!,
          _syncedVersionMeta,
        ),
      );
    }
    if (data.containsKey('rejected_version')) {
      context.handle(
        _rejectedVersionMeta,
        rejectedVersion.isAcceptableOrUnknown(
          data['rejected_version']!,
          _rejectedVersionMeta,
        ),
      );
    }
    if (data.containsKey('rejected_code')) {
      context.handle(
        _rejectedCodeMeta,
        rejectedCode.isAcceptableOrUnknown(
          data['rejected_code']!,
          _rejectedCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bucketStartUtc};
  @override
  DeviceUsageBucketRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceUsageBucketRow(
      bucketStartUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bucket_start_utc'],
      )!,
      bucketStartTimeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bucket_start_time_zone'],
      )!,
      bucketStartUtcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bucket_start_utc_offset_minutes'],
      )!,
      missingReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}missing_reason'],
      ),
      screenOnSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}screen_on_seconds'],
      ),
      unlockCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unlock_count'],
      ),
      appSwitchCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}app_switch_count'],
      ),
      workSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}work_seconds'],
      ),
      communicationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}communication_seconds'],
      ),
      socialSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}social_seconds'],
      ),
      videoSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}video_seconds'],
      ),
      gamesSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}games_seconds'],
      ),
      browserSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}browser_seconds'],
      ),
      productivitySeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}productivity_seconds'],
      ),
      healthSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}health_seconds'],
      ),
      navigationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}navigation_seconds'],
      ),
      otherSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}other_seconds'],
      ),
      computedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}computed_at_utc'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      syncedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_version'],
      ),
      rejectedVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rejected_version'],
      ),
      rejectedCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rejected_code'],
      ),
    );
  }

  @override
  $DeviceUsageBucketsTable createAlias(String alias) {
    return $DeviceUsageBucketsTable(attachedDatabase, alias);
  }
}

class DeviceUsageBucketRow extends DataClass
    implements Insertable<DeviceUsageBucketRow> {
  /// :00 or :30 UTC; one row per bucket on this phone.
  final DateTime bucketStartUtc;
  final String bucketStartTimeZone;
  final int bucketStartUtcOffsetMinutes;

  /// `no_consent` (no usage access) or `source_unavailable`; then every
  /// measurement is `null`.
  final String? missingReason;
  final int? screenOnSeconds;
  final int? unlockCount;
  final int? appSwitchCount;
  final int? workSeconds;
  final int? communicationSeconds;
  final int? socialSeconds;
  final int? videoSeconds;
  final int? gamesSeconds;
  final int? browserSeconds;
  final int? productivitySeconds;
  final int? healthSeconds;
  final int? navigationSeconds;
  final int? otherSeconds;

  /// When the phone computed the bucket; the server keeps the latest.
  final DateTime computedAtUtc;

  /// 1 when written, plus one for each change.
  final int version;

  /// The highest version the server confirmed; `null` until the first.
  final int? syncedVersion;

  /// The version the server refused for good and its stable error code.
  final int? rejectedVersion;
  final String? rejectedCode;
  const DeviceUsageBucketRow({
    required this.bucketStartUtc,
    required this.bucketStartTimeZone,
    required this.bucketStartUtcOffsetMinutes,
    this.missingReason,
    this.screenOnSeconds,
    this.unlockCount,
    this.appSwitchCount,
    this.workSeconds,
    this.communicationSeconds,
    this.socialSeconds,
    this.videoSeconds,
    this.gamesSeconds,
    this.browserSeconds,
    this.productivitySeconds,
    this.healthSeconds,
    this.navigationSeconds,
    this.otherSeconds,
    required this.computedAtUtc,
    required this.version,
    this.syncedVersion,
    this.rejectedVersion,
    this.rejectedCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bucket_start_utc'] = Variable<DateTime>(bucketStartUtc);
    map['bucket_start_time_zone'] = Variable<String>(bucketStartTimeZone);
    map['bucket_start_utc_offset_minutes'] = Variable<int>(
      bucketStartUtcOffsetMinutes,
    );
    if (!nullToAbsent || missingReason != null) {
      map['missing_reason'] = Variable<String>(missingReason);
    }
    if (!nullToAbsent || screenOnSeconds != null) {
      map['screen_on_seconds'] = Variable<int>(screenOnSeconds);
    }
    if (!nullToAbsent || unlockCount != null) {
      map['unlock_count'] = Variable<int>(unlockCount);
    }
    if (!nullToAbsent || appSwitchCount != null) {
      map['app_switch_count'] = Variable<int>(appSwitchCount);
    }
    if (!nullToAbsent || workSeconds != null) {
      map['work_seconds'] = Variable<int>(workSeconds);
    }
    if (!nullToAbsent || communicationSeconds != null) {
      map['communication_seconds'] = Variable<int>(communicationSeconds);
    }
    if (!nullToAbsent || socialSeconds != null) {
      map['social_seconds'] = Variable<int>(socialSeconds);
    }
    if (!nullToAbsent || videoSeconds != null) {
      map['video_seconds'] = Variable<int>(videoSeconds);
    }
    if (!nullToAbsent || gamesSeconds != null) {
      map['games_seconds'] = Variable<int>(gamesSeconds);
    }
    if (!nullToAbsent || browserSeconds != null) {
      map['browser_seconds'] = Variable<int>(browserSeconds);
    }
    if (!nullToAbsent || productivitySeconds != null) {
      map['productivity_seconds'] = Variable<int>(productivitySeconds);
    }
    if (!nullToAbsent || healthSeconds != null) {
      map['health_seconds'] = Variable<int>(healthSeconds);
    }
    if (!nullToAbsent || navigationSeconds != null) {
      map['navigation_seconds'] = Variable<int>(navigationSeconds);
    }
    if (!nullToAbsent || otherSeconds != null) {
      map['other_seconds'] = Variable<int>(otherSeconds);
    }
    map['computed_at_utc'] = Variable<DateTime>(computedAtUtc);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || syncedVersion != null) {
      map['synced_version'] = Variable<int>(syncedVersion);
    }
    if (!nullToAbsent || rejectedVersion != null) {
      map['rejected_version'] = Variable<int>(rejectedVersion);
    }
    if (!nullToAbsent || rejectedCode != null) {
      map['rejected_code'] = Variable<String>(rejectedCode);
    }
    return map;
  }

  DeviceUsageBucketsCompanion toCompanion(bool nullToAbsent) {
    return DeviceUsageBucketsCompanion(
      bucketStartUtc: Value(bucketStartUtc),
      bucketStartTimeZone: Value(bucketStartTimeZone),
      bucketStartUtcOffsetMinutes: Value(bucketStartUtcOffsetMinutes),
      missingReason: missingReason == null && nullToAbsent
          ? const Value.absent()
          : Value(missingReason),
      screenOnSeconds: screenOnSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(screenOnSeconds),
      unlockCount: unlockCount == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockCount),
      appSwitchCount: appSwitchCount == null && nullToAbsent
          ? const Value.absent()
          : Value(appSwitchCount),
      workSeconds: workSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(workSeconds),
      communicationSeconds: communicationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(communicationSeconds),
      socialSeconds: socialSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(socialSeconds),
      videoSeconds: videoSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(videoSeconds),
      gamesSeconds: gamesSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(gamesSeconds),
      browserSeconds: browserSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(browserSeconds),
      productivitySeconds: productivitySeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(productivitySeconds),
      healthSeconds: healthSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(healthSeconds),
      navigationSeconds: navigationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(navigationSeconds),
      otherSeconds: otherSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(otherSeconds),
      computedAtUtc: Value(computedAtUtc),
      version: Value(version),
      syncedVersion: syncedVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedVersion),
      rejectedVersion: rejectedVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectedVersion),
      rejectedCode: rejectedCode == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectedCode),
    );
  }

  factory DeviceUsageBucketRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceUsageBucketRow(
      bucketStartUtc: serializer.fromJson<DateTime>(json['bucketStartUtc']),
      bucketStartTimeZone: serializer.fromJson<String>(
        json['bucketStartTimeZone'],
      ),
      bucketStartUtcOffsetMinutes: serializer.fromJson<int>(
        json['bucketStartUtcOffsetMinutes'],
      ),
      missingReason: serializer.fromJson<String?>(json['missingReason']),
      screenOnSeconds: serializer.fromJson<int?>(json['screenOnSeconds']),
      unlockCount: serializer.fromJson<int?>(json['unlockCount']),
      appSwitchCount: serializer.fromJson<int?>(json['appSwitchCount']),
      workSeconds: serializer.fromJson<int?>(json['workSeconds']),
      communicationSeconds: serializer.fromJson<int?>(
        json['communicationSeconds'],
      ),
      socialSeconds: serializer.fromJson<int?>(json['socialSeconds']),
      videoSeconds: serializer.fromJson<int?>(json['videoSeconds']),
      gamesSeconds: serializer.fromJson<int?>(json['gamesSeconds']),
      browserSeconds: serializer.fromJson<int?>(json['browserSeconds']),
      productivitySeconds: serializer.fromJson<int?>(
        json['productivitySeconds'],
      ),
      healthSeconds: serializer.fromJson<int?>(json['healthSeconds']),
      navigationSeconds: serializer.fromJson<int?>(json['navigationSeconds']),
      otherSeconds: serializer.fromJson<int?>(json['otherSeconds']),
      computedAtUtc: serializer.fromJson<DateTime>(json['computedAtUtc']),
      version: serializer.fromJson<int>(json['version']),
      syncedVersion: serializer.fromJson<int?>(json['syncedVersion']),
      rejectedVersion: serializer.fromJson<int?>(json['rejectedVersion']),
      rejectedCode: serializer.fromJson<String?>(json['rejectedCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bucketStartUtc': serializer.toJson<DateTime>(bucketStartUtc),
      'bucketStartTimeZone': serializer.toJson<String>(bucketStartTimeZone),
      'bucketStartUtcOffsetMinutes': serializer.toJson<int>(
        bucketStartUtcOffsetMinutes,
      ),
      'missingReason': serializer.toJson<String?>(missingReason),
      'screenOnSeconds': serializer.toJson<int?>(screenOnSeconds),
      'unlockCount': serializer.toJson<int?>(unlockCount),
      'appSwitchCount': serializer.toJson<int?>(appSwitchCount),
      'workSeconds': serializer.toJson<int?>(workSeconds),
      'communicationSeconds': serializer.toJson<int?>(communicationSeconds),
      'socialSeconds': serializer.toJson<int?>(socialSeconds),
      'videoSeconds': serializer.toJson<int?>(videoSeconds),
      'gamesSeconds': serializer.toJson<int?>(gamesSeconds),
      'browserSeconds': serializer.toJson<int?>(browserSeconds),
      'productivitySeconds': serializer.toJson<int?>(productivitySeconds),
      'healthSeconds': serializer.toJson<int?>(healthSeconds),
      'navigationSeconds': serializer.toJson<int?>(navigationSeconds),
      'otherSeconds': serializer.toJson<int?>(otherSeconds),
      'computedAtUtc': serializer.toJson<DateTime>(computedAtUtc),
      'version': serializer.toJson<int>(version),
      'syncedVersion': serializer.toJson<int?>(syncedVersion),
      'rejectedVersion': serializer.toJson<int?>(rejectedVersion),
      'rejectedCode': serializer.toJson<String?>(rejectedCode),
    };
  }

  DeviceUsageBucketRow copyWith({
    DateTime? bucketStartUtc,
    String? bucketStartTimeZone,
    int? bucketStartUtcOffsetMinutes,
    Value<String?> missingReason = const Value.absent(),
    Value<int?> screenOnSeconds = const Value.absent(),
    Value<int?> unlockCount = const Value.absent(),
    Value<int?> appSwitchCount = const Value.absent(),
    Value<int?> workSeconds = const Value.absent(),
    Value<int?> communicationSeconds = const Value.absent(),
    Value<int?> socialSeconds = const Value.absent(),
    Value<int?> videoSeconds = const Value.absent(),
    Value<int?> gamesSeconds = const Value.absent(),
    Value<int?> browserSeconds = const Value.absent(),
    Value<int?> productivitySeconds = const Value.absent(),
    Value<int?> healthSeconds = const Value.absent(),
    Value<int?> navigationSeconds = const Value.absent(),
    Value<int?> otherSeconds = const Value.absent(),
    DateTime? computedAtUtc,
    int? version,
    Value<int?> syncedVersion = const Value.absent(),
    Value<int?> rejectedVersion = const Value.absent(),
    Value<String?> rejectedCode = const Value.absent(),
  }) => DeviceUsageBucketRow(
    bucketStartUtc: bucketStartUtc ?? this.bucketStartUtc,
    bucketStartTimeZone: bucketStartTimeZone ?? this.bucketStartTimeZone,
    bucketStartUtcOffsetMinutes:
        bucketStartUtcOffsetMinutes ?? this.bucketStartUtcOffsetMinutes,
    missingReason: missingReason.present
        ? missingReason.value
        : this.missingReason,
    screenOnSeconds: screenOnSeconds.present
        ? screenOnSeconds.value
        : this.screenOnSeconds,
    unlockCount: unlockCount.present ? unlockCount.value : this.unlockCount,
    appSwitchCount: appSwitchCount.present
        ? appSwitchCount.value
        : this.appSwitchCount,
    workSeconds: workSeconds.present ? workSeconds.value : this.workSeconds,
    communicationSeconds: communicationSeconds.present
        ? communicationSeconds.value
        : this.communicationSeconds,
    socialSeconds: socialSeconds.present
        ? socialSeconds.value
        : this.socialSeconds,
    videoSeconds: videoSeconds.present ? videoSeconds.value : this.videoSeconds,
    gamesSeconds: gamesSeconds.present ? gamesSeconds.value : this.gamesSeconds,
    browserSeconds: browserSeconds.present
        ? browserSeconds.value
        : this.browserSeconds,
    productivitySeconds: productivitySeconds.present
        ? productivitySeconds.value
        : this.productivitySeconds,
    healthSeconds: healthSeconds.present
        ? healthSeconds.value
        : this.healthSeconds,
    navigationSeconds: navigationSeconds.present
        ? navigationSeconds.value
        : this.navigationSeconds,
    otherSeconds: otherSeconds.present ? otherSeconds.value : this.otherSeconds,
    computedAtUtc: computedAtUtc ?? this.computedAtUtc,
    version: version ?? this.version,
    syncedVersion: syncedVersion.present
        ? syncedVersion.value
        : this.syncedVersion,
    rejectedVersion: rejectedVersion.present
        ? rejectedVersion.value
        : this.rejectedVersion,
    rejectedCode: rejectedCode.present ? rejectedCode.value : this.rejectedCode,
  );
  DeviceUsageBucketRow copyWithCompanion(DeviceUsageBucketsCompanion data) {
    return DeviceUsageBucketRow(
      bucketStartUtc: data.bucketStartUtc.present
          ? data.bucketStartUtc.value
          : this.bucketStartUtc,
      bucketStartTimeZone: data.bucketStartTimeZone.present
          ? data.bucketStartTimeZone.value
          : this.bucketStartTimeZone,
      bucketStartUtcOffsetMinutes: data.bucketStartUtcOffsetMinutes.present
          ? data.bucketStartUtcOffsetMinutes.value
          : this.bucketStartUtcOffsetMinutes,
      missingReason: data.missingReason.present
          ? data.missingReason.value
          : this.missingReason,
      screenOnSeconds: data.screenOnSeconds.present
          ? data.screenOnSeconds.value
          : this.screenOnSeconds,
      unlockCount: data.unlockCount.present
          ? data.unlockCount.value
          : this.unlockCount,
      appSwitchCount: data.appSwitchCount.present
          ? data.appSwitchCount.value
          : this.appSwitchCount,
      workSeconds: data.workSeconds.present
          ? data.workSeconds.value
          : this.workSeconds,
      communicationSeconds: data.communicationSeconds.present
          ? data.communicationSeconds.value
          : this.communicationSeconds,
      socialSeconds: data.socialSeconds.present
          ? data.socialSeconds.value
          : this.socialSeconds,
      videoSeconds: data.videoSeconds.present
          ? data.videoSeconds.value
          : this.videoSeconds,
      gamesSeconds: data.gamesSeconds.present
          ? data.gamesSeconds.value
          : this.gamesSeconds,
      browserSeconds: data.browserSeconds.present
          ? data.browserSeconds.value
          : this.browserSeconds,
      productivitySeconds: data.productivitySeconds.present
          ? data.productivitySeconds.value
          : this.productivitySeconds,
      healthSeconds: data.healthSeconds.present
          ? data.healthSeconds.value
          : this.healthSeconds,
      navigationSeconds: data.navigationSeconds.present
          ? data.navigationSeconds.value
          : this.navigationSeconds,
      otherSeconds: data.otherSeconds.present
          ? data.otherSeconds.value
          : this.otherSeconds,
      computedAtUtc: data.computedAtUtc.present
          ? data.computedAtUtc.value
          : this.computedAtUtc,
      version: data.version.present ? data.version.value : this.version,
      syncedVersion: data.syncedVersion.present
          ? data.syncedVersion.value
          : this.syncedVersion,
      rejectedVersion: data.rejectedVersion.present
          ? data.rejectedVersion.value
          : this.rejectedVersion,
      rejectedCode: data.rejectedCode.present
          ? data.rejectedCode.value
          : this.rejectedCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceUsageBucketRow(')
          ..write('bucketStartUtc: $bucketStartUtc, ')
          ..write('bucketStartTimeZone: $bucketStartTimeZone, ')
          ..write('bucketStartUtcOffsetMinutes: $bucketStartUtcOffsetMinutes, ')
          ..write('missingReason: $missingReason, ')
          ..write('screenOnSeconds: $screenOnSeconds, ')
          ..write('unlockCount: $unlockCount, ')
          ..write('appSwitchCount: $appSwitchCount, ')
          ..write('workSeconds: $workSeconds, ')
          ..write('communicationSeconds: $communicationSeconds, ')
          ..write('socialSeconds: $socialSeconds, ')
          ..write('videoSeconds: $videoSeconds, ')
          ..write('gamesSeconds: $gamesSeconds, ')
          ..write('browserSeconds: $browserSeconds, ')
          ..write('productivitySeconds: $productivitySeconds, ')
          ..write('healthSeconds: $healthSeconds, ')
          ..write('navigationSeconds: $navigationSeconds, ')
          ..write('otherSeconds: $otherSeconds, ')
          ..write('computedAtUtc: $computedAtUtc, ')
          ..write('version: $version, ')
          ..write('syncedVersion: $syncedVersion, ')
          ..write('rejectedVersion: $rejectedVersion, ')
          ..write('rejectedCode: $rejectedCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    bucketStartUtc,
    bucketStartTimeZone,
    bucketStartUtcOffsetMinutes,
    missingReason,
    screenOnSeconds,
    unlockCount,
    appSwitchCount,
    workSeconds,
    communicationSeconds,
    socialSeconds,
    videoSeconds,
    gamesSeconds,
    browserSeconds,
    productivitySeconds,
    healthSeconds,
    navigationSeconds,
    otherSeconds,
    computedAtUtc,
    version,
    syncedVersion,
    rejectedVersion,
    rejectedCode,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceUsageBucketRow &&
          other.bucketStartUtc == this.bucketStartUtc &&
          other.bucketStartTimeZone == this.bucketStartTimeZone &&
          other.bucketStartUtcOffsetMinutes ==
              this.bucketStartUtcOffsetMinutes &&
          other.missingReason == this.missingReason &&
          other.screenOnSeconds == this.screenOnSeconds &&
          other.unlockCount == this.unlockCount &&
          other.appSwitchCount == this.appSwitchCount &&
          other.workSeconds == this.workSeconds &&
          other.communicationSeconds == this.communicationSeconds &&
          other.socialSeconds == this.socialSeconds &&
          other.videoSeconds == this.videoSeconds &&
          other.gamesSeconds == this.gamesSeconds &&
          other.browserSeconds == this.browserSeconds &&
          other.productivitySeconds == this.productivitySeconds &&
          other.healthSeconds == this.healthSeconds &&
          other.navigationSeconds == this.navigationSeconds &&
          other.otherSeconds == this.otherSeconds &&
          other.computedAtUtc == this.computedAtUtc &&
          other.version == this.version &&
          other.syncedVersion == this.syncedVersion &&
          other.rejectedVersion == this.rejectedVersion &&
          other.rejectedCode == this.rejectedCode);
}

class DeviceUsageBucketsCompanion
    extends UpdateCompanion<DeviceUsageBucketRow> {
  final Value<DateTime> bucketStartUtc;
  final Value<String> bucketStartTimeZone;
  final Value<int> bucketStartUtcOffsetMinutes;
  final Value<String?> missingReason;
  final Value<int?> screenOnSeconds;
  final Value<int?> unlockCount;
  final Value<int?> appSwitchCount;
  final Value<int?> workSeconds;
  final Value<int?> communicationSeconds;
  final Value<int?> socialSeconds;
  final Value<int?> videoSeconds;
  final Value<int?> gamesSeconds;
  final Value<int?> browserSeconds;
  final Value<int?> productivitySeconds;
  final Value<int?> healthSeconds;
  final Value<int?> navigationSeconds;
  final Value<int?> otherSeconds;
  final Value<DateTime> computedAtUtc;
  final Value<int> version;
  final Value<int?> syncedVersion;
  final Value<int?> rejectedVersion;
  final Value<String?> rejectedCode;
  final Value<int> rowid;
  const DeviceUsageBucketsCompanion({
    this.bucketStartUtc = const Value.absent(),
    this.bucketStartTimeZone = const Value.absent(),
    this.bucketStartUtcOffsetMinutes = const Value.absent(),
    this.missingReason = const Value.absent(),
    this.screenOnSeconds = const Value.absent(),
    this.unlockCount = const Value.absent(),
    this.appSwitchCount = const Value.absent(),
    this.workSeconds = const Value.absent(),
    this.communicationSeconds = const Value.absent(),
    this.socialSeconds = const Value.absent(),
    this.videoSeconds = const Value.absent(),
    this.gamesSeconds = const Value.absent(),
    this.browserSeconds = const Value.absent(),
    this.productivitySeconds = const Value.absent(),
    this.healthSeconds = const Value.absent(),
    this.navigationSeconds = const Value.absent(),
    this.otherSeconds = const Value.absent(),
    this.computedAtUtc = const Value.absent(),
    this.version = const Value.absent(),
    this.syncedVersion = const Value.absent(),
    this.rejectedVersion = const Value.absent(),
    this.rejectedCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeviceUsageBucketsCompanion.insert({
    required DateTime bucketStartUtc,
    required String bucketStartTimeZone,
    required int bucketStartUtcOffsetMinutes,
    this.missingReason = const Value.absent(),
    this.screenOnSeconds = const Value.absent(),
    this.unlockCount = const Value.absent(),
    this.appSwitchCount = const Value.absent(),
    this.workSeconds = const Value.absent(),
    this.communicationSeconds = const Value.absent(),
    this.socialSeconds = const Value.absent(),
    this.videoSeconds = const Value.absent(),
    this.gamesSeconds = const Value.absent(),
    this.browserSeconds = const Value.absent(),
    this.productivitySeconds = const Value.absent(),
    this.healthSeconds = const Value.absent(),
    this.navigationSeconds = const Value.absent(),
    this.otherSeconds = const Value.absent(),
    required DateTime computedAtUtc,
    required int version,
    this.syncedVersion = const Value.absent(),
    this.rejectedVersion = const Value.absent(),
    this.rejectedCode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bucketStartUtc = Value(bucketStartUtc),
       bucketStartTimeZone = Value(bucketStartTimeZone),
       bucketStartUtcOffsetMinutes = Value(bucketStartUtcOffsetMinutes),
       computedAtUtc = Value(computedAtUtc),
       version = Value(version);
  static Insertable<DeviceUsageBucketRow> custom({
    Expression<DateTime>? bucketStartUtc,
    Expression<String>? bucketStartTimeZone,
    Expression<int>? bucketStartUtcOffsetMinutes,
    Expression<String>? missingReason,
    Expression<int>? screenOnSeconds,
    Expression<int>? unlockCount,
    Expression<int>? appSwitchCount,
    Expression<int>? workSeconds,
    Expression<int>? communicationSeconds,
    Expression<int>? socialSeconds,
    Expression<int>? videoSeconds,
    Expression<int>? gamesSeconds,
    Expression<int>? browserSeconds,
    Expression<int>? productivitySeconds,
    Expression<int>? healthSeconds,
    Expression<int>? navigationSeconds,
    Expression<int>? otherSeconds,
    Expression<DateTime>? computedAtUtc,
    Expression<int>? version,
    Expression<int>? syncedVersion,
    Expression<int>? rejectedVersion,
    Expression<String>? rejectedCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bucketStartUtc != null) 'bucket_start_utc': bucketStartUtc,
      if (bucketStartTimeZone != null)
        'bucket_start_time_zone': bucketStartTimeZone,
      if (bucketStartUtcOffsetMinutes != null)
        'bucket_start_utc_offset_minutes': bucketStartUtcOffsetMinutes,
      if (missingReason != null) 'missing_reason': missingReason,
      if (screenOnSeconds != null) 'screen_on_seconds': screenOnSeconds,
      if (unlockCount != null) 'unlock_count': unlockCount,
      if (appSwitchCount != null) 'app_switch_count': appSwitchCount,
      if (workSeconds != null) 'work_seconds': workSeconds,
      if (communicationSeconds != null)
        'communication_seconds': communicationSeconds,
      if (socialSeconds != null) 'social_seconds': socialSeconds,
      if (videoSeconds != null) 'video_seconds': videoSeconds,
      if (gamesSeconds != null) 'games_seconds': gamesSeconds,
      if (browserSeconds != null) 'browser_seconds': browserSeconds,
      if (productivitySeconds != null)
        'productivity_seconds': productivitySeconds,
      if (healthSeconds != null) 'health_seconds': healthSeconds,
      if (navigationSeconds != null) 'navigation_seconds': navigationSeconds,
      if (otherSeconds != null) 'other_seconds': otherSeconds,
      if (computedAtUtc != null) 'computed_at_utc': computedAtUtc,
      if (version != null) 'version': version,
      if (syncedVersion != null) 'synced_version': syncedVersion,
      if (rejectedVersion != null) 'rejected_version': rejectedVersion,
      if (rejectedCode != null) 'rejected_code': rejectedCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeviceUsageBucketsCompanion copyWith({
    Value<DateTime>? bucketStartUtc,
    Value<String>? bucketStartTimeZone,
    Value<int>? bucketStartUtcOffsetMinutes,
    Value<String?>? missingReason,
    Value<int?>? screenOnSeconds,
    Value<int?>? unlockCount,
    Value<int?>? appSwitchCount,
    Value<int?>? workSeconds,
    Value<int?>? communicationSeconds,
    Value<int?>? socialSeconds,
    Value<int?>? videoSeconds,
    Value<int?>? gamesSeconds,
    Value<int?>? browserSeconds,
    Value<int?>? productivitySeconds,
    Value<int?>? healthSeconds,
    Value<int?>? navigationSeconds,
    Value<int?>? otherSeconds,
    Value<DateTime>? computedAtUtc,
    Value<int>? version,
    Value<int?>? syncedVersion,
    Value<int?>? rejectedVersion,
    Value<String?>? rejectedCode,
    Value<int>? rowid,
  }) {
    return DeviceUsageBucketsCompanion(
      bucketStartUtc: bucketStartUtc ?? this.bucketStartUtc,
      bucketStartTimeZone: bucketStartTimeZone ?? this.bucketStartTimeZone,
      bucketStartUtcOffsetMinutes:
          bucketStartUtcOffsetMinutes ?? this.bucketStartUtcOffsetMinutes,
      missingReason: missingReason ?? this.missingReason,
      screenOnSeconds: screenOnSeconds ?? this.screenOnSeconds,
      unlockCount: unlockCount ?? this.unlockCount,
      appSwitchCount: appSwitchCount ?? this.appSwitchCount,
      workSeconds: workSeconds ?? this.workSeconds,
      communicationSeconds: communicationSeconds ?? this.communicationSeconds,
      socialSeconds: socialSeconds ?? this.socialSeconds,
      videoSeconds: videoSeconds ?? this.videoSeconds,
      gamesSeconds: gamesSeconds ?? this.gamesSeconds,
      browserSeconds: browserSeconds ?? this.browserSeconds,
      productivitySeconds: productivitySeconds ?? this.productivitySeconds,
      healthSeconds: healthSeconds ?? this.healthSeconds,
      navigationSeconds: navigationSeconds ?? this.navigationSeconds,
      otherSeconds: otherSeconds ?? this.otherSeconds,
      computedAtUtc: computedAtUtc ?? this.computedAtUtc,
      version: version ?? this.version,
      syncedVersion: syncedVersion ?? this.syncedVersion,
      rejectedVersion: rejectedVersion ?? this.rejectedVersion,
      rejectedCode: rejectedCode ?? this.rejectedCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bucketStartUtc.present) {
      map['bucket_start_utc'] = Variable<DateTime>(bucketStartUtc.value);
    }
    if (bucketStartTimeZone.present) {
      map['bucket_start_time_zone'] = Variable<String>(
        bucketStartTimeZone.value,
      );
    }
    if (bucketStartUtcOffsetMinutes.present) {
      map['bucket_start_utc_offset_minutes'] = Variable<int>(
        bucketStartUtcOffsetMinutes.value,
      );
    }
    if (missingReason.present) {
      map['missing_reason'] = Variable<String>(missingReason.value);
    }
    if (screenOnSeconds.present) {
      map['screen_on_seconds'] = Variable<int>(screenOnSeconds.value);
    }
    if (unlockCount.present) {
      map['unlock_count'] = Variable<int>(unlockCount.value);
    }
    if (appSwitchCount.present) {
      map['app_switch_count'] = Variable<int>(appSwitchCount.value);
    }
    if (workSeconds.present) {
      map['work_seconds'] = Variable<int>(workSeconds.value);
    }
    if (communicationSeconds.present) {
      map['communication_seconds'] = Variable<int>(communicationSeconds.value);
    }
    if (socialSeconds.present) {
      map['social_seconds'] = Variable<int>(socialSeconds.value);
    }
    if (videoSeconds.present) {
      map['video_seconds'] = Variable<int>(videoSeconds.value);
    }
    if (gamesSeconds.present) {
      map['games_seconds'] = Variable<int>(gamesSeconds.value);
    }
    if (browserSeconds.present) {
      map['browser_seconds'] = Variable<int>(browserSeconds.value);
    }
    if (productivitySeconds.present) {
      map['productivity_seconds'] = Variable<int>(productivitySeconds.value);
    }
    if (healthSeconds.present) {
      map['health_seconds'] = Variable<int>(healthSeconds.value);
    }
    if (navigationSeconds.present) {
      map['navigation_seconds'] = Variable<int>(navigationSeconds.value);
    }
    if (otherSeconds.present) {
      map['other_seconds'] = Variable<int>(otherSeconds.value);
    }
    if (computedAtUtc.present) {
      map['computed_at_utc'] = Variable<DateTime>(computedAtUtc.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncedVersion.present) {
      map['synced_version'] = Variable<int>(syncedVersion.value);
    }
    if (rejectedVersion.present) {
      map['rejected_version'] = Variable<int>(rejectedVersion.value);
    }
    if (rejectedCode.present) {
      map['rejected_code'] = Variable<String>(rejectedCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceUsageBucketsCompanion(')
          ..write('bucketStartUtc: $bucketStartUtc, ')
          ..write('bucketStartTimeZone: $bucketStartTimeZone, ')
          ..write('bucketStartUtcOffsetMinutes: $bucketStartUtcOffsetMinutes, ')
          ..write('missingReason: $missingReason, ')
          ..write('screenOnSeconds: $screenOnSeconds, ')
          ..write('unlockCount: $unlockCount, ')
          ..write('appSwitchCount: $appSwitchCount, ')
          ..write('workSeconds: $workSeconds, ')
          ..write('communicationSeconds: $communicationSeconds, ')
          ..write('socialSeconds: $socialSeconds, ')
          ..write('videoSeconds: $videoSeconds, ')
          ..write('gamesSeconds: $gamesSeconds, ')
          ..write('browserSeconds: $browserSeconds, ')
          ..write('productivitySeconds: $productivitySeconds, ')
          ..write('healthSeconds: $healthSeconds, ')
          ..write('navigationSeconds: $navigationSeconds, ')
          ..write('otherSeconds: $otherSeconds, ')
          ..write('computedAtUtc: $computedAtUtc, ')
          ..write('version: $version, ')
          ..write('syncedVersion: $syncedVersion, ')
          ..write('rejectedVersion: $rejectedVersion, ')
          ..write('rejectedCode: $rejectedCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeviceUsageStatesTable extends DeviceUsageStates
    with TableInfo<$DeviceUsageStatesTable, DeviceUsageStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceUsageStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstMeasuredAtUtcMeta =
      const VerificationMeta('firstMeasuredAtUtc');
  @override
  late final GeneratedColumn<DateTime> firstMeasuredAtUtc =
      GeneratedColumn<DateTime>(
        'first_measured_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _processedUntilUtcMeta = const VerificationMeta(
    'processedUntilUtc',
  );
  @override
  late final GeneratedColumn<DateTime> processedUntilUtc =
      GeneratedColumn<DateTime>(
        'processed_until_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastRunAtUtcMeta = const VerificationMeta(
    'lastRunAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastRunAtUtc = GeneratedColumn<DateTime>(
    'last_run_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSuccessAtUtcMeta = const VerificationMeta(
    'lastSuccessAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastSuccessAtUtc =
      GeneratedColumn<DateTime>(
        'last_success_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    firstMeasuredAtUtc,
    processedUntilUtc,
    lastRunAtUtc,
    lastSuccessAtUtc,
    lastErrorCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_usage_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceUsageStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('first_measured_at_utc')) {
      context.handle(
        _firstMeasuredAtUtcMeta,
        firstMeasuredAtUtc.isAcceptableOrUnknown(
          data['first_measured_at_utc']!,
          _firstMeasuredAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('processed_until_utc')) {
      context.handle(
        _processedUntilUtcMeta,
        processedUntilUtc.isAcceptableOrUnknown(
          data['processed_until_utc']!,
          _processedUntilUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_run_at_utc')) {
      context.handle(
        _lastRunAtUtcMeta,
        lastRunAtUtc.isAcceptableOrUnknown(
          data['last_run_at_utc']!,
          _lastRunAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_success_at_utc')) {
      context.handle(
        _lastSuccessAtUtcMeta,
        lastSuccessAtUtc.isAcceptableOrUnknown(
          data['last_success_at_utc']!,
          _lastSuccessAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeviceUsageStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceUsageStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      firstMeasuredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_measured_at_utc'],
      ),
      processedUntilUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}processed_until_utc'],
      ),
      lastRunAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_run_at_utc'],
      ),
      lastSuccessAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_success_at_utc'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
    );
  }

  @override
  $DeviceUsageStatesTable createAlias(String alias) {
    return $DeviceUsageStatesTable(attachedDatabase, alias);
  }
}

class DeviceUsageStateRow extends DataClass
    implements Insertable<DeviceUsageStateRow> {
  final int id;

  /// The first run with both the consent and usage access.
  final DateTime? firstMeasuredAtUtc;

  /// End of the last bucket written.
  final DateTime? processedUntilUtc;
  final DateTime? lastRunAtUtc;
  final DateTime? lastSuccessAtUtc;

  /// Stable code of the last failure; `null` after a success.
  final String? lastErrorCode;
  const DeviceUsageStateRow({
    required this.id,
    this.firstMeasuredAtUtc,
    this.processedUntilUtc,
    this.lastRunAtUtc,
    this.lastSuccessAtUtc,
    this.lastErrorCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || firstMeasuredAtUtc != null) {
      map['first_measured_at_utc'] = Variable<DateTime>(firstMeasuredAtUtc);
    }
    if (!nullToAbsent || processedUntilUtc != null) {
      map['processed_until_utc'] = Variable<DateTime>(processedUntilUtc);
    }
    if (!nullToAbsent || lastRunAtUtc != null) {
      map['last_run_at_utc'] = Variable<DateTime>(lastRunAtUtc);
    }
    if (!nullToAbsent || lastSuccessAtUtc != null) {
      map['last_success_at_utc'] = Variable<DateTime>(lastSuccessAtUtc);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    return map;
  }

  DeviceUsageStatesCompanion toCompanion(bool nullToAbsent) {
    return DeviceUsageStatesCompanion(
      id: Value(id),
      firstMeasuredAtUtc: firstMeasuredAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(firstMeasuredAtUtc),
      processedUntilUtc: processedUntilUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(processedUntilUtc),
      lastRunAtUtc: lastRunAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRunAtUtc),
      lastSuccessAtUtc: lastSuccessAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessAtUtc),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
    );
  }

  factory DeviceUsageStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceUsageStateRow(
      id: serializer.fromJson<int>(json['id']),
      firstMeasuredAtUtc: serializer.fromJson<DateTime?>(
        json['firstMeasuredAtUtc'],
      ),
      processedUntilUtc: serializer.fromJson<DateTime?>(
        json['processedUntilUtc'],
      ),
      lastRunAtUtc: serializer.fromJson<DateTime?>(json['lastRunAtUtc']),
      lastSuccessAtUtc: serializer.fromJson<DateTime?>(
        json['lastSuccessAtUtc'],
      ),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'firstMeasuredAtUtc': serializer.toJson<DateTime?>(firstMeasuredAtUtc),
      'processedUntilUtc': serializer.toJson<DateTime?>(processedUntilUtc),
      'lastRunAtUtc': serializer.toJson<DateTime?>(lastRunAtUtc),
      'lastSuccessAtUtc': serializer.toJson<DateTime?>(lastSuccessAtUtc),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
    };
  }

  DeviceUsageStateRow copyWith({
    int? id,
    Value<DateTime?> firstMeasuredAtUtc = const Value.absent(),
    Value<DateTime?> processedUntilUtc = const Value.absent(),
    Value<DateTime?> lastRunAtUtc = const Value.absent(),
    Value<DateTime?> lastSuccessAtUtc = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
  }) => DeviceUsageStateRow(
    id: id ?? this.id,
    firstMeasuredAtUtc: firstMeasuredAtUtc.present
        ? firstMeasuredAtUtc.value
        : this.firstMeasuredAtUtc,
    processedUntilUtc: processedUntilUtc.present
        ? processedUntilUtc.value
        : this.processedUntilUtc,
    lastRunAtUtc: lastRunAtUtc.present ? lastRunAtUtc.value : this.lastRunAtUtc,
    lastSuccessAtUtc: lastSuccessAtUtc.present
        ? lastSuccessAtUtc.value
        : this.lastSuccessAtUtc,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
  );
  DeviceUsageStateRow copyWithCompanion(DeviceUsageStatesCompanion data) {
    return DeviceUsageStateRow(
      id: data.id.present ? data.id.value : this.id,
      firstMeasuredAtUtc: data.firstMeasuredAtUtc.present
          ? data.firstMeasuredAtUtc.value
          : this.firstMeasuredAtUtc,
      processedUntilUtc: data.processedUntilUtc.present
          ? data.processedUntilUtc.value
          : this.processedUntilUtc,
      lastRunAtUtc: data.lastRunAtUtc.present
          ? data.lastRunAtUtc.value
          : this.lastRunAtUtc,
      lastSuccessAtUtc: data.lastSuccessAtUtc.present
          ? data.lastSuccessAtUtc.value
          : this.lastSuccessAtUtc,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceUsageStateRow(')
          ..write('id: $id, ')
          ..write('firstMeasuredAtUtc: $firstMeasuredAtUtc, ')
          ..write('processedUntilUtc: $processedUntilUtc, ')
          ..write('lastRunAtUtc: $lastRunAtUtc, ')
          ..write('lastSuccessAtUtc: $lastSuccessAtUtc, ')
          ..write('lastErrorCode: $lastErrorCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    firstMeasuredAtUtc,
    processedUntilUtc,
    lastRunAtUtc,
    lastSuccessAtUtc,
    lastErrorCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceUsageStateRow &&
          other.id == this.id &&
          other.firstMeasuredAtUtc == this.firstMeasuredAtUtc &&
          other.processedUntilUtc == this.processedUntilUtc &&
          other.lastRunAtUtc == this.lastRunAtUtc &&
          other.lastSuccessAtUtc == this.lastSuccessAtUtc &&
          other.lastErrorCode == this.lastErrorCode);
}

class DeviceUsageStatesCompanion extends UpdateCompanion<DeviceUsageStateRow> {
  final Value<int> id;
  final Value<DateTime?> firstMeasuredAtUtc;
  final Value<DateTime?> processedUntilUtc;
  final Value<DateTime?> lastRunAtUtc;
  final Value<DateTime?> lastSuccessAtUtc;
  final Value<String?> lastErrorCode;
  const DeviceUsageStatesCompanion({
    this.id = const Value.absent(),
    this.firstMeasuredAtUtc = const Value.absent(),
    this.processedUntilUtc = const Value.absent(),
    this.lastRunAtUtc = const Value.absent(),
    this.lastSuccessAtUtc = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
  });
  DeviceUsageStatesCompanion.insert({
    this.id = const Value.absent(),
    this.firstMeasuredAtUtc = const Value.absent(),
    this.processedUntilUtc = const Value.absent(),
    this.lastRunAtUtc = const Value.absent(),
    this.lastSuccessAtUtc = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
  });
  static Insertable<DeviceUsageStateRow> custom({
    Expression<int>? id,
    Expression<DateTime>? firstMeasuredAtUtc,
    Expression<DateTime>? processedUntilUtc,
    Expression<DateTime>? lastRunAtUtc,
    Expression<DateTime>? lastSuccessAtUtc,
    Expression<String>? lastErrorCode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (firstMeasuredAtUtc != null)
        'first_measured_at_utc': firstMeasuredAtUtc,
      if (processedUntilUtc != null) 'processed_until_utc': processedUntilUtc,
      if (lastRunAtUtc != null) 'last_run_at_utc': lastRunAtUtc,
      if (lastSuccessAtUtc != null) 'last_success_at_utc': lastSuccessAtUtc,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
    });
  }

  DeviceUsageStatesCompanion copyWith({
    Value<int>? id,
    Value<DateTime?>? firstMeasuredAtUtc,
    Value<DateTime?>? processedUntilUtc,
    Value<DateTime?>? lastRunAtUtc,
    Value<DateTime?>? lastSuccessAtUtc,
    Value<String?>? lastErrorCode,
  }) {
    return DeviceUsageStatesCompanion(
      id: id ?? this.id,
      firstMeasuredAtUtc: firstMeasuredAtUtc ?? this.firstMeasuredAtUtc,
      processedUntilUtc: processedUntilUtc ?? this.processedUntilUtc,
      lastRunAtUtc: lastRunAtUtc ?? this.lastRunAtUtc,
      lastSuccessAtUtc: lastSuccessAtUtc ?? this.lastSuccessAtUtc,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (firstMeasuredAtUtc.present) {
      map['first_measured_at_utc'] = Variable<DateTime>(
        firstMeasuredAtUtc.value,
      );
    }
    if (processedUntilUtc.present) {
      map['processed_until_utc'] = Variable<DateTime>(processedUntilUtc.value);
    }
    if (lastRunAtUtc.present) {
      map['last_run_at_utc'] = Variable<DateTime>(lastRunAtUtc.value);
    }
    if (lastSuccessAtUtc.present) {
      map['last_success_at_utc'] = Variable<DateTime>(lastSuccessAtUtc.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceUsageStatesCompanion(')
          ..write('id: $id, ')
          ..write('firstMeasuredAtUtc: $firstMeasuredAtUtc, ')
          ..write('processedUntilUtc: $processedUntilUtc, ')
          ..write('lastRunAtUtc: $lastRunAtUtc, ')
          ..write('lastSuccessAtUtc: $lastSuccessAtUtc, ')
          ..write('lastErrorCode: $lastErrorCode')
          ..write(')'))
        .toString();
  }
}

class $SyncCategoryStatesTable extends SyncCategoryStates
    with TableInfo<$SyncCategoryStatesTable, SyncCategoryStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncCategoryStatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _lastAttemptAtUtcMeta = const VerificationMeta(
    'lastAttemptAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAtUtc =
      GeneratedColumn<DateTime>(
        'last_attempt_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastSuccessAtUtcMeta = const VerificationMeta(
    'lastSuccessAtUtc',
  );
  @override
  late final GeneratedColumn<DateTime> lastSuccessAtUtc =
      GeneratedColumn<DateTime>(
        'last_success_at_utc',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    category,
    lastAttemptAtUtc,
    lastSuccessAtUtc,
    lastErrorCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_category_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncCategoryStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('last_attempt_at_utc')) {
      context.handle(
        _lastAttemptAtUtcMeta,
        lastAttemptAtUtc.isAcceptableOrUnknown(
          data['last_attempt_at_utc']!,
          _lastAttemptAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_success_at_utc')) {
      context.handle(
        _lastSuccessAtUtcMeta,
        lastSuccessAtUtc.isAcceptableOrUnknown(
          data['last_success_at_utc']!,
          _lastSuccessAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {category};
  @override
  SyncCategoryStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncCategoryStateRow(
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      lastAttemptAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at_utc'],
      ),
      lastSuccessAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_success_at_utc'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
    );
  }

  @override
  $SyncCategoryStatesTable createAlias(String alias) {
    return $SyncCategoryStatesTable(attachedDatabase, alias);
  }
}

class SyncCategoryStateRow extends DataClass
    implements Insertable<SyncCategoryStateRow> {
  final String category;
  final DateTime? lastAttemptAtUtc;
  final DateTime? lastSuccessAtUtc;

  /// Stable code of the last failure; `null` after a success.
  final String? lastErrorCode;
  const SyncCategoryStateRow({
    required this.category,
    this.lastAttemptAtUtc,
    this.lastSuccessAtUtc,
    this.lastErrorCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || lastAttemptAtUtc != null) {
      map['last_attempt_at_utc'] = Variable<DateTime>(lastAttemptAtUtc);
    }
    if (!nullToAbsent || lastSuccessAtUtc != null) {
      map['last_success_at_utc'] = Variable<DateTime>(lastSuccessAtUtc);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    return map;
  }

  SyncCategoryStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncCategoryStatesCompanion(
      category: Value(category),
      lastAttemptAtUtc: lastAttemptAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAtUtc),
      lastSuccessAtUtc: lastSuccessAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessAtUtc),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
    );
  }

  factory SyncCategoryStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncCategoryStateRow(
      category: serializer.fromJson<String>(json['category']),
      lastAttemptAtUtc: serializer.fromJson<DateTime?>(
        json['lastAttemptAtUtc'],
      ),
      lastSuccessAtUtc: serializer.fromJson<DateTime?>(
        json['lastSuccessAtUtc'],
      ),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'category': serializer.toJson<String>(category),
      'lastAttemptAtUtc': serializer.toJson<DateTime?>(lastAttemptAtUtc),
      'lastSuccessAtUtc': serializer.toJson<DateTime?>(lastSuccessAtUtc),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
    };
  }

  SyncCategoryStateRow copyWith({
    String? category,
    Value<DateTime?> lastAttemptAtUtc = const Value.absent(),
    Value<DateTime?> lastSuccessAtUtc = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
  }) => SyncCategoryStateRow(
    category: category ?? this.category,
    lastAttemptAtUtc: lastAttemptAtUtc.present
        ? lastAttemptAtUtc.value
        : this.lastAttemptAtUtc,
    lastSuccessAtUtc: lastSuccessAtUtc.present
        ? lastSuccessAtUtc.value
        : this.lastSuccessAtUtc,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
  );
  SyncCategoryStateRow copyWithCompanion(SyncCategoryStatesCompanion data) {
    return SyncCategoryStateRow(
      category: data.category.present ? data.category.value : this.category,
      lastAttemptAtUtc: data.lastAttemptAtUtc.present
          ? data.lastAttemptAtUtc.value
          : this.lastAttemptAtUtc,
      lastSuccessAtUtc: data.lastSuccessAtUtc.present
          ? data.lastSuccessAtUtc.value
          : this.lastSuccessAtUtc,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncCategoryStateRow(')
          ..write('category: $category, ')
          ..write('lastAttemptAtUtc: $lastAttemptAtUtc, ')
          ..write('lastSuccessAtUtc: $lastSuccessAtUtc, ')
          ..write('lastErrorCode: $lastErrorCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(category, lastAttemptAtUtc, lastSuccessAtUtc, lastErrorCode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncCategoryStateRow &&
          other.category == this.category &&
          other.lastAttemptAtUtc == this.lastAttemptAtUtc &&
          other.lastSuccessAtUtc == this.lastSuccessAtUtc &&
          other.lastErrorCode == this.lastErrorCode);
}

class SyncCategoryStatesCompanion
    extends UpdateCompanion<SyncCategoryStateRow> {
  final Value<String> category;
  final Value<DateTime?> lastAttemptAtUtc;
  final Value<DateTime?> lastSuccessAtUtc;
  final Value<String?> lastErrorCode;
  final Value<int> rowid;
  const SyncCategoryStatesCompanion({
    this.category = const Value.absent(),
    this.lastAttemptAtUtc = const Value.absent(),
    this.lastSuccessAtUtc = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncCategoryStatesCompanion.insert({
    required String category,
    this.lastAttemptAtUtc = const Value.absent(),
    this.lastSuccessAtUtc = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : category = Value(category);
  static Insertable<SyncCategoryStateRow> custom({
    Expression<String>? category,
    Expression<DateTime>? lastAttemptAtUtc,
    Expression<DateTime>? lastSuccessAtUtc,
    Expression<String>? lastErrorCode,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (category != null) 'category': category,
      if (lastAttemptAtUtc != null) 'last_attempt_at_utc': lastAttemptAtUtc,
      if (lastSuccessAtUtc != null) 'last_success_at_utc': lastSuccessAtUtc,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncCategoryStatesCompanion copyWith({
    Value<String>? category,
    Value<DateTime?>? lastAttemptAtUtc,
    Value<DateTime?>? lastSuccessAtUtc,
    Value<String?>? lastErrorCode,
    Value<int>? rowid,
  }) {
    return SyncCategoryStatesCompanion(
      category: category ?? this.category,
      lastAttemptAtUtc: lastAttemptAtUtc ?? this.lastAttemptAtUtc,
      lastSuccessAtUtc: lastSuccessAtUtc ?? this.lastSuccessAtUtc,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (lastAttemptAtUtc.present) {
      map['last_attempt_at_utc'] = Variable<DateTime>(lastAttemptAtUtc.value);
    }
    if (lastSuccessAtUtc.present) {
      map['last_success_at_utc'] = Variable<DateTime>(lastSuccessAtUtc.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncCategoryStatesCompanion(')
          ..write('category: $category, ')
          ..write('lastAttemptAtUtc: $lastAttemptAtUtc, ')
          ..write('lastSuccessAtUtc: $lastSuccessAtUtc, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LocalSettingsTable localSettings = $LocalSettingsTable(this);
  late final $ConsentDecisionsTable consentDecisions = $ConsentDecisionsTable(
    this,
  );
  late final $OutboxOperationsTable outboxOperations = $OutboxOperationsTable(
    this,
  );
  late final $CheckInsTable checkIns = $CheckInsTable(this);
  late final $LifeEventsTable lifeEvents = $LifeEventsTable(this);
  late final $HealthRecordsTable healthRecords = $HealthRecordsTable(this);
  late final $HealthSyncStatesTable healthSyncStates = $HealthSyncStatesTable(
    this,
  );
  late final $DeviceUsageBucketsTable deviceUsageBuckets =
      $DeviceUsageBucketsTable(this);
  late final $DeviceUsageStatesTable deviceUsageStates =
      $DeviceUsageStatesTable(this);
  late final $SyncCategoryStatesTable syncCategoryStates =
      $SyncCategoryStatesTable(this);
  late final Index lifeEventsStartAt = Index(
    'life_events_start_at',
    'CREATE INDEX life_events_start_at ON life_events (start_at_utc)',
  );
  late final Index healthRecordsKindStart = Index(
    'health_records_kind_start',
    'CREATE INDEX health_records_kind_start ON health_records (kind, start_at_utc)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    localSettings,
    consentDecisions,
    outboxOperations,
    checkIns,
    lifeEvents,
    healthRecords,
    healthSyncStates,
    deviceUsageBuckets,
    deviceUsageStates,
    syncCategoryStates,
    lifeEventsStartAt,
    healthRecordsKindStart,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$LocalSettingsTableCreateCompanionBuilder =
    LocalSettingsCompanion Function({
      Value<int> id,
      Value<String> themePreference,
      Value<String> languagePreference,
      Value<DateTime?> onboardingCompletedAtUtc,
      Value<bool> remindersEnabled,
      Value<List<int>> reminderTimes,
    });
typedef $$LocalSettingsTableUpdateCompanionBuilder =
    LocalSettingsCompanion Function({
      Value<int> id,
      Value<String> themePreference,
      Value<String> languagePreference,
      Value<DateTime?> onboardingCompletedAtUtc,
      Value<bool> remindersEnabled,
      Value<List<int>> reminderTimes,
    });

class $$LocalSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableFilterComposer({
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

  ColumnFilters<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languagePreference => $composableBuilder(
    column: $table.languagePreference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get onboardingCompletedAtUtc => $composableBuilder(
    column: $table.onboardingCompletedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get reminderTimes => $composableBuilder(
    column: $table.reminderTimes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$LocalSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languagePreference => $composableBuilder(
    column: $table.languagePreference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get onboardingCompletedAtUtc => $composableBuilder(
    column: $table.onboardingCompletedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderTimes => $composableBuilder(
    column: $table.reminderTimes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get languagePreference => $composableBuilder(
    column: $table.languagePreference,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get onboardingCompletedAtUtc => $composableBuilder(
    column: $table.onboardingCompletedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get remindersEnabled => $composableBuilder(
    column: $table.remindersEnabled,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<int>, String> get reminderTimes =>
      $composableBuilder(
        column: $table.reminderTimes,
        builder: (column) => column,
      );
}

class $$LocalSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSettingsTable,
          LocalSettingsRow,
          $$LocalSettingsTableFilterComposer,
          $$LocalSettingsTableOrderingComposer,
          $$LocalSettingsTableAnnotationComposer,
          $$LocalSettingsTableCreateCompanionBuilder,
          $$LocalSettingsTableUpdateCompanionBuilder,
          (
            LocalSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $LocalSettingsTable,
              LocalSettingsRow
            >,
          ),
          LocalSettingsRow,
          PrefetchHooks Function()
        > {
  $$LocalSettingsTableTableManager(_$AppDatabase db, $LocalSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themePreference = const Value.absent(),
                Value<String> languagePreference = const Value.absent(),
                Value<DateTime?> onboardingCompletedAtUtc =
                    const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<List<int>> reminderTimes = const Value.absent(),
              }) => LocalSettingsCompanion(
                id: id,
                themePreference: themePreference,
                languagePreference: languagePreference,
                onboardingCompletedAtUtc: onboardingCompletedAtUtc,
                remindersEnabled: remindersEnabled,
                reminderTimes: reminderTimes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themePreference = const Value.absent(),
                Value<String> languagePreference = const Value.absent(),
                Value<DateTime?> onboardingCompletedAtUtc =
                    const Value.absent(),
                Value<bool> remindersEnabled = const Value.absent(),
                Value<List<int>> reminderTimes = const Value.absent(),
              }) => LocalSettingsCompanion.insert(
                id: id,
                themePreference: themePreference,
                languagePreference: languagePreference,
                onboardingCompletedAtUtc: onboardingCompletedAtUtc,
                remindersEnabled: remindersEnabled,
                reminderTimes: reminderTimes,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSettingsTable, LocalSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalSettingsTable,
                    LocalSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSettingsTable,
      LocalSettingsRow,
      $$LocalSettingsTableFilterComposer,
      $$LocalSettingsTableOrderingComposer,
      $$LocalSettingsTableAnnotationComposer,
      $$LocalSettingsTableCreateCompanionBuilder,
      $$LocalSettingsTableUpdateCompanionBuilder,
      (
        LocalSettingsRow,
        BaseReferences<_$AppDatabase, $LocalSettingsTable, LocalSettingsRow>,
      ),
      LocalSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$ConsentDecisionsTableCreateCompanionBuilder =
    ConsentDecisionsCompanion Function({
      required String id,
      required String consentType,
      Value<String?> sourceId,
      required String state,
      required List<String> scopes,
      required String policyVersion,
      required DateTime decidedAtUtc,
      required String decidedTimeZone,
      required int decidedUtcOffsetMinutes,
      Value<bool> deleteCollectedData,
      Value<DateTime?> syncedAtUtc,
      Value<int> rowid,
    });
typedef $$ConsentDecisionsTableUpdateCompanionBuilder =
    ConsentDecisionsCompanion Function({
      Value<String> id,
      Value<String> consentType,
      Value<String?> sourceId,
      Value<String> state,
      Value<List<String>> scopes,
      Value<String> policyVersion,
      Value<DateTime> decidedAtUtc,
      Value<String> decidedTimeZone,
      Value<int> decidedUtcOffsetMinutes,
      Value<bool> deleteCollectedData,
      Value<DateTime?> syncedAtUtc,
      Value<int> rowid,
    });

class $$ConsentDecisionsTableFilterComposer
    extends Composer<_$AppDatabase, $ConsentDecisionsTable> {
  $$ConsentDecisionsTableFilterComposer({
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

  ColumnFilters<String> get consentType => $composableBuilder(
    column: $table.consentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get scopes => $composableBuilder(
    column: $table.scopes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get policyVersion => $composableBuilder(
    column: $table.policyVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get decidedAtUtc => $composableBuilder(
    column: $table.decidedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decidedTimeZone => $composableBuilder(
    column: $table.decidedTimeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get decidedUtcOffsetMinutes => $composableBuilder(
    column: $table.decidedUtcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleteCollectedData => $composableBuilder(
    column: $table.deleteCollectedData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAtUtc => $composableBuilder(
    column: $table.syncedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentDecisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsentDecisionsTable> {
  $$ConsentDecisionsTableOrderingComposer({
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

  ColumnOrderings<String> get consentType => $composableBuilder(
    column: $table.consentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scopes => $composableBuilder(
    column: $table.scopes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get policyVersion => $composableBuilder(
    column: $table.policyVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get decidedAtUtc => $composableBuilder(
    column: $table.decidedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decidedTimeZone => $composableBuilder(
    column: $table.decidedTimeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get decidedUtcOffsetMinutes => $composableBuilder(
    column: $table.decidedUtcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleteCollectedData => $composableBuilder(
    column: $table.deleteCollectedData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAtUtc => $composableBuilder(
    column: $table.syncedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentDecisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsentDecisionsTable> {
  $$ConsentDecisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get consentType => $composableBuilder(
    column: $table.consentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get scopes =>
      $composableBuilder(column: $table.scopes, builder: (column) => column);

  GeneratedColumn<String> get policyVersion => $composableBuilder(
    column: $table.policyVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get decidedAtUtc => $composableBuilder(
    column: $table.decidedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get decidedTimeZone => $composableBuilder(
    column: $table.decidedTimeZone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get decidedUtcOffsetMinutes => $composableBuilder(
    column: $table.decidedUtcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleteCollectedData => $composableBuilder(
    column: $table.deleteCollectedData,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAtUtc => $composableBuilder(
    column: $table.syncedAtUtc,
    builder: (column) => column,
  );
}

class $$ConsentDecisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConsentDecisionsTable,
          ConsentDecisionRow,
          $$ConsentDecisionsTableFilterComposer,
          $$ConsentDecisionsTableOrderingComposer,
          $$ConsentDecisionsTableAnnotationComposer,
          $$ConsentDecisionsTableCreateCompanionBuilder,
          $$ConsentDecisionsTableUpdateCompanionBuilder,
          (
            ConsentDecisionRow,
            BaseReferences<
              _$AppDatabase,
              $ConsentDecisionsTable,
              ConsentDecisionRow
            >,
          ),
          ConsentDecisionRow,
          PrefetchHooks Function()
        > {
  $$ConsentDecisionsTableTableManager(
    _$AppDatabase db,
    $ConsentDecisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentDecisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentDecisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentDecisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> consentType = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<List<String>> scopes = const Value.absent(),
                Value<String> policyVersion = const Value.absent(),
                Value<DateTime> decidedAtUtc = const Value.absent(),
                Value<String> decidedTimeZone = const Value.absent(),
                Value<int> decidedUtcOffsetMinutes = const Value.absent(),
                Value<bool> deleteCollectedData = const Value.absent(),
                Value<DateTime?> syncedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentDecisionsCompanion(
                id: id,
                consentType: consentType,
                sourceId: sourceId,
                state: state,
                scopes: scopes,
                policyVersion: policyVersion,
                decidedAtUtc: decidedAtUtc,
                decidedTimeZone: decidedTimeZone,
                decidedUtcOffsetMinutes: decidedUtcOffsetMinutes,
                deleteCollectedData: deleteCollectedData,
                syncedAtUtc: syncedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String consentType,
                Value<String?> sourceId = const Value.absent(),
                required String state,
                required List<String> scopes,
                required String policyVersion,
                required DateTime decidedAtUtc,
                required String decidedTimeZone,
                required int decidedUtcOffsetMinutes,
                Value<bool> deleteCollectedData = const Value.absent(),
                Value<DateTime?> syncedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentDecisionsCompanion.insert(
                id: id,
                consentType: consentType,
                sourceId: sourceId,
                state: state,
                scopes: scopes,
                policyVersion: policyVersion,
                decidedAtUtc: decidedAtUtc,
                decidedTimeZone: decidedTimeZone,
                decidedUtcOffsetMinutes: decidedUtcOffsetMinutes,
                deleteCollectedData: deleteCollectedData,
                syncedAtUtc: syncedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConsentDecisionsTable, ConsentDecisionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ConsentDecisionsTable,
                    ConsentDecisionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConsentDecisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConsentDecisionsTable,
      ConsentDecisionRow,
      $$ConsentDecisionsTableFilterComposer,
      $$ConsentDecisionsTableOrderingComposer,
      $$ConsentDecisionsTableAnnotationComposer,
      $$ConsentDecisionsTableCreateCompanionBuilder,
      $$ConsentDecisionsTableUpdateCompanionBuilder,
      (
        ConsentDecisionRow,
        BaseReferences<
          _$AppDatabase,
          $ConsentDecisionsTable,
          ConsentDecisionRow
        >,
      ),
      ConsentDecisionRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxOperationsTableCreateCompanionBuilder =
    OutboxOperationsCompanion Function({
      required String id,
      required String kind,
      required String payload,
      required DateTime createdAtUtc,
      Value<int> attempts,
      required DateTime nextAttemptAtUtc,
      Value<String> status,
      Value<String?> lastError,
      Value<int> rowid,
    });
typedef $$OutboxOperationsTableUpdateCompanionBuilder =
    OutboxOperationsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> payload,
      Value<DateTime> createdAtUtc,
      Value<int> attempts,
      Value<DateTime> nextAttemptAtUtc,
      Value<String> status,
      Value<String?> lastError,
      Value<int> rowid,
    });

class $$OutboxOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxOperationsTable> {
  $$OutboxOperationsTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAtUtc => $composableBuilder(
    column: $table.nextAttemptAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxOperationsTable> {
  $$OutboxOperationsTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAtUtc => $composableBuilder(
    column: $table.nextAttemptAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxOperationsTable> {
  $$OutboxOperationsTableAnnotationComposer({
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

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAtUtc => $composableBuilder(
    column: $table.nextAttemptAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$OutboxOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxOperationsTable,
          OutboxOperationRow,
          $$OutboxOperationsTableFilterComposer,
          $$OutboxOperationsTableOrderingComposer,
          $$OutboxOperationsTableAnnotationComposer,
          $$OutboxOperationsTableCreateCompanionBuilder,
          $$OutboxOperationsTableUpdateCompanionBuilder,
          (
            OutboxOperationRow,
            BaseReferences<
              _$AppDatabase,
              $OutboxOperationsTable,
              OutboxOperationRow
            >,
          ),
          OutboxOperationRow,
          PrefetchHooks Function()
        > {
  $$OutboxOperationsTableTableManager(
    _$AppDatabase db,
    $OutboxOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAtUtc = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> nextAttemptAtUtc = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxOperationsCompanion(
                id: id,
                kind: kind,
                payload: payload,
                createdAtUtc: createdAtUtc,
                attempts: attempts,
                nextAttemptAtUtc: nextAttemptAtUtc,
                status: status,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String payload,
                required DateTime createdAtUtc,
                Value<int> attempts = const Value.absent(),
                required DateTime nextAttemptAtUtc,
                Value<String> status = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxOperationsCompanion.insert(
                id: id,
                kind: kind,
                payload: payload,
                createdAtUtc: createdAtUtc,
                attempts: attempts,
                nextAttemptAtUtc: nextAttemptAtUtc,
                status: status,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxOperationsTable, OutboxOperationRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $OutboxOperationsTable,
                    OutboxOperationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxOperationsTable,
      OutboxOperationRow,
      $$OutboxOperationsTableFilterComposer,
      $$OutboxOperationsTableOrderingComposer,
      $$OutboxOperationsTableAnnotationComposer,
      $$OutboxOperationsTableCreateCompanionBuilder,
      $$OutboxOperationsTableUpdateCompanionBuilder,
      (
        OutboxOperationRow,
        BaseReferences<
          _$AppDatabase,
          $OutboxOperationsTable,
          OutboxOperationRow
        >,
      ),
      OutboxOperationRow,
      PrefetchHooks Function()
    >;
typedef $$CheckInsTableCreateCompanionBuilder = CheckInsCompanion Function({
  required String id,
  required DateTime recordedAtUtc,
  required String recordedTimeZone,
  required int recordedUtcOffsetMinutes,
  required DateTime changedAtUtc,
  required String changedTimeZone,
  required int changedUtcOffsetMinutes,
  required int energyLevel,
  required int focusLevel,
  required int overloadLevel,
  Value<int?> moodLevel,
  Value<int?> sleepinessLevel,
  Value<int?> stressLevel,
  Value<String?> note,
  required int version,
  Value<int?> syncedVersion,
  Value<int> rowid,
});
typedef $$CheckInsTableUpdateCompanionBuilder = CheckInsCompanion Function({
  Value<String> id,
  Value<DateTime> recordedAtUtc,
  Value<String> recordedTimeZone,
  Value<int> recordedUtcOffsetMinutes,
  Value<DateTime> changedAtUtc,
  Value<String> changedTimeZone,
  Value<int> changedUtcOffsetMinutes,
  Value<int> energyLevel,
  Value<int> focusLevel,
  Value<int> overloadLevel,
  Value<int?> moodLevel,
  Value<int?> sleepinessLevel,
  Value<int?> stressLevel,
  Value<String?> note,
  Value<int> version,
  Value<int?> syncedVersion,
  Value<int> rowid,
});

class $$CheckInsTableFilterComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableFilterComposer({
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

  ColumnFilters<DateTime> get recordedAtUtc => $composableBuilder(
    column: $table.recordedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedTimeZone => $composableBuilder(
    column: $table.recordedTimeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedUtcOffsetMinutes => $composableBuilder(
    column: $table.recordedUtcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get changedAtUtc => $composableBuilder(
    column: $table.changedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changedTimeZone => $composableBuilder(
    column: $table.changedTimeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changedUtcOffsetMinutes => $composableBuilder(
    column: $table.changedUtcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get focusLevel => $composableBuilder(
    column: $table.focusLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get overloadLevel => $composableBuilder(
    column: $table.overloadLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moodLevel => $composableBuilder(
    column: $table.moodLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepinessLevel => $composableBuilder(
    column: $table.sleepinessLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stressLevel => $composableBuilder(
    column: $table.stressLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CheckInsTableOrderingComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get recordedAtUtc => $composableBuilder(
    column: $table.recordedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedTimeZone => $composableBuilder(
    column: $table.recordedTimeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedUtcOffsetMinutes => $composableBuilder(
    column: $table.recordedUtcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get changedAtUtc => $composableBuilder(
    column: $table.changedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changedTimeZone => $composableBuilder(
    column: $table.changedTimeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedUtcOffsetMinutes => $composableBuilder(
    column: $table.changedUtcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get focusLevel => $composableBuilder(
    column: $table.focusLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get overloadLevel => $composableBuilder(
    column: $table.overloadLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moodLevel => $composableBuilder(
    column: $table.moodLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepinessLevel => $composableBuilder(
    column: $table.sleepinessLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stressLevel => $composableBuilder(
    column: $table.stressLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CheckInsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAtUtc => $composableBuilder(
    column: $table.recordedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordedTimeZone => $composableBuilder(
    column: $table.recordedTimeZone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordedUtcOffsetMinutes => $composableBuilder(
    column: $table.recordedUtcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get changedAtUtc => $composableBuilder(
    column: $table.changedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get changedTimeZone => $composableBuilder(
    column: $table.changedTimeZone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get changedUtcOffsetMinutes => $composableBuilder(
    column: $table.changedUtcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get energyLevel => $composableBuilder(
    column: $table.energyLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get focusLevel => $composableBuilder(
    column: $table.focusLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get overloadLevel => $composableBuilder(
    column: $table.overloadLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get moodLevel =>
      $composableBuilder(column: $table.moodLevel, builder: (column) => column);

  GeneratedColumn<int> get sleepinessLevel => $composableBuilder(
    column: $table.sleepinessLevel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stressLevel => $composableBuilder(
    column: $table.stressLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => column,
  );
}

class $$CheckInsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CheckInsTable,
          CheckInRow,
          $$CheckInsTableFilterComposer,
          $$CheckInsTableOrderingComposer,
          $$CheckInsTableAnnotationComposer,
          $$CheckInsTableCreateCompanionBuilder,
          $$CheckInsTableUpdateCompanionBuilder,
          (
            CheckInRow,
            BaseReferences<_$AppDatabase, $CheckInsTable, CheckInRow>,
          ),
          CheckInRow,
          PrefetchHooks Function()
        > {
  $$CheckInsTableTableManager(_$AppDatabase db, $CheckInsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckInsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckInsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckInsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> recordedAtUtc = const Value.absent(),
                Value<String> recordedTimeZone = const Value.absent(),
                Value<int> recordedUtcOffsetMinutes = const Value.absent(),
                Value<DateTime> changedAtUtc = const Value.absent(),
                Value<String> changedTimeZone = const Value.absent(),
                Value<int> changedUtcOffsetMinutes = const Value.absent(),
                Value<int> energyLevel = const Value.absent(),
                Value<int> focusLevel = const Value.absent(),
                Value<int> overloadLevel = const Value.absent(),
                Value<int?> moodLevel = const Value.absent(),
                Value<int?> sleepinessLevel = const Value.absent(),
                Value<int?> stressLevel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> syncedVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion(
                id: id,
                recordedAtUtc: recordedAtUtc,
                recordedTimeZone: recordedTimeZone,
                recordedUtcOffsetMinutes: recordedUtcOffsetMinutes,
                changedAtUtc: changedAtUtc,
                changedTimeZone: changedTimeZone,
                changedUtcOffsetMinutes: changedUtcOffsetMinutes,
                energyLevel: energyLevel,
                focusLevel: focusLevel,
                overloadLevel: overloadLevel,
                moodLevel: moodLevel,
                sleepinessLevel: sleepinessLevel,
                stressLevel: stressLevel,
                note: note,
                version: version,
                syncedVersion: syncedVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime recordedAtUtc,
                required String recordedTimeZone,
                required int recordedUtcOffsetMinutes,
                required DateTime changedAtUtc,
                required String changedTimeZone,
                required int changedUtcOffsetMinutes,
                required int energyLevel,
                required int focusLevel,
                required int overloadLevel,
                Value<int?> moodLevel = const Value.absent(),
                Value<int?> sleepinessLevel = const Value.absent(),
                Value<int?> stressLevel = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required int version,
                Value<int?> syncedVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion.insert(
                id: id,
                recordedAtUtc: recordedAtUtc,
                recordedTimeZone: recordedTimeZone,
                recordedUtcOffsetMinutes: recordedUtcOffsetMinutes,
                changedAtUtc: changedAtUtc,
                changedTimeZone: changedTimeZone,
                changedUtcOffsetMinutes: changedUtcOffsetMinutes,
                energyLevel: energyLevel,
                focusLevel: focusLevel,
                overloadLevel: overloadLevel,
                moodLevel: moodLevel,
                sleepinessLevel: sleepinessLevel,
                stressLevel: stressLevel,
                note: note,
                version: version,
                syncedVersion: syncedVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CheckInsTable, CheckInRow>(table),
                  BaseReferences<_$AppDatabase, $CheckInsTable, CheckInRow>(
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

typedef $$CheckInsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CheckInsTable,
      CheckInRow,
      $$CheckInsTableFilterComposer,
      $$CheckInsTableOrderingComposer,
      $$CheckInsTableAnnotationComposer,
      $$CheckInsTableCreateCompanionBuilder,
      $$CheckInsTableUpdateCompanionBuilder,
      (CheckInRow, BaseReferences<_$AppDatabase, $CheckInsTable, CheckInRow>),
      CheckInRow,
      PrefetchHooks Function()
    >;
typedef $$LifeEventsTableCreateCompanionBuilder = LifeEventsCompanion Function({
  required String id,
  required String type,
  Value<String?> choice,
  Value<String?> amount,
  required DateTime startAtUtc,
  required String startTimeZone,
  required int startUtcOffsetMinutes,
  Value<DateTime?> endAtUtc,
  Value<String?> endTimeZone,
  Value<int?> endUtcOffsetMinutes,
  Value<String?> note,
  Value<bool> deleted,
  required int version,
  Value<int?> syncedVersion,
  Value<int> rowid,
});
typedef $$LifeEventsTableUpdateCompanionBuilder = LifeEventsCompanion Function({
  Value<String> id,
  Value<String> type,
  Value<String?> choice,
  Value<String?> amount,
  Value<DateTime> startAtUtc,
  Value<String> startTimeZone,
  Value<int> startUtcOffsetMinutes,
  Value<DateTime?> endAtUtc,
  Value<String?> endTimeZone,
  Value<int?> endUtcOffsetMinutes,
  Value<String?> note,
  Value<bool> deleted,
  Value<int> version,
  Value<int?> syncedVersion,
  Value<int> rowid,
});

class $$LifeEventsTableFilterComposer
    extends Composer<_$AppDatabase, $LifeEventsTable> {
  $$LifeEventsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get choice => $composableBuilder(
    column: $table.choice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startAtUtc => $composableBuilder(
    column: $table.startAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTimeZone => $composableBuilder(
    column: $table.startTimeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtcOffsetMinutes => $composableBuilder(
    column: $table.startUtcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endAtUtc => $composableBuilder(
    column: $table.endAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTimeZone => $composableBuilder(
    column: $table.endTimeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endUtcOffsetMinutes => $composableBuilder(
    column: $table.endUtcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LifeEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $LifeEventsTable> {
  $$LifeEventsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get choice => $composableBuilder(
    column: $table.choice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startAtUtc => $composableBuilder(
    column: $table.startAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTimeZone => $composableBuilder(
    column: $table.startTimeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtcOffsetMinutes => $composableBuilder(
    column: $table.startUtcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endAtUtc => $composableBuilder(
    column: $table.endAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTimeZone => $composableBuilder(
    column: $table.endTimeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endUtcOffsetMinutes => $composableBuilder(
    column: $table.endUtcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LifeEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LifeEventsTable> {
  $$LifeEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get choice =>
      $composableBuilder(column: $table.choice, builder: (column) => column);

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get startAtUtc => $composableBuilder(
    column: $table.startAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTimeZone => $composableBuilder(
    column: $table.startTimeZone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startUtcOffsetMinutes => $composableBuilder(
    column: $table.startUtcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get endAtUtc =>
      $composableBuilder(column: $table.endAtUtc, builder: (column) => column);

  GeneratedColumn<String> get endTimeZone => $composableBuilder(
    column: $table.endTimeZone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endUtcOffsetMinutes => $composableBuilder(
    column: $table.endUtcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => column,
  );
}

class $$LifeEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LifeEventsTable,
          LifeEventRow,
          $$LifeEventsTableFilterComposer,
          $$LifeEventsTableOrderingComposer,
          $$LifeEventsTableAnnotationComposer,
          $$LifeEventsTableCreateCompanionBuilder,
          $$LifeEventsTableUpdateCompanionBuilder,
          (
            LifeEventRow,
            BaseReferences<_$AppDatabase, $LifeEventsTable, LifeEventRow>,
          ),
          LifeEventRow,
          PrefetchHooks Function()
        > {
  $$LifeEventsTableTableManager(_$AppDatabase db, $LifeEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LifeEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LifeEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LifeEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> choice = const Value.absent(),
                Value<String?> amount = const Value.absent(),
                Value<DateTime> startAtUtc = const Value.absent(),
                Value<String> startTimeZone = const Value.absent(),
                Value<int> startUtcOffsetMinutes = const Value.absent(),
                Value<DateTime?> endAtUtc = const Value.absent(),
                Value<String?> endTimeZone = const Value.absent(),
                Value<int?> endUtcOffsetMinutes = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> syncedVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LifeEventsCompanion(
                id: id,
                type: type,
                choice: choice,
                amount: amount,
                startAtUtc: startAtUtc,
                startTimeZone: startTimeZone,
                startUtcOffsetMinutes: startUtcOffsetMinutes,
                endAtUtc: endAtUtc,
                endTimeZone: endTimeZone,
                endUtcOffsetMinutes: endUtcOffsetMinutes,
                note: note,
                deleted: deleted,
                version: version,
                syncedVersion: syncedVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                Value<String?> choice = const Value.absent(),
                Value<String?> amount = const Value.absent(),
                required DateTime startAtUtc,
                required String startTimeZone,
                required int startUtcOffsetMinutes,
                Value<DateTime?> endAtUtc = const Value.absent(),
                Value<String?> endTimeZone = const Value.absent(),
                Value<int?> endUtcOffsetMinutes = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required int version,
                Value<int?> syncedVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LifeEventsCompanion.insert(
                id: id,
                type: type,
                choice: choice,
                amount: amount,
                startAtUtc: startAtUtc,
                startTimeZone: startTimeZone,
                startUtcOffsetMinutes: startUtcOffsetMinutes,
                endAtUtc: endAtUtc,
                endTimeZone: endTimeZone,
                endUtcOffsetMinutes: endUtcOffsetMinutes,
                note: note,
                deleted: deleted,
                version: version,
                syncedVersion: syncedVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LifeEventsTable, LifeEventRow>(table),
                  BaseReferences<_$AppDatabase, $LifeEventsTable, LifeEventRow>(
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

typedef $$LifeEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LifeEventsTable,
      LifeEventRow,
      $$LifeEventsTableFilterComposer,
      $$LifeEventsTableOrderingComposer,
      $$LifeEventsTableAnnotationComposer,
      $$LifeEventsTableCreateCompanionBuilder,
      $$LifeEventsTableUpdateCompanionBuilder,
      (
        LifeEventRow,
        BaseReferences<_$AppDatabase, $LifeEventsTable, LifeEventRow>,
      ),
      LifeEventRow,
      PrefetchHooks Function()
    >;
typedef $$HealthRecordsTableCreateCompanionBuilder =
    HealthRecordsCompanion Function({
      required String key,
      required String kind,
      required String sourceKey,
      Value<String?> sourceRecordId,
      required DateTime sourceUpdatedAtUtc,
      Value<bool> deleted,
      required DateTime startAtUtc,
      required String startTimeZone,
      required int startUtcOffsetMinutes,
      required DateTime endAtUtc,
      required String endTimeZone,
      required int endUtcOffsetMinutes,
      Value<int?> stepCount,
      Value<double?> minBpm,
      Value<double?> avgBpm,
      Value<double?> maxBpm,
      Value<int?> sampleCount,
      Value<double?> bpm,
      Value<List<String>> dataOrigins,
      Value<int?> deepMinutes,
      Value<int?> lightMinutes,
      Value<int?> remMinutes,
      Value<int?> awakeMinutes,
      Value<String?> stagesMissingReason,
      Value<String?> activityType,
      required int version,
      Value<int?> syncedVersion,
      Value<int?> rejectedVersion,
      Value<String?> rejectedCode,
      Value<int> rowid,
    });
typedef $$HealthRecordsTableUpdateCompanionBuilder =
    HealthRecordsCompanion Function({
      Value<String> key,
      Value<String> kind,
      Value<String> sourceKey,
      Value<String?> sourceRecordId,
      Value<DateTime> sourceUpdatedAtUtc,
      Value<bool> deleted,
      Value<DateTime> startAtUtc,
      Value<String> startTimeZone,
      Value<int> startUtcOffsetMinutes,
      Value<DateTime> endAtUtc,
      Value<String> endTimeZone,
      Value<int> endUtcOffsetMinutes,
      Value<int?> stepCount,
      Value<double?> minBpm,
      Value<double?> avgBpm,
      Value<double?> maxBpm,
      Value<int?> sampleCount,
      Value<double?> bpm,
      Value<List<String>> dataOrigins,
      Value<int?> deepMinutes,
      Value<int?> lightMinutes,
      Value<int?> remMinutes,
      Value<int?> awakeMinutes,
      Value<String?> stagesMissingReason,
      Value<String?> activityType,
      Value<int> version,
      Value<int?> syncedVersion,
      Value<int?> rejectedVersion,
      Value<String?> rejectedCode,
      Value<int> rowid,
    });

class $$HealthRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sourceUpdatedAtUtc => $composableBuilder(
    column: $table.sourceUpdatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startAtUtc => $composableBuilder(
    column: $table.startAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startTimeZone => $composableBuilder(
    column: $table.startTimeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startUtcOffsetMinutes => $composableBuilder(
    column: $table.startUtcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endAtUtc => $composableBuilder(
    column: $table.endAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endTimeZone => $composableBuilder(
    column: $table.endTimeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endUtcOffsetMinutes => $composableBuilder(
    column: $table.endUtcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepCount => $composableBuilder(
    column: $table.stepCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minBpm => $composableBuilder(
    column: $table.minBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgBpm => $composableBuilder(
    column: $table.avgBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxBpm => $composableBuilder(
    column: $table.maxBpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get dataOrigins => $composableBuilder(
    column: $table.dataOrigins,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get deepMinutes => $composableBuilder(
    column: $table.deepMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lightMinutes => $composableBuilder(
    column: $table.lightMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remMinutes => $composableBuilder(
    column: $table.remMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get awakeMinutes => $composableBuilder(
    column: $table.awakeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stagesMissingReason => $composableBuilder(
    column: $table.stagesMissingReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rejectedVersion => $composableBuilder(
    column: $table.rejectedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rejectedCode => $composableBuilder(
    column: $table.rejectedCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sourceUpdatedAtUtc => $composableBuilder(
    column: $table.sourceUpdatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startAtUtc => $composableBuilder(
    column: $table.startAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startTimeZone => $composableBuilder(
    column: $table.startTimeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startUtcOffsetMinutes => $composableBuilder(
    column: $table.startUtcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endAtUtc => $composableBuilder(
    column: $table.endAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endTimeZone => $composableBuilder(
    column: $table.endTimeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endUtcOffsetMinutes => $composableBuilder(
    column: $table.endUtcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepCount => $composableBuilder(
    column: $table.stepCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minBpm => $composableBuilder(
    column: $table.minBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgBpm => $composableBuilder(
    column: $table.avgBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxBpm => $composableBuilder(
    column: $table.maxBpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataOrigins => $composableBuilder(
    column: $table.dataOrigins,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deepMinutes => $composableBuilder(
    column: $table.deepMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lightMinutes => $composableBuilder(
    column: $table.lightMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remMinutes => $composableBuilder(
    column: $table.remMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get awakeMinutes => $composableBuilder(
    column: $table.awakeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stagesMissingReason => $composableBuilder(
    column: $table.stagesMissingReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rejectedVersion => $composableBuilder(
    column: $table.rejectedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rejectedCode => $composableBuilder(
    column: $table.rejectedCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get sourceKey =>
      $composableBuilder(column: $table.sourceKey, builder: (column) => column);

  GeneratedColumn<String> get sourceRecordId => $composableBuilder(
    column: $table.sourceRecordId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get sourceUpdatedAtUtc => $composableBuilder(
    column: $table.sourceUpdatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get startAtUtc => $composableBuilder(
    column: $table.startAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startTimeZone => $composableBuilder(
    column: $table.startTimeZone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startUtcOffsetMinutes => $composableBuilder(
    column: $table.startUtcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get endAtUtc =>
      $composableBuilder(column: $table.endAtUtc, builder: (column) => column);

  GeneratedColumn<String> get endTimeZone => $composableBuilder(
    column: $table.endTimeZone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endUtcOffsetMinutes => $composableBuilder(
    column: $table.endUtcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepCount =>
      $composableBuilder(column: $table.stepCount, builder: (column) => column);

  GeneratedColumn<double> get minBpm =>
      $composableBuilder(column: $table.minBpm, builder: (column) => column);

  GeneratedColumn<double> get avgBpm =>
      $composableBuilder(column: $table.avgBpm, builder: (column) => column);

  GeneratedColumn<double> get maxBpm =>
      $composableBuilder(column: $table.maxBpm, builder: (column) => column);

  GeneratedColumn<int> get sampleCount => $composableBuilder(
    column: $table.sampleCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bpm =>
      $composableBuilder(column: $table.bpm, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get dataOrigins =>
      $composableBuilder(
        column: $table.dataOrigins,
        builder: (column) => column,
      );

  GeneratedColumn<int> get deepMinutes => $composableBuilder(
    column: $table.deepMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lightMinutes => $composableBuilder(
    column: $table.lightMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remMinutes => $composableBuilder(
    column: $table.remMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get awakeMinutes => $composableBuilder(
    column: $table.awakeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stagesMissingReason => $composableBuilder(
    column: $table.stagesMissingReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rejectedVersion => $composableBuilder(
    column: $table.rejectedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rejectedCode => $composableBuilder(
    column: $table.rejectedCode,
    builder: (column) => column,
  );
}

class $$HealthRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthRecordsTable,
          HealthRecordRow,
          $$HealthRecordsTableFilterComposer,
          $$HealthRecordsTableOrderingComposer,
          $$HealthRecordsTableAnnotationComposer,
          $$HealthRecordsTableCreateCompanionBuilder,
          $$HealthRecordsTableUpdateCompanionBuilder,
          (
            HealthRecordRow,
            BaseReferences<_$AppDatabase, $HealthRecordsTable, HealthRecordRow>,
          ),
          HealthRecordRow,
          PrefetchHooks Function()
        > {
  $$HealthRecordsTableTableManager(_$AppDatabase db, $HealthRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> sourceKey = const Value.absent(),
                Value<String?> sourceRecordId = const Value.absent(),
                Value<DateTime> sourceUpdatedAtUtc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> startAtUtc = const Value.absent(),
                Value<String> startTimeZone = const Value.absent(),
                Value<int> startUtcOffsetMinutes = const Value.absent(),
                Value<DateTime> endAtUtc = const Value.absent(),
                Value<String> endTimeZone = const Value.absent(),
                Value<int> endUtcOffsetMinutes = const Value.absent(),
                Value<int?> stepCount = const Value.absent(),
                Value<double?> minBpm = const Value.absent(),
                Value<double?> avgBpm = const Value.absent(),
                Value<double?> maxBpm = const Value.absent(),
                Value<int?> sampleCount = const Value.absent(),
                Value<double?> bpm = const Value.absent(),
                Value<List<String>> dataOrigins = const Value.absent(),
                Value<int?> deepMinutes = const Value.absent(),
                Value<int?> lightMinutes = const Value.absent(),
                Value<int?> remMinutes = const Value.absent(),
                Value<int?> awakeMinutes = const Value.absent(),
                Value<String?> stagesMissingReason = const Value.absent(),
                Value<String?> activityType = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> syncedVersion = const Value.absent(),
                Value<int?> rejectedVersion = const Value.absent(),
                Value<String?> rejectedCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthRecordsCompanion(
                key: key,
                kind: kind,
                sourceKey: sourceKey,
                sourceRecordId: sourceRecordId,
                sourceUpdatedAtUtc: sourceUpdatedAtUtc,
                deleted: deleted,
                startAtUtc: startAtUtc,
                startTimeZone: startTimeZone,
                startUtcOffsetMinutes: startUtcOffsetMinutes,
                endAtUtc: endAtUtc,
                endTimeZone: endTimeZone,
                endUtcOffsetMinutes: endUtcOffsetMinutes,
                stepCount: stepCount,
                minBpm: minBpm,
                avgBpm: avgBpm,
                maxBpm: maxBpm,
                sampleCount: sampleCount,
                bpm: bpm,
                dataOrigins: dataOrigins,
                deepMinutes: deepMinutes,
                lightMinutes: lightMinutes,
                remMinutes: remMinutes,
                awakeMinutes: awakeMinutes,
                stagesMissingReason: stagesMissingReason,
                activityType: activityType,
                version: version,
                syncedVersion: syncedVersion,
                rejectedVersion: rejectedVersion,
                rejectedCode: rejectedCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String kind,
                required String sourceKey,
                Value<String?> sourceRecordId = const Value.absent(),
                required DateTime sourceUpdatedAtUtc,
                Value<bool> deleted = const Value.absent(),
                required DateTime startAtUtc,
                required String startTimeZone,
                required int startUtcOffsetMinutes,
                required DateTime endAtUtc,
                required String endTimeZone,
                required int endUtcOffsetMinutes,
                Value<int?> stepCount = const Value.absent(),
                Value<double?> minBpm = const Value.absent(),
                Value<double?> avgBpm = const Value.absent(),
                Value<double?> maxBpm = const Value.absent(),
                Value<int?> sampleCount = const Value.absent(),
                Value<double?> bpm = const Value.absent(),
                Value<List<String>> dataOrigins = const Value.absent(),
                Value<int?> deepMinutes = const Value.absent(),
                Value<int?> lightMinutes = const Value.absent(),
                Value<int?> remMinutes = const Value.absent(),
                Value<int?> awakeMinutes = const Value.absent(),
                Value<String?> stagesMissingReason = const Value.absent(),
                Value<String?> activityType = const Value.absent(),
                required int version,
                Value<int?> syncedVersion = const Value.absent(),
                Value<int?> rejectedVersion = const Value.absent(),
                Value<String?> rejectedCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthRecordsCompanion.insert(
                key: key,
                kind: kind,
                sourceKey: sourceKey,
                sourceRecordId: sourceRecordId,
                sourceUpdatedAtUtc: sourceUpdatedAtUtc,
                deleted: deleted,
                startAtUtc: startAtUtc,
                startTimeZone: startTimeZone,
                startUtcOffsetMinutes: startUtcOffsetMinutes,
                endAtUtc: endAtUtc,
                endTimeZone: endTimeZone,
                endUtcOffsetMinutes: endUtcOffsetMinutes,
                stepCount: stepCount,
                minBpm: minBpm,
                avgBpm: avgBpm,
                maxBpm: maxBpm,
                sampleCount: sampleCount,
                bpm: bpm,
                dataOrigins: dataOrigins,
                deepMinutes: deepMinutes,
                lightMinutes: lightMinutes,
                remMinutes: remMinutes,
                awakeMinutes: awakeMinutes,
                stagesMissingReason: stagesMissingReason,
                activityType: activityType,
                version: version,
                syncedVersion: syncedVersion,
                rejectedVersion: rejectedVersion,
                rejectedCode: rejectedCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthRecordsTable, HealthRecordRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HealthRecordsTable,
                    HealthRecordRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthRecordsTable,
      HealthRecordRow,
      $$HealthRecordsTableFilterComposer,
      $$HealthRecordsTableOrderingComposer,
      $$HealthRecordsTableAnnotationComposer,
      $$HealthRecordsTableCreateCompanionBuilder,
      $$HealthRecordsTableUpdateCompanionBuilder,
      (
        HealthRecordRow,
        BaseReferences<_$AppDatabase, $HealthRecordsTable, HealthRecordRow>,
      ),
      HealthRecordRow,
      PrefetchHooks Function()
    >;
typedef $$HealthSyncStatesTableCreateCompanionBuilder =
    HealthSyncStatesCompanion Function({
      required String metric,
      Value<String?> changesToken,
      Value<DateTime?> oldestImportedAtUtc,
      Value<DateTime?> lastAttemptAtUtc,
      Value<DateTime?> lastSuccessAtUtc,
      Value<String?> lastErrorCode,
      Value<int> skippedCount,
      Value<int> rowid,
    });
typedef $$HealthSyncStatesTableUpdateCompanionBuilder =
    HealthSyncStatesCompanion Function({
      Value<String> metric,
      Value<String?> changesToken,
      Value<DateTime?> oldestImportedAtUtc,
      Value<DateTime?> lastAttemptAtUtc,
      Value<DateTime?> lastSuccessAtUtc,
      Value<String?> lastErrorCode,
      Value<int> skippedCount,
      Value<int> rowid,
    });

class $$HealthSyncStatesTableFilterComposer
    extends Composer<_$AppDatabase, $HealthSyncStatesTable> {
  $$HealthSyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changesToken => $composableBuilder(
    column: $table.changesToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get oldestImportedAtUtc => $composableBuilder(
    column: $table.oldestImportedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAtUtc => $composableBuilder(
    column: $table.lastAttemptAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skippedCount => $composableBuilder(
    column: $table.skippedCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HealthSyncStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthSyncStatesTable> {
  $$HealthSyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get metric => $composableBuilder(
    column: $table.metric,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changesToken => $composableBuilder(
    column: $table.changesToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get oldestImportedAtUtc => $composableBuilder(
    column: $table.oldestImportedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAtUtc => $composableBuilder(
    column: $table.lastAttemptAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skippedCount => $composableBuilder(
    column: $table.skippedCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HealthSyncStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthSyncStatesTable> {
  $$HealthSyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get metric =>
      $composableBuilder(column: $table.metric, builder: (column) => column);

  GeneratedColumn<String> get changesToken => $composableBuilder(
    column: $table.changesToken,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get oldestImportedAtUtc => $composableBuilder(
    column: $table.oldestImportedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAttemptAtUtc => $composableBuilder(
    column: $table.lastAttemptAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get skippedCount => $composableBuilder(
    column: $table.skippedCount,
    builder: (column) => column,
  );
}

class $$HealthSyncStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HealthSyncStatesTable,
          HealthSyncStateRow,
          $$HealthSyncStatesTableFilterComposer,
          $$HealthSyncStatesTableOrderingComposer,
          $$HealthSyncStatesTableAnnotationComposer,
          $$HealthSyncStatesTableCreateCompanionBuilder,
          $$HealthSyncStatesTableUpdateCompanionBuilder,
          (
            HealthSyncStateRow,
            BaseReferences<
              _$AppDatabase,
              $HealthSyncStatesTable,
              HealthSyncStateRow
            >,
          ),
          HealthSyncStateRow,
          PrefetchHooks Function()
        > {
  $$HealthSyncStatesTableTableManager(
    _$AppDatabase db,
    $HealthSyncStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthSyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthSyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthSyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> metric = const Value.absent(),
                Value<String?> changesToken = const Value.absent(),
                Value<DateTime?> oldestImportedAtUtc = const Value.absent(),
                Value<DateTime?> lastAttemptAtUtc = const Value.absent(),
                Value<DateTime?> lastSuccessAtUtc = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> skippedCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthSyncStatesCompanion(
                metric: metric,
                changesToken: changesToken,
                oldestImportedAtUtc: oldestImportedAtUtc,
                lastAttemptAtUtc: lastAttemptAtUtc,
                lastSuccessAtUtc: lastSuccessAtUtc,
                lastErrorCode: lastErrorCode,
                skippedCount: skippedCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String metric,
                Value<String?> changesToken = const Value.absent(),
                Value<DateTime?> oldestImportedAtUtc = const Value.absent(),
                Value<DateTime?> lastAttemptAtUtc = const Value.absent(),
                Value<DateTime?> lastSuccessAtUtc = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> skippedCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HealthSyncStatesCompanion.insert(
                metric: metric,
                changesToken: changesToken,
                oldestImportedAtUtc: oldestImportedAtUtc,
                lastAttemptAtUtc: lastAttemptAtUtc,
                lastSuccessAtUtc: lastSuccessAtUtc,
                lastErrorCode: lastErrorCode,
                skippedCount: skippedCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HealthSyncStatesTable, HealthSyncStateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $HealthSyncStatesTable,
                    HealthSyncStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HealthSyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HealthSyncStatesTable,
      HealthSyncStateRow,
      $$HealthSyncStatesTableFilterComposer,
      $$HealthSyncStatesTableOrderingComposer,
      $$HealthSyncStatesTableAnnotationComposer,
      $$HealthSyncStatesTableCreateCompanionBuilder,
      $$HealthSyncStatesTableUpdateCompanionBuilder,
      (
        HealthSyncStateRow,
        BaseReferences<
          _$AppDatabase,
          $HealthSyncStatesTable,
          HealthSyncStateRow
        >,
      ),
      HealthSyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$DeviceUsageBucketsTableCreateCompanionBuilder =
    DeviceUsageBucketsCompanion Function({
      required DateTime bucketStartUtc,
      required String bucketStartTimeZone,
      required int bucketStartUtcOffsetMinutes,
      Value<String?> missingReason,
      Value<int?> screenOnSeconds,
      Value<int?> unlockCount,
      Value<int?> appSwitchCount,
      Value<int?> workSeconds,
      Value<int?> communicationSeconds,
      Value<int?> socialSeconds,
      Value<int?> videoSeconds,
      Value<int?> gamesSeconds,
      Value<int?> browserSeconds,
      Value<int?> productivitySeconds,
      Value<int?> healthSeconds,
      Value<int?> navigationSeconds,
      Value<int?> otherSeconds,
      required DateTime computedAtUtc,
      required int version,
      Value<int?> syncedVersion,
      Value<int?> rejectedVersion,
      Value<String?> rejectedCode,
      Value<int> rowid,
    });
typedef $$DeviceUsageBucketsTableUpdateCompanionBuilder =
    DeviceUsageBucketsCompanion Function({
      Value<DateTime> bucketStartUtc,
      Value<String> bucketStartTimeZone,
      Value<int> bucketStartUtcOffsetMinutes,
      Value<String?> missingReason,
      Value<int?> screenOnSeconds,
      Value<int?> unlockCount,
      Value<int?> appSwitchCount,
      Value<int?> workSeconds,
      Value<int?> communicationSeconds,
      Value<int?> socialSeconds,
      Value<int?> videoSeconds,
      Value<int?> gamesSeconds,
      Value<int?> browserSeconds,
      Value<int?> productivitySeconds,
      Value<int?> healthSeconds,
      Value<int?> navigationSeconds,
      Value<int?> otherSeconds,
      Value<DateTime> computedAtUtc,
      Value<int> version,
      Value<int?> syncedVersion,
      Value<int?> rejectedVersion,
      Value<String?> rejectedCode,
      Value<int> rowid,
    });

class $$DeviceUsageBucketsTableFilterComposer
    extends Composer<_$AppDatabase, $DeviceUsageBucketsTable> {
  $$DeviceUsageBucketsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get bucketStartUtc => $composableBuilder(
    column: $table.bucketStartUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bucketStartTimeZone => $composableBuilder(
    column: $table.bucketStartTimeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bucketStartUtcOffsetMinutes => $composableBuilder(
    column: $table.bucketStartUtcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get missingReason => $composableBuilder(
    column: $table.missingReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get screenOnSeconds => $composableBuilder(
    column: $table.screenOnSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unlockCount => $composableBuilder(
    column: $table.unlockCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appSwitchCount => $composableBuilder(
    column: $table.appSwitchCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get workSeconds => $composableBuilder(
    column: $table.workSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get communicationSeconds => $composableBuilder(
    column: $table.communicationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get socialSeconds => $composableBuilder(
    column: $table.socialSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get videoSeconds => $composableBuilder(
    column: $table.videoSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gamesSeconds => $composableBuilder(
    column: $table.gamesSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get browserSeconds => $composableBuilder(
    column: $table.browserSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productivitySeconds => $composableBuilder(
    column: $table.productivitySeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get healthSeconds => $composableBuilder(
    column: $table.healthSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get navigationSeconds => $composableBuilder(
    column: $table.navigationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get otherSeconds => $composableBuilder(
    column: $table.otherSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get computedAtUtc => $composableBuilder(
    column: $table.computedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rejectedVersion => $composableBuilder(
    column: $table.rejectedVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rejectedCode => $composableBuilder(
    column: $table.rejectedCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeviceUsageBucketsTableOrderingComposer
    extends Composer<_$AppDatabase, $DeviceUsageBucketsTable> {
  $$DeviceUsageBucketsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get bucketStartUtc => $composableBuilder(
    column: $table.bucketStartUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bucketStartTimeZone => $composableBuilder(
    column: $table.bucketStartTimeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bucketStartUtcOffsetMinutes => $composableBuilder(
    column: $table.bucketStartUtcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get missingReason => $composableBuilder(
    column: $table.missingReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get screenOnSeconds => $composableBuilder(
    column: $table.screenOnSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unlockCount => $composableBuilder(
    column: $table.unlockCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appSwitchCount => $composableBuilder(
    column: $table.appSwitchCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get workSeconds => $composableBuilder(
    column: $table.workSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get communicationSeconds => $composableBuilder(
    column: $table.communicationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get socialSeconds => $composableBuilder(
    column: $table.socialSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get videoSeconds => $composableBuilder(
    column: $table.videoSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gamesSeconds => $composableBuilder(
    column: $table.gamesSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get browserSeconds => $composableBuilder(
    column: $table.browserSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productivitySeconds => $composableBuilder(
    column: $table.productivitySeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get healthSeconds => $composableBuilder(
    column: $table.healthSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get navigationSeconds => $composableBuilder(
    column: $table.navigationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get otherSeconds => $composableBuilder(
    column: $table.otherSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get computedAtUtc => $composableBuilder(
    column: $table.computedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rejectedVersion => $composableBuilder(
    column: $table.rejectedVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rejectedCode => $composableBuilder(
    column: $table.rejectedCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeviceUsageBucketsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeviceUsageBucketsTable> {
  $$DeviceUsageBucketsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get bucketStartUtc => $composableBuilder(
    column: $table.bucketStartUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bucketStartTimeZone => $composableBuilder(
    column: $table.bucketStartTimeZone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bucketStartUtcOffsetMinutes => $composableBuilder(
    column: $table.bucketStartUtcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get missingReason => $composableBuilder(
    column: $table.missingReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get screenOnSeconds => $composableBuilder(
    column: $table.screenOnSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unlockCount => $composableBuilder(
    column: $table.unlockCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appSwitchCount => $composableBuilder(
    column: $table.appSwitchCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get workSeconds => $composableBuilder(
    column: $table.workSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get communicationSeconds => $composableBuilder(
    column: $table.communicationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get socialSeconds => $composableBuilder(
    column: $table.socialSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get videoSeconds => $composableBuilder(
    column: $table.videoSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gamesSeconds => $composableBuilder(
    column: $table.gamesSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get browserSeconds => $composableBuilder(
    column: $table.browserSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get productivitySeconds => $composableBuilder(
    column: $table.productivitySeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get healthSeconds => $composableBuilder(
    column: $table.healthSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get navigationSeconds => $composableBuilder(
    column: $table.navigationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get otherSeconds => $composableBuilder(
    column: $table.otherSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get computedAtUtc => $composableBuilder(
    column: $table.computedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get syncedVersion => $composableBuilder(
    column: $table.syncedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rejectedVersion => $composableBuilder(
    column: $table.rejectedVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rejectedCode => $composableBuilder(
    column: $table.rejectedCode,
    builder: (column) => column,
  );
}

class $$DeviceUsageBucketsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeviceUsageBucketsTable,
          DeviceUsageBucketRow,
          $$DeviceUsageBucketsTableFilterComposer,
          $$DeviceUsageBucketsTableOrderingComposer,
          $$DeviceUsageBucketsTableAnnotationComposer,
          $$DeviceUsageBucketsTableCreateCompanionBuilder,
          $$DeviceUsageBucketsTableUpdateCompanionBuilder,
          (
            DeviceUsageBucketRow,
            BaseReferences<
              _$AppDatabase,
              $DeviceUsageBucketsTable,
              DeviceUsageBucketRow
            >,
          ),
          DeviceUsageBucketRow,
          PrefetchHooks Function()
        > {
  $$DeviceUsageBucketsTableTableManager(
    _$AppDatabase db,
    $DeviceUsageBucketsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceUsageBucketsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceUsageBucketsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceUsageBucketsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> bucketStartUtc = const Value.absent(),
                Value<String> bucketStartTimeZone = const Value.absent(),
                Value<int> bucketStartUtcOffsetMinutes = const Value.absent(),
                Value<String?> missingReason = const Value.absent(),
                Value<int?> screenOnSeconds = const Value.absent(),
                Value<int?> unlockCount = const Value.absent(),
                Value<int?> appSwitchCount = const Value.absent(),
                Value<int?> workSeconds = const Value.absent(),
                Value<int?> communicationSeconds = const Value.absent(),
                Value<int?> socialSeconds = const Value.absent(),
                Value<int?> videoSeconds = const Value.absent(),
                Value<int?> gamesSeconds = const Value.absent(),
                Value<int?> browserSeconds = const Value.absent(),
                Value<int?> productivitySeconds = const Value.absent(),
                Value<int?> healthSeconds = const Value.absent(),
                Value<int?> navigationSeconds = const Value.absent(),
                Value<int?> otherSeconds = const Value.absent(),
                Value<DateTime> computedAtUtc = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> syncedVersion = const Value.absent(),
                Value<int?> rejectedVersion = const Value.absent(),
                Value<String?> rejectedCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeviceUsageBucketsCompanion(
                bucketStartUtc: bucketStartUtc,
                bucketStartTimeZone: bucketStartTimeZone,
                bucketStartUtcOffsetMinutes: bucketStartUtcOffsetMinutes,
                missingReason: missingReason,
                screenOnSeconds: screenOnSeconds,
                unlockCount: unlockCount,
                appSwitchCount: appSwitchCount,
                workSeconds: workSeconds,
                communicationSeconds: communicationSeconds,
                socialSeconds: socialSeconds,
                videoSeconds: videoSeconds,
                gamesSeconds: gamesSeconds,
                browserSeconds: browserSeconds,
                productivitySeconds: productivitySeconds,
                healthSeconds: healthSeconds,
                navigationSeconds: navigationSeconds,
                otherSeconds: otherSeconds,
                computedAtUtc: computedAtUtc,
                version: version,
                syncedVersion: syncedVersion,
                rejectedVersion: rejectedVersion,
                rejectedCode: rejectedCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime bucketStartUtc,
                required String bucketStartTimeZone,
                required int bucketStartUtcOffsetMinutes,
                Value<String?> missingReason = const Value.absent(),
                Value<int?> screenOnSeconds = const Value.absent(),
                Value<int?> unlockCount = const Value.absent(),
                Value<int?> appSwitchCount = const Value.absent(),
                Value<int?> workSeconds = const Value.absent(),
                Value<int?> communicationSeconds = const Value.absent(),
                Value<int?> socialSeconds = const Value.absent(),
                Value<int?> videoSeconds = const Value.absent(),
                Value<int?> gamesSeconds = const Value.absent(),
                Value<int?> browserSeconds = const Value.absent(),
                Value<int?> productivitySeconds = const Value.absent(),
                Value<int?> healthSeconds = const Value.absent(),
                Value<int?> navigationSeconds = const Value.absent(),
                Value<int?> otherSeconds = const Value.absent(),
                required DateTime computedAtUtc,
                required int version,
                Value<int?> syncedVersion = const Value.absent(),
                Value<int?> rejectedVersion = const Value.absent(),
                Value<String?> rejectedCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeviceUsageBucketsCompanion.insert(
                bucketStartUtc: bucketStartUtc,
                bucketStartTimeZone: bucketStartTimeZone,
                bucketStartUtcOffsetMinutes: bucketStartUtcOffsetMinutes,
                missingReason: missingReason,
                screenOnSeconds: screenOnSeconds,
                unlockCount: unlockCount,
                appSwitchCount: appSwitchCount,
                workSeconds: workSeconds,
                communicationSeconds: communicationSeconds,
                socialSeconds: socialSeconds,
                videoSeconds: videoSeconds,
                gamesSeconds: gamesSeconds,
                browserSeconds: browserSeconds,
                productivitySeconds: productivitySeconds,
                healthSeconds: healthSeconds,
                navigationSeconds: navigationSeconds,
                otherSeconds: otherSeconds,
                computedAtUtc: computedAtUtc,
                version: version,
                syncedVersion: syncedVersion,
                rejectedVersion: rejectedVersion,
                rejectedCode: rejectedCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeviceUsageBucketsTable, DeviceUsageBucketRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DeviceUsageBucketsTable,
                    DeviceUsageBucketRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeviceUsageBucketsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeviceUsageBucketsTable,
      DeviceUsageBucketRow,
      $$DeviceUsageBucketsTableFilterComposer,
      $$DeviceUsageBucketsTableOrderingComposer,
      $$DeviceUsageBucketsTableAnnotationComposer,
      $$DeviceUsageBucketsTableCreateCompanionBuilder,
      $$DeviceUsageBucketsTableUpdateCompanionBuilder,
      (
        DeviceUsageBucketRow,
        BaseReferences<
          _$AppDatabase,
          $DeviceUsageBucketsTable,
          DeviceUsageBucketRow
        >,
      ),
      DeviceUsageBucketRow,
      PrefetchHooks Function()
    >;
typedef $$DeviceUsageStatesTableCreateCompanionBuilder =
    DeviceUsageStatesCompanion Function({
      Value<int> id,
      Value<DateTime?> firstMeasuredAtUtc,
      Value<DateTime?> processedUntilUtc,
      Value<DateTime?> lastRunAtUtc,
      Value<DateTime?> lastSuccessAtUtc,
      Value<String?> lastErrorCode,
    });
typedef $$DeviceUsageStatesTableUpdateCompanionBuilder =
    DeviceUsageStatesCompanion Function({
      Value<int> id,
      Value<DateTime?> firstMeasuredAtUtc,
      Value<DateTime?> processedUntilUtc,
      Value<DateTime?> lastRunAtUtc,
      Value<DateTime?> lastSuccessAtUtc,
      Value<String?> lastErrorCode,
    });

class $$DeviceUsageStatesTableFilterComposer
    extends Composer<_$AppDatabase, $DeviceUsageStatesTable> {
  $$DeviceUsageStatesTableFilterComposer({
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

  ColumnFilters<DateTime> get firstMeasuredAtUtc => $composableBuilder(
    column: $table.firstMeasuredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get processedUntilUtc => $composableBuilder(
    column: $table.processedUntilUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastRunAtUtc => $composableBuilder(
    column: $table.lastRunAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeviceUsageStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $DeviceUsageStatesTable> {
  $$DeviceUsageStatesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get firstMeasuredAtUtc => $composableBuilder(
    column: $table.firstMeasuredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get processedUntilUtc => $composableBuilder(
    column: $table.processedUntilUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastRunAtUtc => $composableBuilder(
    column: $table.lastRunAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeviceUsageStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeviceUsageStatesTable> {
  $$DeviceUsageStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get firstMeasuredAtUtc => $composableBuilder(
    column: $table.firstMeasuredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get processedUntilUtc => $composableBuilder(
    column: $table.processedUntilUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastRunAtUtc => $composableBuilder(
    column: $table.lastRunAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );
}

class $$DeviceUsageStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeviceUsageStatesTable,
          DeviceUsageStateRow,
          $$DeviceUsageStatesTableFilterComposer,
          $$DeviceUsageStatesTableOrderingComposer,
          $$DeviceUsageStatesTableAnnotationComposer,
          $$DeviceUsageStatesTableCreateCompanionBuilder,
          $$DeviceUsageStatesTableUpdateCompanionBuilder,
          (
            DeviceUsageStateRow,
            BaseReferences<
              _$AppDatabase,
              $DeviceUsageStatesTable,
              DeviceUsageStateRow
            >,
          ),
          DeviceUsageStateRow,
          PrefetchHooks Function()
        > {
  $$DeviceUsageStatesTableTableManager(
    _$AppDatabase db,
    $DeviceUsageStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceUsageStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceUsageStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceUsageStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> firstMeasuredAtUtc = const Value.absent(),
                Value<DateTime?> processedUntilUtc = const Value.absent(),
                Value<DateTime?> lastRunAtUtc = const Value.absent(),
                Value<DateTime?> lastSuccessAtUtc = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
              }) => DeviceUsageStatesCompanion(
                id: id,
                firstMeasuredAtUtc: firstMeasuredAtUtc,
                processedUntilUtc: processedUntilUtc,
                lastRunAtUtc: lastRunAtUtc,
                lastSuccessAtUtc: lastSuccessAtUtc,
                lastErrorCode: lastErrorCode,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> firstMeasuredAtUtc = const Value.absent(),
                Value<DateTime?> processedUntilUtc = const Value.absent(),
                Value<DateTime?> lastRunAtUtc = const Value.absent(),
                Value<DateTime?> lastSuccessAtUtc = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
              }) => DeviceUsageStatesCompanion.insert(
                id: id,
                firstMeasuredAtUtc: firstMeasuredAtUtc,
                processedUntilUtc: processedUntilUtc,
                lastRunAtUtc: lastRunAtUtc,
                lastSuccessAtUtc: lastSuccessAtUtc,
                lastErrorCode: lastErrorCode,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeviceUsageStatesTable, DeviceUsageStateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DeviceUsageStatesTable,
                    DeviceUsageStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeviceUsageStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeviceUsageStatesTable,
      DeviceUsageStateRow,
      $$DeviceUsageStatesTableFilterComposer,
      $$DeviceUsageStatesTableOrderingComposer,
      $$DeviceUsageStatesTableAnnotationComposer,
      $$DeviceUsageStatesTableCreateCompanionBuilder,
      $$DeviceUsageStatesTableUpdateCompanionBuilder,
      (
        DeviceUsageStateRow,
        BaseReferences<
          _$AppDatabase,
          $DeviceUsageStatesTable,
          DeviceUsageStateRow
        >,
      ),
      DeviceUsageStateRow,
      PrefetchHooks Function()
    >;
typedef $$SyncCategoryStatesTableCreateCompanionBuilder =
    SyncCategoryStatesCompanion Function({
      required String category,
      Value<DateTime?> lastAttemptAtUtc,
      Value<DateTime?> lastSuccessAtUtc,
      Value<String?> lastErrorCode,
      Value<int> rowid,
    });
typedef $$SyncCategoryStatesTableUpdateCompanionBuilder =
    SyncCategoryStatesCompanion Function({
      Value<String> category,
      Value<DateTime?> lastAttemptAtUtc,
      Value<DateTime?> lastSuccessAtUtc,
      Value<String?> lastErrorCode,
      Value<int> rowid,
    });

class $$SyncCategoryStatesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncCategoryStatesTable> {
  $$SyncCategoryStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAtUtc => $composableBuilder(
    column: $table.lastAttemptAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncCategoryStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncCategoryStatesTable> {
  $$SyncCategoryStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAtUtc => $composableBuilder(
    column: $table.lastAttemptAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncCategoryStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncCategoryStatesTable> {
  $$SyncCategoryStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAttemptAtUtc => $composableBuilder(
    column: $table.lastAttemptAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );
}

class $$SyncCategoryStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncCategoryStatesTable,
          SyncCategoryStateRow,
          $$SyncCategoryStatesTableFilterComposer,
          $$SyncCategoryStatesTableOrderingComposer,
          $$SyncCategoryStatesTableAnnotationComposer,
          $$SyncCategoryStatesTableCreateCompanionBuilder,
          $$SyncCategoryStatesTableUpdateCompanionBuilder,
          (
            SyncCategoryStateRow,
            BaseReferences<
              _$AppDatabase,
              $SyncCategoryStatesTable,
              SyncCategoryStateRow
            >,
          ),
          SyncCategoryStateRow,
          PrefetchHooks Function()
        > {
  $$SyncCategoryStatesTableTableManager(
    _$AppDatabase db,
    $SyncCategoryStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncCategoryStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncCategoryStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncCategoryStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> category = const Value.absent(),
                Value<DateTime?> lastAttemptAtUtc = const Value.absent(),
                Value<DateTime?> lastSuccessAtUtc = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCategoryStatesCompanion(
                category: category,
                lastAttemptAtUtc: lastAttemptAtUtc,
                lastSuccessAtUtc: lastSuccessAtUtc,
                lastErrorCode: lastErrorCode,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String category,
                Value<DateTime?> lastAttemptAtUtc = const Value.absent(),
                Value<DateTime?> lastSuccessAtUtc = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncCategoryStatesCompanion.insert(
                category: category,
                lastAttemptAtUtc: lastAttemptAtUtc,
                lastSuccessAtUtc: lastSuccessAtUtc,
                lastErrorCode: lastErrorCode,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncCategoryStatesTable, SyncCategoryStateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncCategoryStatesTable,
                    SyncCategoryStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncCategoryStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncCategoryStatesTable,
      SyncCategoryStateRow,
      $$SyncCategoryStatesTableFilterComposer,
      $$SyncCategoryStatesTableOrderingComposer,
      $$SyncCategoryStatesTableAnnotationComposer,
      $$SyncCategoryStatesTableCreateCompanionBuilder,
      $$SyncCategoryStatesTableUpdateCompanionBuilder,
      (
        SyncCategoryStateRow,
        BaseReferences<
          _$AppDatabase,
          $SyncCategoryStatesTable,
          SyncCategoryStateRow
        >,
      ),
      SyncCategoryStateRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LocalSettingsTableTableManager get localSettings =>
      $$LocalSettingsTableTableManager(_db, _db.localSettings);
  $$ConsentDecisionsTableTableManager get consentDecisions =>
      $$ConsentDecisionsTableTableManager(_db, _db.consentDecisions);
  $$OutboxOperationsTableTableManager get outboxOperations =>
      $$OutboxOperationsTableTableManager(_db, _db.outboxOperations);
  $$CheckInsTableTableManager get checkIns =>
      $$CheckInsTableTableManager(_db, _db.checkIns);
  $$LifeEventsTableTableManager get lifeEvents =>
      $$LifeEventsTableTableManager(_db, _db.lifeEvents);
  $$HealthRecordsTableTableManager get healthRecords =>
      $$HealthRecordsTableTableManager(_db, _db.healthRecords);
  $$HealthSyncStatesTableTableManager get healthSyncStates =>
      $$HealthSyncStatesTableTableManager(_db, _db.healthSyncStates);
  $$DeviceUsageBucketsTableTableManager get deviceUsageBuckets =>
      $$DeviceUsageBucketsTableTableManager(_db, _db.deviceUsageBuckets);
  $$DeviceUsageStatesTableTableManager get deviceUsageStates =>
      $$DeviceUsageStatesTableTableManager(_db, _db.deviceUsageStates);
  $$SyncCategoryStatesTableTableManager get syncCategoryStates =>
      $$SyncCategoryStatesTableTableManager(_db, _db.syncCategoryStates);
}
