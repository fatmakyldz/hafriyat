# Hafriyat Patronu

Yatay ekranda oynanan hafriyat şirketi oyunu (Flutter + Flame, iOS).

- Oyun planı, verilmiş kararlar ve ajan görevleri: [HAFRIYAT_PATRONU.md](HAFRIYAT_PATRONU.md)
- Modüller arası sözleşme: [docs/CONTRACTS.md](docs/CONTRACTS.md)

## Çalıştırma (Mac)

```sh
flutter pub get
tool/check.sh                # l10n, analyze, test, gömülü metin taraması, iOS derlemesi
open ios/Runner.xcworkspace  # Xcode: Signing & Capabilities → Team seç, cihazda çalıştır
```
