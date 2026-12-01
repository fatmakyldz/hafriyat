// Ajan 5 — Şirket sekmesi (kasa, seviye, sıralama, ayarlar, dil). Giriş noktası sabit.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../district/district_map.dart';
import '../district/district_picker_page.dart';
import '../kit/kit.dart';
import 'holding_page.dart';
import 'identity_page.dart';

class CompanyTabPage extends ConsumerWidget {
  const CompanyTabPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      const PanelLayout(main: _CompanyMain(), panel: _SettingsPanel());
}

// ── Ana alan: göstergeler + sıralama ───────────────────────────────────

class _RankRow {
  const _RankRow(this.name, this.dugM3, {this.player = false});
  final String name;
  final double dugM3;
  final bool player;
}

class _CompanyMain extends ConsumerStatefulWidget {
  const _CompanyMain();

  @override
  ConsumerState<_CompanyMain> createState() => _CompanyMainState();
}

class _CompanyMainState extends ConsumerState<_CompanyMain> {
  final _rankScroll = ScrollController();
  int? _scrolledToRank;

  @override
  void dispose() {
    _rankScroll.dispose();
    super.dispose();
  }

  /// Oyuncu satırını sıralama kutusunun ortasına kaydırır (sıra değişince).
  void _revealPlayer(int rank) {
    if (_scrolledToRank == rank) return;
    final first = _scrolledToRank == null;
    _scrolledToRank = rank;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_rankScroll.hasClients) return;
      final pos = _rankScroll.position;
      final target =
          ((rank - 1) * AppSizes.rankRowHeight -
                  (pos.viewportDimension - AppSizes.rankRowHeight) / 2)
              .clamp(pos.minScrollExtent, pos.maxScrollExtent);
      if (first) {
        _rankScroll.jumpTo(target);
      } else {
        _rankScroll.animateTo(
          target,
          duration: AppDurations.rankScroll,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final balance = ref.watch(balanceProvider);
    final sections = ref.watch(companySectionsProvider);
    final rank = economy.playerRank(s);
    final locale = Localizations.localeOf(context).toString();
    final volume = NumberFormat.decimalPattern(locale);
    String m3(double v) => l.coreVolumeM3(volume.format(v.round()));

    final rows = [
      _RankRow(
        companyDisplayName(l, s.identity),
        s.company.totalDugM3,
        player: true,
      ),
      for (final r in s.rivals)
        _RankRow(l.rivalName(r.nameIndex), r.totalDugM3),
    ]..sort((a, b) => b.dugM3.compareTo(a.dugM3));
    // Oyuncunun satırı motorun söylediği sıraya oturtulur (tek doğruluk kaynağı).
    final playerRow = rows.firstWhere((r) => r.player);
    rows.remove(playerRow);
    rows.insert((rank - 1).clamp(0, rows.length), playerRow);
    _revealPlayer(rank);

    final openSites = s.jobs.where((j) => j.status != JobStatus.paid).length;
    final maxSites = economy.maxConcurrentSites(s.company.level);

    const hPad = EdgeInsets.symmetric(horizontal: AppSizes.gapLarge);
    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.gapLarge,
        AppSizes.gapMedium,
        AppSizes.gapLarge,
        AppSizes.gapTiny,
      ),
      child: Text(
        text,
        style: displayStyle(AppSizes.bodyText, color: AppColors.steel),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(title: l.uiTabCompany),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSizes.gapLarge),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.gapLarge,
                  AppSizes.gapMedium,
                  AppSizes.gapLarge,
                  0,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _IdentityCard(identity: s.identity)),
                      const SizedBox(width: AppSizes.gap),
                      Expanded(child: _HoldingCard(holding: s.holding)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.gapLarge,
                  AppSizes.gapMedium,
                  AppSizes.gapLarge,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: StatTile(
                        label: l.uiCompanyCash,
                        value: MoneyText(
                          s.company.cash,
                          color: AppColors.yellow,
                          countDownColor: AppColors.loss,
                        ),
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: l.uiCompanyLevel,
                        value: Text(s.company.level.toString()),
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: l.uiCompanyRank,
                        value: Text(l.uiRankOf(rank, rows.length)),
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: l.uiCompanySites,
                        value: Text(l.uiSitesOf(openSites, maxSites)),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.gapLarge,
                  AppSizes.gapMedium,
                  AppSizes.gapLarge,
                  0,
                ),
                child: _LevelProgress(
                  level: s.company.level,
                  totalDugM3: s.company.totalDugM3,
                  thresholds: balance.company.dList('levelThresholdsM3'),
                  m3: m3,
                ),
              ),
              title(l.uiBranchesTitle),
              const Padding(padding: hPad, child: _Branches()),
              title(l.uiRankingTitle(rows.length)),
              Padding(
                padding: hPad,
                child: SizedBox(
                  height: AppSizes.rankRowHeight * AppSizes.rankVisibleRows,
                  child: ListView.builder(
                    controller: _rankScroll,
                    padding: EdgeInsets.zero,
                    itemExtent: AppSizes.rankRowHeight,
                    itemCount: rows.length,
                    itemBuilder: (context, i) => _RankTile(
                      position: i + 1,
                      row: rows[i],
                      volume: m3(rows[i].dugM3),
                    ),
                  ),
                ),
              ),
              // Kabuk yuvası: sıralamanın altına modül bölümleri (Ajan 4).
              for (final b in sections)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.gapLarge,
                    AppSizes.gapLarge,
                    AppSizes.gapLarge,
                    0,
                  ),
                  child: Builder(builder: b),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Seviye ilerleme çubuğu: toplam kazı → bir sonraki seviye eşiği.
