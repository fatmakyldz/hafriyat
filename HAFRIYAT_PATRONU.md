# HAFRİYAT PATRONU — Oyun Planı ve Ajan Görev Dosyası

> Çalışma adı: **Hafriyat Patronu**. Bu dosya projenin tek doğruluk kaynağıdır.
> Her ajan işe başlamadan önce bu dosyanın tamamını okur, yalnızca kendi bölümündeki klasörlere yazar.

---

## 1. Tek cümlede oyun

İhaleye gir, işi kap, kaz, hakedişi al, filonu büyüt: yatay ekranda oynanan, hızlı akan bir hafriyat şirketi oyunu.

**Hedef his:** İlk 30 saniyede ilk ihale kazanılır, ilk 3 dakikada ilk yeni araç alınır. Oyuncu hiçbir zaman "ne yapacağım" diye beklemez.

**Ne değil:** Sürüş simülatörü değil. Konuşmalı / yapay zekâlı NPC yok. Borç, ceza, dert yok. Sunucu yok.

---

## 2. Verilmiş kararlar (tartışmaya kapalı)

| Konu | Karar |
|---|---|
| Platform | iOS (App Store). Derleme Mac'te Xcode ile yapılır. Android v1'de yok |
| Yön | Yatay. Uygulama yataya kilitlidir, dikey desteklenmez |
| Motor | Flutter + Flame (yalnızca şantiye sahnesi Flame, geri kalan normal Flutter ekranı) |
| Durum yönetimi | Riverpod |
| Kayıt | Yerel (Hive). Sunucu, hesap, giriş ekranı yok |
| Dil | Türkçe + İngilizce (tüm metinler ARB dosyasında, koda gömülü metin yasak) |
| Gelir | AdMob ödüllü reklam + seyrek geçiş reklamı + "Reklamları Kaldır" satın alımı |
| Rakipler | Bot. Gerçek oyuncu, sohbet, ortaklık v1'de yok |
| Görsel | Düz 2D, yandan kesit şantiye. Önce yer tutucu şekiller, sonra sprite |
| Denge | Tüm sayılar `assets/config/balance.json` içinde. Koda gömülü sayı yasak |

---

## 3. Çekirdek döngü

```
İHALE SEÇ → TEKLİF VER (20 sn canlı eksiltme) → ARAÇ ATA
   → ŞANTİYE (kazı görünür, istersen dokunup hızlandır)
   → HAKEDİŞ → ARAÇ / ELEMAN AL → daha büyük ihale
```

Bir tur, oyunun başında 45–90 saniye sürer.

### 3.1 İhale
- Ekranda her zaman 3 ihale + 1 **davetli iş** bulunur. Davetli iş ihalesiz alınır, kârı düşüktür. Amaç: oyuncu ihale kaybetse bile akış durmaz.
- Her ihale kartı: iş türü, metreküp, süre, tahmini bedel, gereken asgari filo.
- **Canlı eksiltme (heyecanın merkezi):**
  - 20 saniyelik sayaç. 2–4 bot firma teklif kırar.
  - Oyuncunun tek düğmesi var: **"%2 KIR"**. Her basışta teklif düşer.
  - Ekranda canlı **kâr göstergesi**: yeşil (kârlı), sarı (başa baş), kırmızı (zarar). Oyuncu hesap yapmaz, renge bakar.
  - Son 5 saniyede gelen her teklif sayacı 3 saniye uzatır (en fazla 3 kez).
  - En düşük teklif kazanır. Zarar eden teklifle kazanmak mümkündür, oyun engellemez.
- Bot kişilikleri (`balance.json`): *Temkinli* (erken bırakır), *İnatçı* (düşük marja kadar iner), *Blöfçü* (başta sert kırar, sonra durur).

### 3.2 Şantiye
- Yandan kesit: üstte zemin, altta toprak katmanı. Kazıldıkça çukur derinleşir.
- Ekskavatör kovayı doldurur, kamyona boşaltır. Dolan kamyon ekrandan çıkar, boş kamyon girer.
- Üstte ilerleme çubuğu (kazılan m³ / toplam m³) ve süre sayacı.
- **Dokun-kaz:** Ekrana her dokunuş bir kova kazar. Ritimli dokunuş **kombo** doldurur (x1 → x5). Kombo 2 saniye dokunulmazsa söner.
- **Altın kova:** Rastgele bir kova altın renkte gelir, dokunulursa küçük nakit bonus.
- Dokunmak zorunlu değil. Dokunmazsan iş araçların hızıyla ilerler.
- **Süre:** Erken bitirirsen prim (+%10 ile +%25). Geç bitirirsen yalnızca %10 kesinti. İş asla iptal olmaz.
- Aynı anda yürütülebilen şantiye sayısı şirket seviyesiyle artar (1 → 5).

