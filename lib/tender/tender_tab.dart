// Ajan 2 — İhaleler sekmesinin giriş noktası (adı ve imzası sabit, lib/app bağlar).
// Bölüm 15: ihaleler seyrek duyurulur (pano boş olabilir); işverenlerin doğrudan
// teklifleri ayrı "Teklifler" bölümünde: Kabul et / Reddet / Pazarlık et.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'auction_page.dart';
import 'logic/auto_bid.dart';
import 'logic/negotiation.dart';
import 'logic/tender_flow.dart';
import 'logic/tender_quote.dart';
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

  @override
  void initState() {
    super.initState();
    // İhale akışı, teklifler ve otomatik teklif sekme kapalıyken de sürer (keepAlive).
    _runtime = ref.read(tenderRuntimeProvider)..start();
  }

  void _notify(Tender t) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final l = AppLocalizations.of(context);
    final city = ref.read(cityProvider);
    final state = ref.read(gameStateProvider);
    final place = districtName(l, city, t.regionId);
    final text = t.invited
        ? l.tenderNoticeOffer(
            clientName(
                  ref.read(clientNamesProvider),
                  state.clientById(t.clientId ?? ''),
                ) ??
                l.tenderClientLabel,
            place,
          )
        : l.tenderNoticeTender(place);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          duration: TenderTokens.noticeDuration,
          action: SnackBarAction(
            label: l.tenderNoticeShow,
            onPressed: () {
              if (!mounted) return;
              setState(() => _selectedId = t.id);
              ref.read(currentTabProvider.notifier).go(ShellTab.tenders);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Tender?>(tenderNoticeProvider, (_, t) {
      if (t != null) _notify(t);
    });
    final state = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final board = state.tenderBoard;
    final tenders = [
      for (final t in board)
        if (!t.invited) t,
    ];
    final offers = [
      for (final t in board)
        if (t.invited) t,
    ];

    final expert = state.manager(ManagerType.tenderExpert).level;

    // Pano boşken teklifler öne çıkar ve ilk teklif seçili gelir.
    final selected =
        board.where((t) => t.id == _selectedId).firstOrNull ??
        (tenders.isEmpty ? offers.firstOrNull : tenders.firstOrNull) ??
        board.firstOrNull;

    return PanelLayout(
      main: _BoardList(
        tenders: tenders,
        offers: offers,
        noDistricts: state.company.unlockedRegionIds.isEmpty,
        selectedId: selected?.id,
        isMega: _runtime.generator.isMega,
        nextClassLevel: _runtime.generator.nextUnlockLevel(state.company),
        quoteOf: (t) => TenderQuote.forTender(economy, t, state),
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
          ? const _EmptyPanel()
          : selected.invited
          ? _OfferPanel(key: ValueKey(selected.id), offer: selected)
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
    required this.tenders,
    required this.offers,
    required this.noDistricts,
    required this.selectedId,
    required this.isMega,
    required this.nextClassLevel,
    required this.quoteOf,
    required this.header,
    required this.onSelect,
  });

  final List<Tender> tenders;
  final List<Tender> offers;
  final bool noDistricts;
  final String? selectedId;
  final bool Function(int tier) isMega;

  /// Bir sonraki (kilitli) kademenin açıldığı firma seviyesi; hepsi açıksa null.
  final int? nextClassLevel;
  final TenderQuote Function(Tender t) quoteOf;
  final Widget? header;
  final ValueChanged<Tender> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final muted = bodyStyle(TenderTokens.smallText, color: AppColors.steel);

    Widget card(Tender t) => Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gapTiny),
      child: _TenderCard(
        tender: t,
        quote: quoteOf(t),
        mega: !t.invited && isMega(t.tier),
        selected: t.id == selectedId,
        onTap: () => onSelect(t),
      ),
    );

    final tenderSection = <Widget>[
      SectionLabel(l.tenderBoardTitle),
      if (nextClassLevel case final next?)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.gapTiny),
          child: Text(
            l.tenderNextClassHint(companyClassLetter(l, next)),
            style: muted,
          ),
        ),
      if (tenders.isEmpty)
        _EmptyTenders(noDistricts: noDistricts)
      else
        for (final t in tenders) card(t),
    ];
    final offerSection = <Widget>[
      SectionLabel(l.tenderOffersTitle),
      if (offers.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.gap),
          child: Text(l.tenderOffersEmpty, style: muted),
        )
      else
        for (final t in offers) card(t),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HazardStripe(),
        ?header,
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.gap,
              0,
              AppSizes.gap,
              AppSizes.gap,
            ),
            // Pano boşken doğrudan teklifler öne çıkar.
            children: tenders.isEmpty
                ? [...offerSection, ...tenderSection]
                : [...tenderSection, ...offerSection],
          ),
        ),
      ],
    );
  }
}

