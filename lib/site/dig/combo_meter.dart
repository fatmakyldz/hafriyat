// Ajan 3 — sağ paneldeki kombo sayacı: büyük "x3", bir sonraki çarpana ilerleme ve
// sönme çubuğu. Çarpan artınca kısa büyüme vurgusu + geri bildirim.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../site_providers.dart';
import '../site_tokens.dart';
import 'combo.dart';
import 'tap_dig.dart';

class ComboMeter extends ConsumerStatefulWidget {
  const ComboMeter({super.key});

  @override
  ConsumerState<ComboMeter> createState() => _ComboMeterState();
}

class _ComboMeterState extends ConsumerState<ComboMeter>
    with TickerProviderStateMixin {
  late final TapDigger _digger = ref.read(tapDiggerProvider);
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: SiteUiTokens.comboPopDuration,
  );
  late final _ticker = createTicker(_onTick);

  @override
  void initState() {
    super.initState();
    _digger.addListener(_onTap);
  }

  @override
  void dispose() {
    _digger.removeListener(_onTap);
    _ticker.dispose();
    _pop.dispose();
    super.dispose();
  }

  void _onTap() {
    if (!mounted) return;
    if (_digger.lastTapLeveledUp) {
      _pop.forward(from: 0);
      ref.read(feedbackProvider).countdownTick();
    }
    if (!_ticker.isActive) _ticker.start();
    setState(() {});
  }

  void _onTick(Duration _) {
    if (!mounted) return;
    final now = _digger.now();
    final combo = _digger.combo;
    final idle =
        combo.current(now) <= 1 &&
        (combo is! RhythmCombo || combo.decayLeft(now) <= 0);
    if (idle) _ticker.stop();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = _digger.now();
    final combo = _digger.combo;
    final level = combo.current(now);
    final rhythm = combo is RhythmCombo ? combo : null;
    final max = rhythm?.rules.max ?? 1;
    final step = rhythm?.stepProgress(now) ?? 0;
    final decay = rhythm?.decayLeft(now) ?? 0;
    final color = level >= max && max > 1
        ? AppColors.warning
        : level > 1
        ? AppColors.yellow
        : AppColors.steel;

    return Container(
      padding: const EdgeInsets.all(SiteUiTokens.comboPadding),
      decoration: BoxDecoration(
        color: AppColors.asphalt,
        borderRadius: BorderRadius.circular(SiteUiTokens.comboRadius),
        border: Border.all(color: color, width: SiteUiTokens.comboBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.siteComboLabel,
                  style: displayStyle(
                    SiteUiTokens.comboLabelSize,
                    color: color,
                  ),
                ),
                if (level <= 1 && step <= 0)
                  Text(
                    l.siteComboHint,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.steel,
                      fontSize: SiteUiTokens.comboHintSize,
                    ),
                  )
                else ...[
                  const SizedBox(height: AppSizes.gapTiny),
                  _Bar(value: step, color: color),
                  const SizedBox(height: AppSizes.gapTiny),
                  _Bar(value: decay, color: AppColors.steel),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSizes.gap),
          ScaleTransition(
            scale: TweenSequence<double>([
              TweenSequenceItem(
                tween: Tween(begin: 1, end: SiteUiTokens.comboPopScale),
                weight: 1,
              ),
              TweenSequenceItem(
                tween: Tween(begin: SiteUiTokens.comboPopScale, end: 1),
                weight: 2,
              ),
            ]).animate(_pop),
            child: Text(
              l.siteComboValue(level),
              style: displayStyle(SiteUiTokens.comboValueSize, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(SiteUiTokens.comboBarHeight / 2),
    child: LinearProgressIndicator(
      value: value,
      minHeight: SiteUiTokens.comboBarHeight,
      color: color,
      backgroundColor: AppColors.card,
    ),
  );
}
