// Ajan 5 — İstanbul harita gezgini (Aşama 8, §17): çalışılan ilçeler, işler / şantiyeler /
// projeler / keşifler; yakınlaşınca mahalleler. Mahalleye dokununca bilgi kartı ve keşif.
// Mahalle verisi olmayan ilçede istanbul.json'daki mahalle listesinden seçilir.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../district/district_map.dart';
import '../district/district_map_tokens.dart';
import '../kit/kit.dart';

/// Gezgini kabuğun üstüne tam ekran açar.
Future<void> openCityExplorer(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const CityExplorerPage()));

/// Haritada bir mahalleye (ya da yalnızca ilçeye) bağlı oyun öğesi.
typedef MapItem = ({
  MapMarkerKind kind,
  String districtId,
  String? neighborhood,
  String label,
});

/// Durumdaki açık işler, şantiyeler, projeler ve keşifler.
List<MapItem> mapItemsOf(GameState s, AppLocalizations l) => [
  for (final j in s.jobs)
    if (j.status != JobStatus.paid)
      (
        kind: MapMarkerKind.site,
        districtId: j.regionId,
        neighborhood: j.neighborhood,
        label: l.jobTierName(j.tier),
      ),
  for (final t in s.tenderBoard)
    (
      kind: MapMarkerKind.tender,
      districtId: t.regionId,
      neighborhood: t.neighborhood,
      label: l.jobTierName(t.tier),
    ),
  for (final p in s.constructions)
    if (p.districtId != null &&
        p.phase != ConstructionPhase.done &&
        p.phase != ConstructionPhase.ready)
      (
        kind: MapMarkerKind.project,
        districtId: p.districtId!,
        neighborhood: p.neighborhood,
        label: l.uiMapLegendProject,
      ),
  for (final v in s.surveys)
    (
      kind: v.done ? MapMarkerKind.surveyDone : MapMarkerKind.survey,
      districtId: v.districtId,
      neighborhood: v.neighborhood,
      label: l.uiMapLegendSurvey,
    ),
];

/// Mahalledeki en son keşif.
Survey? surveyAt(GameState s, String districtId, String neighborhood) => s
    .surveys
    .where((v) => v.districtId == districtId && v.neighborhood == neighborhood)
    .lastOrNull;

class CityExplorerPage extends ConsumerStatefulWidget {
  const CityExplorerPage({super.key});

  @override
  ConsumerState<CityExplorerPage> createState() => _CityExplorerPageState();
}

class _CityExplorerPageState extends ConsumerState<CityExplorerPage> {
  NeighborhoodRef? _sel;

  void _select(String districtId, String name) =>
      setState(() => _sel = (districtId: districtId, name: name));