/// Açık ihale yokken: "Sıradaki ihale duyurusu bekleniyor".
class _EmptyTenders extends StatelessWidget {
  const _EmptyTenders({required this.noDistricts});

  final bool noDistricts;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GameCard(
      child: Row(
        children: [
          const Icon(
            Icons.campaign_outlined,
            color: AppColors.steel,
            size: TenderTokens.emptyIcon,
          ),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  noDistricts ? l.tenderNoDistricts : l.tenderBoardEmpty,
                  style: displayStyle(TenderTokens.cardTitleText),
                ),
                if (!noDistricts)
                  Text(
                    l.tenderBoardEmptyHint,
                    style: bodyStyle(
                      TenderTokens.smallText,
                      color: AppColors.steel,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSizes.gapMedium),
      child: Center(
        child: Text(
          l.tenderBoardEmpty,
          textAlign: TextAlign.center,
          style: bodyStyle(TenderTokens.bodyText, color: AppColors.steel),
        ),
      ),
    );
  }
}

/// Kalan süre geri sayımı ("Son teklif 2:14" / "Geçerli 1:05"); saniyede bir yenilenir.
class _Countdown extends ConsumerStatefulWidget {
  const _Countdown({required this.tender, this.size = TenderTokens.smallText});

  final Tender tender;
  final double size;

  @override
  ConsumerState<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends ConsumerState<_Countdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(TenderTokens.countdownTick, (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final left = TenderFlow.remainingSec(
      widget.tender,
      ref.read(clockProvider).nowMs(),
    );
    if (left == null) return const SizedBox.shrink();
    final time = formatClock(left);
    final warn = left < TenderTokens.countdownWarnSec;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.timer_outlined,
          size: TenderTokens.smallIcon,
          color: warn ? AppColors.warning : AppColors.steel,
        ),
        const SizedBox(width: AppSizes.gapTiny),
        Text(
          widget.tender.invited
              ? l.tenderOfferLeft(time)
              : l.tenderDeadlineLeft(time),
          style: bodyStyle(
            widget.size,
            color: warn ? AppColors.warning : AppColors.steel,
            weight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Zemin rozeti (Yumuşak / Killi / Kayalı) ve dar sokak uyarısı.
class _SiteTags extends ConsumerWidget {
  const _SiteTags({required this.tender});

  final Tender tender;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final narrow = narrowStreets(ref.watch(cityProvider), tender);
    return Wrap(
      spacing: AppSizes.gapTiny,
      runSpacing: AppSizes.gapTiny,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TenderBadge(
          soilName(l, tender.soil),
          color: soilColor(tender.soil),
          textColor: AppColors.text,
        ),
        if (narrow)
          TenderBadge(
            l.tenderNarrowStreet,
            color: AppColors.warning,
            textColor: AppColors.asphalt,
          ),
      ],
    );
  }
}

/// İşveren satırı: ad · tür · müdavim rozeti ("3. iş").
class _ClientLine extends ConsumerWidget {
  const _ClientLine({required this.tender, required this.size});

  final Tender tender;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final client = ref
        .watch(gameStateProvider)
        .clientById(tender.clientId ?? '');
    final name =
        clientName(ref.watch(clientNamesProvider), client) ??
        l.tenderClientLabel;
    return Row(
      children: [
        Flexible(
          child: Text(
            name,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(size),
          ),
        ),
        if (client != null) ...[
          const SizedBox(width: AppSizes.gapTiny),
          Text(
            clientTypeName(l, client.type),
            style: bodyStyle(TenderTokens.smallText, color: AppColors.steel),
          ),
          if (client.loyalty > 0) ...[
            const SizedBox(width: AppSizes.gapTiny),
            TenderBadge(l.tenderLoyalBadge(client.loyalty + 1)),
          ],
        ],
        if (TenderFlow.fromSurvey(tender)) ...[
          const SizedBox(width: AppSizes.gapTiny),
          TenderBadge(
            l.tenderSurveyBadge,
            color: AppColors.steel,
            textColor: AppColors.text,
          ),
        ],
        if (tender.negotiated) ...[
          const SizedBox(width: AppSizes.gapTiny),
          TenderBadge(l.tenderNegotiatedBadge, color: AppColors.profit),
        ],
      ],
    );
  }
}

class _TenderCard extends ConsumerWidget {
  const _TenderCard({
    required this.tender,
    required this.quote,
    required this.mega,
    required this.selected,
    required this.onTap,
  });

