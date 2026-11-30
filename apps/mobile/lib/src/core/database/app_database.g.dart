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

  /// `pending`, or `rejected` when the API refused it for good.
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

  /// `meal`, `caffeine`, `exercise`, `rest` or `focus`. Never changes.
  final String type;

  /// Meal size, drink, exercise intensity or kind of rest; `null` for focus.
  final String? choice;

  /// Caffeine only; `null` when left out.
  final String? amount;

  /// When it happened, or started.
  final DateTime startAtUtc;
  final String startTimeZone;
  final int startUtcOffsetMinutes;

  /// End of exercise, rest and a stopped focus session.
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
  late final Index lifeEventsStartAt = Index(
    'life_events_start_at',
    'CREATE INDEX life_events_start_at ON life_events (start_at_utc)',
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
    lifeEventsStartAt,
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
}
