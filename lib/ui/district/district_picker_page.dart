// Ajan 5 — ilçe seçimi (yeni oyun, Bölüm 15.1) ve şube açma (Şirket → Şubeler).
// İlçe seçimi AppEntry'de "Başla"dan sonra, company.unlockedRegionIds boşken gösterilir.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';
import 'district_map.dart';

/// Başlangıçta seçilecek ilçe sayısı (branches.homeDistricts).
int homeDistrictCount(BalanceConfig balance) =>
    balance.branches.has('homeDistricts')
    ? balance.branches.i('homeDistricts')
    : 3; // num-ok

/// Ortak iskelet: başlık + açıklama + simge açıklaması, şema, alt şerit.
class _DistrictScaffold extends StatelessWidget {
  const _DistrictScaffold({
    required this.title,
    required this.body,
    required this.map,
    required this.bar,
    this.closable = false,
  });

  final String title;
  final String body;
  final Widget map;
  final Widget bar;
  final bool closable;

  @override
  Widget build(BuildContext context) => UiScale(
    child: Scaffold(
      backgroundColor: AppColors.asphalt,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.gapLarge,
            AppSizes.gap,
            AppSizes.gapLarge,
            AppSizes.gap,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3, // num-ok
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: displayStyle(AppSizes.titleText),
                        ),
                        Text(
                          body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: bodyStyle(
                            AppSizes.captionText,
                            color: AppColors.steel,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.gapMedium),
                  const Expanded(flex: 2, child: DistrictLegend()),
                  if (closable) const CloseIconButton(),
                ],
              ),
              const SizedBox(height: AppSizes.gapTiny),
              const HazardStripe(),
              const SizedBox(height: AppSizes.gapTiny),
              Expanded(child: map),
              const SizedBox(height: AppSizes.gap),
              SizedBox(height: AppSizes.districtBarHeight, child: bar),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Seçilen ilçenin alt şeritteki yuvası; boşsa ipucu, doluysa dokununca çıkar.
class _Slot extends StatelessWidget {
  const _Slot({required this.district, this.onRemove});

