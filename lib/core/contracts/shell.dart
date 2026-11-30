// Ajan 0 — dondurulmuş sözleşme.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/enums.dart';

/// Seçili alt menü sekmesi. Herhangi bir modül sekme değiştirebilir:
/// `ref.read(currentTabProvider.notifier).go(ShellTab.sites)`.
class CurrentTab extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.tenders;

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
