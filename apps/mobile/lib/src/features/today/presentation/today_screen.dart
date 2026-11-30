import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../app/widgets/placeholder_view.dart';
import '../../check_in/presentation/check_in_screen.dart';
import '../../life_events/presentation/quick_log_card.dart';
import '../../life_events/presentation/today_events_card.dart';

/// Today: the check-in card, quick actions for lifestyle events and the
/// day's events, then a placeholder until the rhythm engine adds estimates. The disclaimer is shown from the start (AGENTS.md rules 1, 2).
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderView(
      title: l10n.navToday,
      icon: Icons.wb_sunny_outlined,
      description: l10n.todayPlaceholder,
      header: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TodayCheckInCard(),
          SizedBox(height: 16),
          TodayQuickLogCard(),
          SizedBox(height: 16),
          TodayEventsCard(),
        ],
      ),
      footer: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.disclaimer)),
            ],
          ),
        ),
      ),
    );
  }
}
