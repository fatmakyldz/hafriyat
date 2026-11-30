// Ajan 2 — İhaleler sekmesinin giriş noktası (adı ve imzası sabit, lib/app bağlar).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'auction_page.dart';
import 'logic/auto_bid.dart';
import 'logic/tender_board.dart';
import 'tender_runtime.dart';
import 'tender_tokens.dart';
import 'widgets/tender_format.dart';

class TenderTabPage extends ConsumerStatefulWidget {
  const TenderTabPage({super.key});

  @override
  ConsumerState<TenderTabPage> createState() => _TenderTabPageState();
}

class _TenderTabPageState extends ConsumerState<TenderTabPage> {
  late final TenderRuntime _runtime;
  String? _selectedId;
  bool _fillScheduled = false;

  @override
  void initState() {
    super.initState();
    // Pano yenilenmesi ve otomatik teklif sekme kapalıyken de sürer (keepAlive).
    _runtime = ref.read(tenderRuntimeProvider)..start();
  }

  void _scheduleFill() {
    if (_fillScheduled) return;
    _fillScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fillScheduled = false;
      if (!mounted) return;
      final gen = _runtime.generator;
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

    final expert = state.manager(ManagerType.tenderExpert).level;

    final selected =
        board.where((t) => t.id == _selectedId).firstOrNull ??
        board.where((t) => !t.invited).firstOrNull ??
        board.firstOrNull;

    return PanelLayout(
      main: _BoardList(
        board: board,
        selectedId: selected?.id,
        isMega: _runtime.generator.isMega,
        header: expert > 0
            ? _AutoBidBar(
                level: expert,
                enabled: state.autoBidEnabled,
                minMargin: state.autoBidMinMargin,
                bidder: _runtime.bidder,
              )
            : null,
        onSelect: (t) => setState(() => _selectedId = t.id),
      ),
      panel: selected == null
          ? const SizedBox.expand()
          : _TenderPanel(
              key: ValueKey(selected.id),
              tender: selected,
              mega: _runtime.generator.isMega(selected.tier),
            ),
    );
  }
}

class _BoardList extends StatelessWidget {
  const _BoardList({
    required this.board,
    required this.selectedId,
    required this.isMega,
    required this.header,
    required this.onSelect,
  });

  final List<Tender> board;
  final String? selectedId;
  final bool Function(int tier) isMega;
  final Widget? header;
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
        ?header,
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
                    mega: isMega(board[i].tier),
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
    required this.mega,
    required this.selected,
    required this.onTap,
  });

  final Tender tender;
  final bool mega;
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
    final card = GameCard(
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
                      if (mega) ...[
                        const SizedBox(width: AppSizes.gap),
                        TenderBadge(
                          l.tenderMegaBadge,
                          color: AppColors.warning,
                        ),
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
              size: mega ? TenderTokens.titleText : TenderTokens.valueText,
              color: mega ? AppColors.yellow : AppColors.profit,
            ),
          ],
        ),
      ),
    );
    if (!mega) return card;
    // Mega ihale: turuncu çerçeveyle panoda belirgin.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        border: Border.all(
          color: AppColors.warning,
          width: TenderTokens.megaBorderWidth,
        ),
      ),
      child: card,
    );
  }
}

/// İhale Uzmanı kartı varsa: otomatik teklif aç/kapa + asgari kâr marjı kaydırıcısı.
class _AutoBidBar extends ConsumerStatefulWidget {
  const _AutoBidBar({
    required this.level,
    required this.enabled,
    required this.minMargin,
    required this.bidder,
  });

  final int level;
  final bool enabled;
  final double minMargin;
  final AutoBidder bidder;

  @override
  ConsumerState<_AutoBidBar> createState() => _AutoBidBarState();
}

class _AutoBidBarState extends ConsumerState<_AutoBidBar> {
  double? _dragging;

  double _clamp(double v) =>
      v.clamp(widget.bidder.minMarginMin, widget.bidder.minMarginMax);

  void _save({bool? enabled, double? minMargin}) {
    ref
        .read(gameActionsProvider)
        .setAutoBid(
          enabled: enabled ?? widget.enabled,
          minMargin: _clamp(minMargin ?? widget.minMargin),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final last = ref.watch(autoBidLastProvider);
    final margin = _clamp(_dragging ?? widget.minMargin);
    final small = Theme.of(context).textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.gapLarge,
        AppSizes.gapTiny,
        AppSizes.gap,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tek satır: yatay ekranda dikey alan kıymetli.
          Row(
            children: [
              const Icon(
                Icons.smart_toy_outlined,
                color: AppColors.yellow,
                size: TenderTokens.autoBidIcon,
              ),
              const SizedBox(width: AppSizes.gap),
              Expanded(
                flex: widget.enabled ? 1 : 2,
                child: Text(
                  widget.enabled
                      ? l.tenderAutoBidMinMargin(formatPercent(context, margin))
                      : l.tenderAutoBidTitle(widget.level),
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(TenderTokens.cardTitleText),
                ),
              ),
              if (widget.enabled)
                Expanded(
                  child: Slider(
                    value: margin,
                    min: widget.bidder.minMarginMin,
                    max: widget.bidder.minMarginMax,
                    divisions: widget.bidder.minMarginDivisions,
                    activeColor: AppColors.yellow,
                    onChanged: (v) => setState(() => _dragging = v),
                    onChangeEnd: (v) {
                      setState(() => _dragging = null);
                      _save(minMargin: v);
                    },
                  ),
                ),
              Switch(
                value: widget.enabled,
                activeThumbColor: AppColors.yellow,
                onChanged: (v) {
                  ref.read(feedbackProvider).buttonTap();
                  _save(enabled: v);
                },
              ),
            ],
          ),
          if (widget.enabled && last != null)
            Text(
              last.won
                  ? l.tenderAutoBidWon(
                      l.jobTierName(last.tender.tier),
                      formatMoney(context, last.price ?? 0),
                    )
                  : l.tenderAutoBidLost(l.jobTierName(last.tender.tier)),
              overflow: TextOverflow.ellipsis,
              style: small?.copyWith(
                color: last.won ? AppColors.profit : AppColors.steel,
              ),
            ),
        ],
      ),
    );
  }
}

class _TenderPanel extends ConsumerWidget {
  const _TenderPanel({super.key, required this.tender, required this.mega});

  final Tender tender;
  final bool mega;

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
                  if (mega) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TenderBadge(
                        l.tenderMegaBadge,
                        color: AppColors.warning,
                      ),
                    ),
                    Text(
                      l.tenderMegaHint,
                      style: const TextStyle(color: AppColors.steel),
                    ),
                  ],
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
