// Ajan 3 — şantiye sahnesinin sprite dosya adları (HAFRIYAT_PATRONU.md Bölüm 12).
// Dosyalar sonradan assets/sprites/ altına AYNI adla konur. Dosya yoksa
// sahne her parçayı site_tokens.dart'taki renkle dikdörtgen olarak çizer.
import 'dart:ui';

import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flutter/services.dart' show AssetManifest;

import '../../core/core.dart';

abstract final class SiteSprites {
  static const prefix = 'assets/sprites/';

  static const sky = 'sky.png';
  static const groundTop = 'ground_top.png';
  static const soilTile = 'soil_tile.png';
  static const rockTile = 'rock_tile.png';

  static const truck = 'truck.png';
  static const tir = 'tir.png';
  static const excavator20 = 'excavator_20.png';
  static const excavator30 = 'excavator_30.png';
  static const excavator50 = 'excavator_50.png';
  static const loader = 'loader.png';
  static const dozer = 'dozer.png';

  static const excBody = 'exc_body.png';
  static const excBoom = 'exc_boom.png';
  static const excArm = 'exc_arm.png';
  static const excBucket = 'exc_bucket.png';

  static const goldenBucket = 'golden_bucket.png'; // Aşama 3

  /// Zengin sahne katmanları (Aşama 5) — tool/art/site_scene/make_scene.py üretir.
  static const sceneStrata = 'scene_strata.png';
  static const sceneBuildingA = 'scene_building_a.png';
  static const sceneBuildingB = 'scene_building_b.png';
  static const sceneCrane = 'scene_crane.png';
  static const sceneScaffold = 'scene_scaffold.png';
  static const sceneFence = 'scene_fence.png';
  static const sceneSign = 'scene_sign.png';
  static const sceneWorkerDigDown = 'scene_worker_a.png';
  static const sceneWorkerDigUp = 'scene_worker_b.png';
  static const sceneWorkerCheer = 'scene_worker_c.png';
  static const sceneRock = 'scene_rock.png';
  static const sceneRoot = 'scene_root.png';
  static const scenePipe = 'scene_pipe.png';

  /// Zemine göre kesit (Aşama 6, job.soil); yoksa [sceneStrata].
  static String sceneStrataFor(SoilType soil) =>
      'scene_strata_${soil.name}.png';

  /// Kayalık zeminde kovanın yerine takılan hidrolik kırıcı.
  static const sceneBreaker = 'scene_breaker.png';

  /// Şans kartı simgeleri (Bölüm 12: "6 şans kartı simgesi", 192×192). Dosya yoksa
  /// kart, chance_card_view.dart'taki Material simgesini yer tutucu olarak çizer.
  static const chanceExtraWork = 'card_extra_work.png';
  static const chanceRushBonus = 'card_rush_bonus.png';
  static const chanceFillBuyer = 'card_fill_buyer.png';
  static const chanceRockVein = 'card_rock_vein.png';
  static const chanceRain = 'card_rain.png';
  static const chanceScrap = 'card_scrap.png';

  /// Bölge silüeti (balance.json regions[].id; 1536×384, yatay döşenebilir).
  static String region(String regionId) => 'region_$regionId.png';

  /// Araç tipi → tam araç sprite'ı.
  static const vehicles = {
    VehicleType.truck: truck,
    VehicleType.tir: tir,
    VehicleType.excavator20: excavator20,
    VehicleType.excavator30: excavator30,
    VehicleType.excavator50: excavator50,
    VehicleType.loader: loader,
    VehicleType.dozer: dozer,
  };
}

/// Sprite dosyası varsa onu, yoksa null döndürür (yer tutucu çizilir).
/// Dosya önce AssetManifest'te aranır: olmayan dosyayı yüklemeye çalışmak Flame
/// önbelleğinde yakalanamayan bir hata raporu üretir (Ajan 0 düzeltmesi, NOTLAR.md).
Future<Sprite?> tryLoadSprite(Images images, String file) async {
  try {
    final manifest = await (_manifest ??= AssetManifest.loadFromAssetBundle(
      Flame.bundle,
    ));
    if (!manifest.listAssets().contains('${images.prefix}$file')) return null;
    return Sprite(await images.load(file));
  } on Object {
    return null;
  }
}

Future<AssetManifest>? _manifest;

/// Bir dikdörtgene sprite ya da (yoksa) düz renk çizer.
class PlaceholderSprite {
  PlaceholderSprite(this.color) : _paint = Paint()..color = color;

  final Color color;
  final Paint _paint;
  final Vector2 _pos = Vector2.zero();
  final Vector2 _size = Vector2.zero();
  Sprite? sprite;

  void render(Canvas canvas, Rect rect) {
    final s = sprite;
    if (s == null) {
      canvas.drawRect(rect, _paint);
    } else {
      _pos.setValues(rect.left, rect.top);
      _size.setValues(rect.width, rect.height);
      s.render(canvas, position: _pos, size: _size);
    }
  }
}