### 3.3 Şans kartları
İş sırasında en fazla 1 kart, %35 ihtimalle. Tek dokunuşla iki seçenek. **Hepsi fırsat tadında, hiçbiri oyuncuyu cezalandırmaz.**

| Kart | Seçenek A | Seçenek B |
|---|---|---|
| Ek iş | Yan parseli de kaz: +%40 m³, aynı birim fiyat | Geç |
| Acele primi | 60 sn içinde bitir: hakediş 2 katı | Geç |
| Dolgu alıcısı | Toprağı dolgu isteyene sat: ek nakit | Geç |
| Kaya damarı | Kırıcı kirala (ücretli), kayayı sat: net kâr | Geç |
| Yağmur | Reklam izle, branda çek: etkilenme | 30 sn boyunca %20 yavaş |
| Hurda çıktı | Topla: küçük nakit | — |

### 3.4 Hakediş
- İş bitince büyük, tatmin edici bir ödeme ekranı: brüt, yakıt + maaş gideri, **net**.
- "Reklam izle, 2 katını al" düğmesi.
- Giderler otomatik düşülür. Ayrı maaş günü, fatura, borç ekranı yok.

---

## 4. Büyüme

### 4.1 Filo
| Araç | Rolü |
|---|---|
| Damperli kamyon | Taşıma kapasitesi |
| Tır (damperli dorse) | Büyük taşıma, büyük işlerde şart |
| Ekskavatör (20t / 30t / 50t) | Kazma hızı |
| Loder | Yükleme hızı, kamyon bekleme süresini kısaltır |
| Dozer | Büyük sahalarda toplam hıza çarpan |

- Her aracın 5 yükseltme seviyesi var (kapasite ya da hız).
- **Leasing:** %30 peşinatla al, kalanı sonraki hakedişlerden otomatik %10 kesilerek ödenir. Faiz, gecikme, haciz yok.

### 4.2 Eleman
- **Şoför / Operatör:** Araç, başında eleman olmadan çalışmaz. İş Gücü ekranında her gün 3 aday çıkar, 1–3 yıldızlı (yıldız = hız). Tek dokunuşla işe alınır, boş araca otomatik atanır.
- **Yönetici kartları** (her biri 5 seviye):
  - **Şantiye Şefi:** Saha, dokunmadan da tam hızda çalışır. Çevrimdışı kazancı açar.
  - **Muhasebeci:** Hakediş kendiliğinden kasaya girer, giderler %5–%15 düşer.
  - **İhale Uzmanı:** Oyuncunun belirlediği asgari kâr marjıyla ihalelere otomatik girer.
  - **Lojistik Şefi:** Kamyon tur süresi kısalır.

### 4.3 Yan işler (orta oyun)
- **Döküm sahası:** Satın alınır, her iş için döküm gideri sıfırlanır, başka firmalardan pasif gelir getirir.
- **Taş ocağı:** Pasif mıcır / kum geliri.

### 4.4 İş kademeleri ve bölgeler
| Kademe | İş | Metreküp |
|---|---|---|
| 1 | Villa temeli | 500 |
| 2 | Apartman temeli | 3.000 |
| 3 | Site | 15.000 |
| 4 | AVM / plaza | 60.000 |
| 5 | Metro istasyonu | 250.000 |
| Mega | Havalimanı, kanal, tünel | 2.000.000+ |

Bölgeler İstanbul ilçeleri olarak açılır (ör. Kartal → Pendik → Maltepe → Kadıköy → Şişli). Her bölge birim fiyatı yükseltir. Kilit, sıralamadaki yere bağlıdır.

### 4.5 Sıralama
- "İstanbul'un 20 hafriyatçısı" tablosu. 19 bot firma + oyuncu. **Bot firma adları uydurmadır, gerçek şirket adı kullanılmaz.**
- Sıra toplam kazılan metreküple belirlenir. Botlar zamanla büyür, oyuncu onları geçtikçe yeni bölge ve mega ihale açılır.

