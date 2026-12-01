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

## Aşama 4 — Yayın (Ajan 5)

### 2. Açılış ekranı zemini (ios/Runner/Base.lproj/LaunchScreen.storyboard — Ajan 0)

- **Ne:** LaunchScreen.storyboard'daki görünüm `backgroundColor`'ını beyazdan asfalt `#1E1F22`
  (red 0.118 green 0.122 blue 0.133) yap. `LaunchImage` artık 200 pt'lik logo (sarı yuvarlak kare,
  ikaz şeridi + ekskavatör; 1x/2x/3x), ortada kalır (`contentMode="center"`).
- **Neden:** Bölüm 6 tek koyu tema; açılışta beyaz flaş olmasın. Storyboard benim yazma alanım değil.

### 3. Bilgi — yeni sprite dosyaları (assets/sprites/, `python3 tool/art/make_sprites.py`)

Bölüm 12'de adı verilmeyenler için seçilen adlar (kodda sabitlemek isteyen ajan bunları kullansın):
- Yönetici portreleri (Ajan 4, 256×256): `manager_site_chief.png`, `manager_accountant.png`,
  `manager_tender_expert.png`, `manager_logistics_chief.png` (ManagerType adlarının snake_case'i).
- Bölge silüetleri (yatay döşenebilir, 1536×384, şeffaf): `region_kartal.png`, `region_pendik.png`,
  `region_maltepe.png`, `region_kadikoy.png`, `region_sisli.png` (balance.json region id'leri).
- Para simgesi: `money.png` (128×128). Sekme simgeleri: `tab_tenders/sites/fleet/workforce/company.png`
  (beyaz silüet; kabuk ImageIcon ile boyuyor — bağlandı).
- Araçlar (`truck`, `tir`, `excavator_20/30/50`, `loader`, `dozer`): yandan, sola bakan, şeffaf;
  filo kartında `BoxFit.contain` ile kullanılmalı (oranları farklı).
- Şans kartı simgeleri (Ajan 3) `card_*.png` 192×192 kare — chance_card_view.dart hâlâ Material
  simgesi çiziyor; `Image.asset(SiteSprites.prefix + SiteSprites.chance…)` ile bağlanabilir.

### 4. Ajan 3'e öneri (lib/site/scene — dokunulmadı)

- `exc_body` gövdeyi (paletsiz) çiziyor; palet kodda düz asfalt dikdörtgen kalıyor. Sprite varken
  paleti de sprite'tan çizmek istenirse ayrı `exc_track.png` üretilebilir (istek yeterli).
- Tablet oranında (sahne ~1.1:1) ölçüler h'ye bağlı olduğu için ekskavatör ile kamyon üst üste
  biniyor ve bom sahnenin solundan taşıyor (yer tutucuda da aynı; sprite kaynaklı değil).

**Ajan 0 kararı (Aşama 4 sonu):** LaunchScreen zemini asfalt yapıldı. Sprite bağlama önerileri
Ajan 3 ve Ajan 4'e cila turunda iletildi.
