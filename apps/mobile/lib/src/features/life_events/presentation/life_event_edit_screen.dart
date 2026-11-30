import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/failure_messages.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/text/code_point_limit.dart';
import '../../../core/text/note.dart';
import '../../../core/time/zone_rules.dart';
import '../../../core/time/zoned_timestamp.dart';
import '../domain/life_event.dart';
import '../domain/life_event_repository.dart';
import '../domain/life_event_rules.dart';
import 'life_event_labels.dart';

enum _Mode { loading, notFound, form }

/// Edits one lifestyle event: the choice, the time, the duration (or a
/// focus session's or sleep's end), the caffeine amount and the note; or
/// deletes it. Events stay editable at any time (decision 0017).
/// [LifeEventEditScreen.newSleep] enters last night's sleep, prefilled with
/// the times of the last entry or 23:00 to 07:00 (decision 0018).
class LifeEventEditScreen extends ConsumerStatefulWidget {
  const LifeEventEditScreen({super.key, required String this.eventId});

  const LifeEventEditScreen.newSleep({super.key}) : eventId = null;

  /// `null` for a new sleep entry.
  final String? eventId;

  @override
  ConsumerState<LifeEventEditScreen> createState() =>
      _LifeEventEditScreenState();
}

class _LifeEventEditScreenState extends ConsumerState<LifeEventEditScreen> {
  final TextEditingController _note = TextEditingController();
  _Mode _mode = _Mode.loading;
  LifeEvent? _event;
  String? _choice;
  String? _amount;

  /// The time of a meal or caffeine, the end of exercise and rest, or the
  /// start of a focus session or sleep.
  late ZonedTimestamp _anchor;
  Duration? _duration;
  ZonedTimestamp? _focusEnd;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _isNew => widget.eventId == null;

  Future<void> _load() async {
    final id = widget.eventId;
    final event = id == null
        ? await _newSleep()
        : await ref.read(lifeEventRepositoryProvider).find(id);
    if (!mounted) return;
    if (event == null || event.details.deleted) {
      setState(() => _mode = _Mode.notFound);
      return;
    }
    final details = event.details;
    setState(() {
      _event = event;
      _choice = details.choice;
      _amount = details.amount;
      _note.text = details.note ?? '';
      if (event.type.hasDuration) {
        _anchor = details.endAt!;
        _duration = details.duration;
      } else {
        _anchor = details.startAt;
        _focusEnd = details.endAt;
      }
      _mode = _Mode.form;
    });
  }

  /// A draft for last night: the bedtime and wake time of the last entry,
  /// or 23:00 to 07:00, ending on the most recent such morning.
  Future<LifeEvent> _newSleep() async {
    final clock = ref.read(zonedClockProvider);
    final now = await clock.now();
    final last = await ref
        .read(lifeEventRepositoryProvider)
        .latestOfType(LifeEventType.sleep);
    final lastEnd = last?.details.endAt;
    final wakeWall = lastEnd == null ? null : wallClockOf(lastEnd);
    final length = last?.details.duration ?? const Duration(hours: 8);
    final today = wallClockOf(now);
    var wake = DateTime.utc(
      today.year,
      today.month,
      today.day,
      wakeWall?.hour ?? 7,
      wakeWall?.minute ?? 0,
    );
    if (wake.isAfter(today)) wake = wake.subtract(const Duration(days: 1));
    final endAt = zonedTimestampFromWallClock(
      now.timeZone,
      wake,
      fallbackOffsetMinutes: now.utcOffsetMinutes,
    );
    final startAt = zonedTimestampIn(
      now.timeZone,
      endAt.instant.subtract(length),
      fallbackOffsetMinutes: now.utcOffsetMinutes,
    );
    return LifeEvent(
      id: '',
      version: 0,
      details: LifeEventDetails(
        type: LifeEventType.sleep,
        startAt: startAt,
        endAt: endAt,
      ),
    );
  }

  LifeEventDetails _details(LifeEvent event) {
    final type = event.type;
    final base = event.details.copyWith(
      choice: _choice,
      amount: type == LifeEventType.caffeine ? _amount : null,
      note: _note.text,
    );
    if (type.hasDuration) {
      return base.copyWith(
        startAt: zonedTimestampIn(
          _anchor.timeZone,
          _anchor.instant.subtract(_duration!),
          fallbackOffsetMinutes: _anchor.utcOffsetMinutes,
        ),
        endAt: _anchor,
      );
    }
    return base.copyWith(startAt: _anchor, endAt: _focusEnd);
  }

