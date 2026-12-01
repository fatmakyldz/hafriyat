// Ajan 5 — harita gezgini (Aşama 8): sahte mahalle verisiyle katman, dokunma ve keşif;
// verisi olmayan ilçede mahalle listesi; süren / biten keşif kartı.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/new_game.dart';
import 'package:hafriyat_patronu/l10n/app_localizations.dart';
import 'package:hafriyat_patronu/ui/district/district_map.dart';
import 'package:hafriyat_patronu/ui/map/city_explorer_page.dart';
import 'package:material_ui/material_ui.dart';

class FakeSurveyEconomy extends DefaultEconomy {
  FakeSurveyEconomy(super.balance, {super.city});

  @override
  int surveyCost(GameState state, String districtId) =>
      balance.survey.i('cost');
}

class FakeSurveyActions implements GameActions {
  final surveys = <String>[];

  @override
  bool startSurvey(String districtId, String neighborhood) {
    surveys.add('$districtId/$neighborhood');
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final balance = BalanceConfig.fromJsonString(
  File(BalanceConfig.assetPath).readAsStringSync(),
);
final city = CityConfig.fromJsonString(
  File(CityConfig.assetPath).readAsStringSync(),
);
final cityMap = CityMap.fromJsonString(
  File(CityMap.assetPath).readAsStringSync(),
);

/// Kadıköy etiket noktasının iki yanında iki kare mahalle.
List<NeighborhoodShape> fakeKadikoy() {
  final l = cityMap.shapes['kadikoy']!.label;
  const w = 0.004;
  NeighborhoodShape square(String name, double x0) => NeighborhoodShape(name, {
    'rings': [
      [
        [x0, l.y - w],
        [x0 + w, l.y - w],
        [x0 + w, l.y + w],
        [x0, l.y + w],
      ],
    ],
    'label': [x0 + w / 2, l.y],
  });
  return [square('Moda', l.x - w), square('Fenerbahçe', l.x)];
}

GameState baseState() {
  final eco = FakeSurveyEconomy(balance, city: city);
  final s = newGameState(balance, eco, 0);
  return s.copyWith(
    company: s.company.copyWith(
      unlockedRegionIds: ['kadikoy', 'besiktas', 'uskudar'],
    ),
  );
}

Future<FakeSurveyActions> pumpExplorer(
  WidgetTester tester,
  GameState state, {
  Future<List<NeighborhoodShape>> Function(String id)? hoods,
}) async {
  tester.view.physicalSize = const Size(2532, 1170); // 19.5:9
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final actions = FakeSurveyActions();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        balanceProvider.overrideWithValue(balance),
        cityProvider.overrideWithValue(city),
        cityMapProvider.overrideWithValue(cityMap),
        economyProvider.overrideWithValue(
          FakeSurveyEconomy(balance, city: city),
        ),
        gameStateProvider.overrideWithValue(state),
        gameActionsProvider.overrideWithValue(actions),
        neighborhoodShapesProvider.overrideWith(
          (ref, id) =>
              hoods?.call(id) ??
              Future.value(id == 'kadikoy' ? fakeKadikoy() : const []),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: CityExplorerPage(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return actions;
}

/// Harita noktasının ekran konumu (güncel görünümle).
Offset screenOf(WidgetTester tester, MapPoint p) {
  final viewer = find.byType(InteractiveViewer);
  final m = tester
      .widget<InteractiveViewer>(viewer)
      .transformationController!
      .value;
  final fit = MapFit(tester.getSize(viewer), cityMap.aspect);
  return tester.getTopLeft(viewer) +
      MatrixUtils.transformPoint(m, fit.toBox(p));
}

double pxPerUnit(WidgetTester tester) {
  final viewer = find.byType(InteractiveViewer);
  final k = tester
      .widget<InteractiveViewer>(viewer)
      .transformationController!
      .value
      .getMaxScaleOnAxis();
  return MapFit(tester.getSize(viewer), cityMap.aspect).scale * k;
}

void main() {
  test('mahalle geometrisi: dokunma ve görünürlük eşiği', () {
    final g = NeighborhoodGeometry.of(fakeKadikoy());
    final moda = g.byName('Moda')!;
    expect(g.hitTest(moda.label), 'Moda');
    expect(g.hitTest(g.byName('Fenerbahçe')!.label), 'Fenerbahçe');
    expect(g.hitTest((x: 0.0, y: 0.0)), isNull);
    expect(identical(NeighborhoodGeometry.of(g.shapes), g), isTrue);
    expect(neighborhoodLayerVisible(500), isFalse);
    expect(neighborhoodLayerVisible(5000), isTrue);
  });

  testWidgets('ilçeye dokun → yakınlaş; mahalleye dokun → kart ve keşif', (
    tester,
  ) async {
    final actions = await pumpExplorer(tester, baseState());
    expect(neighborhoodLayerVisible(pxPerUnit(tester)), isFalse);

    await tester.tapAt(screenOf(tester, cityMap.shapes['kadikoy']!.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(neighborhoodLayerVisible(pxPerUnit(tester)), isTrue);
    expect(find.byType(Dialog), findsNothing);

    final moda = NeighborhoodGeometry.of(fakeKadikoy()).byName('Moda')!;
    await tester.tapAt(screenOf(tester, moda.label));
    await tester.pump();
    expect(find.text('Moda · Kadıköy'), findsOneWidget);
    expect(find.text('Bilinmiyor'), findsOneWidget);
    expect(find.textContaining('Keşif yap'), findsOneWidget);

    await tester.tap(find.textContaining('Keşif yap'));
    await tester.pump();
    expect(actions.surveys, ['kadikoy/Moda']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mahalle verisi olmayan ilçe: listeden seç, keşif çalışır', (
    tester,
  ) async {
    final actions = await pumpExplorer(tester, baseState());
    await tester.tapAt(screenOf(tester, cityMap.shapes['besiktas']!.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final first = city.byId('besiktas')!.neighborhoods.first;
    expect(find.text(first), findsOneWidget);
    await tester.tap(find.text(first));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('$first · Beşiktaş'), findsOneWidget);
    await tester.tap(find.textContaining('Keşif yap'));
    await tester.pump();
    expect(actions.surveys, ['besiktas/$first']);
  });

  testWidgets('süren keşif kalan süre, biten keşif zemin ve teklif gösterir', (
    tester,
  ) async {
    final s = baseState();
    final n = city.byId('besiktas')!.neighborhoods.first;
    await pumpExplorer(
      tester,
      s.copyWith(
        playTimeSec: 100,
        surveys: [
          Survey(
            districtId: 'besiktas',
            neighborhood: n,
            startedAtSec: 90,
            doneAtSec: 130,
          ),
        ],
      ),
    );
    await tester.tapAt(screenOf(tester, cityMap.shapes['besiktas']!.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(n));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Keşif sürüyor · 30 sn kaldı'), findsOneWidget);
    expect(find.textContaining('Keşif yap'), findsNothing);

    await pumpExplorer(
      tester,
      s.copyWith(
        surveys: [
          Survey(
            districtId: 'kadikoy',
            neighborhood: 'Moda',
            startedAtSec: 0,
            doneAtSec: 10,
            soil: SoilType.rock.name,
          ),
        ],
      ),
    );
    await tester.tapAt(screenOf(tester, cityMap.shapes['kadikoy']!.label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final moda = NeighborhoodGeometry.of(fakeKadikoy()).byName('Moda')!;
    await tester.tapAt(screenOf(tester, moda.label));
    await tester.pump();
    expect(find.text('Kayalı zemin'), findsOneWidget);
    expect(find.text('Keşif teklifi yolda'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
