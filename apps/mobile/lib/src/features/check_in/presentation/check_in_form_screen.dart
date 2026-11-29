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
import '../../../core/ids.dart';
import '../domain/check_in.dart';
import '../domain/check_in_rules.dart';
import 'check_in_labels.dart';
import 'scale_selector.dart';

/// The check-in form: three taps and Save (decision 0016). Without
/// [checkInId] it starts a new check-in, unless the latest one can still be
/// edited; then it opens that one, so a reminder and a manual check-in a
/// minute apart do not create two.
class CheckInFormScreen extends ConsumerStatefulWidget {
  const CheckInFormScreen({super.key, this.checkInId});

  final String? checkInId;

  @override
  ConsumerState<CheckInFormScreen> createState() => _CheckInFormScreenState();
}

enum _Mode { loading, form, notFound }

class _CheckInFormScreenState extends ConsumerState<CheckInFormScreen> {
  _Mode _mode = _Mode.loading;

  /// Created when the form opens, so saving twice saves one check-in.
  late String _id;
  CheckIn? _existing;
  bool _reopened = false;
  bool _windowClosed = false;
  bool _saving = false;

  final Map<CheckInScale, int?> _values = {
    for (final scale in CheckInScale.values) scale: null,
  };
  final TextEditingController _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repository = ref.read(checkInRepositoryProvider);
    final now = ref.read(zonedClockProvider).nowUtc();
    final requested = widget.checkInId;
    final existing = requested == null
        ? await repository.latestEditable(now)
        : await repository.find(requested);
    if (!mounted) return;
    setState(() {
      if (requested != null && existing == null) {
        _mode = _Mode.notFound;
        return;
      }
      _mode = _Mode.form;
      _existing = existing;
      _reopened = requested == null && existing != null;
      _id = existing?.id ?? newUuid();
      if (existing != null) {
        final v = existing.values;
        _values
          ..[CheckInScale.energy] = v.energy
          ..[CheckInScale.focus] = v.focus
          ..[CheckInScale.overload] = v.overload
          ..[CheckInScale.mood] = v.mood
          ..[CheckInScale.sleepiness] = v.sleepiness
          ..[CheckInScale.stress] = v.stress;
        _note.text = v.note ?? '';
        _windowClosed = !existing.isEditableAt(now);
      }
    });
  }

  bool get _complete => [
    CheckInScale.energy,
    CheckInScale.focus,
    CheckInScale.overload,
  ].every((scale) => _values[scale] != null);

  bool get _canSave => _complete && !_saving && !_windowClosed;

  Future<void> _save() async {
    if (!_canSave) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final keepMessage = MediaQuery.accessibleNavigationOf(context);
    setState(() => _saving = true);
    try {
      final result = await ref
          .read(checkInRepositoryProvider)
          .save(
            _id,
            CheckInValues(
              energy: _values[CheckInScale.energy]!,
              focus: _values[CheckInScale.focus]!,
              overload: _values[CheckInScale.overload]!,
              mood: _values[CheckInScale.mood],
              sleepiness: _values[CheckInScale.sleepiness],
              stress: _values[CheckInScale.stress],
              note: _note.text,
            ),
          );
      unawaited(HapticFeedback.mediumImpact());
      final now = ref.read(zonedClockProvider).nowUtc();
      final message = !result.changed
          ? l10n.checkInUnchanged
          : result.created
          ? l10n.checkInSaved
          : l10n.checkInUpdated;
      // The snack bar is a live region, so screen readers announce it. With a
      // screen reader it stays until dismissed, so the Edit action is
      // reachable.
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: keepMessage,
            duration: const Duration(seconds: 6),
            action: result.checkIn.isEditableAt(now)
                ? SnackBarAction(
                    label: l10n.checkInEdit,
                    onPressed: () =>
                        router.push(Routes.editCheckIn(result.checkIn.id)),
                  )
                : null,
          ),
        );
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(Routes.today);
      }
    } on CheckInEditWindowClosed {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _windowClosed = true;
      });
      messenger.showSnackBar(SnackBar(content: Text(l10n.checkInWindowClosed)));
    } on CheckInRuleViolation {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorValidation)));
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text(failureMessage(l10n, mapError(error)))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final editing = _existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? l10n.checkInEditTitle : l10n.checkInFormTitle),
      ),
      body: SafeArea(
        child: switch (_mode) {
          _Mode.loading => const Center(child: CircularProgressIndicator()),
          _Mode.notFound => Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.checkInNotFound),
          ),
          _Mode.form => _form(context, l10n),
        },
      ),
      bottomNavigationBar: _mode == _Mode.form ? _saveBar(l10n) : null,
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final existing = _existing;
    final enabled = !_windowClosed && !_saving;
    void select(CheckInScale scale, int? value) =>
        setState(() => _values[scale] = value);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (_windowClosed)
          _Notice(icon: Icons.lock_clock, text: l10n.checkInWindowClosed)
        else if (existing != null) ...[
          if (_reopened)
            _Notice(
              icon: Icons.history,
              text: l10n.checkInEditingRecent(
                formatCheckInTime(context, existing.recordedAt),
              ),
            ),
          _Notice(
            icon: Icons.timer_outlined,
            text: l10n.checkInEditableUntil(
              formatEditableUntil(context, existing),
            ),
          ),
        ] else
          Text(l10n.checkInIntro, style: theme.textTheme.bodyLarge),
        for (final scale in [
          CheckInScale.energy,
          CheckInScale.focus,
          CheckInScale.overload,
        ])
          ScaleSelector(
            scale: scale,
            value: _values[scale],
            enabled: enabled,
            onChanged: (value) => select(scale, value),
          ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            key: const ValueKey('check-in-more'),
            title: Text(l10n.checkInMore),
            subtitle: Text(l10n.checkInMoreHint),
            initiallyExpanded:
                existing != null &&
                (existing.values.mood != null ||
                    existing.values.sleepiness != null ||
                    existing.values.stress != null ||
                    existing.values.note != null),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              for (final scale in [
                CheckInScale.mood,
                CheckInScale.sleepiness,
                CheckInScale.stress,
              ])
                ScaleSelector(
                  scale: scale,
                  value: _values[scale],
                  enabled: enabled,
                  onChanged: (value) => select(scale, value),
                ),
              Text(
                l10n.checkInOptionalClearHint,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('check-in-note'),
                controller: _note,
                enabled: enabled,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: const [
                  _CodePointLimit(checkInNoteMaxCharacters),
                ],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.checkInNote,
                  helperText: l10n.checkInNoteHelper,
                  helperMaxLines: 2,
                  counterText: l10n.checkInNoteCounter(
                    codePointLength(_note.text),
                    checkInNoteMaxCharacters,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _saveBar(AppLocalizations l10n) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_complete && !_windowClosed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.checkInSaveHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            FilledButton.icon(
              key: const ValueKey('check-in-save'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: _canSave ? _save : null,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(l10n.checkInSave),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// Limits the note in code points, the unit the API counts, rather than
/// UTF-16 units or grapheme clusters.
class _CodePointLimit extends TextInputFormatter {
  const _CodePointLimit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => codePointLength(newValue.text) > max ? oldValue : newValue;
}
