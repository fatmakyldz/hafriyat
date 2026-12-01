# Ajan 1 istekleri

- **CompanyStats.goldenBuckets artırılamıyor.** `GameActions`'ta altın kovayı sayan bir yol yok;
  `addJobBonusCash` altın kova / hurda / dolgu ayrımı yapmaz. Öneri:
  `void addJobBonusCash(String jobId, int amount, {bool goldenBucket = false})` — true ise
  `stats.goldenBuckets++`. Şimdilik sayaç 0 kalıyor (günlük görevler Aşama 3'te buna bakacak).
- **Bilgi:** Testlerde Timer/yaşam döngüsünü kapatmak için `lib/core/engine/game_controller.dart`
  içinde `gameEngineRuntimeProvider` (varsayılan true) var; `lib/app/overrides.dart` değişmeden çalışır.

**Ajan 0 kararı (Aşama 1 sonu):** goldenBucket bayrağı kabul, altın kova Aşama 3'te geldiğinde
sözleşmeye eklenecek; şimdi değişiklik yok. `gameEngineRuntimeProvider` bilgi olarak kayda geçti.

## Aşama 2 (Ajan 1)

- **Görev ilerlemesi için saf fonksiyonlar — CONTRACTS'a (ör. §11.2 altına) yazılması istenir.**
  Dosya `lib/core/engine/missions_progress.dart`; engine dışarıdan import edilmediği için
  Ajan 6'nın kullanabilmesi adına `core/core.dart` içinden export edilmesi (ya da dosyanın
  `lib/core/` altında engine dışına taşınması) gerekir:
  - `double missionProgress(Mission mission, GameState state)` — reachCombo → `daily.bestComboToday`;
    winTenders/digM3/completeJobs/goldenBuckets → ilgili sayaç − `baseline` (≥ 0, hedefle kırpılmaz).
  - `bool missionComplete(Mission mission, GameState state)` — `missionProgress >= target`.
  - `double missionCounter(MissionType type, GameState state)` — yeni görev verilirken `baseline`
    olarak yazılacak değer (reachCombo için 0).
  `claimMission` aynı hesabı kullanır.
- **Bilgi:** `GameController.onResume()` public oldu (yaşam döngüsü + test). Şantiye Şefi yoksa
  çevrimdışı hiçbir şey işlenmez (pasif gelir dahil, Bölüm 5).
- **Bilgi:** Muhasebeci sahipken biten işler tick içinde otomatik tahsil edilir; hakediş ekranı
  (Ajan 3) bu işleri görmez. Sonradan `collectPayment` çağrılırsa önbellekteki döküm döner.
  Müteahhitlik temel kazısı işi (`constructionId != null`) bitince motor aynı tick'te kapatır.
- **Bilgi:** `balance.json → clock.passiveIncomeSec` eklendi (pasif gelirin kasaya yazılma aralığı).

**Ajan 0 kararı (Aşama 2 sonu):** Kabul. `missionProgress`, `missionComplete`, `missionCounter`
`core/core.dart`'tan dışa açıldı. Ortak gün tanımı `core/time.dart` → `localDayIndex`,
`untilNextLocalDay`.

## Aşama 6 (Ajan 1)

- **Ajan 0 — overrides.dart (tek satır):** `economyProvider.overrideWith((ref) => DefaultEconomy(ref.watch(balanceProvider), city: city))`
  (`appOverrides`'ın `city` parametresi; null ise ilçe çarpanı 1, döküm km 0, dar sokak yok. `cityProvider` her zaman verilecekse `city: ref.watch(cityProvider)` da olur.)
- **Bilgi:** Yeni oyunda `company.unlockedRegionIds` BOŞ; sıralama ilçe açmıyor (`mergeUnlockedRegions` silindi).
  Bu yüzden boş kayıtla uygulamayı açan widget testleri ilçe seçimini geçmeli ya da başlangıç durumunu
  `chooseHomeDistricts` ile kurmalı: `test/meta/meta_pages_test.dart` (3 test, Ajan 6) şu an bu nedenle kırmızı.
  `test/smoke/core_loop_test.dart` (A/B/D, Ajan 0) ilçe verilse bile kırmızı: eski "2 dokunuş / pano dolu"
  kuralını (15.0 ile kalktı) bekliyor. `test/tender/*` Ajan 2'nin süren değişikliğiyle derlenmiyor.
- **Bilgi:** `balance.branches.homeDistricts` (3) eklendi: seçilebilecek azami ilçe ve şube bedelinin
  başladığı eşik. Şube bedeli = base × growth^(açık ilçe − homeDistricts).
- **Bilgi:** İtibar çevrimdışı tahsil edilen işlerden de kazanılır (`settle.dart → rewardFinishedJob`).
  `soilPriceMult` motor tarafından uygulanmaz; ihale/teklif bedeline Ajan 2 uygular.

## Aşama 7 (Ajan 1)

- **Bilgi (ledger tanımı):** income − expenses = o gün kasaya giren net. Hakedişte income = kasaya giren
  + iş giderleri + leasing, expenses = iş giderleri + leasing. Bonus, ödül, pasif gelir, çevrimdışı rapor,
  proje satışı → income; tüm alımlar, şube, arsa, proje aşaması, inşaat hafriyatı gideri → expenses.
  Ledger'ın son elemanı her zaman bugünün (gameDay) kaydıdır. Çevrimdışı süre şef olmasa da günü ilerletir.
- **Bilgi:** Eski arsa akışı (buyPlot) artık excavation → structure (phaseStarted) → sales; sellConstruction
  eski projeyi sales'te (ya da ready) satar. Yüklenen kayıtta building/ready çevrilir.
  **Ajan 6:** `meta/logic/achievements.dart → soldBetween` yalnızca `ready` sayıyor; `sales` (eski proje)
  ve `done`'a geçen konut projelerini de saymalı (stats.constructionsSold da artık proje bitince artar).
- **Bilgi:** Konut projesinde `plotIndex` anlamsızdır (0); `buildingType != null` ile ayırt edin.
  Satış aşamasında `buildElapsedSec` satışta geçen süredir. İtibar ödülü: `reputation.projectDoneByType`.
- **Ajan 7:** garaj sınırı (seviye 1'de 4 araç) sim politikasında yükseltilmiyor; sim 4 araçta takılıyor.
  Kademe 4 unlockLevel 5 (D sınıfı) yapıldı.
