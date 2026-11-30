# Ajan 5 istekleri

## 1. MaterialApp'e material_ui Malzeme yerelleştirmesi (lib/app/app.dart — Ajan 0)

- **Ne:** `HafriyatApp` içindeki `MaterialApp.localizationsDelegates` listesine
  material_ui'nin delegelerini ekle:
  `localizationsDelegates: [...AppLocalizations.localizationsDelegates, ...GlobalMaterialLocalizations.delegates]`
  (`GlobalMaterialLocalizations` `package:material_ui/material_ui.dart`'tan gelir; flutter_localizations'takiyle
  aynı ad ama farklı tip — üretilen `AppLocalizations.localizationsDelegates` flutter_localizations'ınkini veriyor.)
- **Neden:** Şu an `tr` dilinde `MaterialLocalizations` / `CupertinoLocalizations` yok. Debug'da
  "locale tr is not supported by all of its localization delegates" uyarısı çıkar; `showDialog`,
  `Tooltip`, `TextField`, `BackButton` gibi `MaterialLocalizations.of(context)` çağıran her şey
  Türkçe'de null-check ile çöker.
- **Geçici çözüm (Ajan 5):** `AppEntry` kendi altına `Localizations.override(delegates:
  GlobalMaterialLocalizations.delegates)` + iç `Navigator` koydu. Kabuk ve kabuktan
  `Navigator.of(context).push` ile açılan tam ekran sayfalar (eksiltme, hakediş) bu iç
  Navigator'da olduğu için korunur. **Korunmayan:** `useRootNavigator: true` (varsayılan) ile
  açılan `showDialog` / `showModalBottomSheet`. Ajan 2/3 diyalog açarsa `useRootNavigator: false`
  geçmeli. İstek kabul edilince iç Navigator kalabilir ya da kaldırılır; davranış değişmez.

**Ajan 0 kararı (Aşama 1 sonu):** Kabul ve uygulandı — `lib/app/app.dart` artık
`AppLocalizations.delegate` + material_ui `GlobalMaterialLocalizations.delegates` veriyor.
Geçici iç Navigator / Localizations.override kaldırılabilir (bkz. NOTLAR.md).
