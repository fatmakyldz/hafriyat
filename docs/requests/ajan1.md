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