  /// Mahalle verisi olmayan (ya da eksik) ilçe: listeden seç.
  Future<void> _pickFromList(District d) async {
    final l = AppLocalizations.of(context);
    final name = await showDialog<String>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.dialogMaxWidth),
          child: Material(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.gapMedium),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.uiMapPickNeighborhood(d.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: displayStyle(AppSizes.titleText),
                        ),
                      ),
                      const CloseIconButton(),
                    ],
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: AppSizes.gap,
                        runSpacing: AppSizes.gap,
                        children: [
                          for (final n in d.neighborhoods)
                            ActionChip(
                              label: Text(n),
                              onPressed: () => Navigator.of(context).pop(n),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (name != null && mounted) _select(d.id, name);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final city = ref.watch(cityProvider);
    final state = ref.watch(gameStateProvider);
    final worked = state.company.unlockedRegionIds.toSet();
    final items = mapItemsOf(state, l);
    final sel = _sel;
    // Seçili mahallenin sınırı yoksa ilçesi vurgulanır.
    final selShapes = sel == null
        ? null
        : ref.watch(neighborhoodShapesProvider(sel.districtId)).value;
    final selHasShape = selShapes?.any((s) => s.name == sel?.name) ?? false;

    return UiScale(
      child: Scaffold(
        backgroundColor: AppColors.asphalt,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.gapLarge,
              AppSizes.gapTiny,
              AppSizes.gapLarge,
              AppSizes.gap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.map_rounded,
                      size: AppSizes.topBarIcon,
                      color: AppColors.yellow,
                    ),
                    const SizedBox(width: AppSizes.gapTiny),
                    Text(
                      l.uiMapExplorerTitle,
                      maxLines: 1,
                      style: displayStyle(AppSizes.titleText),
                    ),
                    const SizedBox(width: AppSizes.gapMedium),
                    const Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _Legend(),
                        ),
                      ),
                    ),
                    const CloseIconButton(),
                  ],
                ),
                const HazardStripe(),
                const SizedBox(height: AppSizes.gapTiny),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: DistrictMap(
                          districts: city.districts,
                          selected: {
                            if (sel != null && !selHasShape) sel.districtId,
                          },
                          owned: worked,
                          ownedTappable: true,
                          showInfoCard: false,
                          maxScale: DistrictMapSizes.explorerMaxScale,
                          neighborhoodLayer: true,
                          markers: [
                            for (final i in items)
                              MapMarker(
                                districtId: i.districtId,
                                neighborhood: i.neighborhood,
                                kind: i.kind,
                              ),
                          ],
                          selectedNeighborhood: selHasShape ? sel : null,
                          onNeighborhoodTap: _select,
                          reservedBottomLeft: sel == null
                              ? DistrictMapSizes.explorerHint
                              : Size.zero,
                          reservedLeft: sel == null
                              ? 0
                              : DistrictMapSizes.explorerCardWidth +
                                    AppSizes.gap,
                          onTap: (id) {
                            final d = city.byId(id);
                            if (d != null) _pickFromList(d);
                          },
                        ),
                      ),
                      if (sel == null)
                        Positioned(
                          left: AppSizes.gap,
                          bottom: AppSizes.gap,
                          right: DistrictMapSizes.attributionWidth,
                          child: IgnorePointer(
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.gap,
                                  vertical: AppSizes.gapTiny,
                                ),
                                decoration: BoxDecoration(
                                  color: DistrictMapColors.overlay,
                                  borderRadius: BorderRadius.circular(
                                    DistrictMapSizes.radius,
                                  ),
                                ),
                                child: Text(
                                  l.uiMapExplorerHint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: bodyStyle(
                                    AppSizes.captionText,
                                    color: AppColors.steel,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (sel != null && city.byId(sel.districtId) != null)
                        Positioned(
                          left: AppSizes.gap,
                          top: AppSizes.gap,
                          bottom: AppSizes.gap,
                          width: DistrictMapSizes.explorerCardWidth,
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: NeighborhoodCard(
                              district: city.byId(sel.districtId)!,
                              neighborhood: sel.name,
                              items: [
                                for (final i in items)
                                  if (i.districtId == sel.districtId &&
                                      i.neighborhood == sel.name &&
                                      i.kind != MapMarkerKind.survey &&
                                      i.kind != MapMarkerKind.surveyDone)
                                    i,
                              ],
                              onClose: () => setState(() => _sel = null),
                            ),
                          ),
                        ),
                    ],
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

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = bodyStyle(AppSizes.captionText, color: AppColors.steel);
    Widget dot(Color c, {IconData? icon}) => Container(
      width: DistrictMapSizes.explorerLegendIcon,
      height: DistrictMapSizes.explorerLegendIcon,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      child: icon == null
          ? null
          : Icon(
              icon,
              size:
                  DistrictMapSizes.explorerLegendIcon - AppSizes.cardBorder * 2,
              color: DistrictMapColors.markerGlyph,
            ),
    );
    Widget item(Widget mark, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: AppSizes.gapTiny),
        Text(text, maxLines: 1, style: style),
      ],
    );
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSizes.gapMedium,
        children: [
          item(dot(DistrictMapColors.owned), l.uiMapLegendWorked),
          for (final (k, t) in [
            (MapMarkerKind.site, l.uiMapLegendSite),
            (MapMarkerKind.tender, l.uiMapLegendTender),
            (MapMarkerKind.project, l.uiMapLegendProject),
            (MapMarkerKind.survey, l.uiMapLegendSurvey),
          ])
            item(dot(mapMarkerColor(k), icon: mapMarkerIcon(k)), t),
        ],
      ),
    );
  }
}

String _remaining(AppLocalizations l, double seconds) {
  final s = seconds.ceil().clamp(0, double.maxFinite).toInt();
  const perMin = Duration.secondsPerMinute;
  return s >= perMin
      ? l.coreDurationMinSec(s ~/ perMin, s % perMin)
      : l.coreDurationSec(s);
}

/// Mahalle bilgi kartı: fiyat, bilinen zemin, buradaki işler, keşif.
class NeighborhoodCard extends ConsumerWidget {
  const NeighborhoodCard({
    super.key,
    required this.district,
    required this.neighborhood,
    required this.items,
    required this.onClose,
  });

  final District district;
  final String neighborhood;
  final List<MapItem> items;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(gameStateProvider);
    final balance = ref.watch(balanceProvider);
    final survey = surveyAt(state, district.id, neighborhood);
    final soil = survey?.soil == null
        ? null
        : SoilType.values.asNameMap()[survey!.soil];
    final caption = bodyStyle(AppSizes.captionText, color: AppColors.steel);
    final value = displayStyle(AppSizes.bodyText);

    Widget row(String label, Widget v) => Padding(
      padding: const EdgeInsets.only(top: AppSizes.gapTiny),
      child: Row(
        children: [
          Expanded(child: Text(label, maxLines: 1, style: caption)),
          v,
        ],
      ),
    );

