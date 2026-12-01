// GEÇİCİ — ekran görüntüsü (silinecek).
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/app/app.dart';
import 'package:hafriyat_patronu/app/overrides.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
import 'package:hafriyat_patronu/core/engine/new_game.dart';
import 'package:material_ui/material_ui.dart';

const out = '/tmp/claude-0/-home-user/2758de15-eb4e-51c5-9069-419f0e79441f/scratchpad';

void main() {
  late BalanceConfig balance;
  late CityConfig city;
  setUpAll(() async {
    for (final (family, files) in [
      ('BarlowCondensed', ['BarlowCondensed-SemiBold', 'BarlowCondensed-Bold']),
      ('Inter', ['Inter']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    }
    final mi = FontLoader('MaterialIcons');
    final iconFile = File(
      '/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (iconFile.existsSync()) {
      mi.addFont(Future.value(ByteData.sublistView(iconFile.readAsBytesSync())));
      await mi.load();
    }
    balance = BalanceConfig.fromJsonString(
      File(BalanceConfig.assetPath).readAsStringSync(),
    );
    city = CityConfig.fromJsonString(File(CityConfig.assetPath).readAsStringSync());
  });

  GameState base() {
    final s = newGameState(balance, DefaultEconomy(balance), 1000);
    return s.copyWith(
      tutorialDone: true,
      company: s.company.copyWith(
        unlockedRegionIds: ['kadikoy', 'uskudar', 'atasehir'],
      ),
      identity: s.identity.copyWith(asked: true),
    );
  }

  GameState filled() {
    final s = base();
    final r = math.Random(3);
    final ledger = [
      for (var d = 0; d <= 23; d++)
        DayRecord(
          day: d,
          income: d % 3 == 0 ? 0 : 200000 + r.nextInt(900000) + d * 30000,
          expenses: 80000 + r.nextInt(400000),
          jobsCompleted: d % 3 == 0 ? 0 : 1,
          dugM3: 300,
        ),
    ];
    final vehicles = [
      for (final (i, v) in s.vehicles.indexed)
        v.copyWith(jobId: () => i == 0 ? 'job_a' : null),
    ];
    final clients = [
      const Client(id: 'c1', nameIndex: 3, type: ClientType.contractor, districtId: 'kadikoy'),
      const Client(id: 'c2', nameIndex: 8, type: ClientType.cooperative, districtId: 'uskudar'),
    ];
    final hist = [
      for (var i = 0; i < 10; i++)
        JobRecord(
          jobId: 'h$i',
          tier: 1 + i % 3,
          regionId: ['kadikoy', 'uskudar', 'atasehir'][i % 3],
          neighborhood: ['Moda', 'Kuzguncuk', 'Barbaros'][i % 3],
          clientId: i % 4 == 0 ? null : (i.isEven ? 'c1' : 'c2'),
          contractPrice: 400000 + i * 150000,
          net: i == 4 ? -35000 : 90000 + i * 40000,
          dugM3: 500,
          durationSec: 140 + i * 17,
          finishedDay: i * 2,
          onTime: i != 4,
        ),
    ];
    return s.copyWith(
      gameDay: 23,
      ledger: ledger,
      jobHistory: hist,
      clients: clients,
      vehicles: [
        ...vehicles,
        const Vehicle(id: 'v_extra', type: VehicleType.truck),
      ],
      company: s.company.copyWith(
        cash: 3450000,
        totalDugM3: 3900,
        stats: s.company.stats.copyWith(totalEarned: 8700000, jobsCompleted: 14),
      ),
      holding: s.holding.copyWith(reputation: 7, reputationEarned: 12),
      jobs: [
        Job(
          id: 'job_a',
          tier: 2,
          regionId: 'kadikoy',
          neighborhood: 'Fenerbahçe',
          volumeM3: 1200,
          dugM3: 700,
          contractPrice: 900000,
          durationSec: 300,
          elapsedSec: 140,
          vehicleIds: const [],
        ),
        const Job(
          id: 'job_b',
          tier: 1,
          regionId: 'uskudar',
          neighborhood: 'Çengelköy',
          volumeM3: 500,
          dugM3: 500,
          contractPrice: 300000,
          durationSec: 200,
          elapsedSec: 190,
          vehicleIds: [],
          status: JobStatus.finished,
        ),
      ],
      tenderBoard: [
        for (var i = 0; i < 3; i++)
          Tender(
            id: 't$i',
            tier: 1,
            regionId: 'kadikoy',
            volumeM3: 300,
            durationSec: 120,
            estimatedValue: 200000,
            minHaul: 1,
            minDig: 1,
            invited: i == 2,
          ),
      ],
    );
  }

  final screens = {
    'phone': (const Size(2532, 1170), 3.0, const EdgeInsets.only(left: 47, right: 47, bottom: 21)),
    'ipad': (const Size(2360, 1640), 2.0, const EdgeInsets.only(bottom: 20)),
  };

  for (final (name, stateFn, tab) in [
    ('empty', base, ShellTab.dashboard),
    ('filled', filled, ShellTab.dashboard),
    ('company', filled, ShellTab.company),
  ]) {
    for (final sc in screens.entries) {
      testWidgets('$name ${sc.key}', (tester) async {
        final (size, ratio, safe) = sc.value;
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = ratio;
        tester.view.padding = FakeViewPadding(
          left: safe.left * ratio,
          right: safe.right * ratio,
          bottom: safe.bottom * ratio,
        );
        tester.view.viewPadding = tester.view.padding;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.localeTestValue = const Locale('tr');
        tester.platformDispatcher.localesTestValue = const [Locale('tr')];
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: ProviderScope(
              overrides: [
                ...appOverrides(
                  balance: balance,
                  saveRepository: InMemorySaveRepository(),
                  savedState: stateFn(),
                  city: city,
                  clientNames: ClientNames.fromJsonString(
                    File(ClientNames.assetPath).readAsStringSync(),
                  ),
                  realServices: false,
                ),
                gameEngineRuntimeProvider.overrideWithValue(false),
              ],
              child: const HafriyatApp(),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.text('Başla'));
        await tester.pump(const Duration(seconds: 1));
        final c = ProviderScope.containerOf(
          tester.element(find.byType(HafriyatApp)),
        );
        c.read(currentTabProvider.notifier).go(tab);
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final img = await boundary.toImage(pixelRatio: 1);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          File('$out/$name-${sc.key}.png').writeAsBytesSync(
            bytes!.buffer.asUint8List(),
          );
        });
        if (name == 'filled' && sc.key == 'phone') {
          await tester.drag(find.byType(ListView).first, const Offset(0, -400));
          await tester.pump(const Duration(seconds: 1));
          await tester.runAsync(() async {
            final img = await boundary.toImage(pixelRatio: 1);
            final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
            File('$out/$name-${sc.key}-scrolled.png').writeAsBytesSync(
              bytes!.buffer.asUint8List(),
            );
          });
        }
      });
    }
  }
}
