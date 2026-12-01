// Ajan 5 — İstanbul ilçe şeması (Bölüm 15.1): iki yaka + Boğaz şeridi, ilçeler yaklaşık
// yerlerinde kareler. İlçe seçimi ve şube açma ekranları bunu paylaşır.
// İlçe adları veriden (özel ad), açıklamalar ARB'den.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';
import 'district_map_tokens.dart';

const _europe = 'avrupa';
const _trio = 3; // num-ok

/// Fiyat çarpanı → 1 (₺), 2 (₺₺), 3 (₺₺₺).
int districtPriceTier(District d) => d.priceMult >= DistrictPriceTiers.three
    ? 3 // num-ok
    : d.priceMult >= DistrictPriceTiers.two
    ? 2
    : 1;

String districtPriceText(AppLocalizations l, District d) =>
    switch (districtPriceTier(d)) {
      1 => l.uiDistrictPriceTier1,
      2 => l.uiDistrictPriceTier2,
      _ => l.uiDistrictPriceTier3,
    };

/// En ağır basan zemin.
SoilType dominantSoil(District d) => SoilType.values.reduce(
  (a, b) => (d.soilWeights[b] ?? 0) > (d.soilWeights[a] ?? 0) ? b : a,
);

String soilName(AppLocalizations l, SoilType s) => switch (s) {
  SoilType.soft => l.uiSoilSoft,
  SoilType.clay => l.uiSoilClay,
  SoilType.rock => l.uiSoilRock,
};

Color soilColor(SoilType s) => switch (s) {
  SoilType.soft => AppColors.soilSoft,
  SoilType.clay => AppColors.soilClay,
  SoilType.rock => AppColors.soilRock,
};

/// Ekran okuyucu ve yuva metni: "Kadıköy, ₺₺₺, Killi zemin, Dar sokak".
String districtSummary(AppLocalizations l, District d) => [
  d.name,
  districtPriceText(l, d),
  soilName(l, dominantSoil(d)),
  if (d.narrowStreets) l.uiDistrictNarrow,
].join(', ');

/// Önerilen [count] ilçe: aynı yakada, şemada birbirine komşu; ortalama fiyatı dengeli,
/// dar sokağı ve kayası az. Komşu üçlü yoksa tek tek en iyi puanlılar.
List<String> suggestedDistricts(List<District> districts, int count) {
  double score(Iterable<District> ds) {
    final n = ds.length;
    final mean = ds.map((d) => d.priceMult).reduce((a, b) => a + b) / n;
    final narrow = ds.where((d) => d.narrowStreets).length;
    final rock =
        ds
            .map((d) => d.soilWeights[SoilType.rock] ?? 0)
            .reduce((a, b) => a + b) /
        n;
    return (mean - DistrictSuggestion.targetPriceMult).abs() +
        narrow * DistrictSuggestion.narrowPenalty +
        rock * DistrictSuggestion.rockPenalty;
  }

  bool near(District a, District b) {
    final ca = DistrictMapGrid.cells[a.id];
    final cb = DistrictMapGrid.cells[b.id];
    if (ca == null || cb == null || a.side != b.side) return false;
    final dx = (ca.$1 - cb.$1).abs();
    final dy = (ca.$2 - cb.$2).abs();
    return (dx > dy ? dx : dy) <= DistrictSuggestion.maxCellDistance;
  }

  if (count == _trio && districts.length >= count) {
    List<District>? best;
    var bestScore = double.infinity;
    final n = districts.length;
    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        if (!near(districts[i], districts[j])) continue;
        for (var k = j + 1; k < n; k++) {
          final trio = [districts[i], districts[j], districts[k]];
          if (!near(trio[0], trio[2]) || !near(trio[1], trio[2])) continue;
          final s = score(trio);
          if (s < bestScore) {
            bestScore = s;
            best = trio;
          }
        }
      }
    }
    if (best != null) return [for (final d in best) d.id];
  }
  final sorted = [...districts]
    ..sort((a, b) => score([a]).compareTo(score([b])));
  return [for (final d in sorted.take(count)) d.id];
}

/// İki yakalı şema. [owned] seçilemez (şube var); [full] iken seçili olmayanlar soluk.
class DistrictMap extends StatelessWidget {
  const DistrictMap({
    super.key,
    required this.districts,
    required this.selected,
    required this.onTap,
    this.owned = const {},
    this.suggested = const {},
    this.full = false,
  });