  final Tender tender;
  final TenderQuote quote;
  final bool mega;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final city = ref.watch(cityProvider);
    final muted = bodyStyle(TenderTokens.smallText, color: AppColors.steel);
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
                      Expanded(
                        child: tender.invited
                            ? _ClientLine(
                                tender: tender,
                                size: TenderTokens.cardTitleText,
                              )
                            : Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      l.jobTierName(tender.tier),
                                      overflow: TextOverflow.ellipsis,
                                      style: displayStyle(
                                        TenderTokens.cardTitleText,
                                      ),
                                    ),
                                  ),
                                  if (mega) ...[
                                    const SizedBox(width: AppSizes.gapTiny),
                                    TenderBadge(
                                      l.tenderMegaBadge,
                                      color: AppColors.warning,
                                    ),
                                  ],
                                ],
                              ),
                      ),
                      _Countdown(tender: tender),
                    ],
                  ),
                  Text(
                    addressLine(l, city, tender),
                    style: bodyStyle(TenderTokens.smallText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      _SiteTags(tender: tender),
                      const SizedBox(width: AppSizes.gapTiny),
                      Expanded(
                        child: Text(
                          [
                            if (tender.invited) l.jobTierName(tender.tier),
                            formatVolume(context, tender.volumeM3),
                            formatDuration(context, tender.durationSec),
                            l.tenderMinFleetValue(
                              tender.minHaul,
                              tender.minDig,
                            ),
                          ].join(' · '),
                          style: muted,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  // Piyasa dili: birim fiyat, filonla gider ve tahmini kâr marjı.
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: [
                            formatUnitPrice(context, quote.unitPrice),
                            l.tenderCardCost(formatMoney(context, quote.cost)),
                            '',
                          ].join(' · '),
                        ),
                        TextSpan(
                          text: marginShort(context, quote),
                          style: bodyStyle(
                            TenderTokens.smallText,
                            color: profitColor(quote.level),
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    style: muted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.gap),
            MoneyText(
              quote.price,
              size: mega
                  ? TenderTokens.megaMoneyText
                  : TenderTokens.cardMoneyText,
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

/// Sağ panelin ortak parçaları: etiket–değer satırı ve kâr kutusu.
Widget _row(String label, Widget value) => Padding(
  padding: const EdgeInsets.only(bottom: TenderTokens.panelRowGap),
  child: Row(
    children: [
      Expanded(
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: bodyStyle(TenderTokens.bodyText, color: AppColors.steel),
        ),
      ),
      const SizedBox(width: AppSizes.gapTiny),
      Flexible(child: value),
    ],
  ),
);

Text _val(String s, {Color color = AppColors.text}) => Text(
  s,
  textAlign: TextAlign.end,
  overflow: TextOverflow.ellipsis,
  maxLines: 2, // num-ok
  style: displayStyle(TenderTokens.valueText, color: color),
);

/// Tahmini kâr: renkli çerçeve + açık rakam ("Kâr: %14 · 26 Bin ₺").
class _ProfitBox extends StatelessWidget {
  const _ProfitBox({required this.quote});

  final TenderQuote quote;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final profit = profitColor(quote.level);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.gap,
        vertical: AppSizes.gapTiny,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: profit, width: TenderTokens.borderWidth),
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              profitLine(context, quote),
              overflow: TextOverflow.ellipsis,
              style: displayStyle(TenderTokens.valueText, color: profit),
            ),
          ),
          Text(
            profitLabel(l, quote.level),
            style: displayStyle(TenderTokens.smallText, color: profit),
          ),
        ],
      ),
    );
  }
}

