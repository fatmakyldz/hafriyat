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