class _LevelProgress extends StatelessWidget {
  const _LevelProgress({
    required this.level,
    required this.totalDugM3,
    required this.thresholds,
    required this.m3,
  });

  final int level;
  final double totalDugM3;
  final List<double> thresholds;
  final String Function(double) m3;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final atMax = level >= thresholds.length;
    final from = thresholds[(level - 1).clamp(0, thresholds.length - 1)];
    final to = atMax ? from : thresholds[level];
    final progress = atMax || to <= from
        ? 1.0
        : ((totalDugM3 - from) / (to - from)).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                atMax
                    ? l.uiLevelMaxTitle(level)
                    : l.uiLevelProgressTitle(level, level + 1),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: displayStyle(AppSizes.bodyText),
              ),
            ),
            Text(
              atMax
                  ? m3(totalDugM3)
                  : l.uiProgressValue(m3(totalDugM3), m3(to)),
              maxLines: 1,
              style: displayStyle(AppSizes.bodyText, color: AppColors.steel),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.gapTiny),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.progressHeight),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: progress),
            duration: AppDurations.moneyCountUp,
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: AppSizes.progressHeight,
              color: AppColors.yellow,
              backgroundColor: AppColors.card,
            ),
          ),
        ),
      ],
    );
  }
}

/// Şubeler: çalışılan ilçeler + "Yeni ilçede şube aç" (Bölüm 15.1). Bölgeler artık
/// sıralamayla açılmaz; yeni ilçe kasa + İtibar karşılığı şubeyle açılır.
class _Branches extends ConsumerWidget {
  const _Branches();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final city = ref.watch(cityProvider);
    final ids = s.company.unlockedRegionIds;
    final canGrow = city.districts.any((d) => !ids.contains(d.id));
    final cashCost = economy.branchCashCost(s);
    final repCost = economy.branchReputationCost(s);
    final affordable =
        s.company.cash >= cashCost && s.holding.reputation >= repCost;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.uiBranchesBody,
          style: bodyStyle(AppSizes.captionText, color: AppColors.steel),
        ),
        const SizedBox(height: AppSizes.gapTiny),
        Wrap(
          spacing: AppSizes.gap,
          runSpacing: AppSizes.gap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final id in ids) _BranchChip(id: id, district: city.byId(id)),
            if (canGrow)
              Semantics(
                button: true,
                label: [
                  l.uiBranchOpen,
                  l.uiBranchCost(formatMoney(context, cashCost), repCost),
                ].join(', '),
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    ref.read(feedbackProvider).buttonTap();
                    openBranchPicker(context);
                  },
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.minTouch,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.gapMedium,
                      vertical: AppSizes.gapTiny,
                    ),
                    decoration: BoxDecoration(
                      color: affordable
                          ? Color.alphaBlend(
                              AppColors.selectedTint,
                              AppColors.card,
                            )
                          : AppColors.asphalt,
                      borderRadius: BorderRadius.circular(AppSizes.gap),
                      border: Border.all(
                        color: affordable
                            ? AppColors.yellow
                            : AppColors.divider,
                        width: AppSizes.cardBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_business_rounded,
                          size: AppSizes.buttonIcon,
                          color: AppColors.yellow,
                        ),
                        const SizedBox(width: AppSizes.gap),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.uiBranchOpen,
                              style: displayStyle(AppSizes.bodyText),
                            ),
                            Text(
                              l.uiBranchCost(
                                formatMoney(context, cashCost),
                                repCost,
                              ),
                              style: bodyStyle(
                                AppSizes.captionText,
                                color: affordable
                                    ? AppColors.yellow
                                    : AppColors.steel,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _BranchChip extends StatelessWidget {
  const _BranchChip({required this.id, required this.district});

  final String id;
  final District? district;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = district;
    return Semantics(
      label: d == null ? id : districtSummary(l, d),
      excludeSemantics: true,
      child: Container(
        height: AppSizes.regionChipHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.gapMedium),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSizes.gap),
          border: Border.all(
            color: AppColors.yellow,
            width: AppSizes.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_on_rounded,
              size: AppSizes.topBarIcon,
              color: AppColors.yellow,
            ),
            const SizedBox(width: AppSizes.gapTiny),
            Text(
              d?.name ?? id,
              style: bodyStyle(
                AppSizes.smallText,
                color: AppColors.text,
                weight: FontWeight.w600,
              ),
            ),
            if (d != null) ...[
              const SizedBox(width: AppSizes.gap),
              DistrictMeta(district: d),
            ],
          ],
        ),
      ),
    );
  }
}

