// Ajan 2 — ihale ekranlarının görsel ölçüleri ve süreleri (oyun dengesi değildir).

abstract final class TenderTokens {
  /// Eksiltme ekranının yenilenme aralığı.
  static const auctionTick = Duration(milliseconds: 50);

  /// Kazandın / kaybettin bildiriminin ekranda kalma süresi.
  static const resultBanner = Duration(milliseconds: 1400);

  /// Eksiltme sayfası kapanırken alttaki sekmeye düşen dokunuşların yutulduğu süre
  /// (kapanış animasyonundan biraz uzun).
  static const closeTapSwallow = Duration(milliseconds: 700);

  /// Kazanma kutlamasının giriş animasyonu.
  static const celebrationIn = Duration(milliseconds: 700);
  static const celebrationStartScale = 0.4;
  static const celebrationIcon = 48.0;
  static const celebrationTitleText = 32.0;

  /// Son saniyelerde sayaç nabzının en büyük ek ölçeği.
  static const pulseScale = 0.25;

  /// Mega ihale kartının çerçevesi.
  static const megaBorderWidth = 2.0;

  /// Otomatik teklif şeridi.
  static const autoBidIcon = 18.0;

  // Yazı ölçüleri telefon (844×390 pt) yoğunluğuna göre (Bölüm 14.5): başlık ≤ 18,
  // gövde 12–13; yalnızca eksiltme sayacı ve KIR düğmesi büyük kalır.
  static const titleText = 17.0;
  static const cardTitleText = 15.0;
  static const bodyText = 13.0;
  static const smallText = 12.0;
  static const badgeText = 11.0;
  static const valueText = 15.0;
  static const cardMoneyText = 17.0;
  static const megaMoneyText = 18.0;
  static const countdownText = 64.0;
  static const countdownBoxWidth = 112.0;
  static const countdownStripeWidth = 8.0;
  static const feedNameText = 13.0;
  static const feedAmountText = 16.0;
  static const gaugeLabelText = 18.0;
  static const gaugeBidText = 18.0;
  static const nextGaugeHeight = 32.0;
  static const cutButtonHeight = 56.0;
  static const cutButtonText = 24.0;
  static const resultText = 24.0;
  static const panelRowGap = 4.0;
  static const feedRowPadV = 4.0;
  static const badgeRadius = 6.0;
  static const badgePadH = 6.0;
  static const badgePadV = 1.0;
  static const borderWidth = 2.0;
  static const overlayAlpha = 0.85;

  /// Geri sayım yenilenmesi (kart / panel).
  static const countdownTick = Duration(seconds: 1);

  /// Kalan süre bu kadar saniyenin altındaysa sayaç uyarı rengine döner.
  static const countdownWarnSec = 30.0;

  /// Yeni teklif / ihale bildiriminin ekranda kalma süresi.
  static const noticeDuration = Duration(seconds: 4);

  static const emptyIcon = 28.0;
  static const smallIcon = 14.0;
}
