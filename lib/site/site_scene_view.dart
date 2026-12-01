// Ajan 3 — ana alan: Flame sahnesi + dokun-kaz alanı (ana alanın tamamı).
// Dokunuş: önce altın kovaya isabet mi bakılır (nakit), sonra her durumda kova kazılır
// (kombo çarpanıyla, tapDiggerProvider).
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'bonus/golden_bucket.dart';
import 'scene/site_game.dart';
import 'site_address.dart';
import 'site_providers.dart';
import 'site_tokens.dart';

class SiteSceneView extends ConsumerStatefulWidget {
  const SiteSceneView({
    super.key,
    required this.job,
    required this.autoDigRate,
  });

  final Job job;
  final double autoDigRate;

  @override
  ConsumerState<SiteSceneView> createState() => _SiteSceneViewState();
}

class _CashPop {
  _CashPop(this.id, this.at, this.amount);

  final int id;
  final Offset at;
  final int amount;
}

class _SiteSceneViewState extends ConsumerState<SiteSceneView> {
  late final SiteGame _game;
  late final GoldenBucketRules _golden;
  final _rng = math.Random();
  final _pops = <_CashPop>[];
  int _popId = 0;

  @override
  void initState() {
    super.initState();
    final balance = ref.read(balanceProvider);
    final site = balance.site;
    _golden = GoldenBucketRules.fromBalance(balance);
    _game = SiteGame(
      SiteSceneConfig(
        truckLoadM3: site.d('sceneTruckLoadM3'),
        maxPitDepthFraction: site.d('maxPitDepthFraction'),
      ),
    )..onBucket = _onBucket;
  }

  /// Her kovada altın kova zarı (holding "altın kova şansı" yatırımıyla çarpılır).
  void _onBucket() {
    if (widget.job.status != JobStatus.active) return;
    final mult = goldenChanceMult(
      ref.read(economyProvider),
      ref.read(gameStateProvider),
    );
    if (_golden.roll(_rng, chanceMult: mult)) {
      _game.showGolden(_golden.visibleSec);
    }
  }

  void _onTap(PointerDownEvent e) {
    final job = widget.job;
    final at = Vector2(e.localPosition.dx, e.localPosition.dy);
    if (job.status == JobStatus.active && _game.tryCollectGolden(at)) {
      final cash = _golden.cash(_rng);
      ref
          .read(gameActionsProvider)
          .addJobBonusCash(job.id, cash, goldenBucket: true);
      ref.read(feedbackProvider).coin();
      setState(() => _pops.add(_CashPop(_popId++, e.localPosition, cash)));
    }
    final dug = ref
        .read(tapDiggerProvider)
        .tap(ref.read(gameActionsProvider), job);
    if (dug <= 0) return;
    _game.onTapDig(at);
    ref.read(feedbackProvider).dig();
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final finished = job.status != JobStatus.active;
    final l = AppLocalizations.of(context);
    final crew = ref.watch(
      gameStateProvider.select((s) => sceneCrewOf(s, job.id)),
    );
    _game.sync(
      SiteSceneSnapshot(
        jobId: job.id,
        progress: job.progress,
        dugM3: job.dugM3,
        finished: finished,
        autoDigRate: widget.autoDigRate,
        regionId: job.regionId,
        truckCount: crew.trucks,
        workerCount: crew.workers,
        signTitle: crew.companyName ?? l.siteSignDefaultTitle,
        signSubtitle: finished
            ? l.siteSignDone
            : siteAddress(l, ref.watch(cityProvider), job),
        soil: job.soil,
      ),
    );
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: GameWidget(game: _game)),
          for (final pop in _pops)
            _FlyingCash(
              key: ValueKey(pop.id),
              pop: pop,
              onDone: () => setState(() => _pops.remove(pop)),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: AppSizes.gap,
            child: IgnorePointer(
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.asphalt.withValues(
                      alpha: SiteUiTokens.tapHintOpacity,
                    ),
                    borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SiteUiTokens.tapHintPadding * 2,
                      vertical: SiteUiTokens.tapHintPadding,
                    ),
                    child: Text(
                      finished ? l.siteFinishedBanner : l.siteTapHint,
                      style: displayStyle(
                        SiteUiTokens.tapHintSize,
                        color: finished ? AppColors.profit : AppColors.yellow,
                      ),
                    ),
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

/// Sahnenin işten okuduğu kalabalık: işteki kamyonlar (kuyruk), elemanlı araçlar
/// (işçi figürü, en az 1) ve levhadaki firma adı.
({int trucks, int workers, String? companyName}) sceneCrewOf(
  GameState s,
  String jobId,
) {
  var trucks = 0, workers = 0;
  for (final v in s.vehicles) {
    if (v.jobId != jobId) continue;
    if (v.type == VehicleType.truck || v.type == VehicleType.tir) trucks++;
    if (v.hasCrew) workers++;
  }
  return (
    trucks: trucks,
    workers: workers.clamp(1, SiteSceneTokens.maxWorkers),
    companyName: s.identity.name,
  );
}

/// Altın kova nakdi: dokunulan yerden yukarı süzülüp söner.
class _FlyingCash extends StatelessWidget {
  const _FlyingCash({super.key, required this.pop, required this.onDone});

  final _CashPop pop;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Positioned(
      left: pop.at.dx - SiteUiTokens.cashPopOffsetX,
      top: pop.at.dy - SiteUiTokens.cashPopSize,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: SiteUiTokens.cashPopDuration,
          curve: Curves.easeOutCubic,
          onEnd: onDone,
          builder: (context, t, child) => Transform.translate(
            offset: Offset(0, -SiteUiTokens.cashPopRise * t),
            child: Opacity(opacity: (1 - t).clamp(0.0, 1.0), child: child),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: AppColors.yellow,
                size: SiteUiTokens.cashPopIcon,
              ),
              Text(
                l.siteGoldenBucketCash(formatMoney(context, pop.amount)),
                style: displayStyle(
                  SiteUiTokens.cashPopSize,
                  color: AppColors.profit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
