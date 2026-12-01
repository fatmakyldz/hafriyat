// Ajan 5 — ilk kullanım: 4 adımlı, atlanabilir, elle tutan yönlendirme.
// ilk ihale → ilk kazı → ilk hakediş → ilk satın alma.
// Akışı ASLA engellemez: balon dokunuşları yutmaz (yalnızca "Atla"/"Anladım"
// düğmesi dokunulabilir), ekranın geri kalanı her zamanki gibi çalışır.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';
import '../kit/panel_actions.dart';

/// Adım kimlikleri (GameState.tutorialStep). [done] = bitti.
abstract final class TutorialSteps {
  static const tender = 0;
  static const dig = 1;
  static const payment = 2;
  static const purchase = 3; // num-ok
  static const done = 4; // num-ok
}

/// Gösterilen adım sayısı ("Adım 1/4").
const tutorialStepCount = TutorialSteps.done;

/// Kayıtlı adımdan başlayıp istatistiklere göre ulaşılan adım.
/// Dokunmak zorunlu olmadığı için kazı adımı iş bitince de geçilmiş sayılır.
int tutorialEarnedStep(GameState s) {
  final st = s.company.stats;
  var step = s.tutorialStep;
  if (step == TutorialSteps.tender &&
      (st.tendersWon > 0 || s.jobs.isNotEmpty)) {
    step = TutorialSteps.dig;
  }
  if (step == TutorialSteps.dig &&
      (st.tapDigs > 0 || st.jobsCompleted > 0 || s.finishedJobs.isNotEmpty)) {
    step = TutorialSteps.payment;
  }
  if (step == TutorialSteps.payment && st.jobsCompleted > 0) {
    step = TutorialSteps.purchase;
  }
  if (step == TutorialSteps.purchase && st.purchases > 0) {
    step = TutorialSteps.done;
  }
  return step;
}

enum _Target { navTab, panelAction, mainTop, sceneBottom }

class TutorialOverlay extends ConsumerStatefulWidget {
  const TutorialOverlay({super.key});

