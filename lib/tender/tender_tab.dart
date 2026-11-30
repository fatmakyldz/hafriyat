// Ajan 2 — İhaleler sekmesinin giriş noktası (adı ve imzası sabit, lib/app bağlar).
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'auction_page.dart';
import 'logic/tender_board.dart';
import 'tender_tokens.dart';
import 'widgets/tender_format.dart';

class TenderTabPage extends ConsumerStatefulWidget {
  const TenderTabPage({super.key});

  @override
  ConsumerState<TenderTabPage> createState() => _TenderTabPageState();
}

class _TenderTabPageState extends ConsumerState<TenderTabPage> {
  final _random = Random();
  String? _selectedId;
  bool _fillScheduled = false;

  void _scheduleFill() {
    if (_fillScheduled) return;
    _fillScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fillScheduled = false;
      if (!mounted) return;
      final gen = TenderBoardGenerator(
        ref.read(balanceProvider),
        random: _random,
      );
      final state = ref.read(gameStateProvider);
      if (!gen.needsFill(state.tenderBoard)) return;
      final actions = ref.read(gameActionsProvider);
      actions.setTenderBoard(gen.fill(state, actions.newId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(balanceProvider);
    final state = ref.watch(gameStateProvider);
    final board = state.tenderBoard;
    if (TenderBoardGenerator(balance).needsFill(board)) _scheduleFill();

    final selected =
        board.where((t) => t.id == _selectedId).firstOrNull ??
        board.where((t) => !t.invited).firstOrNull ??
        board.firstOrNull;

    return PanelLayout(
      main: _BoardList(
        board: board,
        selectedId: selected?.id,
        onSelect: (t) => setState(() => _selectedId = t.id),
      ),
      panel: selected == null
          ? const SizedBox.expand()
          : _TenderPanel(key: ValueKey(selected.id), tender: selected),
    );
  }
}

class _BoardList extends StatelessWidget {
  const _BoardList({
    required this.board,
    required this.selectedId,
    required this.onSelect,
  });

  final List<Tender> board;
  final String? selectedId;
  final ValueChanged<Tender> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.gapLarge,
            AppSizes.gap,
            AppSizes.gapLarge,
            AppSizes.gap,
          ),
          child: Text(
            l.tenderBoardTitle,
            style: displayStyle(TenderTokens.titleText),
          ),
        ),
        const HazardStripe(),
        Expanded(
          child: board.isEmpty
              ? Center(child: Text(l.tenderBoardLoading))
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSizes.gap),
                  itemCount: board.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSizes.gap),
                  itemBuilder: (context, i) => _TenderCard(
                    tender: board[i],
                    selected: board[i].id == selectedId,
                    onTap: () => onSelect(board[i]),
                  ),
                ),
        ),
      ],
    );
  }
}

class _TenderCard extends StatelessWidget {
  const _TenderCard({
    required this.tender,
    required this.selected,
    required this.onTap,
  });

  final Tender tender;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final muted = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: AppColors.steel);
    final price = tender.invited
        ? tender.invitedPrice ?? tender.estimatedValue
        : tender.estimatedValue;
    return GameCard(
      selected: selected,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l.jobTierName(tender.tier),
                          overflow: TextOverflow.ellipsis,
                          style: displayStyle(TenderTokens.cardTitleText),
                        ),
                      ),
                      if (tender.invited) ...[
                        const SizedBox(width: AppSizes.gap),
                        TenderBadge(l.tenderInvitedBadge),
                      ],
                    ],
                  ),
                  Text(
                    [
                      l.regionName(tender.regionId),
                      formatVolume(context, tender.volumeM3),
                      formatDuration(context, tender.durationSec),
                      l.tenderMinFleetValue(tender.minHaul, tender.minDig),
                    ].join(' · '),
                    style: muted,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.gap),
            MoneyText(
              price,
              size: TenderTokens.valueText,
              color: AppColors.profit,
            ),
          ],
        ),
      ),
    );
  }
}

class _TenderPanel extends ConsumerWidget {
  const _TenderPanel({super.key, required this.tender});

  final Tender tender;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final reason = blockedReason(l, economy, tender, state);

    Widget row(String label, Widget value) => Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gap),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.steel)),
          ),
          value,
        ],
      ),
    );
    Text val(String s) => Text(s, style: displayStyle(TenderTokens.valueText));

    return Padding(
      padding: const EdgeInsets.all(AppSizes.gapLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.jobTierName(tender.tier),
                    style: displayStyle(TenderTokens.titleText),
                  ),
                  if (tender.invited) ...[
                    Text(
                      l.tenderInvitedHint,
                      style: const TextStyle(color: AppColors.steel),
                    ),
                  ],
                  const SizedBox(height: AppSizes.gap),
                  row(l.tenderRegionLabel, val(l.regionName(tender.regionId))),
                  row(
                    l.tenderVolumeLabel,
                    val(formatVolume(context, tender.volumeM3)),
                  ),
                  row(
                    l.tenderDurationLabel,
                    val(formatDuration(context, tender.durationSec)),
                  ),
                  row(
                    l.tenderMinFleetLabel,
                    val(l.tenderMinFleetValue(tender.minHaul, tender.minDig)),
                  ),
                  row(
                    l.tenderEstimatedValueLabel,
                    MoneyText(
                      tender.estimatedValue,
                      size: TenderTokens.valueText,
                    ),
                  ),
                  if (tender.invited)
                    row(
                      l.tenderInvitedPriceLabel,
                      MoneyText(
                        tender.invitedPrice ?? tender.estimatedValue,
                        size: TenderTokens.valueText,
                        color: AppColors.profit,
                      ),
                    ),
                  if (reason != null)
                    Text(
                      reason,
                      style: const TextStyle(color: AppColors.warning),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gap),
          PrimaryButton(
            expand: true,
            label: tender.invited ? l.tenderAcceptButton : l.tenderBidButton,
            onPressed: reason != null
                ? null
                : () => tender.invited
                      ? _accept(context, ref)
                      : _openAuction(context, ref),
          ),
        ],
      ),
    );
  }

  void _openAuction(BuildContext context, WidgetRef ref) {
    ref.read(feedbackProvider).buttonTap();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TenderAuctionPage(tender: tender),
      ),
    );
  }

  void _accept(BuildContext context, WidgetRef ref) {
    ref.read(feedbackProvider).buttonTap();
    final id = ref
        .read(gameActionsProvider)
        .startJob(tender, tender.invitedPrice ?? tender.estimatedValue);
    if (id == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).tenderNoVehicles)),
      );
      return;
    }
    ref.read(currentTabProvider.notifier).go(ShellTab.sites);
  }
}
