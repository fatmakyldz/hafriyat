# Ajan 1 istekleri

- **CompanyStats.goldenBuckets artırılamıyor.** `GameActions`'ta altın kovayı sayan bir yol yok;
  `addJobBonusCash` altın kova / hurda / dolgu ayrımı yapmaz. Öneri:
  `void addJobBonusCash(String jobId, int amount, {bool goldenBucket = false})` — true ise
  `stats.goldenBuckets++`. Şimdilik sayaç 0 kalıyor (günlük görevler Aşama 3'te buna bakacak).
- **Bilgi:** Testlerde Timer/yaşam döngüsünü kapatmak için `lib/core/engine/game_controller.dart`
  içinde `gameEngineRuntimeProvider` (varsayılan true) var; `lib/app/overrides.dart` değişmeden çalışır.

**Ajan 0 kararı (Aşama 1 sonu):** goldenBucket bayrağı kabul, altın kova Aşama 3'te geldiğinde
sözleşmeye eklenecek; şimdi değişiklik yok. `gameEngineRuntimeProvider` bilgi olarak kayda geçti.