### 4.6 İnşaat (son oyun, kesilebilir)
- Sıralamada ilk 5'e girince "Müteahhitlik Belgesi" açılır.
- Basit hâli: arsa al → temeli kendi filonla kaz → kaba inşaat sayacı → sat.
- **v1 takvimi sıkışırsa ilk kesilecek özellik budur.**

---

## 5. Bağlılık ve gelir

- **Çevrimdışı kazanç:** Şantiye Şefi varsa oyun kapalıyken işler ilerler, en fazla 4 saat. Dönüşte "Sen yokken" özeti ve "reklam izle, 2 katı" düğmesi.
- **Günlük çark:** Günde 1 bedava çevirme, reklamla 2 ek çevirme.
- **Günlük 3 görev:** ör. "2 ihale kazan", "5.000 m³ kaz", "x5 komboya ulaş".
- **Ödüllü reklam noktaları:** hakediş 2x, işi anında bitir, çevrimdışı 2x, ek çark, yağmur brandası.
- **Geçiş reklamı:** Her 3 tamamlanan işte en fazla 1. İlk 10 dakikada hiç gösterilmez. İhale ve şantiye sırasında asla gösterilmez.
- **Satın alım (v1):** Yalnızca "Reklamları Kaldır" (geçiş reklamlarını kaldırır, ödüllü reklamlar isteğe bağlı kalır).

---

## 6. Arayüz ve renkler

Tema: iş makinesi sarısı, asfalt siyahı, toprak.

| Kullanım | Renk | Kod |
|---|---|---|
| Ana vurgu (düğmeler, başlıklar) | İş makinesi sarısı | `#FFC20E` |
| Basılı / koyu vurgu | Koyu sarı | `#E0A800` |
| Zemin | Asfalt | `#1E1F22` |
| Kart zemini | Antrasit | `#2B2D31` |
| Çizgi / pasif | Çelik gri | `#8A8F98` |
| Toprak (üst katman) | Açık toprak | `#A9744F` |
| Toprak (alt katman) | Koyu toprak | `#6B4226` |
| Uyarı / sayaç son saniyeler | İkaz turuncusu | `#FF6A00` |
| Kâr / para | Yeşil | `#3DBE5A` |
| Zarar | Kırmızı | `#E5483F` |
| Ana metin | Kırık beyaz | `#F4F1EA` |

- **İmza öğe:** Sarı-siyah çapraz ikaz şeridi. Yalnızca ekran başlıklarının altında ve ihale sayacında kullanılır, her yere serpilmez.
- **Yazı:** Başlık ve rakamlar için Barlow Condensed (kalın), gövde için Inter.
- **Düğme:** Kalın, köşeleri 12 px, altında 4 px koyu gölge (basınca çöker). Asgari dokunma alanı 48 px.
- **Para:** Kısaltmalı gösterilir (1,2 Mn ₺, 3,4 Mr ₺). Kasaya para girerken rakam sayarak artar.
- Açık tema yok. Tek tema.

### 6.1 Yatay yerleşim

Her ekran aynı üç bölgeye oturur:

```
┌───────────────────────────────────────┬──────────────┐
│  ÜST ŞERİT: kasa · seviye · sıra      │              │
├───────────────────────────────────────┤   SAĞ PANEL  │
│                                       │  (ayrıntı ve │
│            ANA ALAN                   │   eylem      │
│    (şantiye sahnesi ya da liste)      │   düğmeleri) │
│                                       │              │
├───────────────────────────────────────┴──────────────┤
│   🏷 İhaleler  ⛏ Şantiyeler  🚛 Filo  👷 İş Gücü  🏢 Şirket   │
└──────────────────────────────────────────────────────┘
```

