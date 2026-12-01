// Ajan 4 — Şirket sekmesinde "Müteahhitlik" bölümü (Bölüm 4.6, basit hâli):
// belge kilidi → arsalar → projeler (temel kazısı / kaba inşaat / satışa hazır).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../fleet_tokens.dart';
import '../logic/construction.dart';
import 'fleet_widgets.dart';

class ConstructionSection extends ConsumerWidget {
  const ConstructionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final state = ref.watch(gameStateProvider);
    final licensed = economy.contractorLicensed(state);
    final licenseRank = balance.construction.i('licenseRank');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          children: [
            _CardTitle(icon: Icons.apartment, text: l.fleetConstructionTitle),
            const SizedBox(height: AppSizes.gapTiny),
            FleetNote(l.fleetConstructionDescription),
            if (!licensed) ...[
              FleetInfoRow(
                label: l.fleetConstructionRequiredLabel,
                value: fleetValue(l.fleetConstructionTopValue(licenseRank)),
              ),
              FleetInfoRow(
                label: l.fleetConstructionRankLabel,
                value: fleetValue(
                  l.fleetRankValue(economy.playerRank(state)),
                  color: AppColors.warning,
                ),
              ),
              FleetNote(
                l.fleetConstructionLocked(licenseRank),
                color: AppColors.warning,
              ),
            ],
          ],
        ),
        if (licensed)
          for (final plot in plotSpecs(balance)) _PlotCard(plot: plot),
        for (final p in state.constructions)
          _ProjectCard(key: ValueKey(p.id), project: p),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.gap),
    child: GameCard(
      padding: fleetCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.icon, required this.text, this.trailing});

  final IconData icon;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: FleetTokens.cardIcon, color: AppColors.yellow),
      const SizedBox(width: AppSizes.gap),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: displayStyle(FleetTokens.cardTitleText),
        ),
      ),
      ?trailing,
    ],
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minWidth: FleetTokens.sideButtonWidth),
      child: PrimaryButton(label: label, onPressed: onPressed),
    ),
  );
}

String _volume(BuildContext context, double m3) {
  final locale = Localizations.localeOf(context).toString();
  return AppLocalizations.of(context)
      .coreVolumeM3(NumberFormat.decimalPattern(locale).format(m3.round()));
}

String _duration(BuildContext context, int sec) {
  final l = AppLocalizations.of(context);
  if (sec < FleetTokens.secPerMin) return l.coreDurationSec(sec);
  return l.coreDurationMinSec(
    sec ~/ FleetTokens.secPerMin,
    sec % FleetTokens.secPerMin,
  );
}

String? _blockText(
  AppLocalizations l,
  BuildContext context,
  PlotBlock? block, {
  required int cash,
  required int price,
  required TierSpec base,
}) => switch (block) {
  null => null,
  PlotBlock.cash => fleetCashShortReason(context, cash, price),
  PlotBlock.sites => l.fleetPlotBlockSites,
  PlotBlock.fleet => l.fleetPlotBlockFleet(base.minHaul, base.minDig),
};

// ── Arsa kartı ───────────────────────────────────────────────────────

class _PlotCard extends ConsumerWidget {
  const _PlotCard({required this.plot});

  final PlotSpec plot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final economy = ref.watch(economyProvider);
    final state = ref.watch(gameStateProvider);
    final probe = plotProbeTender(balance, state, plot);
    final profit = plotEstimatedProfit(
      plot,
      economy.estimateCost(probe, state),
    );
    PlotBlock? blockNow(GameState s) => plotBlockReason(
      cash: s.company.cash,
      price: plot.price,
      openSites: openSiteCount(s),
      maxSites: economy.maxConcurrentSites(s.company.level),
      fleetReady: economy.pickVehiclesFor(probe, s).isNotEmpty,
    );
    String? reasonFor(PlotBlock? b, GameState s) => _blockText(
      l,
      context,
      b,
      cash: s.company.cash,
      price: plot.price,
      base: balance.tiers.first,
    );
    final reason = reasonFor(blockNow(state), state);