/// Ortak ayrıntılar: adres, zemin, hacim, süre, asgari filo.
List<Widget> _siteRows(BuildContext context, WidgetRef ref, Tender tender) {
  final l = AppLocalizations.of(context);
  final city = ref.watch(cityProvider);
  return [
    _row(l.tenderAddressLabel, _val(addressLine(l, city, tender))),
    _row(l.tenderSoilLabel, _SiteTags(tender: tender)),
    _row(l.tenderVolumeLabel, _val(formatVolume(context, tender.volumeM3))),
    _row(
      l.tenderDurationLabel,
      _val(formatDuration(context, tender.durationSec)),
    ),
    _row(
      l.tenderMinFleetLabel,
      _val(l.tenderMinFleetValue(tender.minHaul, tender.minDig)),
    ),
  ];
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
    final small = bodyStyle(TenderTokens.smallText);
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
              style: small.copyWith(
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
    final quote = TenderQuote.forTender(economy, tender, state);
    final hint = bodyStyle(TenderTokens.smallText, color: AppColors.steel);

    return Padding(
      padding: const EdgeInsets.all(AppSizes.gapMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l.jobTierName(tender.tier),
                          overflow: TextOverflow.ellipsis,
                          style: displayStyle(TenderTokens.titleText),
                        ),
                      ),
                      if (mega) ...[
                        const SizedBox(width: AppSizes.gapTiny),
                        TenderBadge(
                          l.tenderMegaBadge,
                          color: AppColors.warning,
                        ),
                      ],
                    ],
                  ),
                  _Countdown(tender: tender, size: TenderTokens.bodyText),
                  if (mega) Text(l.tenderMegaHint, style: hint),
                  const SizedBox(height: AppSizes.gapTiny),
                  ..._siteRows(context, ref, tender),
                  _row(
                    l.tenderEstimatedValueLabel,
                    MoneyText(
                      tender.estimatedValue,
                      size: TenderTokens.valueText,
                    ),
                  ),
                  _row(
                    l.tenderUnitPriceLabel,
                    _val(formatUnitPrice(context, quote.unitPrice)),
                  ),
                  _row(
                    l.tenderEstCostLabel,
                    MoneyText(quote.cost, size: TenderTokens.valueText),
                  ),
                  _ProfitBox(quote: quote),
                  if (reason != null) ...[
                    const SizedBox(height: AppSizes.gapTiny),
                    Text(
                      reason,
                      style: bodyStyle(
                        TenderTokens.smallText,
                        color: AppColors.warning,
                      ),
                    ),
                    if (sitesFull(economy, state)) const _GrowOfficeLink(),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gap),
          PrimaryButton(
            expand: true,
            label: l.tenderBidButton,
            onPressed: reason != null ? null : () => _openAuction(context, ref),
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
}

/// Doğrudan iş teklifi: Kabul et / Reddet / Pazarlık et (tek tur karşı teklif).
class _OfferPanel extends ConsumerStatefulWidget {
  const _OfferPanel({super.key, required this.offer});

  final Tender offer;

  @override
  ConsumerState<_OfferPanel> createState() => _OfferPanelState();
}

class _OfferPanelState extends ConsumerState<_OfferPanel> {
  /// Karşı teklif kaydırıcısı açıkken istenen bedelin üstü (0..counterMaxOver).
  double? _over;

  Tender get offer => widget.offer;

  int get _asked => offer.invitedPrice ?? offer.estimatedValue;

  int _counterPrice(Negotiation n) =>
      (_asked * (1 + (_over ?? 0))).round().clamp(_asked, n.maxCounter(_asked));