  final List<District> districts;
  final Set<String> selected;
  final Set<String> owned;
  final Set<String> suggested;
  final bool full;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final europe = districts.where((d) => d.side == _europe).toList();
    final anatolia = districts.where((d) => d.side != _europe).toList();
    final onGrid = districts.every(
      (d) => DistrictMapGrid.cells.containsKey(d.id),
    );

    Widget tile(District d) => DistrictTile(
      district: d,
      selected: selected.contains(d.id),
      owned: owned.contains(d.id),
      suggested: suggested.contains(d.id),
      dimmed: full && !selected.contains(d.id) && !owned.contains(d.id),
      onTap: () => onTap(d.id),
    );

    Widget side(List<District> ds, int columns) => onGrid
        ? _Grid(columns: columns, children: {for (final d in ds) d.id: tile(d)})
        : SingleChildScrollView(
            child: Wrap(
              spacing: AppSizes.districtTileGap,
              runSpacing: AppSizes.districtTileGap,
              children: [
                for (final d in ds)
                  SizedBox(
                    width: AppSizes.districtListTileWidth,
                    height: AppSizes.districtListTileHeight,
                    child: tile(d),
                  ),
              ],
            ),
          );

    Widget label(String text) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: displayStyle(AppSizes.captionText, color: AppColors.steel),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppSizes.districtSideLabel,
          child: Row(
            children: [
              Expanded(
                flex: DistrictMapGrid.europeColumns,
                child: label(l.uiDistrictSideEurope),
              ),
              const SizedBox(width: AppSizes.districtBosphorus),
              Expanded(
                flex: DistrictMapGrid.anatoliaColumns,
                child: Padding(
                  padding: const EdgeInsets.only(left: AppSizes.gapTiny),
                  child: label(l.uiDistrictSideAnatolia),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: DistrictMapGrid.europeColumns,
                child: side(europe, DistrictMapGrid.europeColumns),
              ),
              const _Bosphorus(),
              Expanded(
                flex: DistrictMapGrid.anatoliaColumns,
                child: side(anatolia, DistrictMapGrid.anatoliaColumns),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});

  final int columns;
  final Map<String, Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth / columns;
      final rowH = c.maxHeight / DistrictMapGrid.rows;
      // Uzun ekranda (iPad) kareler sünmesin: en çok genişlik × oran, dikeyde ortalı.
      final h = rowH < w * AppSizes.districtTileMaxAspect
          ? rowH
          : w * AppSizes.districtTileMaxAspect;
      final top0 = (c.maxHeight - h * DistrictMapGrid.rows) / 2;
      const gap = AppSizes.districtTileGap;
      return Stack(
        children: [
          for (final MapEntry(key: id, value: child) in children.entries)
            Positioned(
              left: DistrictMapGrid.cells[id]!.$1 * w + gap / 2,
              top: top0 + DistrictMapGrid.cells[id]!.$2 * h + gap / 2,
              width: w - gap,
              height: h - gap,
              child: child,
            ),
        ],
      );
    },
  );
}

class _Bosphorus extends StatelessWidget {
  const _Bosphorus();

  @override
  Widget build(BuildContext context) => Container(
    width: AppSizes.districtBosphorus,
    margin: const EdgeInsets.symmetric(horizontal: AppSizes.gapTiny / 2),
    decoration: BoxDecoration(
      color: AppColors.sea,
      borderRadius: BorderRadius.circular(AppSizes.districtBosphorus / 2),
    ),
    alignment: Alignment.center,
    child: ExcludeSemantics(
      child: RotatedBox(
        quarterTurns: 3, // num-ok
        child: Text(
          AppLocalizations.of(context).uiDistrictBosphorus,
          maxLines: 1,
          style: displayStyle(
            AppSizes.districtMeta,
            color: AppColors.seaText,
          ).copyWith(letterSpacing: AppSizes.districtBosphorusSpacing),
        ),
      ),
    ),
  );
}

/// Fiyat (₺₺), baskın zemin noktası ve dar sokak simgesi.
class DistrictMeta extends StatelessWidget {
  const DistrictMeta({super.key, required this.district, this.color});

