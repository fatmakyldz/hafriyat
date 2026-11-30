// Ajan 0 — derleme ve yapılandırma duman testi.
// main.dart'ı import ettiği için uygulamanın tüm Dart kodu bu testle derlenir.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/main.dart' as app;

void main() {
  test('uygulama derleniyor', () {
    expect(app.main, isNotNull);
  });

  test('balance.json tipli olarak okunuyor', () {
    final b = BalanceConfig.fromJsonString(
      File(BalanceConfig.assetPath).readAsStringSync(),
    );
    expect(b.vehicles.keys, containsAll(VehicleType.values));
    expect(b.tiers, isNotEmpty);
    expect(b.regions, isNotEmpty);
    expect(b.rivals.iList('initialM3').length, b.rivals.i('count'));
  });

  test('tr ve en ARB aynı anahtarlara sahip', () {
    Set<String> keys(String loc) =>
        (jsonDecode(File('assets/l10n/app_$loc.arb').readAsStringSync()) as Map)
            .keys
            .cast<String>()
            .where((k) => !k.startsWith('@'))
            .toSet();
    expect(keys('en'), keys('tr'));
  });
}
