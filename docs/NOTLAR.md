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

## Aşama 3 sonu (2026-11-30)

Durduran madde yok. check.sh --quick YEŞİL (178 test). Duman testi D: gerçek reklam / satın alım /
bildirim servisleriyle (eklenti yokken) açılış çökmüyor. Ajan 0: gerçek servisler
`lib/app/overrides.dart`'a bağlandı (`realServices`, testler sahte servis kullanır); `timezone`
doğrudan bağımlılık oldu.

Denge simülasyonu iki profil (8 sa): [rahat 0,5 dokunuş/sn, x2] ikinci şantiye 9:24 · Kademe 2
11:56 · 5 basamak 28:16 · Kademe 3 46:26 · ikinci bölge 2:02 — hedeflerle uyumlu.
[aktif 2/sn, x3] her taş ~2 kat erken (aktif oynamanın ödülü; bilinçli bırakıldı).

- [Denge] İlk yönetici kartı her iki profilde de geç (1–5 sa); simülasyon oyuncusu araca öncelik veriyor. Gerçek cihaz denemesinde bakılmalı; gerekirse managers.*.costByLevel[0] düşürülür.
- [Denge] Şans kartı / çark / görev nakit gelirleri simülasyonda yok; kaya damarı ve hurda tutarları sabit, büyük kademelerde küçük kalıyor (Ajan 3 notu).
- [Ajan 3] İş %80'in altındayken sağ alttaki ana düğme "Reklamla bitir" oluyor; ana eylemin reklam olması baskıcı görünebilir — ikincil düğme olması önerilir (Ajan 5 ile).
- [Ajan 3] İlk kullanım 3. adım balonu artık "Reklamla bitir" düğmesini gösteriyor (docs/requests/ajan3.md).
- [Ajan 6] "Çarkın hazır" bildirimi gece yarısı çalıyor; sabah saatine kaydırılmalı (Aşama 4).
- [Ajan 6] Uygulama tamamen kapatılırsa gönderilen bildirim sayaca yazılmıyor; günde 2 sınırı yalnızca planlamada uygulanıyor.
- [Ajan 2] İhalenin panoya geliş anı kayda yazılmıyor; yeniden açılışta yenilenme süresi baştan başlıyor.
- [Ajan 2] İhale Uzmanı otomatik teklifi uygulama içinde uçtan uca denenmedi (yalnızca saf mantık testleri).
- [Yayın] Gerçek AdMob uygulama kimliği (Info.plist), ADMOB_REWARDED_ID, ADMOB_INTERSTITIAL_ID, IAP_REMOVE_ADS_ID ve App Store Connect non-consumable ürün kullanıcı tarafından verilecek.

## Aşama 4 sonu — Yayın (2026-12-01)

Durduran madde yok. check.sh --quick iki kez üst üste YEŞİL (198 test). Ekranlar iPhone 19.5:9,
16:9 ve iPad'de geçici görüntü testleriyle göz kontrolünden geçti.

Kapanan notlar: "Reklamla bitir" artık ikincil düğme; kaya damarı / hurda sözleşme bedeliyle
ölçekli; çark bildirimi sabah 10:00; bildirim günlük sınırı kapalıyken de korunuyor; kiralık araç
yükseltmesi; ağırlıklı adaylar; iPad sahne ölçeği; ilk kullanım balonu sahneyi örtmüyor;
ATT metni ve görünen ad TR/EN (InfoPlist.strings); açılış ekranı asfalt.

Denge (son): [rahat] ikinci şantiye 9:34 · Kademe 2 11:32 · 5 basamak 22:39 · Kademe 3 33:35 ·
ikinci bölge 1:44. [aktif] taşlar ~2 kat erken.

- [Ajan 7] Duman testi A eksiltmeyi gerçek zamanla sürüyor; makine çok yüklüyken (paralel test koşuları) bir kez kırıldı, tek başına ve iki tam koşuda yeşil. Kararsızlık sürerse eksiltme saati testte sahte saate bağlanmalı.
- [Ajan 4] İki sekme (Filo / İş Gücü) hiç açılmadıysa günün adayları üretilmiyor.
- [Denge] İlk yönetici kartı simülasyonda geç (rahat profilde ~4 sa); cihazda bakılmalı.
- [Ajan 5] Ekskavatör paleti sprite değil, düz dikdörtgen (istenirse exc_track.png).
- [Yayın] Xcode proje dosyası (InfoPlist.strings variant group) elle düzenlendi; Mac'te ilk açılışta Runner → Info.plist / InfoPlist.strings görünümü kontrol edilmeli.
- [Yayın] App Privacy tablosu (docs/store) Google'ın güncel AdMob veri açıklamasıyla karşılaştırılmalı; gizlilik politikasındaki yer tutucular doldurulmalı.
- [Yayın] iOS derlemesi bu ortamda hiç yapılmadı; ilk `pod install` ve `flutter build ios` Mac'te.

## Aşama 5–6 sonu (2026-12-01) — v1.1