- **Alt simge menüsü (5 sekme, yan yana):** İhaleler · Şantiyeler · Filo · İş Gücü · Şirket. Ekranın en altında, tam genişlikte, ortalanmış. Yükseklik 56 px: büyük simge, altında küçük etiket. Seçili sekme sarı, diğerleri çelik gri. Bildirim varsa simgenin köşesinde turuncu nokta.
- Yatay ekranda yükseklik kıymetli olduğu için üst şerit ince tutulur (36 px) ve alt menü 56 px'i geçmez.
- İhale eksiltmesi ve hakediş ekranı tam ekrandır, bu ikisinde alt menü gizlenir.
- **Ana alan:** Ekranın yaklaşık %65'i. Şantiyede Flame sahnesi burada, geniş kesit olarak görünür: solda kazı, sağda kamyonların çıktığı yol.
- **Sağ panel:** Ekranın yaklaşık %35'i. Seçili ihalenin / aracın / elemanın ayrıntısı ve ana eylem düğmesi burada durur. Ana eylem düğmesi her zaman sağ altta, sağ başparmağın altındadır.
- **Şantiyede:** Dokun-kaz alanı ana alanın tamamıdır. Kombo sayacı ve süre sağ panelde. Birden çok şantiye varsa ana alanın üstünde sekme olarak geçilir.
- **İhale eksiltmesinde:** Ana alanda teklif akışı ve sayaç, sağ panelde kâr göstergesi ve büyük "%2 KIR" düğmesi.
- Çentik ve yuvarlak köşeler için güvenli alan (safe area) her iki yanda uygulanır.
- Hedef oran 19.5:9 – 16:9. Tablette sağ panel genişler, ana alan sabit oranda kalır.

---

## 7. Denge hedefleri

Sayıları ajanlar uydurmaz, `balance.json` içinde durur. Denetçi ajan bir simülasyon betiğiyle şu hedefleri doğrular:

| An | Hedef |
|---|---|
| 0:30 | İlk ihale kazanıldı |
| 1:30 | İlk hakediş alındı |
| 3:00 | İlk yeni araç ya da yükseltme |
| 10:00 | İkinci şantiye açıldı, Kademe 2 iş alındı |
| 30:00 | İlk yönetici kartı, sıralamada en az 5 basamak |
| 1. gün sonu | Kademe 3, ikinci bölge |
| 1. hafta | Kademe 5 görünür, mega ihale ufukta |

Başlangıç: 5.000.000 ₺ kasa, 1 damperli kamyon, 1 kiralık 20t ekskavatör, 1 şoför, 1 operatör.

---

## 8. Teknik yapı

```
lib/
  core/        modeller, GameState, ekonomi motoru, kayıt, zaman        (Ajan 1)
  tender/      ihale üretimi, canlı eksiltme, botlar                    (Ajan 2)
  site/        Flame şantiye sahnesi, dokun-kaz, kombo, şans kartları   (Ajan 3)
  fleet/       filo, eleman, yönetici kartları, yan işler               (Ajan 4)
  ui/          tema, yatay kabuk, ortak bileşenler, açılış, ilk kullanım (Ajan 5)
  meta/        reklam, satın alım, çark, günlük görev, çevrimdışı özet  (Ajan 6)
assets/
  config/balance.json
  l10n/app_tr.arb, app_en.arb
  sprites/
test/                                                                   (Ajan 7)
docs/CONTRACTS.md                                                       (Ajan 0)
```

**Kurallar**
1. Her ajan yalnızca kendi klasörüne yazar. Başka klasörde değişiklik gerekiyorsa `docs/CONTRACTS.md` içine istek yazar, Ajan 0 karar verir.
2. Modüller birbirine yalnızca `core` içindeki arayüzler üzerinden erişir.
3. Koda gömülü sayı ve metin yasak.
4. Birim testi yalnızca para hesabı yapılan yerlerde zorunludur: ekonomi motoru, hakediş, leasing kesintisi, ihale kâr hesabı, çevrimdışı kazanç. Arayüz ve sahne için test yazılmaz.
5. Reklam ve satın alım bir arayüzün arkasındadır (`AdService`, `PurchaseService`). Geliştirme sırasında sahte (mock) uygulama kullanılır.
6. Görsel beklenmez: her sprite için renkli dikdörtgen yer tutucuyla çalışılır. Dosya adları sabittir, sonradan görsel aynı adla bırakılır.

---

## 9. Ajanlar

### Ajan 0 — Mimar (ilk ve tek başına çalışır)
- Flutter projesini kurar, paketleri ekler, klasör yapısını açar.
- `core` içindeki veri modellerini ve arayüzleri yazar: `Vehicle`, `Staff`, `ManagerCard`, `Tender`, `Job`, `Company`, `GameState`, `Economy`, `AdService`, `PurchaseService`.
- `balance.json` şemasını ve ilk değerleri yazar.
- `docs/CONTRACTS.md` dosyasını yazar: her arayüzün imzası ve hangi ajanın neyi çağıracağı.
- `tool/check.sh` betiğini yazar: derleme, testler, gömülü metin / sayı taraması tek komutta.
- Çıktı: derlenen boş uygulama + sözleşme dosyası. **Diğer ajanlar bu bitmeden başlamaz.**

