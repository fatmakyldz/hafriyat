// GEÇİCİ (Ajan 5): ekran görüntüleri. Silinecek.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/app/app.dart';
import 'package:hafriyat_patronu/app/overrides.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
import 'package:hafriyat_patronu/ui/company/holding_page.dart';
import 'package:hafriyat_patronu/ui/company/identity_page.dart';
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

  const screens = {
    'phone': (Size(2532, 1170), 3.0, EdgeInsets.only(left: 47, right: 47, bottom: 21)),
    'ipad': (Size(2388, 1668), 2.0, EdgeInsets.only(bottom: 20)),
  };

  for (final screen in screens.keys) {
    for (final page in ['tenders', 'company', 'identity', 'holding', 'invite', 'fleet', 'sites']) {
      testWidgets('$screen $page', (tester) async {
        final (size, ratio, safe) = screens[screen]!;
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = ratio;
        tester.view.padding = FakeViewPadding(
          left: safe.left * ratio, right: safe.right * ratio, bottom: safe.bottom * ratio);
        tester.view.viewPadding = tester.view.padding;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.localeTestValue = const Locale('tr');
        tester.platformDispatcher.localesTestValue = const [Locale('tr')];
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        GameState? saved;
        if (page == 'invite' || page == 'holding' || page == 'company') {
          saved = null;
        }
        await tester.pumpWidget(ProviderScope(
          overrides: [
            ...appOverrides(balance: balance, saveRepository: InMemorySaveRepository(), savedState: saved, realServices: false),
            gameEngineRuntimeProvider.overrideWithValue(false),
          ],
          child: const HafriyatApp(),
        ));
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.text('Başla'));
        await tester.pump(const Duration(seconds: 1));
        final c = ProviderScope.containerOf(tester.element(find.byType(HafriyatApp)));
        if (page == 'invite') {
          final ctrl = c.read(gameControllerProvider.notifier);
          final s = c.read(gameStateProvider);
          // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
          ctrl.state = (s.copyWith(
            tutorialDone: true,
            company: s.company.copyWith(stats: s.company.stats.copyWith(jobsCompleted: 1), totalDugM3: 3100),
          ));
        }
        if (page == 'company') {
          c.read(gameActionsProvider).setIdentity(const CompanyIdentity(name: 'Yıldız Hafriyat', logoId: 6, colorIndex: 4, asked: true));
        }
        final shellCtx = tester.element(find.byType(Scaffold).first);
        if (page == 'company') c.read(currentTabProvider.notifier).go(ShellTab.company);
        if (page == 'fleet') c.read(currentTabProvider.notifier).go(ShellTab.fleet);
        if (page == 'sites') c.read(currentTabProvider.notifier).go(ShellTab.sites);
        if (page == 'identity') openIdentityPage(shellCtx);
        if (page == 'holding') openHoldingPage(shellCtx);
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            final img = (e.widget as Image).image;
            await precacheImage(img, e);
          }
          for (final e in find.byType(ImageIcon).evaluate()) {
            final img = (e.widget as ImageIcon).image!;
            await precacheImage(img, e);
          }
        });
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        await expectLater(find.byType(HafriyatApp), matchesGoldenFile('shots/${screen}_$page.png'));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
