// Ajan 5 — Şirket sekmesi (kasa, seviye, sıralama, ayarlar, dil). Giriş noktası sabit.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';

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

class _CompanyMain extends ConsumerWidget {
  const _CompanyMain();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(gameStateProvider);
    final rank = ref.watch(economyProvider).playerRank(s);
    final locale = Localizations.localeOf(context).toString();
    final volume = NumberFormat.decimalPattern(locale);

    final rows = [
      _RankRow(l.corePlayerCompany, s.company.totalDugM3, player: true),
      for (final r in s.rivals)
        _RankRow(l.rivalName(r.nameIndex), r.totalDugM3),
    ]..sort((a, b) => b.dugM3.compareTo(a.dugM3));
    // Oyuncunun satırı motorun söylediği sıraya oturtulur (tek doğruluk kaynağı).
    final playerRow = rows.firstWhere((r) => r.player);
    rows.remove(playerRow);
    rows.insert((rank - 1).clamp(0, rows.length), playerRow);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenHeader(title: l.uiTabCompany),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.gapLarge,
            AppSizes.gapMedium,
            AppSizes.gapLarge,
            AppSizes.gap,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: StatTile(
                  label: l.uiCompanyCash,
                  value: MoneyText(s.company.cash, color: AppColors.yellow),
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
                flex: 2,
                child: StatTile(
                  label: l.uiCompanyTotalDug,
                  value: Text(
                    l.coreVolumeM3(volume.format(s.company.totalDugM3.round())),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.gapLarge),
          child: Text(
            l.uiRankingTitle(rows.length),
            style: displayStyle(AppSizes.bodyText, color: AppColors.steel),
          ),
        ),
        const SizedBox(height: AppSizes.gapTiny),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.gapLarge,
              0,
              AppSizes.gapLarge,
              AppSizes.gapLarge,
            ),
            itemExtent: AppSizes.rankRowHeight,
            itemCount: rows.length,
            itemBuilder: (context, i) => _RankTile(
              position: i + 1,
              row: rows[i],
              volume: l.coreVolumeM3(volume.format(rows[i].dugM3.round())),
            ),
          ),
        ),
      ],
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

// ── Sağ panel: ayarlar ─────────────────────────────────────────────────

class _SettingsPanel extends ConsumerWidget {
  const _SettingsPanel();

  void _update(WidgetRef ref, GameSettings settings) =>
      ref.read(gameActionsProvider).updateSettings(settings);

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      // AppEntry'nin iç Navigator'ı (Malzeme yerelleştirmesi orada).
      useRootNavigator: false,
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