    final canStartAgain = survey == null || (survey.done && survey.offerUsed);
    Widget surveyPart;
    if (canStartAgain) {
      final cost = ref.watch(economyProvider).surveyCost(state, district.id);
      final maxActive = balance.survey.i('maxActive');
      final active = state.surveys.where((v) => !v.done).length;
      final busy = active >= maxActive;
      final poor = state.company.cash < cost;
      final outside = !state.company.unlockedRegionIds.contains(district.id);
      surveyPart = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (survey != null)
            Text(l.uiMapSurveyOfferArrived, maxLines: 1, style: caption),
          Text(
            busy
                ? l.uiMapSurveyBusy(maxActive)
                : poor
                ? l.uiMapSurveyNoCash
                : outside
                ? l.uiMapSurveyOutside
                : l.uiMapSurveyHint,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: bodyStyle(
              AppSizes.captionText,
              color: busy || poor ? AppColors.loss : AppColors.steel,
            ),
          ),
          const SizedBox(height: AppSizes.gapTiny),
          PrimaryButton(
            label: l.uiMapSurveyStart(formatMoney(context, cost)),
            icon: Icons.travel_explore_rounded,
            expand: true,
            feedback: true,
            onPressed: busy || poor
                ? null
                : () => ref
                      .read(gameActionsProvider)
                      .startSurvey(district.id, neighborhood),
          ),
        ],
      );
    } else if (!survey.done) {
      surveyPart = Row(
        children: [
          const Icon(
            Icons.travel_explore_rounded,
            size: AppSizes.topBarIcon,
            color: DistrictMapColors.markerSurvey,
          ),
          const SizedBox(width: AppSizes.gapTiny),
          Expanded(
            child: Text(
              l.uiMapSurveyRunning(
                _remaining(l, survey.doneAtSec - state.playTimeSec),
              ),
              maxLines: 2,
              style: displayStyle(
                AppSizes.captionText,
                color: DistrictMapColors.markerSurvey,
              ),
            ),
          ),
        ],
      );
    } else {
      surveyPart = Row(
        children: [
          const Icon(
            Icons.local_shipping_rounded,
            size: AppSizes.topBarIcon,
            color: AppColors.yellow,
          ),
          const SizedBox(width: AppSizes.gapTiny),
          Expanded(
            child: Text(
              l.uiMapSurveyOfferPending,
              maxLines: 2,
              style: displayStyle(
                AppSizes.captionText,
                color: AppColors.yellow,
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.gapMedium,
        AppSizes.gapTiny,
        AppSizes.gapTiny,
        AppSizes.gapMedium,
      ),
      decoration: BoxDecoration(
        color: DistrictMapColors.overlay,
        borderRadius: BorderRadius.circular(DistrictMapSizes.radius),
        border: Border.all(
          color: AppColors.divider,
          width: AppSizes.cardBorder,
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(right: AppSizes.gap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.uiMapPlace(neighborhood, district.name),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: displayStyle(AppSizes.bodyText),
                  ),
                ),
                IconButton(
                  tooltip: l.uiClose,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: AppSizes.topBarIcon,
                    color: AppColors.steel,
                  ),
                  onPressed: onClose,
                ),
              ],
            ),
            row(
              l.uiDistrictPriceLegend,
              Text(
                districtPriceText(l, district),
                style: value.copyWith(color: AppColors.yellow),
              ),
            ),
            row(
              l.uiMapSoil,
              soil == null
                  ? Text(l.uiMapSoilUnknown, style: value)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: AppSizes.districtSoilDot,
                          height: AppSizes.districtSoilDot,
                          decoration: BoxDecoration(
                            color: soilColor(soil),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSizes.gapTiny),
                        Text(soilName(l, soil), style: value),
                      ],
                    ),
            ),
            const SizedBox(height: AppSizes.gap),
            Text(l.uiMapHere, maxLines: 1, style: caption),
            if (items.isEmpty)
              Text(
                l.uiMapHereNone,
                maxLines: 1,
                style: bodyStyle(AppSizes.smallText),
              ),
            for (final i in items)
              Padding(
                padding: const EdgeInsets.only(top: AppSizes.gapTiny),
                child: Row(
                  children: [
                    Icon(
                      mapMarkerIcon(i.kind),
                      size: AppSizes.topBarIcon,
                      color: mapMarkerColor(i.kind),
                    ),
                    const SizedBox(width: AppSizes.gapTiny),
                    Expanded(
                      child: Text(
                        i.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle(AppSizes.smallText),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSizes.gap),
            surveyPart,
          ],
        ),
      ),
    );
  }
}

/// Merkez ve üst şerit için küçük "İstanbul haritası" düğmesi.
class CityMapButton extends ConsumerWidget {
  const CityMapButton({super.key, this.compact = false});

  /// true: yalnızca simge (üst şerit).
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l.uiMapExplorerOpen,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ref.read(feedbackProvider).buttonTap();
          openCityExplorer(context);
        },
        child: compact
            ? const SizedBox(
                width: AppSizes.minTouch,
                height: AppSizes.topBarHeight,
                child: Icon(
                  Icons.map_rounded,
                  size: AppSizes.topBarIcon,
                  color: AppColors.steel,
                ),
              )
            : Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.gap,
                  vertical: AppSizes.gapTiny,
                ),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
                  border: Border.all(
                    color: AppColors.yellow,
                    width: AppSizes.cardBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.map_rounded,
                      size: AppSizes.topBarIcon,
                      color: AppColors.yellow,
                    ),
                    const SizedBox(width: AppSizes.gapTiny),
                    Text(
                      l.uiMapExplorerTitle,
                      maxLines: 1,
                      style: displayStyle(AppSizes.bodyText),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
