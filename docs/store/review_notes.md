# App Review notları

> App Store Connect → Sürüm → "App Review Information" → Notes alanına aşağıdaki İngilizce
> metin yapıştırılır (inceleme ekibi İngilizce okur). "Sign-in required" kutusu **işaretlenmez**.
> Köşeli parantezli yerler yayın öncesi doldurulur.

## Notes (paste into App Store Connect)

```
Thank you for reviewing Hafriyat Patronu.

SIGN-IN
No account or sign-in. The game starts immediately; progress is saved only on the device. There is no server.

ORIENTATION
Landscape only, on iPhone and iPad.

IN-APP PURCHASE
One non-consumable product: "Remove Ads" ([PRODUCT ID]).
- Where: tap the shop (storefront) icon in the top bar → "Remove Ads" → "Buy".
- Effect: interstitial ads are removed permanently. Rewarded ads remain optional (the player chooses to watch them for in-game bonuses).
- "Restore purchases" is on the same Shop screen.
No currency packs, subscriptions or other purchases.

ADS AND PRIVACY
Google AdMob (rewarded + interstitial). On launch the Google UMP consent form appears where required (EEA/UK), then the App Tracking Transparency prompt. Declining does not limit the game. Interstitials are never shown during bidding or on a dig site, at most once every 3 completed jobs, and not in the first 10 minutes of play. "Privacy options" in the Shop reopens the consent form where required.

DAILY WHEEL
The daily wheel (top bar) gives 1 free spin per day plus 2 optional spins after a rewarded ad. It only awards in-game cash that cannot be bought, sold or cashed out. No real money is involved.

NOTIFICATIONS
Local notifications only ("Job done", "Your wheel is ready"), at most 2 per day. Permission is requested after the first job is completed, not at launch.

HOW TO SEE THE MAIN FEATURES QUICKLY (about 3 minutes)
1. Tenders tab → pick a tender (or the invited job, which needs no bidding).
2. In the 20-second live bid, tap "CUT 2%" a few times; the meter shows green / yellow / red profit. Lowest bid wins.
3. Assign the truck and excavator; on the dig site, tap the screen repeatedly to dig faster (combo up to x5). Tapping is optional.
4. When the job finishes, the payment screen appears ("Watch an ad, get 2x" is optional).
5. Fleet tab → buy or lease a vehicle; Workforce tab → hire a driver/operator.
6. Top bar icons: daily wheel, daily missions, shop.
Company tab → Settings: language (English / Turkish) and "Reset game" to start over.

Rival companies in the game are fictional bots; there are no real players or chat.

Contact: [İLETİŞİM E-POSTASI]
```

## İç kontrol listesi (gönderimden önce)

- [ ] "Reklamları Kaldır" ürünü App Store Connect'te "Ready to Submit" ve bu sürüme eklendi;
      ürün kimliği `IAP_REMOVE_ADS_ID` ile aynı.
- [ ] Sandbox hesabıyla satın al + geri yükle denendi.
- [ ] Gerçek AdMob kimlikleri `--dart-define` ile verildi; Info.plist'te gerçek `GADApplicationIdentifier`.
- [ ] AdMob'da UMP (GDPR) mesajı ve ATT açıklama mesajı yayımlandı.
- [ ] ATT açıklama metni İngilizce cihazda da İngilizce görünüyor (InfoPlist.strings; bkz.
      docs/requests/ajan6.md).
- [ ] Gizlilik politikası URL'si ve destek URL'si girildi.
- [ ] App Privacy formu `app_store_*.md` tablosuna göre dolduruldu, Google'ın güncel listesiyle karşılaştırıldı.
