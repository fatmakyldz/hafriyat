// Ajan 2 — tam ekran canlı eksiltme (Bölüm 3.1, 6.1). Navigator.push ile açılır;
// alt menü görünmez. Mantık logic/auction.dart içindedir, burası yalnızca sürer ve çizer.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'logic/auction.dart';
import 'logic/profit_gauge.dart';
import 'logic/tender_quote.dart';
import 'tender_runtime.dart';
import 'tender_tokens.dart';
import 'widgets/tender_format.dart';

enum _Result { won, lost, noVehicles }

class TenderAuctionPage extends ConsumerStatefulWidget {
  const TenderAuctionPage({super.key, required this.tender});

  final Tender tender;

  @override
  ConsumerState<TenderAuctionPage> createState() => _TenderAuctionPageState();
}

class _TenderAuctionPageState extends ConsumerState<TenderAuctionPage> {
  late final Auction _auction;
  late final ProfitGauge _gauge;
  late final double _warnSec;
  late final GameClock _clock;
  late final TenderRuntime _runtime;
  late final AppLifecycleListener _lifecycle;

  /// Eksiltme süresi duvar saatinden (clockProvider) ölçülür; uygulama arka plandayken
  /// sayaç durur, dönüşte kaldığı yerden devam eder.
  int _pausedElapsedMs = 0;
  int? _runningSinceMs;
  Timer? _timer;
  int _lastTickSec = -1;
  _Result? _result;