  @override
  ConsumerState<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends ConsumerState<TutorialOverlay> {
  int? _saving;

  /// Sağ paneldeki ana düğmenin yüzü (bu katmanın koordinatlarında). Balonun oku
  /// buna hizalanır; modüllerin panel dolgusu farklı olsa da kayma olmaz.
  Rect? _actionRect;
  bool _measureScheduled = false;

  void _scheduleMeasure() {
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) return;
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      final rect = PanelActions.lowestVisible(box);
      final old = _actionRect;
      final same =
          rect == null && old == null ||
          rect != null &&
              old != null &&
              (rect.center - old.center).distance < 1 &&
              (rect.left - old.left).abs() < 1;
      if (!same) setState(() => _actionRect = rect);
    });
  }

  /// Kazanılan adımı kaydeder (build dışında, kare sonunda).
  void _sync(GameState s) {
    final earned = tutorialEarnedStep(s);
    if (earned <= s.tutorialStep || _saving == earned) return;
    _saving = earned;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(gameActionsProvider)
          .setTutorialStep(earned, done: earned >= TutorialSteps.done);
    });
  }

  void _finish(int step) {
    ref.read(feedbackProvider).buttonTap();
    ref.read(gameActionsProvider).setTutorialStep(step, done: true);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(gameStateProvider);
    final tab = ref.watch(currentTabProvider);
    if (s.tutorialDone) return const SizedBox.shrink();
    _sync(s);
    final step = tutorialEarnedStep(s);
    if (step >= TutorialSteps.done) return const SizedBox.shrink();

    final l = AppLocalizations.of(context);
    final paymentReady = s.finishedJobs.isNotEmpty;
    final (target, targetTab, text) = switch (step) {
      TutorialSteps.tender when tab == ShellTab.tenders => (
        _Target.panelAction,
        ShellTab.tenders,
        l.uiTutorialTender,
      ),
      TutorialSteps.tender => (
        _Target.navTab,
        ShellTab.tenders,
        l.uiTutorialGoTenders,
      ),
      TutorialSteps.dig when tab == ShellTab.sites => (
        _Target.sceneBottom,
        ShellTab.sites,
        l.uiTutorialDig,
      ),
      TutorialSteps.dig => (
        _Target.navTab,
        ShellTab.sites,
        l.uiTutorialGoSites,
      ),
      // Kazı sürerken sağ alttaki düğme "Reklamla bitir" olabilir: ona değil, ilerleme
      // çubuğuna yönlendir. Ok yalnızca iş bitince (düğme "Hakedişi al") düğmeyi gösterir.
      TutorialSteps.payment when tab == ShellTab.sites && paymentReady => (
        _Target.panelAction,
        ShellTab.sites,
        l.uiTutorialPaymentReady,
      ),
      TutorialSteps.payment when tab == ShellTab.sites => (
        _Target.sceneBottom,
        ShellTab.sites,
        l.uiTutorialPayment,
      ),
      TutorialSteps.payment => (
        _Target.navTab,
        ShellTab.sites,
        paymentReady ? l.uiTutorialPaymentReady : l.uiTutorialGoSites,
      ),
      // Filo/İş Gücü gerçek: 4. adım ilk satın almayla (stats.purchases) biter.
      _ when tab == ShellTab.fleet => (
        _Target.panelAction,
        ShellTab.fleet,
        l.uiTutorialPurchaseFleet,
      ),
      _ => (_Target.navTab, ShellTab.fleet, l.uiTutorialPurchase),
    };
    if (target == _Target.panelAction) _scheduleMeasure();
    final actionRect = target == _Target.panelAction ? _actionRect : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = MediaQuery.paddingOf(context);
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final left = pad.left;
        final right = width - pad.right;
        final contentWidth = right - left;
        final navTop = height - pad.bottom - AppSizes.bottomNavHeight;
        final contentTop = pad.top + AppSizes.topBarHeight;
        final mainWidth = panelLayoutMainWidth(
          contentWidth,
          tablet: isTablet(context),
        );

        final bubble = _Bubble(
          step: step,
          text: text,
          actionLabel: l.uiTutorialSkip,
          onAction: () => _finish(step),
          compact: target == _Target.sceneBottom,
          arrow: switch (target) {
            _Target.navTab => AxisDirection.down,
            _Target.panelAction when actionRect == null => null,
            _Target.panelAction => AxisDirection.right,
            _Target.mainTop || _Target.sceneBottom => null,
          },
        );

        final Widget placed;
        switch (target) {
          case _Target.navTab:
            final navWidth = contentWidth < AppSizes.bottomNavMaxWidth
                ? contentWidth
                : AppSizes.bottomNavMaxWidth;
            final navLeft = left + (contentWidth - navWidth) / 2;
            final itemWidth = navWidth / ShellTab.values.length;
            final cx = navLeft + itemWidth * (targetTab.index + 0.5);
            final w = _bubbleWidth(contentWidth);
            final bx = (cx - w / 2).clamp(
              left + AppSizes.gap,
              right - AppSizes.gap - w,
            );
            placed = Positioned(
              left: bx,
              width: w,
              bottom: height - navTop,
              child: _ArrowAnchor(offset: cx - bx, child: bubble),
            );
          case _Target.panelAction when actionRect != null:
            final w = _bubbleWidth(mainWidth - AppSizes.gapLarge);
            // Okun ortası düğme yüzünün ortasına: ok, balonun altından
            // tutorialArrowLift kadar yukarıdan çıkar.
            const lift = AppSizes.tutorialArrowLift;
            placed = Positioned(
              right: width - (actionRect.left - AppSizes.gapTiny),
              width: w,
              bottom:
                  height -
                  (actionRect.center.dy + AppSizes.tutorialArrow + lift),
              child: _ArrowAnchor(offset: lift, child: bubble),
            );
          case _Target.sceneBottom:
            // Öğretilen şeyi (çukur, ekskavatör, kamyon) örtmesin: sahnenin sağ altı.
            final sceneLeft =
                left + mainWidth * AppSizes.tutorialSceneLeftShare;
            final avail = left + mainWidth - AppSizes.gap - sceneLeft;
            final w = avail < AppSizes.tutorialSceneMaxWidth
                ? avail
                : AppSizes.tutorialSceneMaxWidth;
            placed = Positioned(
              left: left + mainWidth - AppSizes.gap - w,
              width: w,
              bottom: height - navTop + AppSizes.tutorialSceneBottomClear,
              child: bubble,
            );
          case _Target.panelAction:
          case _Target.mainTop:
            // Panel düğmesi henüz ölçülmediyse (ilk kare) ya da yoksa: ana alanın üstü.
            final w = _bubbleWidth(mainWidth - AppSizes.gapLarge * 2);
            placed = Positioned(
              left: left + (mainWidth - w) / 2,
              width: w,
              top: contentTop + AppSizes.gapLarge,
              child: bubble,
            );
        }

        return AnimatedSwitcher(
          duration: AppDurations.tutorialFade,
          layoutBuilder: (current, previous) =>
              Stack(children: [...previous, ?current]),
          child: Stack(
            key: ValueKey((step, target, targetTab, actionRect != null)),
            children: [placed],
          ),
        );
      },
    );
  }

  double _bubbleWidth(double available) {
    final max = available - AppSizes.gap * 2;
    return max < AppSizes.tutorialMaxWidth ? max : AppSizes.tutorialMaxWidth;
  }
}