### Ajan 1 — Çekirdek ve Ekonomi
- Oyun saati (tick), gelir-gider hesabı, hakediş, leasing kesintisi.
- Kayıt / yükleme (Hive), çevrimdışı geçen sürenin hesaplanması (4 saat tavan).
- Şirket seviyesi, sıralama tablosu ve bot firmaların büyümesi.

### Ajan 2 — İhale
- İhale ve davetli iş üretimi (kademe, bölge, filo şartı).
- Canlı eksiltme ekranı: sayaç, "%2 KIR" düğmesi, kâr göstergesi, süre uzatma.
- Üç bot kişiliği. İhale Uzmanı kartı için otomatik teklif.

### Ajan 3 — Şantiye
- Flame sahnesi: kesit zemin, derinleşen çukur, ekskavatör ve kamyon döngüsü.
- Dokun-kaz, kombo sayacı, altın kova.
- Süre sayacı, erken / geç bitirme, şans kartları.
- Hakediş ekranı.

### Ajan 4 — Filo ve İş Gücü
- Filo ekranı: satın alma, leasing, yükseltme.
- İş Gücü ekranı: günlük adaylar, işe alma, otomatik atama.
- Yönetici kartları ve etkileri. Döküm sahası, taş ocağı.
- (Son aşama, kesilebilir) İnşaat modülü.

### Ajan 5 — Arayüz Kabuğu
- Tema (Bölüm 6) ve yatay kabuk (Bölüm 6.1): üst şerit, ana alan, sağ panel, alt simge menüsü. Diğer ajanlar ekranlarını bu kabuğun içine yerleştirir.
- Uygulamayı yataya kilitler (iOS Info.plist + SystemChrome).
- Ortak bileşenler: düğme, kart, para sayacı, ikaz şeridi.
- Açılış ekranı, Şirket sekmesi (kasa, seviye, sıralama, ayarlar, dil).
- İlk kullanım: 4 adımlı, atlanabilir, elle tutan yönlendirme (ilk ihale → ilk kazı → ilk hakediş → ilk satın alma).
- Ses ve titreşim: kazma, para, ihale kazanma, sayaç tik sesi.

### Ajan 6 — Gelir ve Bağlılık
- AdMob ödüllü ve geçiş reklamı (Bölüm 5 kurallarıyla), "Reklamları Kaldır" satın alımı.
- Günlük çark, günlük görevler, "Sen yokken" özeti.
- Yerel bildirim: yalnızca "işin bitti" ve "çarkın hazır", günde en fazla 2.

### Ajan 7 — Denetçi (hafif, yalnızca aşama sonunda)
**Ne zaman çalışır:** Her aşamanın sonunda **bir kez**. Ajanlar çalışırken araya girmez, tek tek değişiklikleri incelemez, kod üslubuna karışmaz.

**Tek geçiş, iki liste:**
- **Durduranlar (aşamayı kapatmaz):** yalnızca şu dördü
  1. Uygulama derlenmiyor ya da açılışta çöküyor
  2. Aşamanın çekirdek akışı baştan sona oynanamıyor
  3. Kayıt bozuluyor (kapat-aç sonrası ilerleme kayboluyor)
  4. Bölüm 11'deki kapsam dışı bir özellik eklenmiş
- **Notlar (aşamayı durdurmaz):** geri kalan her şey. `docs/NOTLAR.md` dosyasına tek satırlık maddeler olarak yazılır, ilgili ajan bir sonraki aşamada fırsat buldukça ele alır.

**Kurallar**
- Denetim tek tur. Durduran madde çıkarsa yalnızca o madde düzeltilir ve yalnızca o madde yeniden bakılır, baştan denetim yapılmaz.
- Rapor en fazla 15 satır. Uzun inceleme yazısı yok.
- Derleme, test ve gömülü metin / sayı taraması ajan işi değildir: `tool/check.sh` betiği yapar, sonucu Denetçi yalnızca okur.
- Denge simülasyonu yalnızca Aşama 2 ve Aşama 3 sonunda çalıştırılır. Sapma varsa `balance.json` için değer önerir, kod değişikliği istemez.
- Emin olmadığı konuda durdurmaz, not düşer.

---

## 10. Aşamalar