  void _snack(String text) =>
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(text)));

  void _accept() {
    ref.read(feedbackProvider).buttonTap();
    final id = ref.read(gameActionsProvider).startJob(offer, _asked);
    if (id == null) {
      _snack(AppLocalizations.of(context).tenderNoVehicles);
      return;
    }
    ref.read(currentTabProvider.notifier).go(ShellTab.sites);
  }

  void _reject() {
    ref.read(feedbackProvider).buttonTap();
    final actions = ref.read(gameActionsProvider);
    actions.setTenderBoard(
      Negotiation.without(ref.read(gameStateProvider).tenderBoard, offer.id),
    );
  }

  void _sendCounter() {
    final n = ref.read(tenderRuntimeProvider).negotiation;
    final state = ref.read(gameStateProvider);
    final client = state.clientById(offer.clientId ?? '');
    final name =
        clientName(ref.read(clientNamesProvider), client) ??
        AppLocalizations.of(context).tenderClientLabel;
    final result = n.counter(
      offer: offer,
      counterPrice: _counterPrice(n),
      client: client,
    );
    ref
        .read(gameActionsProvider)
        .setTenderBoard(Negotiation.apply(state.tenderBoard, offer.id, result));
    final l = AppLocalizations.of(context);
    if (result.accepted) {
      ref.read(feedbackProvider).buttonTap();
      setState(() => _over = null);
      _snack(l.tenderCounterAccepted(name));
    } else {
      _snack(l.tenderCounterRejected(name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final n = ref.watch(tenderRuntimeProvider).negotiation;
    final reason = blockedReason(l, economy, offer, state);
    final quote = TenderQuote.forTender(economy, offer, state);
    final hint = bodyStyle(TenderTokens.smallText, color: AppColors.steel);
    final countering = _over != null;
    final counterQuote = TenderQuote.of(
      economy,
      price: _counterPrice(n),
      cost: quote.cost,
      volumeM3: offer.volumeM3,
    );

    return Padding(
      padding: const EdgeInsets.all(AppSizes.gapMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ClientLine(tender: offer, size: TenderTokens.titleText),
                  _Countdown(tender: offer, size: TenderTokens.bodyText),
                  Text(l.tenderOfferHint, style: hint),
                  const SizedBox(height: AppSizes.gapTiny),
                  _row(l.tenderJobTypeLabel, _val(l.jobTierName(offer.tier))),
                  ..._siteRows(context, ref, offer),
                  _row(
                    l.tenderAskedPriceLabel,
                    MoneyText(
                      quote.price,
                      size: TenderTokens.valueText,
                      color: AppColors.profit,
                    ),
                  ),
                  _row(
                    l.tenderEstCostLabel,
                    MoneyText(quote.cost, size: TenderTokens.valueText),
                  ),
                  _ProfitBox(quote: countering ? counterQuote : quote),
                  if (countering) ...[
                    const SizedBox(height: AppSizes.gapTiny),
                    Text(
                      l.tenderCounterTitle(
                        formatMoney(context, counterQuote.price),
                      ),
                      style: displayStyle(TenderTokens.valueText),
                    ),
                    Text(
                      l.tenderCounterOver(formatPercent(context, _over!)),
                      style: hint,
                    ),
                    Slider(
                      value: _over!,
                      max: n.maxOver,
                      activeColor: AppColors.yellow,
                      onChanged: (v) => setState(() => _over = v),
                    ),
                  ],
                  if (reason != null) ...[
                    const SizedBox(height: AppSizes.gapTiny),
                    Text(
                      reason,
                      style: bodyStyle(
                        TenderTokens.smallText,
                        color: AppColors.warning,
                      ),
                    ),
                    if (sitesFull(economy, state)) const _GrowOfficeLink(),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gap),
          if (countering)
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    expand: true,
                    label: l.tenderWithdraw,
                    color: AppColors.steel,
                    onPressed: () => setState(() => _over = null),
                  ),
                ),
                const SizedBox(width: AppSizes.gap),
                Expanded(
                  child: PrimaryButton(
                    expand: true,
                    label: l.tenderCounterSend,
                    onPressed: _sendCounter,
                  ),
                ),
              ],
            )
          else ...[
            PrimaryButton(
              expand: true,
              label: l.tenderAcceptButton,
              onPressed: reason != null ? null : _accept,
            ),
            const SizedBox(height: AppSizes.gapTiny),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    expand: true,
                    label: l.tenderRejectButton,
                    color: AppColors.steel,
                    onPressed: _reject,
                  ),
                ),
                const SizedBox(width: AppSizes.gap),
                Expanded(
                  child: PrimaryButton(
                    expand: true,
                    label: l.tenderNegotiateButton,
                    color: AppColors.warning,
                    onPressed: offer.negotiated
                        ? null
                        : () {
                            ref.read(feedbackProvider).buttonTap();
                            setState(() => _over = n.maxOver / 2);
                          },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// "Şantiye sınırı dolu" yanında: Şirket sekmesine (ofisi büyüt) götürür.
class _GrowOfficeLink extends ConsumerWidget {
  const _GrowOfficeLink();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () =>
          ref.read(currentTabProvider.notifier).go(ShellTab.company),
      icon: const Icon(Icons.apartment, color: AppColors.yellow),
      label: Text(
        AppLocalizations.of(context).tenderGrowOffice,
        style: bodyStyle(TenderTokens.smallText, color: AppColors.yellow),
      ),
    ),
  );
}
