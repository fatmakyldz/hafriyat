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

const out = '/tmp/claude-0/-home-user/2758de15-eb4e-51c5-9069-419f0e79441f/scratchpad';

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
    final mi = FontLoader('MaterialIcons');
    final p = '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(p).existsSync()) {
      mi.addFont(Future.value(ByteData.sublistView(File(p).readAsBytesSync())));
      await mi.load();
    }
    balance = BalanceConfig.fromJsonString(File(BalanceConfig.assetPath).readAsStringSync());
  });

  Widget appWith(GameState? saved) => ProviderScope(
        overrides: [
          ...appOverrides(
            balance: balance,
            saveRepository: InMemorySaveRepository(),
            savedState: saved,
            city: CityConfig.fromJsonString(File(CityConfig.assetPath).readAsStringSync()),
            clientNames: ClientNames.fromJsonString(File(ClientNames.assetPath).readAsStringSync()),
            realServices: false,
          ),
          gameEngineRuntimeProvider.overrideWithValue(false),
        ],
        child: const HafriyatApp(),
      );

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 600));
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    final logical = view.size;
    late ui.Image img;
    await tester.runAsync(() async {
      img = await layer.toImage(Offset.zero & (logical * tester.view.devicePixelRatio), pixelRatio: 1);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$out/a5_$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  const screens = {
    'phone': (Size(2532, 1170), 3.0, EdgeInsets.only(left: 47, right: 47, bottom: 21)),
    'ipad': (Size(2732, 2048), 2.0, EdgeInsets.zero),
  };

  for (final e in screens.entries) {
    testWidgets('shots ${e.key}', (tester) async {
      final (size, ratio, safe) = e.value;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = ratio;
      tester.view.padding = FakeViewPadding(left: safe.left * ratio, right: safe.right * ratio, bottom: safe.bottom * ratio);
      tester.view.viewPadding = tester.view.padding;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localeTestValue = const Locale('tr');
      tester.platformDispatcher.localesTestValue = const [Locale('tr')];
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(appWith(null));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Başla'));
      await tester.pump(const Duration(seconds: 1));
      await shot(tester, '${e.key}_1_picker');
      await tester.tap(find.text('Kadıköy'));
      await tester.pump();
      await shot(tester, '${e.key}_2_one');
      await tester.tap(find.text('Önerileni seç'));
      await tester.pump();
      await shot(tester, '${e.key}_3_suggested');
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Bu ilçelerde çalış'));
      await tester.pump(const Duration(seconds: 1));
      final c = ProviderScope.containerOf(tester.element(find.byType(HafriyatApp)));
      expect(c.read(gameStateProvider).company.unlockedRegionIds, hasLength(3));
      c.read(currentTabProvider.notifier).go(ShellTab.company);
      await tester.pump(const Duration(seconds: 1));
      await tester.drag(find.byType(ListView).first, const Offset(0, -150));
      await shot(tester, '${e.key}_4_company');
      if (find.text('Atla').evaluate().isNotEmpty) { await tester.tap(find.text('Atla').first); await tester.pump(const Duration(seconds: 1)); }
      await tester.tap(find.text('Yeni ilçede şube aç'));
      await tester.pump(const Duration(seconds: 1));
      // ignore: avoid_print
      print('EXC ${tester.takeException()} atla=${find.text('Atla').evaluate().length} title=${find.text('Yeni şube').evaluate().length}');
      await shot(tester, '${e.key}_5a');
      await tester.tap(find.text('Beşiktaş', skipOffstage: false).last, warnIfMissed: false); await tester.pump();
      await shot(tester, '${e.key}_5_branch');
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.text('Beşiktaş', skipOffstage: false).last)).pop();
      await tester.pump(const Duration(seconds: 1));
      c.read(gameActionsProvider);
      await tester.tap(find.byIcon(Icons.apartment_rounded).first);
      await tester.pump(const Duration(seconds: 1));
      await shot(tester, '${e.key}_6_holding');
      expect(tester.takeException(), isNull);
    });
  }
}