Aşama içindeki ajanlar **paralel** çalışır ve birbirini beklemez. Denetçi yalnızca aşama sonunda tek geçiş yapar; durduran madde yoksa bir sonraki aşama hemen başlar.

| Aşama | Kim | Sonunda ne oynanır |
|---|---|---|
| 0. İskelet | Ajan 0 | Boş uygulama açılır, sözleşmeler hazır |
| 1. Çekirdek döngü | 1, 2, 3, 5 | İhale kazan → kaz → hakediş al. Tek araçla baştan sona oynanır |
| 2. Büyüme | 1, 4, 5 | Araç al, eleman al, yükselt, ikinci şantiye, kademe 2–3 |
| 3. Heyecan ve gelir | 2, 3, 6 | Şans kartları, kombo, sıralama, çark, görevler, reklamlar, çevrimdışı kazanç |
| 4. Yayın | 5, 6, 7 (+4 inşaat) | Sprite'lar, ses, İngilizce, mağaza sayfası, kapalı test |

**Aşama 1 kabul listesi**
- [ ] Uygulama açılışından ilk ihale ekranına 2 dokunuşta varılıyor
- [ ] Eksiltmede kâr göstergesi rengi gerçek kârla tutarlı
- [ ] Şantiyede dokunmadan iş bitiyor, dokununca belirgin hızlanıyor
- [ ] Hakediş kasaya giriyor, uygulama kapatılıp açılınca kayıt duruyor
- [ ] Hiçbir ekranda koda gömülü metin yok
- [ ] Uygulama yataya kilitli, telefon çevrilince dikeye dönmüyor
- [ ] 16:9 ve 19.5:9 ekranlarda hiçbir öğe çentiğin altında kalmıyor, sağ paneldeki ana düğme hep görünür

**En kısa yol:** Aşama 1 bitince oyun gerçek cihazda oynanır ve eğlenceli mi diye bakılır. Eğlenceli değilse Aşama 2'ye geçilmez, ihale ve dokun-kaz hissi düzeltilir.

---

## 11. Kapsam dışı (v1'de yapılmayacak)

Gerçek oyunculu ihale · sohbet · ortaklık · hesap ve bulut kaydı · 3D · sürüş · konuşan NPC · kredi ve borç · arıza ve ceza · birden çok şehir · para paketi satışı · Android.

Bunlardan biri "hızlıca ekleyelim" diye gelirse ajan eklemez; eklenmişse Denetçi aşama sonunda çıkarttırır.

---

## 12. Gereken görseller (sonradan, aynı dosya adıyla bırakılır)

Yandan görünüş, düz renkli, kalın konturlu, şeffaf zeminli PNG.

- Araçlar: `truck.png`, `tir.png`, `excavator_20.png`, `excavator_30.png`, `excavator_50.png`, `loader.png`, `dozer.png`
- Ekskavatör parçaları (animasyon için): `exc_body.png`, `exc_boom.png`, `exc_arm.png`, `exc_bucket.png`
- Sahne: `sky.png`, `ground_top.png`, `soil_tile.png`, `rock_tile.png`, 5 bölge için geniş (yatay, yan yana döşenebilir) arka plan silüeti
- Arayüz: uygulama simgesi, 4 yönetici portresi, 6 şans kartı simgesi, 5 sekme simgesi, altın kova, para simgesi

---

## 13. Claude Code'a ilk komut

```
HAFRIYAT_PATRONU.md dosyasını baştan sona oku. Sen Ajan 0'sın (Mimar).
Bölüm 8'deki yapıyı kur, Bölüm 9'daki Ajan 0 görevlerini tamamla.
Bitince docs/CONTRACTS.md dosyasını göster ve dur.
Sonra Aşama 1 için Ajan 1, 2, 3 ve 5'i ayrı alt ajanlar olarak paralel başlat;
her birine bu dosyadaki kendi bölümünü ve CONTRACTS.md'yi ver.
Ajanlar çalışırken araya girip inceleme yapma.
Aşama sonunda tool/check.sh çalıştır, sonra Ajan 7 olarak tek geçişte denetle:
yalnızca dört durduran maddeye bak, gerisini docs/NOTLAR.md'ye yaz ve devam et.
Bölüm 11'deki hiçbir şeyi ekleme.
```

---

## 14. v1.1 kararları (kullanıcı, 2026-12-01) — Aşama 5

Kullanıcı Aşama 4 sonrası web önizlemesini telefonda denedi. Aşağıdakiler onun kararıdır ve
önceki bölümlerle çelişirse bu bölüm geçerlidir.

