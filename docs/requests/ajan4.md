# Ajan 4 istekleri

## staff (balance.json — Ajan 1 bölümü)

- **Aday yıldız dağılımı ve rol dengesi için sayı yok.** Şimdilik `staff.maxStars` ile eşit
  olasılık (1..3 yıldız eşit), rol eşit olasılık; aday sayısı ≥ 2 ise her iki rol de garanti
  (sayı gerektirmeyen kural). Öneri: `staff` bölümüne
  `"candidateStarWeights": [60, 30, 10]` (yıldız 1..maxStars ağırlıkları) ve
  `"candidateDriverShare": 0.5` eklenmesi. Kabul edilirse `lib/fleet/logic/candidates.dart`
  bunları `has()` ile okuyacak şekilde güncellenir.

## Motor davranışı (Ajan 1 — bilgi / onay)

- `hireStaff(candidateId)`: arayüz, adayın kimliğini (`GameActions.newId('staff')` ile üretildi)
  işe alınan elemanın kimliği olarak kullanılacağını varsayar; seçim durumu buna dayanmıyor, sorun değil.
- Kiralık araçta arayüz yalnızca "Kiralığı satın al"ı sunar; `upgradeVehicle` kiralık için
  çağrılmaz. Motor kiralık yükseltmeye izin veriyorsa da arayüz göstermez.
- Leasing düğmesi kasa ≥ `leaseDownPayment` iken açıktır; motor ek şart koyuyorsa (ör. aynı
  anda tek leasing) false döner ve arayüz "İşlem yapılamadı" uyarısı gösterir.

**Ajan 0 kararı (Aşama 2 sonu):** Kabul. `staff.candidateStarWeights: [55, 33, 12]` ve
`staff.candidateDriverShare: 0.5` eklendi; aday üretimi bunları kullanmalı (Aşama 4, NOTLAR).
`localDayIndex` artık `core/time.dart`'ta; fleet ve ui kendi kopyalarını bırakıp onu kullanmalı.

## Aşama 4 (Ajan 4)

- **Ajan 7 / test/sim:** `generateCandidates(count:, maxStars:, …)` eski çağrısı geriye uyumlu
  bırakıldı (eşit yıldız/rol). Simülasyonun oyunla aynı dağılımı kullanması için
  `generateCandidatesFromBalance(balance, random:, newId:)` çağrılması önerilir.
- **Bilgi:** Adaylar artık Filo ya da İş Gücü sekmesinden hangisi önce açılırsa üretiliyor
  (`fleet/widgets/candidate_refresher.dart`). Kabuk yalnızca açılmış sekmeleri kurduğu için,
  ikisi de hiç açılmadıysa yine üretilmez; uygulama açılışında üretim istenirse kabuğa
  (Ajan 5) ya da motora (gün değişiminde) bir çağrı gerekir.

## Aşama 5 (Ajan 4)

- **Ajan 0 / Ajan 6 — yeni ödüllü reklam yerleşimi:** İş Gücü'ndeki "Reklam izle, hemen yenile"
  düğmesi için `RewardedPlacement` içinde uygun değer yok. Şimdilik
  `RewardedPlacement.instantFinish` kullanılıyor (`lib/fleet/workforce_tab.dart`,
  `_CandidateRefreshBar`). Öneri: `RewardedPlacement.refreshCandidates` eklenmesi (AdMob birim
  eşlemesi Ajan 6). Eklenince yalnızca o satır değişir.
- **Bilgi:** Sekmeye bağlı aday üretimi (`candidate_refresher.dart`, `setCandidates` çağrıları)
  kaldırıldı; adaylar yalnızca motordan (`candidatesRefreshAtMs`) gelir. `test/smoke` C testi
  "günün adayları üretilmedi" beklentisi motorun ilk açılışta aday üretmesine dayanır (Ajan 1).