class _RankTile extends StatelessWidget {
  const _RankTile({
    required this.position,
    required this.row,
    required this.volume,
  });

  final int position;
  final _RankRow row;
  final String volume;

  @override
  Widget build(BuildContext context) {
    final color = row.player ? AppColors.asphalt : AppColors.text;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSizes.cardBorder),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.gapMedium),
      decoration: BoxDecoration(
        color: row.player ? AppColors.yellow : AppColors.card,
        borderRadius: BorderRadius.circular(AppSizes.gap),
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppSizes.rankNumberWidth,
            child: Text(
              '$position',
              style: displayStyle(
                AppSizes.bodyText,
                color: row.player ? AppColors.asphalt : AppColors.steel,
              ),
            ),
          ),
          if (row.player) ...[
            const _PlayerLogo(),
            const SizedBox(width: AppSizes.gap),
          ],
          Expanded(
            child: Text(
              row.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(
                AppSizes.smallText,
                color: color,
                weight: row.player ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(volume, style: displayStyle(AppSizes.bodyText, color: color)),
        ],
      ),
    );
  }
}

/// Sıralamadaki oyuncu satırının küçük logosu.
class _PlayerLogo extends ConsumerWidget {
  const _PlayerLogo();

  @override
  Widget build(BuildContext context, WidgetRef ref) => CompanyLogo.of(
    ref.watch(gameStateProvider.select((s) => s.identity)),
    size: AppSizes.logoRank,
  );
}

/// Firma kimliği kartı: logo + ad, dokununca kimlik ekranı.
class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.identity});

  final CompanyIdentity identity;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GameCard(
      padding: const EdgeInsets.all(AppSizes.gap),
      onTap: () => openIdentityPage(context),
      child: Row(
        children: [
          CompanyLogo.of(identity, size: AppSizes.logoCard),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.uiIdentitySection,
                  style: bodyStyle(AppSizes.statLabel, color: AppColors.steel),
                ),
                Text(
                  companyDisplayName(l, identity),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(AppSizes.statValue),
                ),
              ],
            ),
          ),
          Semantics(
            label: l.uiIdentityEdit,
            child: const Icon(
              Icons.edit_rounded,
              size: AppSizes.topBarIcon,
              color: AppColors.yellow,
            ),
          ),
        ],
      ),
    );
  }
}

