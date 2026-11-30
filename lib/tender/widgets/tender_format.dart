// Ajan 2 — ihale ekranlarında ortak metin / renk yardımcıları.
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../tender_tokens.dart';

const int _secPerMin = 60; // num-ok

String formatVolume(BuildContext context, double m3) {
  final locale = Localizations.localeOf(context).toString();
  return AppLocalizations.of(context)
      .coreVolumeM3(NumberFormat.decimalPattern(locale).format(m3.round()));
}

String formatDuration(BuildContext context, int sec) {
  final l = AppLocalizations.of(context);
  if (sec < _secPerMin) return l.coreDurationSec(sec);
  return l.coreDurationMinSec(sec ~/ _secPerMin, sec % _secPerMin);
}

String formatPercent(BuildContext context, double fraction) {
  final locale = Localizations.localeOf(context).toString();
  return NumberFormat('#,##0.#', locale).format(fraction * 100);
}

String profitLabel(AppLocalizations l, ProfitLevel level) => switch (level) {
  ProfitLevel.profit => l.tenderProfitProfit,
  ProfitLevel.breakEven => l.tenderProfitBreakEven,
  ProfitLevel.loss => l.tenderProfitLoss,
};

Color profitColor(ProfitLevel level) => switch (level) {
  ProfitLevel.profit => AppColors.profit,
  ProfitLevel.breakEven => AppColors.yellow,
  ProfitLevel.loss => AppColors.loss,
};

/// Neden alınamıyor: şantiye sınırı mı, filo mu. Alınabiliyorsa null.
String? blockedReason(
  AppLocalizations l,
  Economy economy,
  Tender tender,
  GameState state,
) {
  if (economy.canTake(tender, state)) return null;
  final openSites = state.jobs.where((j) => j.status != JobStatus.paid).length;
  if (openSites >= economy.maxConcurrentSites(state.company.level)) {
    return l.tenderBlockedSites;
  }
  return l.tenderBlockedFleet;
}

class TenderBadge extends StatelessWidget {
  const TenderBadge(this.text, {super.key, this.color = AppColors.yellow});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(TenderTokens.badgeRadius),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: TenderTokens.badgePadH,
        vertical: TenderTokens.badgePadV,
      ),
      child: Text(
        text,
        style: displayStyle(TenderTokens.smallText, color: AppColors.asphalt),
      ),
    ),
  );
}
