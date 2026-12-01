// GEÇİCİ — sahne görüntüsü (silinecek).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/site/scene/site_game.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const out = String.fromEnvironment('OUT');
  testWidgets('shot', (tester) async {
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
    const sizes = {
      'p195': Size(487, 277),
      'p169': Size(433, 283),
      'p43': Size(620, 676),
    };
    for (final e in sizes.entries) {
      for (final (p, fin, trucks, workers) in [
        (0.08, false, 1, 1),
        (0.5, false, 3, 2),
        (1.0, true, 4, 3),
      ]) {
        await tester.binding.setSurfaceSize(e.value);
        final game = SiteGame(
          const SiteSceneConfig(truckLoadM3: 12, maxPitDepthFraction: 0.6),
        );
        SiteSceneSnapshot snap(bool f) => SiteSceneSnapshot(
          jobId: 'j${e.key}$p',
          progress: f ? 1 : p,
          dugM3: (f ? 1 : p) * 500,
          finished: f,
          autoDigRate: 4,
          regionId: 'kadikoy',
          truckCount: trucks,
          workerCount: workers,
          signTitle: 'Yıldız Hafriyat',
          signSubtitle: f ? 'KAZI TAMAMLANDI' : 'KAZI ÇALIŞMASI · Kadıköy',
        );
        game.sync(snap(false));
        final key = GlobalKey();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: RepaintBoundary(
              key: key,
              child: SizedBox.fromSize(
                size: e.value,
                child: GameWidget(game: game),
              ),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 1500)),
        );
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        if (fin) game.sync(snap(true));
        for (var shot = 0; shot < (fin ? 1 : 2); shot++) {
          for (var i = 0; i < (fin ? 8 : 9 + shot * 7); i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
          await tester.runAsync(() async {
            final b =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final img = await b.toImage(pixelRatio: 2);
            final data = await img.toByteData(format: ui.ImageByteFormat.png);
            File(
              '$out/${e.key}_${(p * 100).round()}_$shot.png',
            ).writeAsBytesSync(data!.buffer.asUint8List());
          });
        }
      }
    }
  });
}
