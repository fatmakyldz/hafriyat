// Ajan 6 — meta sayfaları mock servislerle açılır, taşma/hata yok; çark, görev ve
// "Sen yokken" akışları durumu doğru değiştirir.
import 'dart:io';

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

void main() {
  late BalanceConfig balance;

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
    balance = BalanceConfig.fromJsonString(
      File(BalanceConfig.assetPath).readAsStringSync(),
    );
  });

  Future<ProviderContainer> start(WidgetTester tester, GameState? saved) async {
    tester.view.physicalSize = const Size(1334, 750);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localeTestValue = const Locale('tr');
    tester.platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...appOverrides(
            balance: balance,
            saveRepository: InMemorySaveRepository(),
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
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Başla'));
    await tester.pump(const Duration(seconds: 1));
    if (find.text('Önerileni seç').evaluate().isNotEmpty) {
      await tester.tap(find.text('Önerileni seç'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Bu ilçelerde çalış'));
      await tester.pump(const Duration(seconds: 1));
    }
    return ProviderScope.containerOf(tester.element(find.byType(HafriyatApp)));
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('gün kurulur; çark çevrilir; görevler ve dükkân açılır', (
    tester,
  ) async {
    final c = await start(tester, null);
    final s0 = c.read(gameStateProvider);
    expect(
      s0.daily.dayIndex,
      localDayIndex(DateTime.now().millisecondsSinceEpoch),
    );
    expect(s0.daily.missions.length, balance.missions.i('perDay'));

    await tester.tap(find.byIcon(Icons.casino_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Bedava çevir'));
    await tester.pump();
    await tester.pump(
      Duration(milliseconds: balance.wheel.i('spinDurationMs') + 500),
    );
    final s1 = c.read(gameStateProvider);
    expect(s1.daily.freeSpinsUsed, 1);
    expect(s1.company.cash, greaterThan(s0.company.cash));
    expect(find.text('Şirket kasasına prim eklendi'), findsOneWidget);
    expect(find.text('Reklam izle, çevir'), findsOneWidget);
    await tester.tap(find.text('Reklam izle, çevir'));
    await tester.pump();
    await tester.pump(
      Duration(milliseconds: balance.ads.i('mockAdDurationMs')),
    );
    await tester.pump(
      Duration(milliseconds: balance.wheel.i('spinDurationMs') + 500),
    );
    expect(c.read(gameStateProvider).daily.adSpinsUsed, 1);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Kapat').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byIcon(Icons.assignment_turned_in_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text('Al'), findsNWidgets(balance.missions.i('perDay')));
    await tester.tap(find.byTooltip('Kapat').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byIcon(Icons.storefront_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Satın al'));
    await tester.pump(const Duration(seconds: 1));
    expect(c.read(gameStateProvider).company.removeAds, isTrue);
    expect(find.text('Satın alımları geri yükle'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('başarımlar sayfası açılır; Game Center girişsiz notu', (
    tester,
  ) async {
    await start(tester, null);
    await tester.tap(find.byIcon(Icons.emoji_events_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    final total = balance.achievements.subList('list').length;
    expect(find.textContaining('/ $total açık'), findsOneWidget);
    expect(find.text("Game Center'da gör"), findsNothing);
    expect(find.byIcon(Icons.lock_rounded), findsWidgets);
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets('"Sen yokken": reklamla 2 katı kasaya', (tester) async {
    final fresh = newGameState(balance, DefaultEconomy(balance), 1000);
    const report = OfflineReport(seconds: 5400, cash: 300000, dugM3: 1200);
    final c = await start(tester, fresh.copyWith(pendingOffline: () => report));
    expect(find.text('Sen yokken'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final cash = c.read(gameStateProvider).company.cash;
    final mult = balance.payment.i('rewardedAdMultiplier');
    await tester.tap(find.text('Reklam izle, $mult katı'));
    await tester.pump(
      Duration(milliseconds: balance.ads.i('mockAdDurationMs')),
    );
    await tester.pump(const Duration(seconds: 1));
    final s = c.read(gameStateProvider);
    expect(s.pendingOffline, isNull);
    expect(s.company.cash, cash + report.cash * mult);
    expect(find.text('Sen yokken'), findsNothing);
    await finish(tester);
  });
}
