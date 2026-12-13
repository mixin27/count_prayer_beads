import 'package:material_ui/material_ui.dart';

import '../../design_system/theme.dart';
import '../../design_system/tokens.dart';
import '../../l10n/gen/app_localizations.dart';

/// Placeholder until this feature is built in Phase 1.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.historyTitle)),
      body: Padding(
        padding: const EdgeInsets.all(CalmSpace.s4),
        child: Text(
          l.comingSoon,
          style: CalmText.body.copyWith(color: context.calm.textSecondary),
        ),
      ),
    );
  }
}
