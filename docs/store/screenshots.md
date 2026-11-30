# Ekran görüntüleri listesi

Uygulama yalnızca **yatay** çalışır; tüm görüntüler yatay alınır. Proje iPhone ve iPad'i
destekler (`TARGETED_DEVICE_FAMILY = 1,2`), bu yüzden iPad seti de zorunludur.

## Cihaz boyutları

| Set | Cihaz (Simulator) | Yatay piksel | Durum |
|---|---|---|---|
| iPhone 6.9" | iPhone 16 Pro Max / 17 Pro Max | 2868 × 1320 | Zorunlu (ana set; küçük iPhone'lara ölçeklenir) |
| iPhone 6.5" | iPhone 11 Pro Max / XS Max | 2688 × 1242 (ya da 2778 × 1284) | 6.9" set yüklenmezse zorunlu; ikisini de yüklemek önerilir |
| iPad 13" | iPad Pro 13" (M4) | 2752 × 2064 (ya da 2732 × 2048) | iPad desteklendiği için zorunlu |

- Her set için 3–10 görüntü; aşağıdaki sıra kullanılır (ilk 3 arama sonuçlarında görünür).
- Simulator'da: Device → Rotate Left, sonra File → Save Screen (⌘S). Durum çubuğu
  temiz olsun: `xcrun simctl status_bar booted override --time 9:41 --batteryLevel 100`.
- Hem Türkçe (tr) hem İngilizce (en-US) yerel ayarı için ayrı set alınır: Şirket → Ayarlar → Dil.
- Görüntülerde gerçek reklam, test reklamı etiketi, hata ayıklama şeridi (debug banner) ya da
  gerçek şirket/marka adı olmamalı. Release ya da profile derlemesinden alınır.
- Görüntülerin üstüne metin eklenecekse kısa ve doğru olmalı; "1 numara", "en iyi" gibi
  doğrulanamayan iddia yazılmaz.

## Çekim listesi (sırayla)

| # | Ekran | Ne görünmeli | Önerilen başlık (TR / EN, isteğe bağlı) |
|---|---|---|---|
| 1 | Canlı eksiltme | Sayaç son saniyelerde (turuncu), bot teklifleri akıyor, kâr göstergesi yeşil, büyük "%2 KIR" düğmesi | İhaleyi kap! / Win the bid! |
| 2 | Şantiye | Derin çukur, ekskavatör kova boşaltıyor, kamyon çıkıyor, sağ panelde x4–x5 kombo | Dokun, kaz! / Tap to dig! |
| 3 | Hakediş | Büyük net tutar, brüt / gider / net satırları, kasaya sayarak giren para | Hakedişini al / Get paid |
| 4 | Filo | Birkaç farklı araç (kamyon, tır, ekskavatör, loder), yükseltme seviyeleri | Filonu büyüt / Grow your fleet |
| 5 | İhale panosu | 3 ihale + davetli iş, farklı kademeler; üst şeritte kasa ve sıra | Büyük işlere uzan / Take on bigger jobs |
| 6 | Şirket / sıralama | "İstanbul'un 20 hafriyatçısı" tablosu, oyuncu üst sıralarda (bot adları uydurma) | Zirveye tırman / Climb the ranks |
| 7 | İş Gücü + yönetici kartları | Yıldızlı adaylar, Şantiye Şefi / Muhasebeci kartları | Ekibini kur / Build your crew |
| 8 | Günlük çark | Çark dönerken ya da prim sonucu ("Şirket kasasına prim eklendi") | Her gün bedava çevirme / A free spin every day |

Notlar:
- 1–3 ilk oturumda alınabilir; 4–7 için ilerlemiş bir kayıt gerekir (ör. birkaç saat oynanmış
  cihaz kaydı). Aynı kayıt iki dil için kullanılır.
- Çark görüntüsünde "kazan / para kazan" gibi gerçek parayı ima eden başlık kullanılmaz.
- Uygulama önizleme videosu (isteğe bağlı) aynı boyutlarda, 15–30 sn: eksiltme → kazı → hakediş.