  @override
  void initState() {
    super.initState();
    final balance = ref.read(balanceProvider);
    final economy = ref.read(economyProvider);
    final state = ref.read(gameStateProvider);
    final stats = state.company.stats;
    final cost = economy.estimateCost(widget.tender, state);
    _gauge = ProfitGauge(economy, cost);
    _warnSec = balance.tender.d('extendWindowSec');
    _auction = Auction.setup(
      balance: balance,
      tender: widget.tender,
      estimatedCost: cost,
      firstTender: stats.tendersWon == 0 && stats.tendersLost == 0,
      rivalNameIndexes: [for (final r in state.rivals) r.nameIndex],
      tenderEdge: economy.perkEffect(HoldingPerk.tenderEdge, state),
    );
    _clock = ref.read(clockProvider);
    _runtime = ref.read(tenderRuntimeProvider)
      ..auctionOpenId = widget.tender.id;
    _lifecycle = AppLifecycleListener(onHide: _pause, onShow: _resume);
    _resume();
    _timer = Timer.periodic(TenderTokens.auctionTick, (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    if (_runtime.auctionOpenId == widget.tender.id) {
      _runtime.auctionOpenId = null;
    }
    super.dispose();
  }

  void _pause() {
    final since = _runningSinceMs;
    if (since == null) return;
    _pausedElapsedMs += _clock.nowMs() - since;
    _runningSinceMs = null;
  }

  void _resume() {
    _runningSinceMs ??= _clock.nowMs();
  }

  double get _elapsed {
    final since = _runningSinceMs;
    final ms = _pausedElapsedMs + (since == null ? 0 : _clock.nowMs() - since);
    return ms / Duration.millisecondsPerSecond;
  }

  void _tick() {
    if (!mounted || _result != null || _runningSinceMs == null) return;
    _auction.advanceTo(_elapsed);
    final left = _auction.remainingSec.ceil();
    if (left != _lastTickSec) {
      _lastTickSec = left;
      if (left > 0 && left <= _warnSec) {
        ref.read(feedbackProvider).countdownTick();
      }
    }
    if (_auction.finished) {
      _finish();
    } else {
      setState(() {});
    }
  }

  void _cut() {
    if (_result != null || _runningSinceMs == null) return;
    _auction.advanceTo(_elapsed);
    if (_auction.finished) {
      _finish();
      return;
    }
    if (_auction.playerCut() != null) ref.read(feedbackProvider).buttonTap();
    setState(() {});
  }

  void _finish() {
    _timer?.cancel();
    final actions = ref.read(gameActionsProvider);
    final _Result result;
    if (_auction.playerWon) {
      final jobId = actions.startJob(widget.tender, _auction.playerBid!);
      if (jobId == null) {
        result = _Result.noVehicles;
      } else {
        ref.read(feedbackProvider).tenderWon();
        result = _Result.won;
      }
    } else {
      actions.recordTenderLost(widget.tender.id);
      result = _Result.lost;
    }
    setState(() => _result = result);
    final tabs = ref.read(currentTabProvider.notifier);
    Future<void>.delayed(TenderTokens.resultBanner, () {
      if (!mounted) return;
      _popSwallowingTaps();
      if (result == _Result.won) tabs.go(ShellTab.sites);
    });
  }

  /// Sayfa kapanırken seri "%2 KIR" dokunuşları alttaki sekmeye düşmesin: kapanış
  /// animasyonu boyunca ve biraz sonrasına kadar tüm ekranı kaplayan görünmez bir
  /// engel dokunuşları yutar.
  void _popSwallowingTaps() {
    final navigator = Navigator.of(context);
    final overlay = navigator.overlay;
    final barrier = OverlayEntry(
      builder: (_) => const AbsorbPointer(child: SizedBox.expand()),
    );
    overlay?.insert(barrier);
    navigator.pop();
    if (overlay != null) {
      Future<void>.delayed(TenderTokens.closeTapSwallow, () {
        if (barrier.mounted) barrier.remove();
      });
    }
  }

  /// Vazgeç / geri: kayıp sayılır.
  void _withdraw() {
    if (_result != null) return;
    _timer?.cancel();
    _result = _Result.lost;
    ref.read(gameActionsProvider).recordTenderLost(widget.tender.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _withdraw();
      },
      // Sonuç geldikten sonra hiçbir dokunuş işlenmez (düğme kilitli, sayfa kapanıyor).
      child: AbsorbPointer(
        absorbing: _result != null,
        child: FullScreenLayout(
          main: Stack(
            children: [
              Positioned.fill(child: _buildMain(context, l)),
              if (_result != null)
                Positioned.fill(
                  child: _ResultBanner(
                    result: _result!,
                    price: _auction.playerBid,
                  ),
                ),
            ],
          ),
          panel: _buildPanel(context, l),
        ),
      ),
    );
  }

  Widget _buildMain(BuildContext context, AppLocalizations l) {
    final remaining = _auction.remainingSec;
    final warn = remaining <= _warnSec;
    final counterColor = warn ? AppColors.warning : AppColors.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.steel,
                minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
              ),
              onPressed: _result == null ? _withdraw : null,
              icon: const Icon(Icons.close),
              label: Text(
                l.tenderWithdraw,
                style: bodyStyle(TenderTokens.bodyText),
              ),
            ),
            Expanded(
              child: Text(
                '${l.tenderAuctionTitle} · ${l.jobTierName(widget.tender.tier)}'
                ' · ${l.regionName(widget.tender.regionId)}',
                overflow: TextOverflow.ellipsis,
                style: displayStyle(TenderTokens.titleText),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.gap),
              child: Text(
                l.tenderRivalCount(_auction.bots.length),
                style: bodyStyle(TenderTokens.bodyText, color: AppColors.steel),
              ),
            ),
          ],
        ),
        const HazardStripe(),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildFeed(context, l)),
              const SizedBox(
                width: TenderTokens.countdownStripeWidth,
                child: HazardStripe(height: double.infinity),
              ),
              SizedBox(
                width: TenderTokens.countdownBoxWidth,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      child: Transform.scale(
                        scale: warn ? _pulseScale(remaining) : 1,
                        child: Text(
                          '${remaining.ceil()}',
                          style: displayStyle(
                            TenderTokens.countdownText,
                            color: counterColor,
                          ),
                        ),
                      ),
                    ),
                    if (_auction.extendsUsed > 0)
                      Text(
                        l.tenderExtended(
                          (_auction.rules.extendBySec * _auction.extendsUsed)
                              .round(),
                        ),
                        style: displayStyle(
                          TenderTokens.cardTitleText,
                          color: AppColors.warning,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Son saniyelerde sayaç nabzı: her saniyenin başında büyür, saniye içinde söner.
  static double _pulseScale(double remaining) {
    final phase = remaining - remaining.floorToDouble();
    return 1 + TenderTokens.pulseScale * phase;
  }

  Widget _buildFeed(BuildContext context, AppLocalizations l) {
    final bids = _auction.bids.reversed.toList();
    if (bids.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.tenderFeedEmpty,
              style: bodyStyle(TenderTokens.bodyText, color: AppColors.steel),
            ),
            const SizedBox(height: AppSizes.gap),
            Text(
              l.tenderStartPrice(formatMoney(context, _auction.startPrice)),
              style: displayStyle(TenderTokens.feedAmountText),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.gap),
      itemCount: bids.length,
      itemBuilder: (context, i) {
        final bid = bids[i];
        final bot = bid.isPlayer ? null : _auction.bots[bid.bidder];
        final name = bot == null
            ? l.corePlayerCompany
            : l.rivalName(bot.nameIndex);
        final leader = i == 0;
        final nameColor = bid.isPlayer ? AppColors.yellow : AppColors.text;
        return Container(
          margin: const EdgeInsets.only(bottom: AppSizes.gapTiny),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.gap,
            vertical: TenderTokens.feedRowPadV,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
            border: Border.all(
              color: leader ? nameColor : Colors.transparent,
              width: TenderTokens.borderWidth,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: displayStyle(
                        TenderTokens.feedNameText,
                        color: nameColor,
                      ),
                    ),
                    Row(
                      children: [
                        if (bot != null) ...[
                          TenderBadge(
                            l.botPersonalityName(bot.personality),
                            color: AppColors.steel,
                          ),
                          const SizedBox(width: AppSizes.gap),
                        ],
                        Text(
                          l.tenderCutPercent(
                            formatPercent(context, bid.cutFraction),
                          ),
                          style: bodyStyle(
                            TenderTokens.smallText,
                            color: AppColors.steel,
                          ),
                        ),
                        if (bid.extended) ...[
                          const SizedBox(width: AppSizes.gap),
                          TenderBadge(
                            l.tenderExtended(
                              _auction.rules.extendBySec.round(),
                            ),
                            color: AppColors.warning,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              MoneyText(
                bid.amount,
                size: TenderTokens.feedAmountText,
                color: leader ? AppColors.text : AppColors.steel,
              ),
            ],
          ),
        );
      },
    );
  }

  TenderQuote _quote(ProfitReading r) => TenderQuote(
    price: r.bid,
    cost: r.cost,
    volumeM3: widget.tender.volumeM3,
    level: r.level,
  );

  Widget _buildPanel(BuildContext context, AppLocalizations l) {
    final playerBid = _auction.playerBid;
    final current = playerBid == null ? null : _gauge.read(playerBid);
    final next = _gauge.read(_auction.nextPlayerBid);
    final active = _result == null && !_auction.finished;
    final percent = formatPercent(context, _auction.rules.playerCutFraction);
    final volume = widget.tender.volumeM3;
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
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          l.tenderLowestBid,
                          overflow: TextOverflow.ellipsis,
                          style: bodyStyle(
                            TenderTokens.smallText,
                            color: AppColors.steel,
                          ),
                        ),
                      ),
                      MoneyText(
                        _auction.lowest,
                        size: TenderTokens.gaugeBidText,
                      ),
                    ],
                  ),
                  Text(
                    [
                      formatUnitPrice(
                        context,
                        TenderQuote.unitPriceOf(_auction.lowest, volume),
                      ),
                      l.tenderCardCost(
                        formatMoney(context, _gauge.estimatedCost),
                      ),
                    ].join(' · '),
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(
                      TenderTokens.smallText,
                      color: AppColors.steel,
                    ),
                  ),
                  const SizedBox(height: AppSizes.gapTiny),
                  _GaugeBox(
                    title: _auction.playerLeading
                        ? l.tenderLeading
                        : l.tenderYourBid,
                    quote: current == null ? null : _quote(current),
                    emptyText: l.tenderNoBidYet,
                  ),
                  const SizedBox(height: AppSizes.gapTiny),
                  _NextGauge(label: l.tenderNextCut, quote: _quote(next)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.gap),
          SizedBox(
            height: TenderTokens.cutButtonHeight,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: active ? _cut : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.yellow,
                foregroundColor: AppColors.asphalt,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
                ),
                elevation: AppSizes.buttonShadow,
                shadowColor: AppColors.yellowDark,
              ),
              child: FittedBox(
                child: Text(
                  l.tenderCutButton(percent),
                  style: displayStyle(
                    TenderTokens.cutButtonText,
                    color: AppColors.asphalt,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugeBox extends StatelessWidget {
  const _GaugeBox({
    required this.title,
    required this.quote,
    required this.emptyText,
  });

  final String title;
  final TenderQuote? quote;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = quote;
    final color = q == null ? AppColors.steel : profitColor(q.level);
    TextStyle small() =>
        bodyStyle(TenderTokens.smallText, color: AppColors.asphalt);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.gap,
        vertical: AppSizes.gapTiny,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    TenderTokens.smallText,
                    color: AppColors.asphalt,
                  ),
                ),
              ),
              if (q != null)
                Text(
                  profitLabel(l, q.level),
                  style: displayStyle(
                    TenderTokens.gaugeLabelText,
                    color: AppColors.asphalt,
                  ),
                ),
            ],
          ),
          if (q == null)
            Text(
              emptyText,
              style: displayStyle(
                TenderTokens.cardTitleText,
                color: AppColors.asphalt,
              ),
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                MoneyText(
                  q.price,
                  size: TenderTokens.gaugeBidText,
                  color: AppColors.asphalt,
                ),
                const SizedBox(width: AppSizes.gap),
                Expanded(
                  child: Text(
                    formatUnitPrice(context, q.unitPrice),
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: small(),
                  ),
                ),
              ],
            ),
            // Açık rakam: "Kâr: %14 · 26 Bin ₺".
            Text(
              profitLine(context, q),
              overflow: TextOverflow.ellipsis,
              style: displayStyle(
                TenderTokens.valueText,
                color: AppColors.asphalt,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NextGauge extends StatelessWidget {
  const _NextGauge({required this.label, required this.quote});

  final String label;
  final TenderQuote quote;

  @override
  Widget build(BuildContext context) {
    final color = profitColor(quote.level);
    return Container(
      constraints: const BoxConstraints(
        minHeight: TenderTokens.nextGaugeHeight,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.gap),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: TenderTokens.borderWidth),
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$label · ${marginShort(context, quote)}',
              overflow: TextOverflow.ellipsis,
              style: displayStyle(TenderTokens.smallText, color: color),
            ),
          ),
          MoneyText(quote.price, size: TenderTokens.smallText, color: color),
        ],
      ),
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.result, required this.price});

  final _Result result;
  final int? price;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (text, color) = switch (result) {
      _Result.won => (l.tenderWon, AppColors.profit),
      _Result.lost => (l.tenderLost, AppColors.loss),
      _Result.noVehicles => (l.tenderNoVehicles, AppColors.warning),
    };
    final won = result == _Result.won;
    final message = Text(
      text,
      textAlign: TextAlign.center,
      style: displayStyle(TenderTokens.resultText, color: color),
    );
    return ColoredBox(
      color: AppColors.asphalt.withValues(alpha: TenderTokens.overlayAlpha),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.gapLarge),
          child: won ? _Celebration(message: message, price: price) : message,
        ),
      ),
    );
  }
}

/// Kazanma anında kısa kutlama: kupa, büyüyerek gelen yazı ve sözleşme bedeli.
class _Celebration extends StatelessWidget {
  const _Celebration({required this.message, required this.price});

  final Widget message;
  final int? price;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: TenderTokens.celebrationIn,
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(
        scale:
            TenderTokens.celebrationStartScale +
            (1 - TenderTokens.celebrationStartScale) * t,
        child: child,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.emoji_events,
            color: AppColors.yellow,
            size: TenderTokens.celebrationIcon,
          ),
          const SizedBox(height: AppSizes.gap),
          Text(
            l.tenderWonTitle,
            textAlign: TextAlign.center,
            style: displayStyle(
              TenderTokens.celebrationTitleText,
              color: AppColors.yellow,
            ),
          ),
          message,
          if (price != null) ...[
            const SizedBox(height: AppSizes.gap),
            Text(
              l.tenderWonContract,
              style: bodyStyle(TenderTokens.bodyText, color: AppColors.steel),
            ),
            MoneyText(
              price!,
              size: TenderTokens.gaugeBidText,
              color: AppColors.profit,
            ),
          ],
        ],
      ),
    );
  }
}