  Future<void> _save() async {
    final event = _event;
    if (event == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final details = _details(event);
    final latest = ref
        .read(zonedClockProvider)
        .nowUtc()
        .add(lifeEventMaxClockSkew);
    if (details.startAt.instant.isAfter(latest) ||
        (details.endAt?.instant.isAfter(latest) ?? false)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.lifeEventInFuture)));
      return;
    }
    setState(() => _busy = true);
    try {
      if (_isNew) {
        await ref.read(lifeEventRepositoryProvider).create(details);
        unawaited(HapticFeedback.mediumImpact());
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                l10n.lifeEventLogged(lifeEventTypeLabel(l10n, event.type)),
              ),
            ),
          );
        _leave(router);
        return;
      }
      final saved = await ref
          .read(lifeEventRepositoryProvider)
          .save(event.id, details);
      unawaited(HapticFeedback.mediumImpact());
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              saved.version == event.version
                  ? l10n.lifeEventUnchanged
                  : l10n.lifeEventUpdated,
            ),
          ),
        );
      _leave(router);
    } on LifeEventRuleViolation catch (violation) {
      if (!mounted) return;
      setState(() => _busy = false);
      final message = violation.field != 'endAt'
          ? l10n.errorValidation
          : event.type == LifeEventType.sleep
          ? l10n.sleepInvalidLength
          : l10n.lifeEventInvalidEnd;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } on LifeEventNotFound {
      if (!mounted) return;
      setState(() => _mode = _Mode.notFound);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(failureMessage(l10n, mapError(error)))),
        );
    }
  }

  Future<void> _delete() async {
    final event = _event;
    if (event == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final keepMessage = MediaQuery.accessibleNavigationOf(context);
    final repository = ref.read(lifeEventRepositoryProvider);
    setState(() => _busy = true);
    try {
      final previous = await repository.delete(event.id);
      unawaited(HapticFeedback.mediumImpact());
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              l10n.lifeEventDeleted(
                lifeEventTitle(l10n, event.type, event.details.choice),
              ),
            ),
            persist: keepMessage,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: l10n.lifeEventUndo,
              onPressed: () => unawaited(
                repository
                    .restore(previous)
                    .then<void>(
                      (_) {},
                      onError: (Object error) => messenger
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              failureMessage(l10n, mapError(error)),
                            ),
                          ),
                        ),
                    ),
              ),
            ),
          ),
        );
      _leave(router);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(failureMessage(l10n, mapError(error)))),
        );
    }
  }

  void _leave(GoRouter router) {
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(Routes.today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.sleepNewTitle : l10n.lifeEventEditTitle),
      ),
      body: SafeArea(
        child: switch (_mode) {
          _Mode.loading => const Center(child: CircularProgressIndicator()),
          _Mode.notFound => Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.lifeEventNotFound),
          ),
          _Mode.form => _form(context, l10n, _event!),
        },
      ),
      bottomNavigationBar: _mode == _Mode.form ? _actions(l10n) : null,
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, LifeEvent event) {
    final theme = Theme.of(context);
    final type = event.type;
    final choices = lifeEventChoices[type]!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Icon(lifeEventIcon(type)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                lifeEventTypeLabel(l10n, type),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
        if (choices.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final choice in choices)
                ChoiceChip(
                  key: ValueKey('life-event-choice-$choice'),
                  label: Text(lifeEventTitle(l10n, type, choice)),
                  selected: _choice == choice,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => setState(() => _choice = choice),
                ),
            ],
          ),
        ],
        if (type == LifeEventType.caffeine) ...[
          const SizedBox(height: 16),
          Text(l10n.lifeEventAmount, style: theme.textTheme.labelLarge),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final amount in [null, ...caffeineAmounts])
                ChoiceChip(
                  key: ValueKey('life-event-amount-${amount ?? 'none'}'),
                  label: Text(caffeineAmountLabel(l10n, amount)),
                  selected: _amount == amount,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (_) => setState(() => _amount = amount),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        _DateTimeField(
          id: 'life-event-anchor',
          label: switch (type) {
            LifeEventType.meal || LifeEventType.caffeine => l10n.lifeEventTime,
            LifeEventType.exercise ||
            LifeEventType.rest => l10n.lifeEventFinishedAt,
            LifeEventType.focus => l10n.lifeEventStartedAt,
            LifeEventType.sleep => l10n.sleepWentToBed,
          },
          value: _anchor,
          onChanged: (value) => setState(() => _anchor = value),
        ),
        if (type.hasDuration) ...[
          const SizedBox(height: 16),
          _DurationField(
            type: type,
            value: _duration!,
            onChanged: (value) => setState(() => _duration = value),
          ),
        ],
        if ((type == LifeEventType.focus || type == LifeEventType.sleep) &&
            _focusEnd != null) ...[
          const SizedBox(height: 16),
          _DateTimeField(
            id: 'life-event-focus-end',
            label: type == LifeEventType.sleep
                ? l10n.sleepWokeUp
                : l10n.lifeEventEndedAt,
            value: _focusEnd!,
            onChanged: (value) => setState(() => _focusEnd = value),
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('life-event-note'),
          controller: _note,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: const [CodePointLimit(noteMaxCharacters)],
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.checkInNote,
            helperText: l10n.checkInNoteHelper,
            helperMaxLines: 2,
            counterText: l10n.checkInNoteCounter(
              codePointLength(_note.text),
              noteMaxCharacters,
            ),
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _actions(AppLocalizations l10n) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            if (!_isNew) ...[
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('life-event-delete'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: _busy ? null : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.lifeEventDelete),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('life-event-save'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: _busy ? null : _save,
                icon: const Icon(Icons.check),
                label: Text(l10n.lifeEventSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A date and a time in the zone the event was recorded in.
class _DateTimeField extends StatelessWidget {
  const _DateTimeField({
    required this.id,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  /// Prefix of the keys of the date and time buttons.
  final String id;
  final String label;
  final ZonedTimestamp value;
  final ValueChanged<ZonedTimestamp> onChanged;

  ZonedTimestamp _withWallClock(DateTime wallClock) =>
      zonedTimestampFromWallClock(
        value.timeZone,
        wallClock,
        fallbackOffsetMinutes: value.utcOffsetMinutes,
      );

  Future<void> _pickDate(BuildContext context) async {
    final wall = wallClockOf(value);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(wall.year, wall.month, wall.day),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null) return;
    onChanged(
      _withWallClock(
        DateTime(picked.year, picked.month, picked.day, wall.hour, wall.minute),
      ),
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final wall = wallClockOf(value);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: wall.hour, minute: wall.minute),
    );
    if (picked == null) return;
    onChanged(
      _withWallClock(
        DateTime(wall.year, wall.month, wall.day, picked.hour, picked.minute),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = formatEventDate(context, value);
    final time = formatEventTime(context, value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Semantics(
                label: l10n.lifeEventChangeDate(date),
                container: true,
                button: true,
                excludeSemantics: true,
                child: OutlinedButton.icon(
                  key: ValueKey('$id-date'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => _pickDate(context),
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(date),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                label: l10n.lifeEventChangeTime(time),
                container: true,
                button: true,
                excludeSemantics: true,
                child: OutlinedButton.icon(
                  key: ValueKey('$id-time'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => _pickTime(context),
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(time),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Duration of exercise or rest in whole minutes, in steps of five.
class _DurationField extends StatelessWidget {
  const _DurationField({
    required this.type,
    required this.value,
    required this.onChanged,
  });

  static const int _step = 5;

  final LifeEventType type;
  final Duration value;
  final ValueChanged<Duration> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bounds = lifeEventDurationMinutes[type]!;
    final minutes = (value.inSeconds / 60).round();
    void set(int next) =>
        onChanged(Duration(minutes: next.clamp(bounds.min, bounds.max)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.lifeEventDuration,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        Row(
          children: [
            IconButton.outlined(
              key: const ValueKey('life-event-shorter'),
              iconSize: 24,
              constraints: const BoxConstraints.tightFor(width: 56, height: 56),
              tooltip: l10n.lifeEventShorter,
              onPressed: minutes > bounds.min
                  ? () => set(minutes - _step)
                  : null,
              icon: const Icon(Icons.remove),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.lifeEventMinutes(minutes),
                  key: const ValueKey('life-event-duration'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            IconButton.outlined(
              key: const ValueKey('life-event-longer'),
              iconSize: 24,
              constraints: const BoxConstraints.tightFor(width: 56, height: 56),
              tooltip: l10n.lifeEventLonger,
              onPressed: minutes < bounds.max
                  ? () => set(minutes + _step)
                  : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }
}
