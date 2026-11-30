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
  final _clock = Stopwatch();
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
    );
    _clock.start();
    _timer = Timer.periodic(TenderTokens.auctionTick, (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  double get _elapsed =>
      _clock.elapsedMicroseconds / Duration.microsecondsPerSecond;

  void _tick() {
    if (!mounted || _result != null) return;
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
    if (_result != null) return;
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
      Navigator.of(context).pop();
      if (result == _Result.won) tabs.go(ShellTab.sites);
    });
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
      child: FullScreenLayout(
        main: Stack(
          children: [
            Positioned.fill(child: _buildMain(context, l)),
            if (_result != null)
              Positioned.fill(child: _ResultBanner(result: _result!)),
          ],
        ),
        panel: _buildPanel(context, l),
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
              label: Text(l.tenderWithdraw),
            ),
            const SizedBox(width: AppSizes.gap),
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
                style: const TextStyle(color: AppColors.steel),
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
                      child: Text(
                        '${remaining.ceil()}',
                        style: displayStyle(
                          TenderTokens.countdownText,
                          color: counterColor,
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

  Widget _buildFeed(BuildContext context, AppLocalizations l) {
    final bids = _auction.bids.reversed.toList();
    if (bids.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.tenderFeedEmpty,
              style: const TextStyle(color: AppColors.steel),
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
          margin: const EdgeInsets.only(bottom: AppSizes.gap),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.gap,
            vertical: AppSizes.gap,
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
                          style: const TextStyle(color: AppColors.steel),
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

  Widget _buildPanel(BuildContext context, AppLocalizations l) {
    final playerBid = _auction.playerBid;
    final current = playerBid == null ? null : _gauge.read(playerBid);
    final next = _gauge.read(_auction.nextPlayerBid);
    final active = _result == null && !_auction.finished;
    final percent = formatPercent(context, _auction.rules.playerCutFraction);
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
                    l.tenderLowestBid,
                    style: const TextStyle(color: AppColors.steel),
                  ),
                  MoneyText(_auction.lowest, size: TenderTokens.gaugeBidText),
                  const SizedBox(height: AppSizes.gap),
                  _GaugeBox(
                    title: _auction.playerLeading
                        ? l.tenderLeading
                        : l.tenderYourBid,
                    reading: current,
                    emptyText: l.tenderNoBidYet,
                  ),
                  const SizedBox(height: AppSizes.gap),
                  _NextGauge(label: l.tenderNextCut, reading: next),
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
    required this.reading,
    required this.emptyText,
  });

  final String title;
  final ProfitReading? reading;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = reading;
    final color = r == null ? AppColors.steel : profitColor(r.level);
    return Container(
      padding: const EdgeInsets.all(AppSizes.gap),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: displayStyle(
              TenderTokens.smallText,
              color: AppColors.asphalt,
            ),
          ),
          if (r == null)
            Text(
              emptyText,
              style: displayStyle(
                TenderTokens.cardTitleText,
                color: AppColors.asphalt,
              ),
            )
          else ...[
            Text(
              profitLabel(l, r.level),
              style: displayStyle(
                TenderTokens.gaugeLabelText,
                color: AppColors.asphalt,
              ),
            ),
            MoneyText(
              r.bid,
              size: TenderTokens.gaugeBidText,
              color: AppColors.asphalt,
            ),
            Text(
              l.tenderExpectedProfit(formatMoney(context, r.profit)),
              style: displayStyle(
                TenderTokens.smallText,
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
  const _NextGauge({required this.label, required this.reading});

  final String label;
  final ProfitReading reading;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = profitColor(reading.level);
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
              '$label · ${profitLabel(l, reading.level)}',
              overflow: TextOverflow.ellipsis,
              style: displayStyle(TenderTokens.smallText, color: color),
            ),
          ),
          MoneyText(reading.bid, size: TenderTokens.smallText, color: color),
        ],
      ),
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.result});

  final _Result result;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (text, color) = switch (result) {
      _Result.won => (l.tenderWon, AppColors.profit),
      _Result.lost => (l.tenderLost, AppColors.loss),
      _Result.noVehicles => (l.tenderNoVehicles, AppColors.warning),
    };
    return ColoredBox(
      color: AppColors.asphalt.withValues(alpha: TenderTokens.overlayAlpha),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.gapLarge),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: displayStyle(TenderTokens.resultText, color: color),
          ),
        ),
      ),
    );
  }
}