/// Oku balonun hangi noktasından çıkacağını taşır ([_Bubble] okur).
class _ArrowAnchor extends InheritedWidget {
  const _ArrowAnchor({required this.offset, required super.child});

  /// Aşağı okta: balonun solundan uzaklık. Sağa okta: balonun altından uzaklık.
  final double offset;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ArrowAnchor>()?.offset;

  @override
  bool updateShouldNotify(_ArrowAnchor old) => old.offset != offset;
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.step,
    required this.text,
    required this.actionLabel,
    required this.onAction,
    required this.arrow,
    this.compact = false,
  });

  /// Tek satır başlıksız küçük balon: "Adım 2/4 · metin" + sağda Atla.
  final bool compact;
  final int step;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;
  final AxisDirection? arrow;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final anchor = _ArrowAnchor.of(context);
    if (compact) return _compactBody(l);

    // Balon gövdesi dokunuş yutmaz; yalnızca sağ üstteki düğme dokunulabilir.
    final body = Stack(
      children: [
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.tutorialBubble,
              borderRadius: BorderRadius.circular(AppSizes.tutorialRadius),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.scrim,
                  blurRadius: AppSizes.tutorialElevation,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.gapMedium,
                0,
                AppSizes.gapMedium,
                AppSizes.gapMedium,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: AppSizes.minTouch,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l.uiTutorialStepOf(step + 1, tutorialStepCount),
                        style: displayStyle(
                          AppSizes.tutorialStepText,
                          color: AppColors.asphalt,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    text,
                    style: bodyStyle(
                      AppSizes.tutorialText,
                      color: AppColors.asphalt,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.asphalt,
              minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.gapMedium,
              ),
              textStyle: displayStyle(AppSizes.bodyText),
            ),
            child: Text(actionLabel),
          ),
        ),
      ],
    );

    final arrowSize = AppSizes.tutorialArrow;
    switch (arrow) {
      case AxisDirection.down:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            body,
            IgnorePointer(
              child: Padding(
                padding: EdgeInsets.only(
                  left: ((anchor ?? arrowSize) - arrowSize).clamp(
                    AppSizes.tutorialRadius,
                    double.infinity,
                  ),
                ),
                child: CustomPaint(
                  size: Size(arrowSize * 2, arrowSize),
                  painter: const _ArrowPainter(AxisDirection.down),
                ),
              ),
            ),
          ],
        );
      case AxisDirection.right:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: body),
            IgnorePointer(
              child: Padding(
                padding: EdgeInsets.only(bottom: anchor ?? AppSizes.gapLarge),
                child: CustomPaint(
                  size: Size(arrowSize, arrowSize * 2),
                  painter: const _ArrowPainter(AxisDirection.right),
                ),
              ),
            ),
          ],
        );
      default:
        return body;
    }
  }
}

extension on _Bubble {
  // Zemin dokunuş yutmaz (alttaki sahne kazmaya devam eder); yalnızca Atla dokunulur.
  Widget _compactBody(AppLocalizations l) => Stack(
    children: [
      Positioned.fill(
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.tutorialBubble,
              borderRadius: BorderRadius.circular(AppSizes.tutorialRadius),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.scrim,
                  blurRadius: AppSizes.tutorialElevation,
                ),
              ],
            ),
          ),
        ),
      ),
      _compactRow(l),
    ],
  );

  Widget _compactRow(AppLocalizations l) => Row(
    children: [
      Expanded(
        child: IgnorePointer(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.gapMedium,
              AppSizes.gap,
              0,
              AppSizes.gap,
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: l.uiTutorialStepOf(step + 1, tutorialStepCount),
                    style: displayStyle(
                      AppSizes.tutorialCompactText,
                      color: AppColors.asphalt,
                    ),
                  ),
                  const TextSpan(text: '  '),
                  TextSpan(text: text),
                ],
              ),
              style: bodyStyle(
                AppSizes.tutorialCompactText,
                color: AppColors.asphalt,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      TextButton(
        onPressed: onAction,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.asphalt,
          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.gapMedium),
          textStyle: displayStyle(AppSizes.bodyText),
        ),
        child: Text(actionLabel),
      ),
    ],
  );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.direction);

  final AxisDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    if (direction == AxisDirection.down) {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width / 2, size.height);
    } else {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width, size.height / 2)
        ..lineTo(0, size.height);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = AppColors.tutorialBubble);
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.direction != direction;
}
