// Ajan 3 — tam ekran hakediş (Bölüm 3.4). Alt menü görünmez.
// Önizleme economy.computePayment; "Topla" → collectPayment; "Reklam izle" →
// showRewarded(doublePayment) → collectPayment(multiplier). Kapanırken (yalnızca burada)
// adService.maybeShowInterstitial(); başka biten iş varsa onun hakedişi sırayla açılır,
// hepsi bitince İhaleler sekmesine dönülür.
// Aşama 6: işin adresi, doğrudan işte işveren adı, kazanılan İtibar satırı
// (economy.reputationForJob, tahsilattan önce hesaplanır) ve oyuncu firma rozeti.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../site_address.dart';
import '../site_providers.dart';
import '../site_tokens.dart';
import 'payment_view.dart';

Future<void> openPaymentScreen(BuildContext context, String jobId) =>
    Navigator.of(context).push(_route(jobId));

MaterialPageRoute<void> _route(String jobId) => MaterialPageRoute<void>(
  fullscreenDialog: true,
  builder: (_) => PaymentScreen(jobId: jobId),
);

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.jobId});

  final String jobId;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rows = AnimationController(
    vsync: this,
    duration: SiteUiTokens.paymentRowsDuration,
  )..forward();

  PaymentView? _view;
  Job? _job;
  int? _reputation;
  int _netShown = 0;
  int _netFrom = 0;
  int? _multiplied;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final state = ref.read(gameStateProvider);
    final job = state.jobById(widget.jobId);
    if (job == null || job.status != JobStatus.finished) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return;
    }
    final view = PaymentView.from(
      ref.read(economyProvider).computePayment(job, state),
    );
    _view = view;
    _job = job;
    _netShown = view.net;
    _reputation = _reputationFor(job, state);
  }

  /// Tahsilatta kazanılacak İtibar (önizleme; motor collectPayment'ta ekler).
  int? _reputationFor(Job job, GameState state) {
    try {
      return ref.read(economyProvider).reputationForJob(job, state);
    } on UnimplementedError {
      return null; // motor henüz yazılmadıysa satır gösterilmez
    }
  }

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  void _collect() {
    if (_busy) return;
    setState(() => _busy = true);
    ref.read(gameActionsProvider).collectPayment(widget.jobId);
    ref.read(feedbackProvider).coin();
    _close();
  }

  Future<void> _watchAd() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(adServiceProvider)
        .showRewarded(RewardedPlacement.doublePayment);
    if (!mounted) return;
    if (!ok) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).sitePaymentAdFailed),
        ),
      );
      return;
    }
    final mult = ref.read(balanceProvider).payment.i('rewardedAdMultiplier');
    ref
        .read(gameActionsProvider)
        .collectPayment(widget.jobId, multiplier: mult);
    ref.read(feedbackProvider).coin();
    setState(() {
      _netFrom = _netShown;
      _netShown = _view!.netWith(mult);
      _multiplied = mult;
    });
    await Future<void>.delayed(SiteUiTokens.paymentDoubledHold);
    await _close();
  }

  Future<void> _close() async {
    await ref.read(adServiceProvider).maybeShowInterstitial();
    if (!mounted) return;
    final next = ref
        .read(gameStateProvider)
        .finishedJobs
        .where((j) => j.id != widget.jobId && j.constructionId == null)
        .firstOrNull;
    if (next != null) {
      // Sıradaki hakediş: İhaleler'e gitmeden aynı yerde açılır.
      ref.read(shownPaymentsProvider.notifier).mark(next.id);
      ref.read(selectedSiteProvider.notifier).select(next.id);
      await Navigator.of(context).pushReplacement(_route(next.id));
      return;
    }
    ref.read(currentTabProvider.notifier).go(ShellTab.tenders);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final view = _view;
    final job = _job;
    if (view == null || job == null) {
      return const Scaffold(body: SizedBox.expand());
    }
    final l = AppLocalizations.of(context);
    final mult = ref.watch(balanceProvider).payment.i('rewardedAdMultiplier');
    final ads = ref.watch(adServiceProvider);
    return PopScope(
      canPop: false,
      child: FullScreenLayout(
        main: _Rows(
          view: view,
          animation: _rows,
          address: siteAddress(l, ref.watch(cityProvider), job),
          client: siteClientName(
            ref.watch(gameStateProvider),
            ref.watch(clientNamesProvider),
            job,
          ),
          reputation: _reputation,
        ),
        panel: Padding(
          padding: const EdgeInsets.all(SiteUiTokens.paymentPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: PlayerCompanyBadge(
                  logoSize: SiteUiTokens.paymentBadgeLogo,
                  textSize: SiteUiTokens.paymentBadgeText,
                ),
              ),
              const Spacer(),
              Text(
                l.sitePaymentNet,
                textAlign: TextAlign.center,
                style: displayStyle(
                  SiteUiTokens.paymentNetLabelSize,
                  color: AppColors.steel,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(_netShown),
                  tween: Tween(
                    begin: _netFrom.toDouble(),
                    end: _netShown.toDouble(),
                  ),
                  duration: SiteUiTokens.paymentNetCountUp,
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => Text(
                    formatMoney(context, v.round()),
                    style: displayStyle(
                      SiteUiTokens.paymentNetSize,
                      color: _netShown >= 0 ? AppColors.profit : AppColors.loss,
                    ),
                  ),
                ),
              ),
              if (_multiplied != null)
                Text(
                  l.sitePaymentMultiplied(_multiplied!),
                  textAlign: TextAlign.center,
                  style: displayStyle(
                    SiteUiTokens.paymentNetLabelSize,
                    color: AppColors.yellow,
                  ),
                ),
              const Spacer(),
              if (view.net > 0 && ads.rewardedReady && mult > 1) ...[
                PrimaryButton(
                  label: l.sitePaymentWatchAd(mult),
                  icon: Icons.play_circle_fill_rounded,
                  color: AppColors.profit,
                  expand: true,
                  onPressed: _busy ? null : _watchAd,
                ),
                const SizedBox(height: AppSizes.gap),
              ],
              PrimaryButton(
                label: l.sitePaymentCollect,
                icon: Icons.savings_rounded,
                expand: true,
                onPressed: _busy ? null : _collect,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows({
    required this.view,
    required this.animation,
    required this.address,
    this.client,
    this.reputation,
  });

  final PaymentView view;
  final Animation<double> animation;
  final String address;

  /// Doğrudan işte işveren adı.
  final String? client;

  /// Kazanılan İtibar; null = gösterilmez.
  final int? reputation;

  String _label(AppLocalizations l, PaymentLine line) => switch (line) {
    PaymentLine.gross => l.sitePaymentGross,
    PaymentLine.earlyBonus => l.sitePaymentEarlyBonus,
    PaymentLine.lateCut => l.sitePaymentLateCut,
    PaymentLine.fuel => l.sitePaymentFuel,
    PaymentLine.wage => l.sitePaymentWage,
    PaymentLine.rent => l.sitePaymentRent,
    PaymentLine.dump => l.sitePaymentDump,
    PaymentLine.lease => l.sitePaymentLease,
    PaymentLine.bonusCash => l.sitePaymentBonusCash,
  };

  Color _color(PaymentRow r) => !r.countsToNet
      ? AppColors.steel
      : r.line == PaymentLine.gross
      ? AppColors.text
      : r.amount >= 0
      ? AppColors.profit
      : AppColors.loss;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n = view.rows.length;
    const fade = SiteUiTokens.paymentRowFade;
    return ColoredBox(
      color: AppColors.asphalt,
      child: Padding(
        padding: const EdgeInsets.all(SiteUiTokens.paymentPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.sitePaymentTitle,
              style: displayStyle(
                SiteUiTokens.paymentTitleSize,
                color: AppColors.yellow,
              ),
            ),
            Text(
              [
                address,
                if (client != null) l.sitePaymentClient(client!),
              ].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: SiteUiTokens.paymentAddressSize,
                color: AppColors.steel,
              ),
            ),
            const SizedBox(height: AppSizes.gapTiny),
            const HazardStripe(),
            const SizedBox(height: AppSizes.gap),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final (i, row) in view.rows.indexed)
                      FadeTransition(
                        opacity: CurvedAnimation(
                          parent: animation,
                          curve: Interval(
                            n <= 1 ? 0 : i / (n - 1) * (1 - fade),
                            n <= 1 ? 1 : i / (n - 1) * (1 - fade) + fade,
                            curve: Curves.easeOut,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: SiteUiTokens.paymentRowGap / 2,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _label(l, row.line),
                                  style: const TextStyle(
                                    fontSize: SiteUiTokens.paymentRowLabelSize,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              Text(
                                [
                                  if (row.amount > 0 &&
                                      row.line != PaymentLine.gross)
                                    '+',
                                  formatMoney(context, row.amount),
                                ].join(),
                                style: displayStyle(
                                  SiteUiTokens.paymentRowValueSize,
                                  color: _color(row),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (reputation case final rep? when rep > 0)
                      FadeTransition(
                        opacity: CurvedAnimation(
                          parent: animation,
                          curve: const Interval(
                            1 - fade,
                            1,
                            curve: Curves.easeOut,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: SiteUiTokens.paymentRowGap / 2,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.military_tech_rounded,
                                color: AppColors.yellow,
                                size: SiteUiTokens.paymentRowValueSize,
                              ),
                              const SizedBox(width: AppSizes.gapTiny),
                              Expanded(
                                child: Text(
                                  l.sitePaymentReputationLabel,
                                  style: const TextStyle(
                                    fontSize: SiteUiTokens.paymentRowLabelSize,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              Text(
                                l.sitePaymentReputation(
                                  NumberFormat(
                                    '#,##0',
                                    Localizations.localeOf(context).toString(),
                                  ).format(rep),
                                ),
                                style: displayStyle(
                                  SiteUiTokens.paymentRowValueSize,
                                  color: AppColors.yellow,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
