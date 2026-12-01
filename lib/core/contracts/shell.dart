// Ajan 0 — dondurulmuş sözleşme.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/enums.dart';

/// Seçili alt menü sekmesi. Herhangi bir modül sekme değiştirebilir:
/// `ref.read(currentTabProvider.notifier).go(ShellTab.sites)`.
class CurrentTab extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.dashboard;

  void go(ShellTab tab) => state = tab;
}

final currentTabProvider = NotifierProvider<CurrentTab, ShellTab>(
  CurrentTab.new,
);

/// Sekme içerikleri. Kabuk (Ajan 5) bu haritadan okur; eşleme lib/app/ içinde yapılır.
/// Her sayfa kabuğun ANA ALAN + SAĞ PANEL bölgesini doldurur (üst şerit ve alt menü kabuğundur).
final shellPagesProvider = Provider<Map<ShellTab, WidgetBuilder>>(
  (ref) => throw UnimplementedError('lib/app/overrides.dart içinde verilir'),
);

// ── Aşama 2 eki: kabuk yuvaları ─────────────────────────────────────
// Kabuk (Ajan 5) bunları çizer; içerik lib/app/overrides.dart içinde verilir.

/// Üst şeritte kasanın sağına dizilen küçük eylem simgeleri (çark, görevler — Ajan 6).
/// Her biri en fazla 36 px yükseklikte bir widget döndürür.
final shellTopActionsProvider = Provider<List<WidgetBuilder>>(
  (ref) => const [],
);

/// Kabuğun tamamının üstüne (alt menü dahil) Stack ile çizilen katmanlar
/// ("Sen yokken" özeti, ilk kullanım — kendi konumlarını ve görünürlüklerini yönetir).
final shellOverlaysProvider = Provider<List<WidgetBuilder>>((ref) => const []);

/// Şirket sekmesinin ana alanında, sıralamanın altına dizilen bölümler
/// (yan işler, müteahhitlik — Ajan 4).
final companySectionsProvider = Provider<List<WidgetBuilder>>(
  (ref) => const [],
);
