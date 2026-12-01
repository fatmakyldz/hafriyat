# Sözleşmeler (Ajan 0)

Bu dosya modüller arası tek anlaşmadır. `HAFRIYAT_PATRONU.md` ile çelişirse o dosya kazanır.
Sözleşmede değişiklik gerekiyorsa koda dokunma: `docs/requests/<ajan>.md` dosyasına istek yaz,
Ajan 0 karar verir. O arada kendi klasöründe geçici bir çözümle devam et.

## 1. Platform ve araçlar

- Hedef: **iOS (App Store)**, yalnızca yatay. Derleme Mac'te Xcode ile. Android yok.
- Flutter 3.50 / Dart 3.14. **Material importu:** `package:material_ui/material_ui.dart`
  (`package:flutter/material.dart` bu sürümde kullanımdan kalktı).
- Paketler: `flame`, `flutter_riverpod` (3.x), `hive_ce` + `hive_ce_flutter`, `intl`,
  `flutter_localizations`. **Yeni paket ekleme** — gerekiyorsa istek yaz (`pubspec.yaml` Ajan 0'ındır).
- Yön kilidi hazır: `ios/Runner/Info.plist` yalnızca yatay + `bootstrap()` içinde `SystemChrome`.

## 2. Klasör sahipliği

| Yol | Sahip | Not |
|---|---|---|
| `lib/core/models/`, `lib/core/contracts/`, `lib/core/config/`, `lib/core/core.dart`, `lib/core/l10n_names.dart` | Ajan 0 | **Dondurulmuş.** Okunur, değiştirilmez |
| `lib/core/engine/`, `lib/core/save/`, `test/core/` | Ajan 1 | |
| `lib/tender/`, `test/tender/` | Ajan 2 | |
| `lib/site/`, `test/site/` | Ajan 3 | |
| `lib/fleet/` | Ajan 4 | Aşama 2 |
| `lib/ui/`, `assets/fonts/` | Ajan 5 | |
| `lib/meta/` | Ajan 6 | Aşama 1-2'de yalnızca `meta/mock/` (Ajan 0 tohumu) |
| `lib/app/`, `lib/main.dart`, `lib/l10n/` (üretilmiş), `pubspec.yaml`, `ios/`, `tool/`, `docs/CONTRACTS.md` | Ajan 0 | |
| `test/smoke/`, `docs/NOTLAR.md` | Ajan 7 | |
| `assets/l10n/src/<modül>_tr.arb`, `<modül>_en.arb` | modülün ajanı | bkz. §6 |
| `assets/config/balance.json` | Ajan 0 | ajan yalnızca **kendi bölümünü** düzenler, bkz. §5 |

Kendi klasöründe istediğin kadar dosya açabilirsin. Başka bir ajanın dosyasına yazmak yasak.

## 3. Modüller arası erişim

Bir modül başka bir modülü **import etmez**. İzin verilen importlar:

- `package:hafriyat_patronu/core/core.dart` — modeller, arayüzler, sağlayıcılar, ARB ad eşlemeleri
- `package:hafriyat_patronu/ui/kit/kit.dart` — ortak bileşenler (Ajan 5'in yayımladığı tek yüzey)
- `package:hafriyat_patronu/l10n/app_localizations.dart` — metinler

`lib/core/engine/` ve `lib/core/save/` dışarıdan import edilmez; yalnızca `lib/app/overrides.dart` bağlar.

### 3.1 Sağlayıcılar (`core/contracts/providers.dart`, `shell.dart`)

| Sağlayıcı | Tip | Kullanım |
|---|---|---|
| `balanceProvider` | `BalanceConfig` | denge değerleri |
| `gameStateProvider` | `GameState` | `ref.watch` — güncel durum |
| `gameActionsProvider` | `GameActions` | `ref.read(...).startJob(...)` — durumu değiştirmenin tek yolu |
| `economyProvider` | `Economy` | saf hesaplar (kâr, hız, hakediş) |
| `adServiceProvider` | `AdService` | Aşama 1: `MockAdService` (her zaman ödül verir) |
| `purchaseServiceProvider` | `PurchaseService` | Aşama 1: `MockPurchaseService` |
| `feedbackProvider` | `GameFeedback` | ses + titreşim tetikleri |
| `clockProvider` | `GameClock` | duvar saati (testte sahte) |
| `saveRepositoryProvider`, `initialGameStateProvider` | — | yalnızca motor kullanır |
| `currentTabProvider` | `ShellTab` | `ref.read(currentTabProvider.notifier).go(ShellTab.sites)` |
| `shellPagesProvider` | `Map<ShellTab, WidgetBuilder>` | yalnızca kabuk okur |

Testte: `ProviderContainer(overrides: [balanceProvider.overrideWithValue(...), ...])`.
`Override` tipi `package:flutter_riverpod/misc.dart` içindedir.

### 3.2 Modeller (`core/models/`)

`Vehicle`, `Staff`, `ManagerCard`, `Tender`, `Job`, `Company` (+ `CompanyStats`, `Rival`),
`GameState` (+ `GameSettings`), `PaymentBreakdown`, enumlar (`VehicleType`, `StaffRole`,
`ManagerType`, `BotPersonality`, `JobStatus`, `ProfitLevel`, `ShellTab`).
Hepsi değişmez (immutable), `copyWith` + `toJson`/`fromJson`. Para `int` ₺, hacim `double` m³,
süre `double`/`int` saniye. Alan anlamları dosyalardaki belge yorumlarındadır.

### 3.3 `GameActions` — kim neyi çağırır

| Metot | Çağıran | Ne olur |
|---|---|---|
| `setTenderBoard(list)` | Ajan 2 | pano değişir |
| `newId(prefix)` | Ajan 2, 3 | benzersiz kimlik |
| `startJob(tender, price)` | Ajan 2 | araçlar atanır, Job açılır, ihale panodan düşer → Job id (olmazsa null) |
| `recordTenderLost(id)` | Ajan 2 | ihale panodan düşer |
| `tapDig(jobId, combo)` | Ajan 3 | kova kazılır → kazılan m³ |
| `addJobBonusCash(jobId, n)` | Ajan 3 | altın kova vb. nakit kasaya |
| `recordCombo(n)` | Ajan 3 | en iyi kombo |
| `modifyJob(jobId, fn)` | Ajan 3 (Aşama 3) | şans kartı alanları |
| `collectPayment(jobId, multiplier:)` | Ajan 3 | hakediş kasaya, araçlar boşa, iş `paid` |
| `setTutorialStep`, `updateSettings` | Ajan 5 | ilk kullanım, ayarlar |
| `addCash`, `setRemoveAds`, `resetInterstitialCounter` | Ajan 6 (Aşama 3) | |
| `flush()`, `resetGame()` | Ajan 5 (ayarlar), motorun kendisi | |

**Motor kendiliğinden yapar (tick):** aktif işleri `autoDigRate` ile ilerletir, `elapsedSec`
artırır, hacim dolunca işi `finished` yapar, botları büyütür, seviyeyi ve açılan bölgeleri
günceller, `playTimeSec` artırır, `clock.autosaveSec`'te bir ve uygulama arka plana geçerken
kaydeder. Modüller tick çağırmaz, kendi Timer'larıyla para/hacim değiştirmez.

### 3.4 `Economy` — tutarlılık kuralı

İhale kâr göstergesi `economy.profitLevel(teklif, economy.estimateCost(tender, state))` ile
boyanır. `estimateCost` ve `computePayment` **aynı gider formülünü** kullanır
(yakıt + maaş + kira saniyede × süre, + döküm × m³). Tahmin süresi dokunmadan geçen süredir;
dokunarak erken bitiren oyuncu tahminden fazla kâr eder, asla daha az değil (erken prim de
pozitiftir). Böylece yeşil gösterilen teklif gerçekte zarar etmez.

### 3.5 Akış (Aşama 1)

```
AppEntry (Ajan 5: açılış, 1 dokunuş) → AppShell, sekme = tenders
  TenderTabPage (Ajan 2): 3 ihale + 1 davetli; pano eksikse doldurur (setTenderBoard)
    ihaleyi seç → "Teklif ver" (2. dokunuş) → tam ekran eksiltme (Navigator.push)
    kazanınca startJob → currentTab.go(ShellTab.sites) ; kaybedince recordTenderLost
  SiteTabPage (Ajan 3): activeJobs için Flame sahnesi, dokun-kaz (tapDig)
    iş finished olunca tam ekran hakediş → collectPayment → adService.maybeShowInterstitial()
AppShell üst şerit: kasa (MoneyText), seviye, sıra (economy.playerRank)
AppShell alt menü: sites sekmesinde finishedJobs varsa turuncu nokta
```

### 3.6 Sabit giriş noktaları (lib/app bağlar — ad ve kurucu değişmez)

| Sınıf | Dosya | Sahip |
|---|---|---|
| `TenderTabPage()` | `lib/tender/tender_tab.dart` | Ajan 2 |
| `SiteTabPage()` | `lib/site/site_tab.dart` | Ajan 3 |
| `AppEntry()`, `AppShell()` | `lib/ui/entry/app_entry.dart`, `lib/ui/shell/app_shell.dart` | Ajan 5 |
| `CompanyTabPage()`, `ComingSoonTabPage()` | `lib/ui/company/company_tab.dart`, `lib/ui/shell/coming_soon_page.dart` | Ajan 5 |
| `AppFeedback(Ref)` | `lib/ui/feedback/app_feedback.dart` | Ajan 5 |
| `gameControllerProvider`, `GameController` | `lib/core/engine/game_controller.dart` | Ajan 1 |
| `DefaultEconomy(BalanceConfig)` | `lib/core/engine/default_economy.dart` | Ajan 1 |
| `HiveSaveRepository.open()` | `lib/core/save/hive_save_repository.dart` | Ajan 1 |

### 3.7 UI kit yüzeyi (`ui/kit/kit.dart`) — imzalar sabit, görünüm Ajan 5'in

`AppColors`, `AppSizes`, `AppFonts`, `AppDurations`, `buildAppTheme()`, `displayStyle(size)`,
`PrimaryButton(label:, onPressed:, icon:, color:, expand:)`, `GameCard(child:, onTap:, selected:)`,
`HazardStripe()`, `formatMoney(context, amount)`, `MoneyText(amount, size:, color:)`,
`PanelLayout(main:, panel:)` (sekme sayfaları), `FullScreenLayout(main:, panel:)` (eksiltme, hakediş).
Ajan 5 yeni ortak bileşen ekleyebilir (kit.dart'tan export ederek); var olan imzayı bozamaz.

## 4. Sayılar

- Oyun sayıları **yalnızca** `assets/config/balance.json`. Kodda `ref.watch(balanceProvider)`.
- Çekirdek bölümler tipli: `balance.vehicles[VehicleType.truck]!.price`, `balance.tier(1)`,
  `balance.region('kartal')`. Diğerleri: `balance.tender.d('auctionSec')`, `.i()`, `.s()`,
  `.dList()`, `.sub('bots').sub('cautious')`. Eksik anahtar `StateError` fırlatır.
- Görsel ölçüler (px, süre animasyonu) denge değildir: `*tokens.dart` adlı dosyada tutulur
  (UI kit'te `AppSizes`/`AppDurations`; modül kendine `lib/<modül>/<modül>_tokens.dart` açabilir).
- 0, 1, 2, -1, 0.5, 100 serbest. Kaçınılmaz durumda satır sonuna `// num-ok`.

## 5. `balance.json` bölüm sahipliği

| Bölüm | Düzenleyen |
|---|---|
| `start`, `clock`, `vehicles`, `upgrades`, `staff`, `managers`, `tiers`, `regions`, `payment`, `lease`, `company`, `rivals` | Ajan 1 |
| `tender` | Ajan 2 |
| `site`, `chanceCards` | Ajan 3 |
| `ads` | Ajan 6 |
| `schemaVersion` | Ajan 0 |

Düzenleme kuralı: dosyayı baştan yazma; Edit aracıyla yalnızca kendi bölümündeki satırları
değiştir ya da bölümüne anahtar ekle (paralel ajanlar aynı dosyaya yazar). Yeni üst düzey bölüm
gerekiyorsa istek yaz. `BalanceConfig`'in tipli sınıfları değişmez; yeni anahtarı genel
erişimciyle oku.

## 6. Metinler (ARB)

- Her modül kendi parçasına yazar: `assets/l10n/src/<önek>_tr.arb` ve `<önek>_en.arb`.
  Önekler: `core`, `tender`, `site`, `ui`, `fleet`, `meta`. Her anahtar önekle başlar
  (`tenderCutButton`, `siteComboLabel`, `uiTabTenders` …). Türkçe ve İngilizce ikisi de yazılır.
- `tool/l10n.sh` birleştirir (`assets/l10n/app_*.arb`) ve `lib/l10n/` kodunu üretir. Bu çıktılar
  elle düzenlenmez. Kullanım: `AppLocalizations.of(context).tenderCutButton`.
- Enum / kimlik adları için `core/l10n_names.dart`: `l.jobTierName(t)`, `l.regionName(id)`,
  `l.vehicleName(type)`, `l.rivalName(i)`, `l.botPersonalityName(p)` …
- Para her yerde `formatMoney` / `MoneyText`; birimler ARB'de (`coreVolumeM3`, `coreDurationSec`).
- Koda gömülü metin yasak: `tool/scan_hardcoded.py` Türkçe harfli dizeleri ve
  `Text('…')`/`label: '…'` kalıplarını HATA sayar. Hata/assert mesajları muaftır.

## 7. Görseller

Sprite beklenmez: her sprite için renkli dikdörtgen yer tutucu. Dosya adları Bölüm 12'deki
gibi sabittir (`assets/sprites/truck.png` …); yer tutucu kodu bu adları sabit olarak tutar
ve dosya yoksa dikdörtgen çizer. Renkler `AppColors`'tan.

## 8. Testler

Birim testi yalnızca para hesabında zorunlu: ekonomi motoru, hakediş, leasing kesintisi,
ihale kâr hesabı, çevrimdışı kazanç. Arayüz ve sahne için test yazılmaz.
Testler kendi `test/<modül>/` klasöründe; denge değerleri `File('assets/config/balance.json')`
ile okunur (`BalanceConfig.fromJsonString`).

## 9. Denetim

`tool/check.sh` (Linux'ta `--quick`): l10n üretimi → `flutter analyze` → `flutter test` →
gömülü metin/sayı taraması → (macOS'ta) `flutter build ios --no-codesign`.
Paralel çalışırken kendi işini `flutter analyze lib/<modül> test/<modül>` ile doğrula;
başka modüllerin yarım kalmış hataları seni ilgilendirmez. `flutter pub get` çalıştırma.

## 10. İstekler

Sözleşme değişikliği isteği: `docs/requests/ajan<N>.md` içine madde olarak yaz
(ne, neden, önerilen imza). Ajan 0 bir sonraki aşama başında karar verir.

---

## 11. Aşama 2–4 eki (Ajan 0, Aşama 1 sonrası)

Kullanıcı kararıyla Aşama 2, 3 ve 4 arka arkaya yapılır (aralarda telefon denemesi yok,
derleme en sonda Mac'te). Aşama 3'te motor ajanı (Ajan 1) olmadığı için Aşama 3–4'ün
ihtiyaç duyduğu TÜM durum eylemleri şimdiden sözleşmeye eklendi ve Aşama 2'de Ajan 1 yazar.

### 11.1 Yeni model alanları
- `GameState`: `candidates`, `candidatesDay`, `dumpSiteOwned`, `quarryLevel`,
  `autoBidEnabled`, `autoBidMinMargin`, `daily` (`DailyState`), `pendingOffline`
  (`OfflineReport?`), `constructions` (`List<ConstructionProject>`). Eski kayıtta yoksa varsayılan.
- `Job.constructionId` (müteahhitlik temel kazısı).
- Yeni dosyalar: `core/models/daily.dart` (`MissionType`, `Mission`, `DailyState`, `OfflineReport`),
  `core/models/construction.dart` (`ConstructionPhase`, `ConstructionProject`).

### 11.2 Yeni eylemler (`GameActions`) — çağıran
| Metot | Çağıran |
|---|---|
| `addJobBonusCash(jobId, n, goldenBucket:)` | Ajan 3 (imza genişledi) |
| `finishJobInstantly(jobId)` | Ajan 3 (ödüllü reklam) |
| `buyVehicle(type, lease:)`, `upgradeVehicle`, `buyOutRental`, `setCandidates`, `hireStaff`, `upgradeManager`, `buyDumpSite`, `upgradeQuarry` | Ajan 4 |
| `setAutoBid(enabled:, minMargin:)` | Ajan 2 (Aşama 3) |
| `setDaily`, `recordSpin`, `claimMission`, `takeOfflineReport`, `recordNotification` | Ajan 6 (Aşama 3) |
| `buyPlot`, `sellConstruction` | Ajan 4 (Aşama 4) |

Motorun kendiliğinden yaptıkları (game_actions.dart başındaki liste): pasif gelir, günlük en iyi
kombo, Şantiye Şefi varsa çevrimdışı ilerleme + `pendingOffline`, Muhasebeci varsa otomatik
tahsil, inşaat sayacı.

### 11.3 Yeni `Economy` metotları
`vehiclePrice`, `leaseDownPayment`, `upgradeCost`, `hireCost`, `managerUpgradeCost`,
`dumpSitePrice`, `quarryUpgradeCost`, `passiveIncomePerSec`, `contractorLicensed`.

### 11.4 Yeni sağlayıcılar ve yuvalar
| Sağlayıcı | Kim doldurur | Kim çizer |
|---|---|---|
| `notificationServiceProvider` (`NotificationService`) | Ajan 6 | — |
| `shellTopActionsProvider` (`List<WidgetBuilder>`) | Ajan 6 (`meta/meta_entry.dart` → `metaTopActions`) | Ajan 5, üst şerit |
| `shellOverlaysProvider` | Ajan 6 (`metaOverlays`) | Ajan 5, kabuğun üstünde Stack |
| `companySectionsProvider` | Ajan 4 (`fleet/company_sections.dart` → `fleetCompanySections`) | Ajan 5, Şirket sekmesi |

### 11.5 Yeni giriş noktaları
`FleetTabPage()` → `lib/fleet/fleet_tab.dart`, `WorkforceTabPage()` → `lib/fleet/workforce_tab.dart`
(Ajan 4). `ComingSoonTabPage` artık bağlı değil.

### 11.6 Yeni `balance.json` bölümleri
| Bölüm | Düzenleyen |
|---|---|
| `sideBusinesses`, `offline` | Ajan 1 |
| `construction` | Ajan 4 |
| `wheel`, `missions`, `notifications` | Ajan 6 |
Tipli erişim: `balance.sideBusinesses`, `.construction`, `.wheel`, `.missions`, `.notifications`, `.offline`.

### 11.7 Sahiplik eki
`lib/fleet/**`, `test/fleet/**`, `assets/l10n/src/fleet_*.arb` → Ajan 4.
`lib/meta/**` (mock dahil), `test/meta/**`, `assets/l10n/src/meta_*.arb`, `ios/Runner/Info.plist`
içinde yalnızca reklam/izin anahtarları → Ajan 6 (Aşama 3).

## 12. Aşama 3 eki (Ajan 0)

- Paketler: `google_mobile_ads`, `in_app_purchase`, `flutter_local_notifications`,
  `app_tracking_transparency`. Yalnızca `lib/meta/` import eder.
- iOS: `Info.plist` → `GADApplicationIdentifier` (Google TEST kimliği), `SKAdNetworkItems`,
  `NSUserTrackingUsageDescription`; `AppDelegate.swift` bildirim delegesi. Gerçek kimlikler yayın
  öncesi kullanıcı tarafından verilir.
- Reklam birimi ve ürün kimlikleri koda gömülmez: `--dart-define` ile gelir
  (`ADMOB_REWARDED_ID`, `ADMOB_INTERSTITIAL_ID`, `IAP_REMOVE_ADS_ID`); verilmezse Google test
  birimleri ve varsayılan ürün kimliği kullanılır. Bu sabitler `lib/meta/meta_config.dart` içinde
  tek yerde, açıklamalı durur (`// num-ok` / `// l10n-ok` gerekmez: metin değil kimlik).
- Testlerde ve `flutter test`'te eklenti kanalları yoktur: `lib/app/overrides.dart` gerçek
  servisleri bağlar; testler mock kullanır. Gerçek servisler `init()` hatasında sessizce mock
  davranışına düşmelidir (oyun reklamsız da oynanır).
- `lib/app/overrides.dart` Ajan 6'nın gerçek servislerine Aşama 3 sonunda Ajan 0 tarafından
  bağlanır; giriş noktaları: `AdMobAdService(Ref)`, `StorePurchaseService(Ref)`,
  `LocalNotificationService(Ref)` (`lib/meta/services/`).

## 13. Aşama 4 eki — Yayın (Ajan 0)

| Yol | Sahip |
|---|---|
| `tool/art/**` (sprite / simge / ses üretim betikleri), `assets/sprites/**`, `assets/sounds/**`, `ios/Runner/Assets.xcassets/**` (AppIcon, LaunchImage) | Ajan 5 |
| `docs/store/**` (App Store sayfası TR/EN, gizlilik metni, inceleme notları) | Ajan 6 |
| `lib/fleet/**` müteahhitlik (Bölüm 4.6), `fleetCompanySections`'a bölüm olarak | Ajan 4 |
| `docs/RELEASE.md` | Ajan 0 |

- Ses paketi: `audioplayers`. Ses dosyaları `assets/sounds/` (pubspec'te kayıtlı). Yalnızca
  `lib/ui/feedback/` çalar.
- Sprite dosya adları Bölüm 12'deki gibidir ve kodda sabittir; görsel aynı adla bırakılır,
  kod değişmez. Kart simgeleri `card_*.png` (lib/site/scene/site_sprites.dart).

## 14. Aşama 5 eki — v1.1 (Ajan 0)

Kaynak: HAFRIYAT_PATRONU.md Bölüm 14 (kullanıcı kararları).

### 14.1 Modeller (`core/models/holding.dart`)
`CompanyIdentity {name?, logoId, colorIndex, asked}`, `HoldingPerk` (8 yatırım),
`HoldingState {resets, reputation, reputationEarned, perks, runDugM3}`.
`GameState` ekleri: `identity`, `holding`, `achievements` (açık kimlikler), `candidatesRefreshAtMs`.

### 14.2 Eylemler / hesaplar
| | Çağıran |
|---|---|
| `setIdentity(identity)` | Ajan 5 |
| `refreshCandidates()` (ödüllü reklam) | Ajan 4 |
| `prestige()`, `buyPerk(perk)` | Ajan 5 (Şirket → Holding) |
| `unlockAchievement(id)` | Ajan 6 |
| Economy: `canPrestige`, `reputationFor`, `perkCost`, `perkEffect`, `candidateCount` | herkes okur; Ajan 1 yazar |
| Motor kendiliğinden: aday yenileme (`candidatesRefreshAtMs`), `holding.runDugM3` | Ajan 1 |

Yatırım etkileri Economy içinde uygulanır: digSpeed/haulSpeed → autoDigRate; tenderEdge → bot
maliyet tahmini (Ajan 2'nin auction.dart'ı `economy.perkEffect(HoldingPerk.tenderEdge, state)` okur:
botlar bu oran kadar daha yüksek alt sınırla durur); startCash → devirde başlangıç kasası çarpanı;
offlineCap → çevrimdışı tavan çarpanı; passiveIncome → pasif gelir çarpanı; managerDiscount →
yönetici kartı bedeli; goldenChance → altın kova olasılığı çarpanı (Ajan 3 okur).

### 14.3 Game Center
`GameCenterService` (`core/contracts/game_center_service.dart`), `gameCenterProvider`
(varsayılan Noop). Gerçek uygulama Ajan 6: `lib/meta/services/game_center_service_impl.dart` →
`GamesServicesGameCenter(Ref)`; `lib/app/real_services_io.dart`'a Ajan 0 bağlar.
Paket `games_services`. iOS: `Runner.entitlements` (game-center) projeye bağlı.

### 14.4 balance.json yeni bölümler
| Bölüm | Düzenleyen |
|---|---|
| `prestige`, `perks`, `staff.candidateRefreshMin`, `staff.candidateCountByLevel` | Ajan 1 |
| `achievements.list` (`{id, type, target, reward}`), `gameCenter` | Ajan 6 |
**Var olan ekonomi değerleri (fiyat, maliyet, birim fiyat, bot marjları, başlangıç kasası) bu
aşamada Ajan 7 tarafından piyasa verisiyle yeniden ayarlanır; ajanlar bunlara dokunmaz.**

### 14.5 Sahiplik eki
Logo sprite'ları `assets/sprites/logo_<n>.png` ve logo renk paleti → Ajan 5.
Holding ekranı ve kimlik ekranı → Ajan 5 (`lib/ui/`). Başarım ekranı → Ajan 6 (`lib/meta/`).

## 15. Aşama 6 eki — semtler, ihale akışı, doğrudan işler (Ajan 0)

Kaynak: HAFRIYAT_PATRONU.md Bölüm 14 (sıfırlama yok) ve **Bölüm 15** (15.0: kullanıcı isteği eski
kurallardan önce gelir — 2 dokunuş, 3+1 pano ve "panoda her zaman alınabilir ihale" kuralları kalktı).

### 15.1 Veri
- `assets/config/istanbul.json` → `CityConfig` / `District` (`core/config/city.dart`),
  `cityProvider`. 38 ilçe; `id, name, side, priceMult, soil{soft,clay,rock}, dumpKm, narrowStreets,
  neighborhoods[]`. İlçe/mahalle adları özel ad: ARB'ye girmez, veriden gösterilir.
- `assets/config/clients.json` → `ClientNames` (`core/config/client_names.dart`),
  `clientNamesProvider`. Uydurma işveren adları ve türü.
- `lib/app/overrides.dart` `appOverrides(city:, clientNames:)`; testler dosyadan okur.

### 15.2 Model
- `Tender.regionId` ve `Job.regionId` artık **ilçe kimliği**. `company.unlockedRegionIds` =
  çalışılan ilçeler (boşsa ilçe seçim ekranı). Eski 5 bölge kimliği ilçe olarak da geçerli.
- `Tender` ekleri: `neighborhood, ada, parsel, soil (SoilType), announcedAtMs, deadlineAtMs,
  clientId, negotiated`, `copyWith`. `invited == true` = ihalesiz doğrudan iş teklifi.
- `Job` ekleri: `neighborhood, soil, clientId`.
- `Client {id, nameIndex, type (ClientType), districtId, loyalty, patience}`, `GameState.clients`.
- `CompanyStats.constructionsSold`, `directJobsTaken`.
- `RewardedPlacement.refreshCandidates`.

### 15.3 Eylemler / hesaplar
| | Çağıran |
|---|---|
| `chooseHomeDistricts(ids)` | Ajan 5 (ilçe seçim ekranı) |
| `openBranch(id)` | Ajan 5 (Şirket → Şubeler) |
| `addClient(client)` | Ajan 2 (doğrudan teklif üretirken) |
| `setTenderBoard` (var) | Ajan 2: ihale duyurusu, süre dolunca kapanma, doğrudan teklifler, pazarlık sonucu |
| Economy: `districtPriceMult, soilSpeedMult, soilPriceMult, reputationForJob, branchCashCost, branchReputationCost` | Ajan 1 yazar |
| Motor: collectPayment → İtibar + müdavimlik; startJob(invited) → directJobsTaken; sellConstruction → constructionsSold; zemin hızı, döküm km gideri, dar sokakta tır yok | Ajan 1 |
| `prestige()`, `canPrestige`, `reputationFor` | **kullanılmaz** (Bölüm 14) |

### 15.4 balance.json
| Bölüm | Düzenleyen |
|---|---|
| `soil`, `reputation`, `branches`, `payment.dumpCostPerKmPerM3` | Ajan 1 |
| `tender.arrival`, `offers` | Ajan 2 |
Ekonomi değerleri (fiyat, maliyet, birim fiyat, bot marjı, başlangıç kasası) Ajan 7'nindir.

## 16. Aşama 7 eki — Merkez, takvim, firma sınıfı, ofis/garaj, konut projeleri (Ajan 0)

Kaynak: HAFRIYAT_PATRONU.md **Bölüm 16**.

### 16.1 Model
- `core/models/records.dart`: `DayRecord {day, income, expenses, jobsCompleted, dugM3, reputation}`,
  `JobRecord {jobId, tier, regionId, neighborhood, clientId, contractPrice, net, dugM3,
  durationSec, finishedDay, invited, onTime}`.
- `GameState` ekleri: `gameDay`, `dayElapsedSec`, `ledger`, `jobHistory`, `officeLevel`, `garageLevel`.
- `ConstructionPhase`: `excavation, foundation, structure, finishing, sales, done` (+ eski
  `building`, `ready` yalnızca eski kayıt için; motor okurken çevirir).
  `ConstructionProject` ekleri: `buildingType, districtId, neighborhood, phaseStarted, unitsTotal,
  unitsSold, revenue, spent`.
- `ShellTab`: `dashboard, tenders, sites, projects, fleet, workforce, company`; açılış sekmesi
  `dashboard`.

### 16.2 Eylemler / hesaplar
| | Çağıran |
|---|---|
| `upgradeOffice()`, `upgradeGarage()` | Ajan 5 (Şirket sekmesi) |
| `startProject(typeId, districtId)`, `startProjectPhase(projectId)` | Ajan 4 (Projeler) |
| Economy: `siteCapacity`, `vehicleCapacity`, `staffCapacity`, `officeUpgradeCost`, `garageUpgradeCost`, `nextClassRequirements`, `projectLandCost`, `projectPhaseCost`, `projectUnitPrice`, `projectTypeUnlocked` | Ajan 1 yazar |
| **`maxConcurrentSites(level)` yerine `siteCapacity(state)` kullanılır** (Ajan 2, 4, 5 çağrılarını değiştirir) | |
| Motor: takvim, ledger, jobHistory, sınıf atlama (m³ + ciro + İtibar), araç/eleman sınırı (buyVehicle/hireStaff), proje aşamaları ve satış | Ajan 1 |

### 16.3 Giriş noktaları
`DashboardTabPage()` → `lib/ui/dashboard/dashboard_tab.dart` (Ajan 5),
`ProjectsTabPage()` → `lib/fleet/projects_tab.dart` (Ajan 4).

### 16.4 balance.json
`clock.daySec`, `dashboard`, `office`, `garage`, `projects`, `company.levelThresholdsM3 /
levelTurnover / levelReputation` (8 sınıf), kademe unlockLevel → Ajan 1. Firma sınıfı adları
(H…A) ARB'de (`ui` öneki, Ajan 5).

## 17. Aşama 8 eki — mahalle haritası ve hafriyat keşfi (Ajan 0)

Kullanıcı: "mahalleleri de ekleyebilir miyiz, kullanıcılar haritada gezip bakabilse; çok
komplike olmasına gerek yok, hafriyat keşif falan yaparlar."
- İlçe haritası: `assets/config/istanbul_map.json` → `CityMap` / `DistrictShape` (`cityMapProvider`).
  © OpenStreetMap katkıcıları, ODbL; haritada atıf zorunlu. Üretim betiği `tool/map/build_map.py`.
- Mahalle sınırları: `assets/config/mahalle/<ilçe>.json` → `NeighborhoodMaps.load(id)` /
  `neighborhoodShapesProvider(id)` (FutureProvider.family, tembel; dosya yoksa boş liste).
  Biçim: `{"neighborhoods": {"Ad": {"rings": [[[x,y],…]], "label": [x,y]}}}` — ilçe haritasıyla
  aynı normalize düzlem. Veri OSM'den gelince Ajan 0 ekler; o zamana kadar boş.
- `Survey {districtId, neighborhood, startedAtSec, doneAtSec, soil?, offerUsed}`, `GameState.surveys`.
- `startSurvey(districtId, neighborhood)`, `markSurveyOfferUsed(...)`, `Economy.surveyCost(state, id)`;
  `balance.survey` (Ajan 1; offer* anahtarları Ajan 2 okur).
- Motor: süre (`playTimeSec` ölçeği) dolunca zemini ilçe ağırlığıyla yazar. Ajan 2: biten ve
  `offerUsed` false keşif için o mahallede primli (offerPriceBonus) doğrudan teklif üretir ve işaretler.
