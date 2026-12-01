// Ajan 7 — Aşama 1 duman testi: uygulamanın tamamı açılır, çekirdek döngü baştan sona
// oynanır ve kayıt yeniden açılışta korunur (durduran maddeler 1, 2, 3).
// A: eksiltme duvar saatiyle (Stopwatch) çalıştığı için runAsync içinde gerçek zamanla geçer.
// B: motor saati kapalıdır ve advance() ile elle ilerletilir (sahne sahte saatte kalır).
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/app/app.dart';
import 'package:hafriyat_patronu/app/overrides.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:flutter/services.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
import 'package:hafriyat_patronu/tender/auction_page.dart';
import 'package:hafriyat_patronu/tender/logic/tender_board.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BalanceConfig balance;

  setUpAll(() async {
    // Gerçek fontlar: taşma ölçümü test fontuyla değil, oyunun fontuyla yapılsın.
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
    balance = BalanceConfig.fromJsonString(
      File(BalanceConfig.assetPath).readAsStringSync(),
    );
  });

  Widget appWith(InMemorySaveRepository repo, GameState? saved) =>
      ProviderScope(
        overrides: [
          ...appOverrides(
            balance: balance,
            saveRepository: repo,
            savedState: saved,
            city: CityConfig.fromJsonString(
              File(CityConfig.assetPath).readAsStringSync(),
            ),
            cityMap: CityMap.fromJsonString(
              File(CityMap.assetPath).readAsStringSync(),
            ),
            clientNames: ClientNames.fromJsonString(
              File(ClientNames.assetPath).readAsStringSync(),
            ),
            realServices: false,
          ),
          gameEngineRuntimeProvider.overrideWithValue(false),
        ],
        child: const HafriyatApp(),
      );

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(HafriyatApp)));

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text);
    expect(f, findsWidgets, reason: '"$text" ekranda yok');
    await tester.tap(f.first, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
  }

  // iPhone 19.5:9 (844×390, çentikli) ve 16:9 (667×375) yatay.
  const screens = {
    '19.5:9': (
      Size(2532, 1170),
      3.0,
      EdgeInsets.only(left: 47, right: 47, bottom: 21),
    ),
    '16:9': (Size(1334, 750), 2.0, EdgeInsets.zero),
  };

  Future<void> setUpView(
    WidgetTester tester, [
    String screen = '19.5:9',
  ]) async {
    final (size, ratio, safe) = screens[screen]!;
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
  }

  /// Yeni oyun: Başla → önerilen 3 ilçe → "Bu ilçelerde çalış" (Bölüm 15.1).
  Future<void> startNewGame(WidgetTester tester) async {
    await tapText(tester, 'Başla');
    await tester.pump(const Duration(seconds: 1));
    await tapText(tester, 'Önerileni seç');
    await tapText(tester, 'Bu ilçelerde çalış');
    await tester.pump(const Duration(seconds: 1));
    expect(
      containerOf(tester).read(gameStateProvider).company.unlockedRegionIds,
      hasLength(3),
      reason: 'ilçe seçimi kaydedilmedi',
    );
  }

  /// İhaleler seyrek ve zamanla gelir (Bölüm 15.3); test bir duyuruyu hemen enjekte eder.
  void announceTenders(WidgetTester tester) {
    final c = containerOf(tester);
    final actions = c.read(gameActionsProvider);
    final board = TenderBoardGenerator(
      balance,
      city: CityConfig.fromJsonString(
        File(CityConfig.assetPath).readAsStringSync(),
      ),
    ).fill(c.read(gameStateProvider), actions.newId);
    actions.setTenderBoard(board);
  }

  for (final screen in screens.keys) {
    testWidgets(
      'A ($screen): açılış → ilçe seçimi → canlı eksiltme kazanılır',
      (tester) async {
        await setUpView(tester, screen);
        await tester.pumpWidget(appWith(InMemorySaveRepository(), null));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: 'açılışta hata');

        await startNewGame(tester);
        announceTenders(tester);
        await tester.pump(const Duration(seconds: 1));
        final board = containerOf(tester).read(gameStateProvider).tenderBoard;
        expect(board.where((t) => !t.invited), isNotEmpty, reason: 'pano boş');
        await tapText(tester, 'Teklif ver');
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(TenderAuctionPage), findsOneWidget);

        // Eksiltme duvar saatiyle (Stopwatch) işler: gerçek zamanla, yarım saniyede bir kır.
        await tester.runAsync(() async {
          for (var i = 0; i < 80; i++) {
            final stats = containerOf(tester)
                .read(gameStateProvider)
                .company
                .stats;
            if (stats.tendersWon + stats.tendersLost > 0) break;
            final cut = find.descendant(
              of: find.byType(TenderAuctionPage),
              matching: find.textContaining('KIR'),
            );
            if (cut.evaluate().isEmpty) break;
            await tester.tap(cut.last, warnIfMissed: false);
            await Future<void>.delayed(const Duration(milliseconds: 500));
            await tester.pump();
          }
        });
        final state = containerOf(tester).read(gameStateProvider);
        expect(
          state.company.stats.tendersWon,
          1,
          reason: 'ilk ihale kazanılmadı',
        );
        expect(state.activeJobs, hasLength(1));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('B: kazı → hakediş → Topla → kapat-aç kayıt duruyor', (
    tester,
  ) async {
    await setUpView(tester);
    final repo = InMemorySaveRepository();
    await tester.pumpWidget(appWith(repo, null));
    await tester.pump(const Duration(seconds: 1));
    await startNewGame(tester);
    announceTenders(tester);
    await tester.pump(const Duration(seconds: 1));

    final c = containerOf(tester);
    final startCash = c.read(gameStateProvider).company.cash;
    final tender = c
        .read(gameStateProvider)
        .tenderBoard
        .firstWhere((t) => !t.invited);
    final jobId = c
        .read(gameActionsProvider)
        .startJob(tender, tender.estimatedValue)!;
    c.read(currentTabProvider.notifier).go(ShellTab.sites);
    await tester.pump(const Duration(seconds: 1));

    // Dokun-kaz: sahneye gerçek dokunuş
    final before = c.read(gameStateProvider).jobById(jobId)!.dugM3;
    await tester.tapAt(const Offset(300, 250));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      c.read(gameStateProvider).jobById(jobId)!.dugM3,
      greaterThan(before),
      reason: 'dokunuş kazmadı',
    );

    // Dokunmadan: motor saati işi bitirir
    final controller = c.read(gameControllerProvider.notifier);
    final dt = balance.clock.i('tickMs') / 1000;
    for (var i = 0; i < 10000; i++) {
      controller.advance(dt);
      if (c.read(gameStateProvider).finishedJobs.isNotEmpty) break;
    }
    expect(
      c.read(gameStateProvider).jobById(jobId)!.status,
      JobStatus.finished,
    );

    // Hakediş ekranı kendiliğinden açılır → Topla
    for (var i = 0; i < 20 && find.text('Topla').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await tester.pump(const Duration(seconds: 3)); // giriş ve satır animasyonu
    await tester.tap(find.text('Topla').last);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);

    var state = c.read(gameStateProvider);
    expect(state.jobById(jobId)?.status ?? JobStatus.paid, JobStatus.paid);
    expect(state.company.stats.jobsCompleted, 1);
    expect(c.read(currentTabProvider), ShellTab.tenders);
    final paidCash = state.company.cash;
    expect(paidCash, isNot(startCash));

    // Kapat-aç: diske yaz, ağacı sök, kayıttan yeniden kur.
    await c.read(gameActionsProvider).flush();
    await tester.pumpWidget(const SizedBox());
    final reloaded = await repo.load();
    expect(reloaded, isNotNull);
    await tester.pumpWidget(appWith(repo, reloaded));
    await tester.pump(const Duration(seconds: 1));
    state = containerOf(tester).read(gameStateProvider);
    expect(state.company.cash, paidCash);
    expect(state.company.stats.jobsCompleted, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('C: Aşama 2 — tüm sekmeler açılır, alımlar kayıttan geri gelir', (
    tester,
  ) async {
    await setUpView(tester);
    final repo = InMemorySaveRepository();
    await tester.pumpWidget(appWith(repo, null));
    await tester.pump(const Duration(seconds: 1));
    await startNewGame(tester);
    final c = containerOf(tester);

    for (final tab in ShellTab.values) {
      c.read(currentTabProvider.notifier).go(tab);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: '$tab açılırken hata');
    }

    final actions = c.read(gameActionsProvider);
    expect(actions.buyVehicle(VehicleType.truck, lease: true), isTrue);
    c.read(currentTabProvider.notifier).go(ShellTab.workforce);
    await tester.pump(const Duration(seconds: 1));
    final candidates = c.read(gameStateProvider).candidates;
    expect(candidates, isNotEmpty, reason: 'günün adayları üretilmedi');
    final driver = candidates.where((x) => x.role == StaffRole.driver);
    if (driver.isNotEmpty) expect(actions.hireStaff(driver.first.id), isTrue);
    expect(actions.upgradeManager(ManagerType.accountant), isTrue);
    c.read(currentTabProvider.notifier).go(ShellTab.fleet);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);

    final before = c.read(gameStateProvider);
    await actions.flush();
    await tester.pumpWidget(const SizedBox());
    final reloaded = (await repo.load())!;
    expect(reloaded.vehicles.length, before.vehicles.length);
    expect(reloaded.staff.length, before.staff.length);
    expect(reloaded.company.cash, before.company.cash);
    expect(reloaded.manager(ManagerType.accountant).level, 1);
    expect(
      reloaded.vehicles.fold<int>(0, (a, v) => a + v.leaseRemaining),
      before.vehicles.fold<int>(0, (a, v) => a + v.leaseRemaining),
    );
  });

  testWidgets(
    'D: gerçek reklam/satın alım/bildirim servisleriyle açılış çökmez',
    (tester) async {
      await setUpView(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...appOverrides(
              balance: balance,
              saveRepository: InMemorySaveRepository(),
              savedState: null,
              city: CityConfig.fromJsonString(
                File(CityConfig.assetPath).readAsStringSync(),
              ),
              cityMap: CityMap.fromJsonString(
                File(CityMap.assetPath).readAsStringSync(),
              ),
              clientNames: ClientNames.fromJsonString(
                File(ClientNames.assetPath).readAsStringSync(),
              ),
            ),
            gameEngineRuntimeProvider.overrideWithValue(false),
          ],
          child: const HafriyatApp(),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await startNewGame(tester);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Teklifler'), findsWidgets);
    },
  );
}
