// Ajan 4 — Filo / İş Gücü / yan işler ekranlarında ortak küçük parçalar.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../fleet_tokens.dart';
import '../logic/fleet_summary.dart';

/// Kesir → "12,5" (yüzde işaretini ARB metni koyar).
String fleetPercent(BuildContext context, double fraction) {
  final locale = Localizations.localeOf(context).toString();
  return NumberFormat('#,##0.#', locale).format(fraction * FleetTokens.percent);
}

/// m³/sn hız metni.
String fleetRate(BuildContext context, double m3PerSec) {
  final locale = Localizations.localeOf(context).toString();
  return AppLocalizations.of(context)
      .fleetRateValue(NumberFormat('#,##0.#', locale).format(m3PerSec));
}

/// Satın alım / işe alım eylemini çalıştırır: düğme sesi, başarıda para sesi,
/// başarısızlıkta kısa uyarı.
void runFleetPurchase(
  BuildContext context,
  WidgetRef ref,
  bool Function(GameActions actions) action,
) {
  final feedback = ref.read(feedbackProvider)..buttonTap();
  final ok = action(ref.read(gameActionsProvider));
  if (ok) {
    feedback.coin();
    return;
  }
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context).fleetActionFailed)),
  );
}

/// Kasa yetmiyorsa "Kasa yetmiyor: X eksik" metni, yetiyorsa null.
String? fleetCashShortReason(BuildContext context, int cash, int price) {
  if (cash >= price) return null;
  return AppLocalizations.of(context)
      .fleetNotEnoughCash(formatMoney(context, price - cash));
}

/// Filo / İş Gücü / yan iş kartlarının sıkı iç boşluğu.
const fleetCardPadding = EdgeInsets.symmetric(
  horizontal: FleetTokens.cardPadH,
  vertical: FleetTokens.cardPadV,
);

class FleetSectionTitle extends StatelessWidget {
  const FleetSectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSizes.gapTiny,
      AppSizes.gap,
      AppSizes.gapTiny,
      AppSizes.gapTiny,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(
              FleetTokens.sectionTitleText,
              color: AppColors.yellow,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Sağ panelde etiket + değer satırı.
class FleetInfoRow extends StatelessWidget {
  const FleetInfoRow({super.key, required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: FleetTokens.rowGap),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bodyStyle(FleetTokens.labelText, color: AppColors.steel),
          ),
        ),
        const SizedBox(width: AppSizes.gap),
        Flexible(
          child: DefaultTextStyle.merge(
            style: displayStyle(FleetTokens.valueText),
            textAlign: TextAlign.end,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: value,
            ),
          ),
        ),
      ],
    ),
  );
}

Text fleetValue(String s, {Color color = AppColors.text}) => Text(
  s,
  maxLines: 1,
  style: displayStyle(FleetTokens.valueText, color: color),
);

/// Açıklama / uyarı paragrafı.
class FleetNote extends StatelessWidget {
  const FleetNote(this.text, {super.key, this.color = AppColors.steel});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: FleetTokens.rowGap),
    child: Text(text, style: bodyStyle(FleetTokens.bodyText, color: color)),
  );
}

class FleetStars extends StatelessWidget {
  const FleetStars({
    super.key,
    required this.stars,
    required this.max,
    this.size = FleetTokens.starIcon,
  });

  final int stars;
  final int max;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).fleetStarsLabel(stars),
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < max; i++)
          Icon(
            i < stars ? Icons.star : Icons.star_border,
            size: size,
            color: i < stars ? AppColors.yellow : AppColors.steel,
          ),
      ],
    ),
  );
}

class FleetBadge extends StatelessWidget {
  const FleetBadge(this.text, {super.key, this.color = AppColors.steel});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: FleetTokens.badgePadH,
      vertical: FleetTokens.badgePadV,
    ),
    decoration: BoxDecoration(
      border: Border.all(color: color),
      borderRadius: BorderRadius.circular(FleetTokens.badgeRadius),
    ),
    child: Text(
      text,
      maxLines: 1,
      style: bodyStyle(
        FleetTokens.badgeText,
        color: color,
        weight: FontWeight.w600,
      ),
    ),
  );
}

/// Seviye çubukları (ör. 3/5).
class FleetLevelPips extends StatelessWidget {
  const FleetLevelPips({super.key, required this.level, required this.max});

  final int level;
  final int max;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).fleetLevelValue(level, max),
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < max; i++)
          Container(
            width: FleetTokens.levelPipWidth,
            height: FleetTokens.levelPipHeight,
            margin: const EdgeInsetsDirectional.only(
              end: FleetTokens.levelPipGap,
            ),
            decoration: BoxDecoration(
              color: i < level ? AppColors.yellow : AppColors.divider,
              borderRadius: BorderRadius.circular(FleetTokens.levelPipGap),
            ),
          ),
      ],
    ),
  );
}

