import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/app/app.dart';
import 'package:hafriyat_patronu/app/overrides.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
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
  final shot = GlobalKey();
  const screens = {
    'p195': (Size(2532, 1170), 3.0, EdgeInsets.only(left: 47, right: 47, bottom: 21)),
    'p169': (Size(1334, 750), 2.0, EdgeInsets.zero),
    'ipad': (Size(2360, 1640), 2.0, EdgeInsets.only(bottom: 20)),
    'ipad43': (Size(2048, 1536), 2.0, EdgeInsets.only(bottom: 20)),
  };
  for (final e in screens.entries) {
    for (final fin in [false, true]) {
    testWidgets('shot ${e.key} $fin', (tester) async {
      final (size, ratio, safe) = e.value;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = ratio;
      tester.view.padding = FakeViewPadding(left: safe.left * ratio, right: safe.right * ratio, bottom: safe.bottom * ratio);
      tester.view.viewPadding = tester.view.padding;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localeTestValue = const Locale('tr');
      tester.platformDispatcher.localesTestValue = const [Locale('tr')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpWidget(RepaintBoundary(key: shot, child: ProviderScope(
        overrides: [
          ...appOverrides(balance: balance, saveRepository: InMemorySaveRepository(), savedState: null, realServices: false),
          gameEngineRuntimeProvider.overrideWithValue(false),
        ],
        child: const HafriyatApp(),
      )));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Başla').first, warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));
      final c = ProviderScope.containerOf(tester.element(find.byType(HafriyatApp)));
      final tender = c.read(gameStateProvider).tenderBoard.firstWhere((t) => !t.invited);
      final jobId = c.read(gameActionsProvider).startJob(tender, tender.estimatedValue)!;
      final controller = c.read(gameControllerProvider.notifier);
      for (var i = 0; i < 10000; i++) {
        controller.advance(0.1);
        final j = c.read(gameStateProvider).jobById(jobId)!;
        if (fin ? j.status != JobStatus.active : j.progress > 0.5) break;
      }
      c.read(currentTabProvider.notifier).go(ShellTab.sites);
      for (var i = 0; i < 6; i++) {
        final skip = find.text('Atla');
        if (skip.evaluate().isNotEmpty) await tester.tap(skip.first, warnIfMissed: false);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.runAsync(() async {
        final b = shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 1);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        File('/tmp/claude-0/site_${e.key}_$fin.png').writeAsBytesSync(data!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox());
    });
    }
  }
}
