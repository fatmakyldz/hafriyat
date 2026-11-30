import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hafriyat_patronu/site/scene/site_game.dart';

Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
  await tester.runAsync(() async {
    final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final bd = await img.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/claude-0/$name.png').writeAsBytesSync(bd!.buffer.asUint8List());
  });
}

void main() {
  for (final (w, h, tag) in [(488.0, 250.0, 'phone'), (665.0, 580.0, 'tablet')]) {
    testWidgets('scene $tag', (tester) async {
      tester.view.physicalSize = Size(w * 2, h * 2);
      tester.view.devicePixelRatio = 2;
      final game = SiteGame(const SiteSceneConfig(truckLoadM3: 10, maxPitDepthFraction: 0.6));
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: GameWidget(game: game)));
      game.sync(const SiteSceneSnapshot(jobId: 'a', progress: 0.5, dugM3: 5, finished: false, autoDigRate: 1));
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump(const Duration(milliseconds: 16));
      }
      game.sync(const SiteSceneSnapshot(jobId: 'a', progress: 0.5, dugM3: 8, finished: false, autoDigRate: 1));
      for (var k = 0; k < 4; k++) {
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        if (k == 2) game.showGolden(5);
        await tester.pump(const Duration(milliseconds: 16));
        await shot(tester, key, 'scene_${tag}_$k');
      }
      tester.view.reset();
    });
  }
}