1. **Game Center** (iOS): açılışta sessiz giriş denenir, zorunlu değildir, ayrı giriş ekranı yoktur.
   Liderlik tabloları (toplam kazılan m³, itibar) ve başarımlar Game Center'a gönderilir. Bulut
   kaydı ve kendi sunucumuz yine yok (Bölüm 11 bu yönüyle geçerli).
2. **Firma kimliği:** oyuncu firma adını yazar ve hazır logolardan birini seçer (en az 16 logo,
   renk seçeneğiyle). İlk hakedişten sonra bir kez nazikçe sorulur (açılıştan ilk ihaleye 2 dokunuş
   kuralı bozulmaz), Şirket sekmesinden her zaman değiştirilir. Üst şeritte, sıralamada ve
   kutlamalarda görünür.
3. **Aday kuralı:** "her gün 3 aday" kaldırıldı. Her `staff.candidateRefreshMin` dakikada yeni
   adaylar gelir; aday sayısı şirket seviyesiyle artar; ödüllü reklamla anında yenilenebilir.
   Adaylar sekme açılmasa da motor tarafından üretilir.
4. **Uzun soluk (3 saatte sıkılmamak):**
   - **Sıfırlama YOK** (kullanıcı kararı, 2026-12-01: "holdinge devredip sıfırdan başlamak saçma").
     Holding devri / prestij kaldırıldı.
   - **İtibar:** biten her işten kazanılır (zamanında / erken bitirme, semt, iş büyüklüğü). İtibar
     kalıcı **Holding yatırımlarına** harcanır (kazı hızı, taşıma hızı, ihale avantajı, çevrimdışı
     tavanı, pasif gelir, yönetici indirimi, altın kova şansı; her biri 5 seviye) ve yeni semtte
     şube açmaya gerekir. Kendini geliştirme duygusu buradan gelir; hiçbir şey kaybolmaz.
   - **Başarımlar:** 30+ başarım, her biri küçük ödüllü; Game Center'la eşleşir.
   - **Sonraki hedef şeridi:** oyuncu her an bir sonraki somut hedefi görür.
5. **Görsel:** yazılar telefonda daha küçük ve yoğun; kazı sahnesi zenginleşir (toprak katmanları,
   kaya, kök, boru, iskele, komşu bina, şantiye çiti, işçiler, toz, kamyon kuyruğu).
6. **Piyasa uyumu:** birim fiyatlar, araç fiyatları, kira, maaş, yakıt, döküm bedeli ve ihale kâr
   marjları 2026 İstanbul piyasasına göre (oyun zamanı sıkıştırılmıştır; oranlar korunur).
   Başlangıç kasası bu fiyatlarla oynanabilir tempo için yeniden ayarlanır (Bölüm 7 tempo hedefleri
   korunur).
7. **Web önizleme:** "yan çevir" engeli yok; oyun her zaman yatay çizilir.
8. **İnşaat (müteahhitlik)** v2'de genişletilecek; şu anki basit hâli kalır.

## 15. Semtler, ihale akışı ve doğrudan işler (kullanıcı, 2026-12-01) — Aşama 6

Kullanıcı: "sürekli açık ihale olmasın, ihalesiz de iş bağlayabilsin, kısır döngü olmasın."

0. **Öncelik:** Kullanıcı: "başlangıç kurallarına illa uymak için isteklerimi bozma." Bölüm 14–15
   ile çelişen eski kurallar geçersizdir; özellikle: açılıştan ilk ihaleye 2 dokunuş (Aşama 1
   kabulü), panoda her zaman 3 ihale + 1 davetli iş (Bölüm 3.1), "akış durmaz" için panoda her zaman
   alınabilir ihale bulunması (Aşama 2 düzeltmesi), bölge kilidinin sıralamaya bağlı olması.
1. **Semt seçimi:** Oyun başında oyuncu İstanbul'da çalışmak istediği **3 ilçeyi** seçer.
   İşler yalnızca bu ilçelerden gelir. Yeni ilçeye **şube açarak** genişler (kasa + İtibar).
   Bölge kilidinin sıralamaya bağlı olması (Bölüm 4.4) kaldırıldı.