  final District district;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = color ?? AppColors.steel;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          districtPriceText(l, district),
          maxLines: 1,
          style: displayStyle(AppSizes.districtMeta, color: c),
        ),
        const SizedBox(width: AppSizes.gapTiny),
        Container(
          width: AppSizes.districtSoilDot,
          height: AppSizes.districtSoilDot,
          decoration: BoxDecoration(
            color: soilColor(dominantSoil(district)),
            shape: BoxShape.circle,
            border: Border.all(color: c, width: AppSizes.cardBorder / 2),
          ),
        ),
        if (district.narrowStreets) ...[
          const SizedBox(width: AppSizes.gapTiny),
          Icon(narrowStreetIcon, size: AppSizes.districtIcon, color: c),
        ],
      ],
    );
  }
}

const narrowStreetIcon = Icons.compare_arrows_rounded;

class DistrictTile extends ConsumerWidget {
  const DistrictTile({
    super.key,
    required this.district,
    required this.onTap,
    this.selected = false,
    this.owned = false,
    this.suggested = false,
    this.dimmed = false,
  });

  final District district;
  final bool selected;
  final bool owned;
  final bool suggested;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final fg = selected ? AppColors.asphalt : AppColors.text;
    final meta = selected ? AppColors.asphalt : AppColors.steel;
    final radius = BorderRadius.circular(AppSizes.districtTileRadius);
    final flag = owned
        ? Icons.location_on_rounded
        : selected
        ? Icons.check_circle_rounded
        : suggested
        ? Icons.star_rounded
        : null;
    return Semantics(
      button: !owned,
      selected: selected,
      enabled: !owned,
      label: [
        districtSummary(l, district),
        if (owned) l.uiBranchOwned,
        if (suggested && !selected) l.uiDistrictSuggested,
      ].join(', '),
      excludeSemantics: true,
      child: Opacity(
        opacity: dimmed ? AppSizes.districtDisabledOpacity : 1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: owned
              ? null
              : () {
                  ref.read(feedbackProvider).buttonTap();
                  onTap();
                },
          child: AnimatedContainer(
            duration: AppDurations.pressDown,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.yellow
                  : owned
                  ? AppColors.bar
                  : AppColors.card,
              borderRadius: radius,
              border: Border.all(
                color: selected || owned ? AppColors.yellow : AppColors.divider,
                width: AppSizes.cardBorder,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.gapTiny),
            child: LayoutBuilder(
              builder: (context, c) {
                // Büyük karede (iPad) yazı da orantılı büyür.
                final k = (c.maxHeight / AppSizes.districtTileBaseHeight).clamp(
                  1.0,
                  AppSizes.districtTileMaxScale,
                );
                return Stack(
                  children: [
                    Positioned.fill(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: c.maxWidth / k,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  district.name,
                                  maxLines: 1,
                                  style: displayStyle(
                                    AppSizes.districtName,
                                    color: owned ? AppColors.yellow : fg,
                                  ),
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: DistrictMeta(
                                  district: district,
                                  color: meta,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (flag != null)
                      Positioned(
                        top: AppSizes.cardBorder,
                        right: 0,
                        child: Icon(
                          flag,
                          size: AppSizes.districtFlag * k,
                          color: selected
                              ? AppColors.asphalt
                              : AppColors.yellow,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Simge açıklaması: fiyat, zemin renkleri, dar sokak.
class DistrictLegend extends StatelessWidget {
  const DistrictLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final style = bodyStyle(AppSizes.captionText, color: AppColors.steel);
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
        alignment: WrapAlignment.end,
        spacing: AppSizes.gapMedium,
        runSpacing: AppSizes.cardBorder,
        children: [
          item(
            Text(
              l.uiDistrictPriceTier3,
              style: displayStyle(AppSizes.captionText, color: AppColors.text),
            ),
            l.uiDistrictPriceLegend,
          ),
          item(
            const Icon(
              narrowStreetIcon,
              size: AppSizes.districtIcon,
              color: AppColors.text,
            ),
            l.uiDistrictNarrowLegend,
          ),
          for (final s in SoilType.values)
            item(
              Container(
                width: AppSizes.districtSoilDot,
                height: AppSizes.districtSoilDot,
                decoration: BoxDecoration(
                  color: soilColor(s),
                  shape: BoxShape.circle,
                ),
              ),
              soilName(l, s),
            ),
        ],
      ),
    );
  }
}