/// "Ne eksik" kartı: boştaki elemanlı araçlar, elemansız araçlar, boştaki
/// elemanlar, şantiye doluluğu ve bir sonraki kademenin filo şartı.
class FleetCapacityCard extends ConsumerWidget {
  const FleetCapacityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final s = FleetSummary.of(
      state,
      ref.watch(balanceProvider),
      ref.watch(economyProvider),
    );
    final lines = <(String, Color)>[
      (
        [
          l.fleetSummarySites(s.activeSites, s.maxSites),
          l.fleetSummaryIdle(s.idleHaul, s.idleDig),
        ].join(' · '),
        AppColors.text,
      ),
      if (s.crewlessVehicles > 0)
        (l.fleetSummaryCrewless(s.crewlessVehicles), AppColors.warning),
      if (s.idleDrivers + s.idleOperators > 0)
        (
          l.fleetSummaryIdleStaff(s.idleDrivers, s.idleOperators),
          AppColors.steel,
        ),
      if (s.nextSiteTier != null &&
          (s.missingIdleHaul > 0 || s.missingIdleDig > 0))
        (
          l.fleetSummaryNextSite(s.missingIdleHaul, s.missingIdleDig),
          AppColors.warning,
        ),
      if (s.targetTier != null)
        (
          l.fleetSummaryTarget(
            l.jobTierName(s.targetTier!.tier),
            s.targetTier!.minHaul,
            s.targetTier!.minDig,
            s.missingTargetHaul,
            s.missingTargetDig,
          ),
          AppColors.yellow,
        ),
    ];
    return GameCard(
      padding: fleetCardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (text, color) in lines)
            Text(text, style: bodyStyle(FleetTokens.bodyText, color: color)),
        ],
      ),
    );
  }
}

/// balance.staff içindeki yıldıza göre listeden değer (hız, maaş).
double starValue(BalanceConfig balance, String key, int stars) {
  final list = balance.staff.dList(key);
  return list[(stars - 1).clamp(0, list.length - 1)];
}

/// Çarpan metni: 1.2 → "1,2".
String fleetMult(BuildContext context, double value) {
  final locale = Localizations.localeOf(context).toString();
  return NumberFormat('#,##0.##', locale).format(value);
}

/// Sprite görseli; dosya yoksa / açılamazsa [fallback] simgesi çizilir.
class FleetSprite extends StatelessWidget {
  const FleetSprite({
    super.key,
    required this.asset,
    required this.fallback,
    required this.width,
    required this.height,
    this.fallbackColor = AppColors.steel,
    this.dimmed = false,
  });

  /// Araç sprite'ı (FleetSprites.vehicles tablosu üzerinden).
  factory FleetSprite.vehicle(
    VehicleType type,
    VehicleSpec spec, {
    Key? key,
    double width = FleetTokens.vehicleSpriteWidth,
    double height = FleetTokens.vehicleSpriteHeight,
    Color fallbackColor = AppColors.steel,
    bool dimmed = false,
  }) => FleetSprite(
    key: key,
    asset: FleetSprites.vehicle(type),
    fallback: fleetVehicleIcon(spec.role),
    width: width,
    height: height,
    fallbackColor: fallbackColor,
    dimmed: dimmed,
  );

  final String asset;
  final IconData fallback;
  final double width;
  final double height;
  final Color fallbackColor;

  /// Soluk çiz (ör. personeli olmayan araç).
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      width: width,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => SizedBox(
        width: width,
        height: height,
        child: Icon(
          fallback,
          size: height >= FleetTokens.panelSpriteHeight
              ? FleetTokens.panelIcon
              : FleetTokens.cardIcon,
          color: fallbackColor,
        ),
      ),
    );
    return ExcludeSemantics(
      child: dimmed
          ? Opacity(opacity: FleetTokens.idleSpriteOpacity, child: image)
          : image,
    );
  }
}

/// Sağ panel gövdesi (SidePanel scrollable: false ile): kaydırılır, alt kenarda
/// solar — görünüm sınırında yarım kalan satır kırpık bir çizgi gibi görünmez.
class FleetPanelBody extends StatelessWidget {
  const FleetPanelBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) {
      final stop = rect.height <= FleetTokens.panelFadeHeight
          ? 0.0
          : 1 - FleetTokens.panelFadeHeight / rect.height;
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Colors.white, Colors.white, Colors.transparent],
        stops: [0, stop, 1],
      ).createShader(rect);
    },
    child: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: FleetTokens.panelFadeHeight),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

/// Küçük, çerçeveli ikincil düğme (ör. "Reklam izle, hemen yenile").
class FleetSecondaryButton extends StatelessWidget {
  const FleetSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null ? AppColors.disabledText : AppColors.yellow;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(0, FleetTokens.secondaryButtonHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.gap),
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            FleetTokens.secondaryButtonRadius,
          ),
        ),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: FleetTokens.secondaryButtonIcon, color: color),
            const SizedBox(width: AppSizes.gapTiny),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(
                FleetTokens.labelText,
                color: color,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kalan süre → "12:34" (dakika:saniye); bir saati aşarsa dakika büyür.
String fleetCountdown(int remainingMs) {
  final sec = (remainingMs / Duration.millisecondsPerSecond).ceil();
  final clamped = sec < 0 ? 0 : sec;
  final m = clamped ~/ Duration.secondsPerMinute;
  final s = clamped % Duration.secondsPerMinute;
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// Başlık sağındaki doluluk rozeti ("Araçlar 6/8 (garaj)"); doluysa uyarı renginde.
class FleetCapacityBadge extends StatelessWidget {
  const FleetCapacityBadge({super.key, required this.text, required this.full});

  final String text;
  final bool full;

  @override
  Widget build(BuildContext context) =>
      FleetBadge(text, color: full ? AppColors.warning : AppColors.steel);
}

/// Garaj / ofis dolu uyarısı ve Şirket sekmesine yönlendiren düğme.
class FleetCapacityFullNote extends ConsumerWidget {
  const FleetCapacityFullNote({
    super.key,
    required this.text,
    required this.buttonLabel,
  });

  final String text;
  final String buttonLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FleetNote(text, color: AppColors.warning),
      FleetSecondaryButton(
        icon: Icons.business,
        label: buttonLabel,
        onPressed: () {
          ref.read(feedbackProvider).buttonTap();
          ref.read(currentTabProvider.notifier).go(ShellTab.company);
        },
      ),
    ],
  );
}