    void buy() {
      final feedback = ref.read(feedbackProvider)..buttonTap();
      final id = ref.read(gameActionsProvider).buyPlot(plot.index);
      if (id != null) {
        feedback.coin();
        return;
      }
      final s = ref.read(gameStateProvider);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(reasonFor(blockNow(s), s) ?? l.fleetActionFailed),
        ),
      );
    }

    return _Card(
      children: [
        _CardTitle(
          icon: Icons.crop_square,
          text: l.fleetPlotTitle(plot.index + 1),
        ),
        const SizedBox(height: AppSizes.gap),
        FleetInfoRow(
          label: l.fleetPlotPriceLabel,
          value: fleetValue(formatMoney(context, plot.price)),
        ),
        FleetInfoRow(
          label: l.fleetPlotDigLabel,
          value: fleetValue(_volume(context, plot.volumeM3)),
        ),
        FleetInfoRow(
          label: l.fleetPlotBuildLabel,
          value: fleetValue(_duration(context, plot.buildSec.round())),
        ),
        FleetInfoRow(
          label: l.fleetPlotSaleLabel,
          value: fleetValue(formatMoney(context, plot.salePrice)),
        ),
        FleetInfoRow(
          label: l.fleetPlotProfitLabel,
          value: fleetValue(
            formatMoney(context, profit),
            color: profit >= 0 ? AppColors.profit : AppColors.loss,
          ),
        ),
        if (reason != null) FleetNote(reason, color: AppColors.warning),
        _ActionButton(
          label: l.fleetPlotBuyButton(formatMoney(context, plot.price)),
          onPressed: reason == null ? buy : null,
        ),
      ],
    );
  }
}

// ── Proje kartı ──────────────────────────────────────────────────────

class _ProjectCard extends ConsumerWidget {
  const _ProjectCard({super.key, required this.project});

  final ConstructionProject project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final plot = PlotSpec.fromBalance(balance, project.plotIndex);
    final job = ref.watch(
      gameStateProvider.select((s) => s.jobById(project.jobId)),
    );

    final (String phase, Color color) = switch (project.phase) {
      ConstructionPhase.excavation => (
        l.fleetPhaseExcavation,
        AppColors.soilLight,
      ),
      ConstructionPhase.ready ||
      ConstructionPhase.sales ||
      ConstructionPhase.done => (l.fleetPhaseReady, AppColors.profit),
      _ => (l.fleetPhaseBuilding, AppColors.yellow),
    };

    final List<Widget> body = switch (project.phase) {
      ConstructionPhase.excavation => [
        _Bar(progress: job?.progress ?? 1, color: color),
        FleetNote(
          l.fleetPhaseDugValue(fleetPercent(context, job?.progress ?? 1)),
        ),
        _ActionButton(
          label: l.fleetGoSiteButton,
          onPressed: () {
            ref.read(feedbackProvider).buttonTap();
            ref.read(currentTabProvider.notifier).go(ShellTab.sites);
          },
        ),
      ],
      // geçici (Ajan 0): Aşama 7'de Projeler sekmesi yerini alır
      ConstructionPhase.foundation ||
      ConstructionPhase.structure ||
      ConstructionPhase.finishing ||
      ConstructionPhase.sales ||
      ConstructionPhase.done => const <Widget>[],
      ConstructionPhase.building => [
        _Bar(progress: buildProgress(project, plot.buildSec), color: color),
        FleetNote(
          l.fleetBuildRemaining(
            _duration(context, buildRemainingSec(project, plot.buildSec)),
          ),
        ),
      ],
      ConstructionPhase.ready => [
        _ActionButton(
          label: l.fleetSellButton(formatMoney(context, plot.salePrice)),
          onPressed: () {
            final feedback = ref.read(feedbackProvider)..buttonTap();
            if (ref.read(gameActionsProvider).sellConstruction(project.id)) {
              feedback.coin();
            }
          },
        ),
      ],
    };

    return _Card(
      children: [
        _CardTitle(
          icon: Icons.apartment,
          text: l.fleetPlotTitle(plot.index + 1),
          trailing: FleetBadge(phase, color: color),
        ),
        const SizedBox(height: AppSizes.gap),
        ...body,
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.gap),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.progressHeight),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: AppSizes.progressHeight,
        color: color,
        backgroundColor: AppColors.asphalt,
      ),
    ),
  );
}
