// Ajan 3 — şans kartı: ana alanın üstünde küçük kart, sahne durmaz (Bölüm 3.3).
// Tetik: görüntülenen iş, planındaki ilerlemeye gelince (ChanceCardRules.planFor).
// Kart açılınca job.chanceCardShown kalıcı yazılır (modifyJob); iş başına en fazla 1 kart.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../scene/site_sprites.dart';
import '../site_panel.dart' show formatSiteDuration;
import '../site_providers.dart';
import '../site_tokens.dart';
import 'chance_cards.dart';

/// Ana alanın üstüne konur; kart yoksa yer kaplamaz.
class ChanceCardHost extends ConsumerStatefulWidget {
  const ChanceCardHost({
    super.key,
    required this.job,
    required this.autoDigRate,
  });

  final Job job;
  final double autoDigRate;

  @override
  ConsumerState<ChanceCardHost> createState() => _ChanceCardHostState();
}

class _ChanceCardHostState extends ConsumerState<ChanceCardHost> {
  late final ChanceCardRules _rules = ChanceCardRules.fromBalance(
    ref.read(balanceProvider),
  );
  final _plans = <String, ChancePlan>{};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(ChanceCardHost old) {
    super.didUpdateWidget(old);
    _schedule();
  }

  void _schedule() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());

  /// Kartı açar ya da (iş artık aktif değilse) kapatır. Durum değişikliği build dışında.
  void _check() {
    if (!mounted) return;
    final pending = ref.read(pendingChanceCardsProvider.notifier);
    final job = ref.read(gameStateProvider).jobById(widget.job.id);
    if (job == null) return;
    final open = ref.read(pendingChanceCardsProvider)[job.id];
    if (open != null) {
      // Bitmiş işte "ek iş / acele" anlamsızlaşır: kart sessizce kapanır (ceza yok).
      if (job.status != JobStatus.active && !_busy) pending.close(job.id);
      return;
    }
    // Yalnızca oyuncu bu şantiyeye bakarken.
    if (!TickerMode.valuesOf(context).enabled) return;
    if (ref.read(currentTabProvider) != ShellTab.sites) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final plan = _plans.putIfAbsent(job.id, () => _rules.planFor(job.id));
    if (!plan.isDue(job)) return;

    ref
        .read(gameActionsProvider)
        .modifyJob(job.id, (j) => j.copyWith(chanceCardShown: true));
    final type = _rules.pick(plan.pickRoll, job, widget.autoDigRate);
    if (type == null) return;
    final cash = switch (type) {
      ChanceCardType.fillBuyer => _rules.fillBuyerCash(job),
      ChanceCardType.rockVein => _rules.rockVeinNet(job),
      ChanceCardType.scrap => _rules.scrapCash(job, plan.cashRoll),
      _ => 0,
    };
    pending.open(job.id, PendingChanceCard(type: type, cash: cash));
  }

  void _close() =>
      ref.read(pendingChanceCardsProvider.notifier).close(widget.job.id);

  void _cash(int amount) {
    if (amount > 0) {
      ref.read(gameActionsProvider).addJobBonusCash(widget.job.id, amount);
      ref.read(feedbackProvider).coin();
    }
    _close();
  }

  void _modify(Job Function(Job) update) {
    ref.read(gameActionsProvider).modifyJob(widget.job.id, update);
    ref.read(feedbackProvider).buttonTap();
    _close();
  }

  Future<void> _rainTarp() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(adServiceProvider)
        .showRewarded(RewardedPlacement.rainTarp);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _close();
      return;
    }
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).sitePaymentAdFailed)),
    );
  }

  void _accept(PendingChanceCard card) {
    switch (card.type) {
      case ChanceCardType.extraWork:
        _modify(_rules.applyExtraWork);
      case ChanceCardType.rushBonus:
        _modify(_rules.applyRush);
      case ChanceCardType.fillBuyer:
      case ChanceCardType.rockVein:
      case ChanceCardType.scrap:
        _cash(card.cash);
      case ChanceCardType.rain:
        _rainTarp();
    }
  }

  void _skip(PendingChanceCard card) {
    if (card.type == ChanceCardType.rain) {
      _modify(_rules.applyRainSlow);
      return;
    }
    ref.read(feedbackProvider).buttonTap();
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final card = ref.watch(pendingChanceCardsProvider)[widget.job.id];
    return AnimatedSwitcher(
      duration: SiteUiTokens.chanceSlideDuration,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, SiteUiTokens.chanceSlideOffset),
            end: Offset.zero,
          ).animate(a),
          child: child,
        ),
      ),
      child: card == null
          ? const SizedBox.shrink()
          : _CardBody(
              key: ValueKey('${widget.job.id}:${card.type.name}'),
              job: widget.job,
              card: card,
              rules: _rules,
              busy: _busy,
              adReady: ref.watch(adServiceProvider).rewardedReady,
              onAccept: () => _accept(card),
              onSkip: () => _skip(card),
            ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({
    super.key,
    required this.job,
    required this.card,
    required this.rules,
    required this.busy,
    required this.adReady,
    required this.onAccept,
    required this.onSkip,
  });

  final Job job;
  final PendingChanceCard card;
  final ChanceCardRules rules;
  final bool busy;
  final bool adReady;
  final VoidCallback onAccept;
  final VoidCallback onSkip;

  /// Kart simgesi: assets/sprites/card_*.png; dosya yoksa [_icons] yer tutucusu.
  static const _sprites = {
    ChanceCardType.extraWork: SiteSprites.chanceExtraWork,
    ChanceCardType.rushBonus: SiteSprites.chanceRushBonus,
    ChanceCardType.fillBuyer: SiteSprites.chanceFillBuyer,
    ChanceCardType.rockVein: SiteSprites.chanceRockVein,
    ChanceCardType.rain: SiteSprites.chanceRain,
    ChanceCardType.scrap: SiteSprites.chanceScrap,
  };

  /// Yer tutucu Material simgesi (sprite yüklenemezse).
  static const _icons = {
    ChanceCardType.extraWork: Icons.add_location_alt_rounded,
    ChanceCardType.rushBonus: Icons.bolt_rounded,
    ChanceCardType.fillBuyer: Icons.local_shipping_rounded,
    ChanceCardType.rockVein: Icons.landscape_rounded,
    ChanceCardType.rain: Icons.umbrella_rounded,
    ChanceCardType.scrap: Icons.recycling_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final whole = NumberFormat('#,##0', locale);
    final oneDecimal = NumberFormat('#,##0.#', locale);
    String money(int v) => formatMoney(context, v);

    final (String title, String body, String accept) = switch (card.type) {
      ChanceCardType.extraWork => (
        l.siteChanceExtraWorkTitle,
        l.siteChanceExtraWorkBody(
          l.coreVolumeM3(whole.format(rules.extraWorkAddedM3(job).round())),
          money(rules.extraWorkAddedPrice(job)),
        ),
        l.siteChanceExtraWorkAccept,
      ),
      ChanceCardType.rushBonus => (
        l.siteChanceRushTitle,
        l.siteChanceRushBody(
          formatSiteDuration(l, rules.rushWindowSec.round()),
          oneDecimal.format(rules.rushPaymentMult),
        ),
        l.siteChanceRushAccept,
      ),
      ChanceCardType.fillBuyer => (
        l.siteChanceFillTitle,
        l.siteChanceFillBody(money(card.cash)),
        l.siteChanceFillAccept,
      ),
      ChanceCardType.rockVein => (
        l.siteChanceRockTitle,
        l.siteChanceRockBody(
          money(rules.rockBreakerCost(job)),
          money(rules.rockValue(job)),
          money(card.cash),
        ),
        l.siteChanceRockAccept,
      ),
      ChanceCardType.rain => (
        l.siteChanceRainTitle,
        l.siteChanceRainBody,
        l.siteChanceRainAccept,
      ),
      ChanceCardType.scrap => (
        l.siteChanceScrapTitle,
        l.siteChanceScrapBody(money(card.cash)),
        l.siteChanceScrapAccept,
      ),
    };
    final rain = card.type == ChanceCardType.rain;
    final skipLabel = rain
        ? l.siteChanceRainSkip(
            formatSiteDuration(l, rules.rainDurationSec.round()),
            rules.rainSlowPercent,
          )
        : l.siteChanceSkip;
    final canSkip = card.type != ChanceCardType.scrap;

    return SizedBox(
      width: SiteUiTokens.chanceCardWidth,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SiteUiTokens.chanceCardRadius),
          side: const BorderSide(
            color: AppColors.yellow,
            width: SiteUiTokens.chanceCardBorder,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(SiteUiTokens.chanceCardPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CardIcon(
                    sprite: _sprites[card.type]!,
                    fallback: _icons[card.type]!,
                  ),
                  const SizedBox(width: AppSizes.gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: displayStyle(
                            SiteUiTokens.chanceTitleSize,
                            color: AppColors.yellow,
                          ),
                        ),
                        Text(
                          body,
                          maxLines: SiteUiTokens.chanceBodyMaxLines,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: SiteUiTokens.chanceBodySize,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.gap),
              Row(
                children: [
                  Expanded(
                    child: _CardButton(
                      label: accept,
                      icon: rain ? Icons.play_circle_fill_rounded : null,
                      filled: true,
                      onTap: busy || (rain && !adReady) ? null : onAccept,
                    ),
                  ),
                  if (canSkip) ...[
                    const SizedBox(width: AppSizes.gap),
                    Expanded(
                      child: _CardButton(
                        label: skipLabel,
                        filled: false,
                        onTap: busy ? null : onSkip,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// card_*.png; dosya yoksa ya da yüklenemezse sarı kutuda Material simgesi.
class _CardIcon extends StatelessWidget {
  const _CardIcon({required this.sprite, required this.fallback});

  final String sprite;
  final IconData fallback;

  @override
  Widget build(BuildContext context) => Image.asset(
    SiteSprites.prefix + sprite,
    width: SiteUiTokens.chanceSpriteSize,
    height: SiteUiTokens.chanceSpriteSize,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
    errorBuilder: (context, error, stack) => Container(
      width: SiteUiTokens.chanceIconBox,
      height: SiteUiTokens.chanceIconBox,
      decoration: BoxDecoration(
        color: AppColors.yellow,
        borderRadius: BorderRadius.circular(SiteUiTokens.chanceCardRadius / 2),
      ),
      child: Icon(
        fallback,
        color: AppColors.asphalt,
        size: SiteUiTokens.chanceIconSize,
      ),
    ),
  );
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.filled,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool filled;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final fg = !enabled
        ? AppColors.disabledText
        : filled
        ? AppColors.asphalt
        : AppColors.text;
    return Material(
      color: !enabled
          ? AppColors.disabledFill
          : filled
          ? AppColors.yellow
          : AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.steel),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SiteUiTokens.chanceButtonPadH,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: fg, size: SiteUiTokens.chanceButtonText),
                  const SizedBox(width: AppSizes.gapTiny),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: displayStyle(
                      SiteUiTokens.chanceButtonText,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
