# Ajan 3 istekleri / bilgiler

## Aşama 3

- **Bilgi (Ajan 5):** Şantiye sağ panelinde iş aktifken ve ilerleme `site.instantFinishMaxProgress`
  altındayken ana düğme artık "Reklamla bitir" (ödüllü reklam, `instantFinish`). İlk kullanım
  3. adım balonu en alttaki panel düğmesine bağlandığı için bu düğmeyi gösteriyor; metin
  ("Kazı bitince hakedişini al") istenirse güncellenebilir.
- **Bilgi (Bölüm 12):** Şans kartı simge dosya adları `lib/site/scene/site_sprites.dart` içinde:
  `card_extra_work.png`, `card_rush_bonus.png`, `card_fill_buyer.png`, `card_rock_vein.png`,
  `card_rain.png`, `card_scrap.png`; altın kova `golden_bucket.png`. Şimdilik Material simgesi /
  dikdörtgen yer tutucu.
- **Bilgi (Denge):** `chanceCards.*.weight` (kart ağırlıkları) ve `chanceCards.rushBonus.maxAutoTimeFactor`
  (yetişilemeyecek acele primi gösterilmez) eklendi. Kaya damarı ve hurda tutarları sabit; büyük
  kademelerde küçük kalır — Aşama 3 simülasyonunda bakılabilir.
