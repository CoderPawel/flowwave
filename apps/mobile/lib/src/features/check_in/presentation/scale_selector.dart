import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../domain/check_in_rules.dart';
import 'check_in_labels.dart';

/// One scale as a grid of large buttons, five per row, so a value is one tap
/// (decision 0016). Nothing is preselected. Tapping the selected value of an
/// optional scale clears it.
class ScaleSelector extends StatelessWidget {
  const ScaleSelector({
    super.key,
    required this.scale,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  static const double buttonHeight = 56;
  static const int perRow = 5;

  final CheckInScale scale;
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final labels = scaleLabels(l10n, scale);
    final options = scale.options;
    final anchorStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(labels.name, style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: 4),
          ExcludeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${scale.min} = ${labels.low}',
                    style: anchorStyle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${scale.max} = ${labels.high}',
                    style: anchorStyle,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (var start = 0; start < options.length; start += perRow)
            Row(
              children: [
                for (final option in options.skip(start).take(perRow))
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: _ScaleButton(
                        key: ValueKey('${scale.name}-$option'),
                        value: option,
                        label: scaleValueLabel(l10n, scale, option),
                        selected: option == value,
                        onTap: enabled
                            ? () => onChanged(
                                option == value && scale.isOptional
                                    ? null
                                    : option,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ScaleButton extends StatelessWidget {
  const _ScaleButton({
    super.key,
    required this.value,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int value;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    final background = selected
        ? colors.primary
        : colors.surfaceContainerHighest;
    final foreground = selected ? colors.onPrimary : colors.onSurface;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: selected ? colors.primary : colors.outline,
        width: selected ? 2 : 1,
      ),
    );
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.6,
        child: Material(
          color: background,
          shape: shape,
          child: InkWell(
            customBorder: shape,
            onTap: onTap,
            child: SizedBox(
              height: ScaleSelector.buttonHeight,
              child: Center(
                child: Text(
                  '$value',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.bold : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
