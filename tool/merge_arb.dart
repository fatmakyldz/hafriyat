// Ajan 0 — ARB parçalarını birleştirir.
//
// Her modül kendi parçasına yazar: assets/l10n/src/<modül>_<dil>.arb
// Anahtarlar modül önekiyle başlamak zorundadır (core*, tender*, site*, ui*, fleet*, meta*).
// Çıktı: assets/l10n/app_tr.arb, assets/l10n/app_en.arb (elle düzenlenmez).
import 'dart:convert';
import 'dart:io';

const locales = ['tr', 'en'];
const srcDir = 'assets/l10n/src';
const outDir = 'assets/l10n';

void main() {
  var failed = false;
  final keysByLocale = <String, Set<String>>{};
  for (final locale in locales) {
    final merged = <String, dynamic>{'@@locale': locale};
    final files =
        Directory(srcDir)
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('_$locale.arb'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files) {
      final name = f.uri.pathSegments.last;
      final prefix = name.substring(0, name.length - '_$locale.arb'.length);
      final Map<String, dynamic> data;
      try {
        data = (jsonDecode(f.readAsStringSync()) as Map)
            .cast<String, dynamic>();
      } on FormatException catch (e) {
        stderr.writeln('HATA $name: geçersiz JSON: ${e.message}');
        failed = true;
        continue;
      }
      for (final entry in data.entries) {
        if (entry.key == '@@locale') continue;
        final bare = entry.key.startsWith('@')
            ? entry.key.substring(1)
            : entry.key;
        if (!bare.startsWith(prefix)) {
          stderr.writeln(
            'HATA $name: "${entry.key}" "$prefix" önekiyle başlamalı',
          );
          failed = true;
          continue;
        }
        if (merged.containsKey(entry.key)) {
          stderr.writeln('HATA $name: "${entry.key}" iki kez tanımlı');
          failed = true;
          continue;
        }
        merged[entry.key] = entry.value;
      }
    }
    keysByLocale[locale] = merged.keys.where((k) => !k.startsWith('@')).toSet();
    File('$outDir/app_$locale.arb').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(merged)}\n',
    );
  }
  final tr = keysByLocale['tr']!;
  for (final locale in locales.skip(1)) {
    final missing = tr.difference(keysByLocale[locale]!);
    if (missing.isNotEmpty) {
      stderr.writeln(
        'UYARI app_$locale.arb eksik anahtar: ${missing.join(', ')}',
      );
    }
  }
  if (failed) exit(1);
}
