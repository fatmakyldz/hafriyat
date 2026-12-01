// Ajan 6 — günlük çark (Bölüm 5): günde wheel.freeSpinsPerDay bedava,
// wheel.adSpinsPerDay reklamla. Ödül çevirme başında kasaya yazılır; animasyon görseldir.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../logic/rewards.dart';
import '../meta_tokens.dart';
import 'common.dart';

class WheelPage extends ConsumerStatefulWidget {
  const WheelPage({super.key});

  @override
  ConsumerState<WheelPage> createState() => _WheelPageState();
}

class _WheelPageState extends ConsumerState<WheelPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;
  final _random = math.Random();
  double _from = 0, _to = 0;
  bool _busy = false;
  int? _wonAmount;

  /// Çevirme başladığında sabitlenen dilim tutarları (kasa değişse de çark aynı kalır).
  List<int>? _frozen;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: ref.read(balanceProvider).wheel.i('spinDurationMs'),
      ),
    );
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  double get _angle =>
      _from + (_to - _from) * Curves.easeOutCubic.transform(_spin.value);

  Future<void> _go({required bool ad}) async {
    if (_busy) return;
    final balance = ref.read(balanceProvider);
    final state = ref.read(gameStateProvider);
    final left = ad
        ? adSpinsLeft(balance, state.daily)
        : freeSpinsLeft(balance, state.daily);
    if (left <= 0) return;
    setState(() => _busy = true);
    if (ad) {
      final ok = await ref
          .read(adServiceProvider)
          .showRewarded(RewardedPlacement.extraSpin);
      if (!mounted) return;
      if (!ok) {
        setState(() => _busy = false);
        showMetaSnack(context, AppLocalizations.of(context).metaAdNotReady);
        return;
      }
    }
    final rewards = wheelRewards(
      balance,
      typicalJobValue(balance, ref.read(gameStateProvider)),
    );
    final index = pickWeighted(
      balance.wheel.dList('weights'),
      _random.nextDouble(),
    );
    final actions = ref.read(gameActionsProvider);
    actions.recordSpin(ad: ad);
    actions.addCash(rewards[index]);

    final sweep = 2 * math.pi / rewards.length;
    final current = _angle % (2 * math.pi);
    final target = (-(index + 0.5) * sweep) % (2 * math.pi);
    final delta = (target - current) % (2 * math.pi);
    setState(() {
      _frozen = rewards;
      _wonAmount = null;
      _from = current;
      _to = current + MetaTokens.wheelExtraTurns * 2 * math.pi + delta;
    });
    await _spin.forward(from: 0);
    if (!mounted) return;
    ref.read(feedbackProvider).coin();
    setState(() {
      _busy = false;
      _wonAmount = rewards[index];
    });
    requestNotificationPermissionOnce(ref);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final balance = ref.watch(balanceProvider);
    final state = ref.watch(gameStateProvider);
    final rewards =
        _frozen ?? wheelRewards(balance, typicalJobValue(balance, state));
    final free = freeSpinsLeft(balance, state.daily);
    final adLeft = adSpinsLeft(balance, state.daily);
    final now = ref.watch(clockProvider).nowMs();

    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MetaPageHeader(title: l.metaWheelTitle, icon: Icons.casino_rounded),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(MetaTokens.wheelPadding),
            child: AnimatedBuilder(
              animation: _spin,
              builder: (context, _) => _Wheel(
                rewards: rewards,
                angle: _angle,
                labelOf: (v) => formatMoney(context, v),
              ),
            ),
          ),
        ),
      ],
    );

    final panel = SidePanel(
      title: l.metaWheelTitle,
      action: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (free > 0)
            PrimaryButton(
              label: l.metaWheelSpinFree,
              icon: Icons.casino_rounded,
              expand: true,
              large: true,
              onPressed: _busy ? null : () => _go(ad: false),
            )
          else if (adLeft > 0)
            PrimaryButton(
              label: l.metaWheelSpinAd,
              icon: Icons.ondemand_video_rounded,
              expand: true,
              large: true,
              onPressed: _busy ? null : () => _go(ad: true),
            )
          else
            PrimaryButton(
              label: l.metaClose,
              expand: true,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.metaWheelFreeLeft(free)),
          const SizedBox(height: AppSizes.gapTiny),
          Text(l.metaWheelAdLeft(adLeft)),
          const SizedBox(height: AppSizes.gapMedium),
          if (free == 0)
            Text(
              l.metaWheelNextFree(
                formatMetaDuration(l, untilNextLocalDay(now)),
              ),
              style: const TextStyle(color: AppColors.steel),
            ),
          if (free == 0 && adLeft == 0) ...[
            const SizedBox(height: AppSizes.gap),
            Text(
              l.metaWheelNoSpins,
              style: const TextStyle(color: AppColors.steel),
            ),
          ],
          if (_wonAmount != null) ...[
            const SizedBox(height: AppSizes.gapLarge),
            Text(
              l.metaWheelWon,
              style: displayStyle(
                MetaTokens.pageTitle,
                color: AppColors.yellow,
              ),
            ),
            MoneyText(
              _wonAmount!,
              size: MetaTokens.wheelResultSize,
              color: AppColors.profit,
            ),
          ],
        ],
      ),
    );

    return FullScreenLayout(main: metaDense(main), panel: metaDense(panel));
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel({
    required this.rewards,
    required this.angle,
    required this.labelOf,
  });

  final List<int> rewards;
  final double angle;
  final String Function(int) labelOf;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final size = math.min(c.maxWidth, c.maxHeight);
      return Center(
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned.fill(
                child: Transform.rotate(
                  angle: angle,
                  child: CustomPaint(
                    painter: _WheelPainter(
                      labels: [for (final r in rewards) labelOf(r)],
                      textStyle: displayStyle(MetaTokens.wheelLabelSize),
                    ),
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_drop_down_rounded,
                size: MetaTokens.wheelPointer * 2,
                color: AppColors.warning,
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _WheelPainter extends CustomPainter {
  _WheelPainter({required this.labels, required this.textStyle});

  final List<String> labels;
  final TextStyle textStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - MetaTokens.wheelRim;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final n = labels.length;
    final sweep = 2 * math.pi / n;
    const colors = MetaTokens.wheelSegmentColors;
    for (var i = 0; i < n; i++) {
      final start = -math.pi / 2 + i * sweep;
      final color = colors[i % colors.length];
      canvas.drawArc(rect, start, sweep, true, Paint()..color = color);

      final mid = start + sweep / 2;
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: textStyle.copyWith(
            color: color.computeLuminance() > 0.5
                ? MetaTokens.wheelLabelOnLight
                : MetaTokens.wheelLabelOnDark,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(
        center.dx + math.cos(mid) * radius * MetaTokens.wheelLabelRadiusFactor,
        center.dy + math.sin(mid) * radius * MetaTokens.wheelLabelRadiusFactor,
      );
      canvas.rotate(mid + math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = MetaTokens.wheelRim
        ..color = AppColors.yellow,
    );
    canvas.drawCircle(
      center,
      radius * MetaTokens.wheelHubFactor,
      Paint()..color = AppColors.asphalt,
    );
  }

  @override
  bool shouldRepaint(_WheelPainter old) =>
      old.labels.join() != labels.join() || old.textStyle != textStyle;
}
