# Yayın: Mac'te derleme ve TestFlight (Ajan 0)

Bu ortamda (Linux) iOS derlemesi yapılamadı. Aşağıdaki adımlar Mac + Xcode içindir.

## 1. Kurulum (bir kez)

```sh
# Flutter 3.50 (stable), Xcode 26+, CocoaPods
flutter --version
sudo gem install cocoapods      # ya da: brew install cocoapods
git clone <repo> && cd hafriyat
git checkout claude/hafriyat-flutter-stage-0-3p2fj4
flutter pub get
cd ios && pod install && cd ..
```

## 2. Denetim

```sh
tool/check.sh            # l10n, analyze, test, gömülü metin taraması, iOS derlemesi (--no-codesign)
```

`CHECK: YEŞİL` görmeden devam etme. Sonuç `build/` altındaki denge simülasyonu
(`build/balance_sim_*.txt`) ile birlikte docs/NOTLAR.md'ye yazılır.

## 3. Xcode'da çalıştırma

1. `open ios/Runner.xcworkspace`
2. Runner → Signing & Capabilities → **Team** seç. Bundle Identifier:
   `com.hafriyatpatronu.hafriyatPatronu` (istersen değiştir; App Store Connect'tekiyle aynı olmalı).
3. **Capabilities**: In-App Purchase ekle. (Push Notifications GEREKMEZ — yalnızca yerel bildirim.)
4. Telefonu bağla, Run. İlk açılışta: UMP onay formu (AdMob konsolunda mesaj yayımlandıysa),
   ardından iOS izleme izni sorulur.

Hızlı deneme için reklamlar Google **test** birimleriyle gelir; gerçek para yok.

## 4. Yayın öncesi verilecek kimlikler

| Ne | Nerede |
|---|---|
| AdMob uygulama kimliği (iOS) | `ios/Runner/Info.plist` → `GADApplicationIdentifier` (şu an Google TEST) |
| Ödüllü reklam birimi | `--dart-define=ADMOB_REWARDED_ID=ca-app-pub-…/…` |
| Geçiş reklamı birimi | `--dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-…/…` |
| "Reklamları Kaldır" ürün kimliği | `--dart-define=IAP_REMOVE_ADS_ID=…` (varsayılan `remove_ads`); App Store Connect → In-App Purchases → **Non-Consumable**, aynı kimlik |
| UMP (GDPR) ve ATT açıklama mesajları | AdMob konsolu → Privacy & messaging |

## 5. Arşiv ve TestFlight

```sh
flutter build ipa --release \
  --dart-define=ADMOB_REWARDED_ID=... \
  --dart-define=ADMOB_INTERSTITIAL_ID=... \
  --dart-define=IAP_REMOVE_ADS_ID=remove_ads
```

`build/ios/ipa/*.ipa` → Transporter ya da Xcode Organizer ile App Store Connect'e yükle →
TestFlight → iç test grubu (kapalı test, Bölüm 10 Aşama 4).

## 6. App Store Connect

Metinler, gizlilik etiketi rehberi, gizlilik politikası taslağı ve inceleme notları:
`docs/store/`. Ekran görüntüleri yatay (6.9" ve 6.5"); liste `docs/store/screenshots.md`.

## 7. Telefonda kontrol listesi (Aşama 1 kabul + yayın)

- [ ] Açılıştan ilk ihale ekranına 2 dokunuş
- [ ] Eksiltmede kâr göstergesi rengi gerçek kârla tutarlı
- [ ] Şantiyede dokunmadan iş bitiyor, dokununca belirgin hızlanıyor
- [ ] Hakediş kasaya giriyor; uygulamayı tamamen kapatıp açınca kayıt duruyor
- [ ] Telefon çevrilince dikeye dönmüyor; çentik altında öğe yok, ana düğme hep görünür
- [ ] Türkçe / İngilizce dil değişimi (Şirket → Ayarlar)
- [ ] Ödüllü reklam (test) izlenince ödül geliyor; "Reklamları Kaldır" sandbox satın alımı ve geri yükleme
- [ ] Bildirim izni sorulup "işin bitti" bildirimi geliyor
