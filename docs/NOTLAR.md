# Notlar (Ajan 7)

Aşamayı durdurmayan bulgular. İlgili ajan bir sonraki aşamada fırsat buldukça ele alır.

## Aşama 1 sonu (2026-11-30)

- [Ajan 2] Eksiltme biterken seri basılan "%2 KIR" dokunuşu sayfa kapanırken alttaki Şirket sekmesine düşüyor; sonuç gelince düğmeyi kilitle / dokunuşu yut.
- [Ajan 2] Uygulama arka plana geçince eksiltme sayacı (Stopwatch) durmuyor.
- [Ajan 2] Eksiltme süresi clockProvider yerine Stopwatch ile ölçülüyor; test yalnızca gerçek zamanla sürülebiliyor (~30 sn).
- [Ajan 3] Ajan 0, eksik sprite yüklemesinin Flame önbelleğinde yakalanamayan hata raporlamasını önlemek için `site_sprites.dart` içine AssetManifest kontrolü ekledi; gözden geçir.
- [Ajan 3] Hakediş ekranı açıkken uygulama kapanırsa yeniden açılışta ekran tekrar açılıyor (çift ödeme yok).
- [Ajan 3] Birden çok iş aynı anda biterse sonraki hakediş ancak Şantiyeler sekmesine dönülünce açılıyor.
- [Ajan 5] `app.dart` yerelleştirme düzeltildi; AppEntry'deki geçici iç Navigator + Localizations.override kaldırılabilir.
- [Ajan 5] İkaz şeridi açılış ekranında da kullanılıyor (Bölüm 6: yalnızca ekran başlığı ve ihale sayacı).
- [Ajan 5] Ses yalnızca SystemSound.click; gerçek ses dosyaları Aşama 4.
- [Ajan 5] İlk kullanım ipucu balonu büyük düğmede ~6 px kayıyor.
- [Ajan 1] Hive kaydı yalnızca geçici klasörle test edildi; gerçek iOS cihazda kapat-aç denenmeli (kabul maddesi 4).
- [Ajan 1] goldenBucket sayacı isteği Aşama 3'e bırakıldı (docs/requests/ajan1.md).
- [Denge] İlk ihale testte gerçek zamanla ~30 sn'de kazanıldı (hedef 0:30, sınırda); Aşama 2 simülasyonunda bakılacak.
- [Ajan 0] iOS derlemesi bu ortamda yapılamadı (Mac gerekiyor); ilk Xcode derlemesinde Team/imzalama ve bundle id `com.hafriyatpatronu.hafriyatPatronu` kontrol edilmeli.
- [Ajan 0] Aşama 3'te gerçek AdMob için iOS App Tracking Transparency izni ve SKAdNetwork girdileri planlanmalı.

## Aşama 2 sonu (2026-11-30)

Durduran madde (düzeltildi, yalnızca o yeniden bakıldı): ihale panosu hiç yenilenmediği ve
kademe rastgele seçildiği için filonun karşılayamadığı ihalelerle kalıcı olarak kilitlenebiliyordu
(Bölüm 3.1 "akış durmaz"). `tender_board.dart`: davetli iş ve en az bir normal ihale elemanlı
filonun karşılayabildiği kademeden; test eklendi.

Denge simülasyonu (`test/sim/balance_sim_test.dart`, gerçek motor, 8 sa, 2 dokunuş/sn, %25 kâr):
ilk ihale 0:20 · ilk hakediş 0:49 · ilk alım 0:00 · ikinci şantiye 7:22 · Kademe 2 7:42 ·
5 basamak 21:16 · Kademe 3 34:32 · ikinci bölge 1:39 · ilk yönetici kartı ~3:50 (hedef 30:00).
Uygulanan balance değerleri (Denetçi önerisi, Ajan 0 uyguladı): levelThresholdsM3 [0, 5000,
25000, 100000, 400000]; yönetici kartı 1. seviye 1,6–2,0 Mn, sonrakiler ×2,2; rakip initialM3
800 → 14 Mn, growthPerSec = initialM3 / 400000; Kademe 3/4/5 filo şartı 3+2 / 6+3 / 10+4;
Kademe 2–6 birim fiyatı 380/350/330/310/290; staff.candidateStarWeights, candidateDriverShare.

- [Denge] İlk yönetici kartı simülasyonda geç (oyuncu parayı araca/leasinge yatırıyor); gerçek oyuncu tercihine bağlı, Aşama 3 sonunda tekrar bakılacak.
- [Denge] Günde 3 aday (Bölüm 4.2) 1. günde elemanlı araç sayısını 5'te tutuyor; Kademe 4 ilk gün erişilemez. Bilinçli tasarım mı, karar sahibine sorulmalı (plan dışı çözüm eklenmedi).
- [Ajan 4] Aday üretimi `staff.candidateStarWeights` / `candidateDriverShare` değerlerini kullanmıyor (balance'a eklendi).
- [Ajan 4] Adaylar yalnızca İş Gücü sekmesi açılınca üretiliyor; kabuk noktası bu yüzden ilk gün açılana kadar yanmayabilir.
- [Ajan 4] Kiralık araç için yükseltme düğmesi yok; motor ise kiralık aracı yükseltmeye izin veriyor — biri seçilmeli.
- [Ajan 1] Çevrimdışında yağmur yavaşlaması ve bot büyümesi işlenmiyor.
- [Ajan 1] Muhasebeci varken biten işler hakediş ekranı olmadan kasaya giriyor; oyuncuya küçük bir "hakediş yattı" bildirimi iyi olur (Ajan 3/5).
- [Ajan 2] İhale panosunda ihaleler süresiz duruyor (yenilenme yok); oyuncu kaybedene kadar aynı 3 ihale kalabilir.