2. **Gerçek adres:** Her iş gerçek bir ilçe ve mahallede geçer; parsel bilgisi tapu biçimindedir
   (ör. "Kadıköy · Caddebostan Mah. · Ada 482 Parsel 7"). Projeler ve işverenler uydurmadır.
   İlçe fiyat çarpanı, zemin (yumuşak / killi / kayalı), döküm sahası uzaklığı gerçeğe yakın.
3. **İhale akışı:** İhaleler **seyrek** gelir, sürekli açık durmaz. Zamanla duyurulur (seçili ilçelerde, şirket
   büyüdükçe daha sık ve büyük), her birinin **son teklif zamanı** vardır, süresi dolunca kapanır.
   Panonun boş kaldığı anlar olabilir; o anlarda doğrudan işler ve şantiyeler oyuncuyu meşgul eder.
4. **Doğrudan işler (ihalesiz):** Özel müteahhitler ve bireysel işverenler telefonla teklif getirir
   (bildirim gibi). Oyuncu kabul eder, reddeder ya da **pazarlık** eder (tek tur karşı teklif;
   işverenin sabrına göre kabul/ret). İşi iyi bitirilen işveren **müdavim** olur, tekrar ve daha iyi
   fiyatla gelir. Davetli iş (Bölüm 3.1) bunun parçası olur.
5. **Zemin ve iş çeşitliliği:** kayalı zeminde kırıcı gerekir (yavaş, pahalı, yüksek bedel);
   derin kazıda iksa; merkezde dar sokak (tır giremez). Bu çeşitlilik ihale kararını anlamlı kılar.

## 16. Uzun döngü: hafriyatçıdan müteahhide (kullanıcı, 2026-12-01) — Aşama 7

Kullanıcı: "Müteahhit simülatörüne en yakın tarzda, döngüsü uzun bir oyun; ana ekran dashboard
gibi olsun, yaptığı işler, toplam paralar görünsün; öylesine bir şey istemiyorum, kararlarını ver."
Tür aynı, kopya değil: başka bir oyunun adı, görselleri, bölümleri ya da arayüzü alınmaz.
Kararlar (Ajan 0):

1. **Merkez (dashboard) — ilk sekme, açılışta gelinen yer.** Şirketin anlık durumu:
   kasa, bu ay ciro / gider / net kâr, toplam ciro, tamamlanan iş, toplam kazılan m³, aktif şantiye
   ve kapasite, filo kullanımı, İtibar, firma sınıfı ve bir sonraki sınıfa ilerleme, sıralama;
   son 30 günün gelir–gider grafiği; aktif şantiyeler (ilerleme), bekleyen ihale/teklif özeti,
   uyarılar (elemansız araç, biten iş, kapasite dolu), son işler tablosu (adres, işveren, bedel,
   net kâr, süre). Her kart ilgili sekmeye götürür.
2. **Oyun takvimi:** 1 oyun günü = `clock.daySec` gerçek saniye (60). Ay = 30 gün. Raporlar ve
   grafikler oyun gününe göre tutulur. (Takvim yeni gider ya da ceza getirmez.)
3. **Firma sınıfı H → A** (8 sınıf; müteahhitlik yetki belgesi grupları gibi). Şirket seviyesi artık
   sınıftır. Sınıf atlamak için üç şart birlikte: iş deneyimi (toplam m³), toplam ciro, İtibar.
   Büyük kademeler sınıfla açılır (Kademe 4 → D, Kademe 5 → C, mega → A).
4. **Merkez ofis ve garaj** (her biri 6 seviye, para batağı ve görünür büyüme): ofis aynı anda
   yürütülebilen şantiye sayısını ve eleman sınırını, garaj araç sınırını belirler. Şantiye
   kapasitesi artık ofisten gelir (sınıftan değil).
5. **Müteahhitlik (konut projeleri)** — uzun döngünün omurgası, "Projeler" sekmesi: seçili
   ilçelerden arsa al → **hafriyat** (kendi filonla, şantiye olarak) → **temel** → **kaba inşaat**
   → **ince işler** (her aşamanın bedeli başlatırken ödenir, süre işler) → **satış**: daireler
   ilçe fiyatına ve talebe göre zamanla satılır, hasılat kasaya girer. Yapı türleri: villa,
   apartman, site, rezidans (sınıfla açılır). Bölüm 4.6'daki basit hâlin yerini alır.
6. Sekmeler: **Merkez · İhaleler · Şantiyeler · Projeler · Filo · İş Gücü · Şirket**.
7. Borç, ceza, arıza yine yok (Bölüm 11). Leasing faizsiz kalır.