  final District? district;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = district;
    return Semantics(
      button: d != null && onRemove != null,
      label: d == null
          ? l.uiDistrictSlotEmpty
          : [
              districtSummary(l, d),
              if (onRemove != null) l.uiDistrictRemove,
            ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: d == null ? null : onRemove,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.gap),
          decoration: BoxDecoration(
            color: d == null ? AppColors.asphalt : AppColors.card,
            borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
            border: Border.all(
              color: d == null ? AppColors.divider : AppColors.yellow,
              width: AppSizes.cardBorder,
            ),
          ),
          child: d == null
              ? Center(
                  child: Text(
                    l.uiDistrictSlotEmpty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(
                      AppSizes.smallText,
                      color: AppColors.steel,
                    ),
                  ),
                )
              : Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: AppSizes.topBarIcon,
                      color: AppColors.yellow,
                    ),
                    const SizedBox(width: AppSizes.gapTiny),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: displayStyle(AppSizes.bodyText),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: DistrictMeta(district: d),
                          ),
                        ],
                      ),
                    ),
                    if (onRemove != null)
                      const Icon(
                        Icons.close_rounded,
                        size: AppSizes.topBarIcon,
                        color: AppColors.steel,
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ── Yeni oyun: 3 ilçe seçimi ───────────────────────────────────────────

class DistrictPickerPage extends ConsumerStatefulWidget {
  const DistrictPickerPage({super.key});

  @override
  ConsumerState<DistrictPickerPage> createState() => _DistrictPickerPageState();
}

class _DistrictPickerPageState extends ConsumerState<DistrictPickerPage> {
  final _picked = <String>[];

  void _toggle(String id, int count) => setState(() {
    if (!_picked.remove(id) && _picked.length < count) _picked.add(id);
  });

  void _confirm() {
    if (ref.read(gameActionsProvider).chooseHomeDistricts([..._picked])) {
      ref.read(feedbackProvider).coin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final city = ref.watch(cityProvider);
    final count = homeDistrictCount(ref.watch(balanceProvider));
    final suggested = suggestedDistricts(
      city.districts,
      count,
      geometry: DistrictGeometry.of(ref.watch(cityMapProvider)),
    );
    final isSuggested =
        _picked.length == suggested.length && suggested.every(_picked.contains);

    return _DistrictScaffold(
      title: l.uiDistrictPickTitle,
      body: l.uiDistrictPickBody(count),
      map: DistrictMap(
        districts: city.districts,
        selected: _picked.toSet(),
        suggested: suggested.toSet(),
        full: _picked.length >= count,
        onTap: (id) => _toggle(id, count),
      ),
      bar: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < count; i++) ...[
            Expanded(
              child: _Slot(
                district: i < _picked.length ? city.byId(_picked[i]) : null,
                onRemove: i < _picked.length
                    ? () => _toggle(_picked[i], count)
                    : null,
              ),
            ),
            const SizedBox(width: AppSizes.gap),
          ],
          Center(
            child: PrimaryButton(
              label: l.uiDistrictSuggest,
              icon: Icons.star_rounded,
              color: AppColors.card,
              feedback: true,
              onPressed: isSuggested
                  ? null
                  : () => setState(
                      () => _picked
                        ..clear()
                        ..addAll(suggested),
                    ),
            ),
          ),
          const SizedBox(width: AppSizes.gap),
          SizedBox(
            width: AppSizes.districtConfirmWidth,
            child: Center(
              child: PrimaryButton(
                label: l.uiDistrictConfirm,
                icon: Icons.check_rounded,
                expand: true,
                feedback: true,
                onPressed: _picked.length == count ? _confirm : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Şube açma ──────────────────────────────────────────────────────────

/// Şube açma ekranını kabuğun üstüne tam ekran açar.
Future<void> openBranchPicker(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const BranchPickerPage()));

class BranchPickerPage extends ConsumerStatefulWidget {
  const BranchPickerPage({super.key});

  @override
  ConsumerState<BranchPickerPage> createState() => _BranchPickerPageState();
}

class _BranchPickerPageState extends ConsumerState<BranchPickerPage> {
  String? _picked;

  Future<void> _confirm(District d, String cash, int reputation) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.dialogMaxWidth),
        child: AlertDialog(
          title: Text(l.uiBranchConfirmTitle(d.name)),
          content: SingleChildScrollView(
            child: Text(l.uiBranchConfirmBody(cash, reputation)),
          ),
          actionsAlignment: MainAxisAlignment.end,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.uiCancel),
            ),
            PrimaryButton(
              label: l.uiBranchConfirm,
              feedback: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    if (ref.read(gameActionsProvider).openBranch(d.id)) {
      ref.read(feedbackProvider).coin();
      if (mounted) Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final city = ref.watch(cityProvider);
    final state = ref.watch(gameStateProvider);
    final economy = ref.watch(economyProvider);
    final owned = state.company.unlockedRegionIds.toSet();
    final cashCost = economy.branchCashCost(state);
    final repCost = economy.branchReputationCost(state);
    final cashOk = state.company.cash >= cashCost;
    final repOk = state.holding.reputation >= repCost;
    final cash = formatMoney(context, cashCost);
    final picked = _picked == null || owned.contains(_picked)
        ? null
        : city.byId(_picked!);

    return _DistrictScaffold(
      title: l.uiBranchPickTitle,
      body: l.uiBranchPickBody,
      closable: true,
      map: DistrictMap(
        districts: city.districts,
        selected: {?picked?.id},
        owned: owned,
        onTap: (id) => setState(() => _picked = _picked == id ? null : id),
      ),
      bar: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppSizes.districtSlotWidth * 2,
            child: _Slot(district: picked),
          ),
          const SizedBox(width: AppSizes.gapMedium),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l.uiBranchCost(cash, repCost),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    AppSizes.statValue,
                    color: cashOk && repOk ? AppColors.yellow : AppColors.loss,
                  ),
                ),
                if (!cashOk || !repOk)
                  Text(
                    l.uiBranchShort,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(
                      AppSizes.captionText,
                      color: AppColors.loss,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.gapMedium),
          SizedBox(
            width: AppSizes.districtConfirmWidth,
            child: Center(
              child: PrimaryButton(
                label: l.uiBranchConfirm,
                icon: Icons.add_business_rounded,
                expand: true,
                feedback: true,
                onPressed: picked != null && cashOk && repOk
                    ? () => _confirm(picked, cash, repCost)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
