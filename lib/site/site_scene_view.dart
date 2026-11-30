// Ajan 3 — ana alan: Flame sahnesi + dokun-kaz alanı (ana alanın tamamı).
import 'package:flame/game.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/kit/kit.dart';
import 'dig/tap_dig.dart';
import 'scene/site_game.dart';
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

class _SiteSceneViewState extends ConsumerState<SiteSceneView> {
  late final SiteGame _game;
  final _digger = TapDigger();

  @override
  void initState() {
    super.initState();
    final site = ref.read(balanceProvider).site;
    _game = SiteGame(
      SiteSceneConfig(
        truckLoadM3: site.d('sceneTruckLoadM3'),
        maxPitDepthFraction: site.d('maxPitDepthFraction'),
      ),
    );
  }

  void _onTap(PointerDownEvent e) {
    final dug = _digger.tap(ref.read(gameActionsProvider), widget.job);
    if (dug <= 0) return;
    _game.onTapDig(Vector2(e.localPosition.dx, e.localPosition.dy));
    ref.read(feedbackProvider).dig();
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final finished = job.status != JobStatus.active;
    _game.sync(
      SiteSceneSnapshot(
        jobId: job.id,
        progress: job.progress,
        dugM3: job.dugM3,
        finished: finished,
        autoDigRate: widget.autoDigRate,
      ),
    );
    final l = AppLocalizations.of(context);
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: GameWidget(game: _game)),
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