/// Holding özeti: İtibar bakiyesi, dokununca Holding yatırımları ekranı.
class _HoldingCard extends StatelessWidget {
  const _HoldingCard({required this.holding});

  final HoldingState holding;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GameCard(
      padding: const EdgeInsets.all(AppSizes.gap),
      onTap: () => openHoldingPage(context),
      child: Row(
        children: [
          const Icon(
            Icons.apartment_rounded,
            size: AppSizes.logoCard,
            color: AppColors.yellow,
          ),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: StatTile(
              label: l.uiHoldingReputation,
              value: Text(holding.reputation.toString()),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.steel),
        ],
      ),
    );
  }
}

// ── Sağ panel: ayarlar ─────────────────────────────────────────────────

class _SettingsPanel extends ConsumerWidget {
  const _SettingsPanel();

  void _update(WidgetRef ref, GameSettings settings) =>
      ref.read(gameActionsProvider).updateSettings(settings);

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.dialogMaxWidth),
        child: AlertDialog(
          title: Text(l.uiResetConfirmTitle),
          content: SingleChildScrollView(child: Text(l.uiResetConfirmBody)),
          actionsAlignment: MainAxisAlignment.end,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.uiCancel),
            ),
            PrimaryButton(
              label: l.uiResetConfirm,
              color: AppColors.loss,
              feedback: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await ref.read(gameActionsProvider).resetGame();
    ref.read(currentTabProvider.notifier).go(ShellTab.tenders);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final settings = ref.watch(gameStateProvider.select((s) => s.settings));

    return SidePanel(
      title: l.uiSettingsTitle,
      action: PrimaryButton(
        label: l.uiResetGame,
        icon: Icons.restart_alt_rounded,
        color: AppColors.loss,
        expand: true,
        feedback: true,
        onPressed: () => _confirmReset(context, ref),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.uiSettingsLanguage,
            style: bodyStyle(AppSizes.statLabel, color: AppColors.steel),
          ),
          const SizedBox(height: AppSizes.gapTiny),
          _LanguagePicker(
            value: settings.localeCode,
            onChanged: (code) =>
                _update(ref, settings.copyWith(localeCode: () => code)),
          ),
          const SizedBox(height: AppSizes.gap),
          _ToggleRow(
            icon: Icons.volume_up_rounded,
            label: l.uiSettingsSound,
            value: settings.soundOn,
            onChanged: (v) => _update(ref, settings.copyWith(soundOn: v)),
          ),
          _ToggleRow(
            icon: Icons.vibration_rounded,
            label: l.uiSettingsHaptics,
            value: settings.hapticsOn,
            onChanged: (v) => _update(ref, settings.copyWith(hapticsOn: v)),
          ),
        ],
      ),
    );
  }
}

/// Sistem / Türkçe / English — üç parçalı seçici (her parça ≥ 48 px).
class _LanguagePicker extends ConsumerWidget {
  const _LanguagePicker({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final options = <(String?, String)>[
      (null, l.uiLanguageSystem),
      ('tr', l.uiLanguageTurkish),
      ('en', l.uiLanguageEnglish),
    ];
    return Container(
      height: AppSizes.minTouch,
      decoration: BoxDecoration(
        color: AppColors.asphalt,
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      ),
      padding: const EdgeInsets.all(AppSizes.gapTiny),
      child: Row(
        children: [
          for (final (code, name) in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: code == value,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (code == value) return;
                    ref.read(feedbackProvider).buttonTap();
                    onChanged(code);
                  },
                  child: AnimatedContainer(
                    duration: AppDurations.pressDown,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: code == value
                          ? AppColors.yellow
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppSizes.gap),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        name,
                        maxLines: 1,
                        style: displayStyle(
                          AppSizes.bodyText,
                          color: code == value
                              ? AppColors.asphalt
                              : AppColors.text,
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

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppSizes.gap),
      child: SizedBox(
        height: AppSizes.settingsRowHeight,
        child: Row(
          children: [
            Icon(icon, color: AppColors.steel),
            const SizedBox(width: AppSizes.gapMedium),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: bodyStyle(AppSizes.bodyText),
              ),
            ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    ),
  );
}
