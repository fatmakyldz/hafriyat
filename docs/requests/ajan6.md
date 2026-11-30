# Ajan 6 istekleri (Aşama 3)

## 1. Gerçek servisleri bağla (lib/app/overrides.dart — Ajan 0)
```dart
import '../meta/services/admob_ad_service.dart';
import '../meta/services/store_purchase_service.dart';
import '../meta/services/local_notification_service.dart';
...
adServiceProvider.overrideWith(AdMobAdService.new),
purchaseServiceProvider.overrideWith(StorePurchaseService.new),
notificationServiceProvider.overrideWith(LocalNotificationService.new),
```
- `init()` çağrılarını bootstrap'e eklemeye gerek yok: `metaOverlays` içindeki görünmez
  `MetaLifecycle` kabuk açılınca sırayla bildirim → satın alım → reklam (UMP → ATT →
  MobileAds) servislerini başlatır. Testler (test/smoke) mock'larla kalmalı; gerçek servisler
  eklenti yokken de hata vermez (test/meta/services_fallback_test.dart).

## 2. `timezone` doğrudan bağımlılık (pubspec.yaml — Ajan 0)
- **Ne:** `dependencies:` altına `timezone: ^0.11.2` (zaten flutter_local_notifications'ın
  geçişli bağımlılığı, pub-cache'te var; yeni indirme yok).
- **Neden:** `zonedSchedule` `TZDateTime` ister. Göreli süre için konum veritabanı gerekmez,
  `tz.UTC` kullanılıyor. Şu an import `// ignore: depend_on_referenced_packages` ile.
  Eklenince o satır silinebilir.

## 3. Info.plist / yayın öncesi (kullanıcı)
- `GADApplicationIdentifier` → gerçek AdMob uygulama kimliği (şu an Google TEST).
- `--dart-define=ADMOB_REWARDED_ID=…`, `ADMOB_INTERSTITIAL_ID=…`, `IAP_REMOVE_ADS_ID=…`
  (lib/meta/meta_config.dart). App Store Connect'te aynı kimlikle non-consumable ürün.
- AdMob konsolunda UMP (GDPR) mesajı ve iOS ATT açıklama mesajı yayımlanmalı.

## 4. Öneri (karar Ajan 0 / denge)
- "Çarkın hazır" bildirimi sözleşme gereği yerel gece yarısında kurulur. Gece sesli bildirim
  rahatsız edebilir; istenirse `notifications.wheelNotifyHour` gibi bir anahtarla sabaha
  kaydırılabilir (şu an yok, eklenmedi).

**Ajan 0 kararı (Aşama 3 sonu):** 1 ve 2 kabul ve uygulandı (`realServices` bayrağıyla; testler
sahte servis kullanır). 3 kullanıcıya bildirildi (README).

# Ajan 6 istekleri (Aşama 4)

## 5. ATT izin metni İngilizce (ios/ — Ajan 0 / kullanıcı)
- **Ne:** `ios/Runner/en.lproj/InfoPlist.strings` (ve `tr.lproj`) ile
  `NSUserTrackingUsageDescription` yerelleştirmesi; Xcode'da Runner hedefine "Localizations:
  English, Turkish" eklenmeli. Önerilen EN metin:
  `"NSUserTrackingUsageDescription" = "Used to show you more relevant ads. The game works the same if you don't allow it.";`
- **Neden:** Info.plist'teki metin yalnızca Türkçe; İngilizce cihazda ATT penceresi Türkçe
  çıkar, App Review bunu reddedebilir (5.1.1). Aşama 4'te Info.plist yazma iznim yok.

## Bilgi: yeni balance anahtarı
- `notifications.wheelReadyHour` (10): "Çarkın hazır" ertesi gün bu yerel saatte çalar.

**Ajan 0 kararı (Aşama 4 sonu):** Madde 5 kabul ve uygulandı — `ios/Runner/{en,tr}.lproj/InfoPlist.strings`
(Xcode projesine variant group olarak eklendi), `CFBundleLocalizations` [tr, en].