Kullanıcı kararları: HAFRIYAT_PATRONU.md Bölüm 14–15 (sıfırlama yok, ilçe seçimi, seyrek süreli
ihaleler, doğrudan işler ve pazarlık, Game Center, firma kimliği, piyasa fiyatları).
check.sh --quick YEŞİL (277 test). Duman testleri yeni akışa uyarlandı (Başla → Önerileni seç →
Bu ilçelerde çalış; ihale testte enjekte edilir).

Piyasa ayarı (Ajan 7 uyguladı; kaynaklar kullanıcıya verildi): birim fiyat 430→330 ₺/m³ (kademe),
ilçe çarpanı 0,88–1,45, zemin (kaya ×1,9 bedel, ×0,55 hız); kamyon 7,8 Mn, tır 9,5 Mn, ekskavatör
11/16/30 Mn, loder 8,5 Mn, dozer 14 Mn; maaş/yakıt/kira saniyelik yeniden; döküm 60 ₺/m³ + 2 ₺/m³/km;
bot taban marjı %13–30 (sektör %15–25); başlangıç kasası 20 Mn; yönetici, yan iş, arsa ×2–3.

Simülasyon (20 sa, rahat oyuncu): ilk ihale 0:25 · ilk hakediş 1:09 · Kademe 2 21:30 · 5 basamak
42:24 · ilk şube ~13,7 sa · filo 58 araç, 5 eş zamanlı şantiye · en uzun durgunluk 51 dk.

- [Denge] Seyrek ihale akışıyla ikinci eş zamanlı şantiye geç (sim'de ~7,5 sa); doğrudan teklif sıklığı (offers.intervalSec) cihazda denenip ayarlanmalı.
- [Denge] Geç oyunda kasa birikiyor; v2 inşaat/müteahhitlik genişlemesi ve büyük makineler para batağı olacak.
- [Ajan 2] İhale ve teklif zamanlayıcıları (nextTenderAtMs) bellekte; uygulama yeniden açılınca ilk duyuru firstDelaySec sonra.
- [Ajan 1] prestige()/canPrestige/reputationFor ölü kod (Bölüm 14); temizlenebilir.
- [Ajan 5] Tablet (4:3) şantiye sahnesinin üstünde geniş boş gökyüzü kalıyor (Ajan 3 notu).
- [Yayın] App Store Connect'te Game Center liderlik tabloları (hafriyat.total_dug, hafriyat.reputation) ve 44 başarım (hafriyat.<id>) tanımlanmalı; Xcode'da Game Center capability görünmeli (Runner.entitlements bağlı).

## Aşama 7 sonu (2026-12-01) — uzun döngü

Bölüm 16: Merkez (dashboard), oyun takvimi, firma sınıfı H→A, ofis/garaj, konut projeleri
(arsa → hafriyat → temel → kaba → ince → satış). check.sh --quick YEŞİL (318 test). Web önizleme
güncellendi; Merkez, Projeler, Şirket ekranları 19.5:9'da göz kontrolünden geçti.

Simülasyon (20 sa, rahat oyuncu): ofis 0:05 · Kademe 2 25:50 · sınıf F ~2,8 sa · ilk konut projesi
~12,5 sa · sınıf D ~14 sa · 2 şube · en uzun durgunluk 49 dk.

- [Ajan 7] Bildirim (SnackBar) alt menüyü ve sağ paneldeki ana düğmeyi örtüyordu; tema ile yüzer ve sola daraltıldı (Ajan 0).
- [Denge] Simülasyon oyuncusu leasinge çok yükleniyor; konut projeleri geç başlıyor. Cihazda villa projesinin ne zaman alınabildiğine bakılmalı (projects.types).
- [Ajan 5] Yeni oyunda ilk kullanım sürerken açılış İhaleler'de, sonra Merkez'de (bilinçli).
- [Ajan 4] Konut proje kartlarında simgeler testte kare çıktı (font yüklenmemesi); cihazda kontrol.

## Aşama 8 sonu (2026-12-01) — gerçek harita ve mahalle keşfi

Tüm İstanbul ilçeleri OSM sınırlarıyla (39 ilçe), yakınlaşınca 33 ilçede 672 mahalle; mahalle kartı
ve hafriyat keşfi (zemin açığa çıkar, "Keşiften" doğrudan teklif). check.sh --quick YEŞİL (340 test).
Web önizleme sürüm 4.

- [Veri] Silivri, Çatalca, Şile, Büyükçekmece, Tuzla, Adalar için OSM mahalle sınırı yok; Pendik, Beylikdüzü, Sultanbeyli kısmi. Keşif bu ilçelerde istanbul.json listesine düşer.
- [Ajan 2] Üst şeritteki harita simgesinin kontrastı düşük.
- [Ajan 5] İlk kullanım 1. adım balonu, henüz ihale gelmemişken boş panoyu gösteriyor.
- [Ajan 0] Bildirim, harita gezgininde alttaki ipucu yazısını örtüyor.
- [Lisans] Harita verisi © OpenStreetMap katkıcıları (ODbL); atıf harita ekranında gösteriliyor, mağaza açıklamasına da eklenmeli.
