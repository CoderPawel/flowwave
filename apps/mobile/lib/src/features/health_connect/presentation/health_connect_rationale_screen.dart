import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/routes.dart';
import '../domain/health_metric.dart';
import 'health_connect_labels.dart';

/// FlowWave's privacy rationale for Health Connect (decision 0018). Health
/// Connect links here from its permission screen; it is also shown before
/// connecting.
class HealthConnectRationaleScreen extends StatelessWidget {
  const HealthConnectRationaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.healthRationaleTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.today),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(l10n.healthRationaleIntro, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            const HealthPurposeList(),
            const SizedBox(height: 16),
            for (final point in [
              l10n.healthRationaleReadOnly,
              l10n.healthRationaleOnPhone,
              l10n.healthRationaleNotRead,
              l10n.healthRationaleWithdraw,
              l10n.healthNotMedical,
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_circle_outline, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(point)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Each type FlowWave reads and what it is used for.
class HealthPurposeList extends StatelessWidget {
  const HealthPurposeList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final metric in HealthMetric.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(healthMetricIcon(metric)),
            title: Text(healthMetricLabel(l10n, metric)),
            subtitle: Text(healthMetricPurpose(l10n, metric)),
          ),
      ],
    );
  }
}
