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
  static const celebrationIcon = 64.0;
  static const celebrationTitleText = 44.0;

  /// Son saniyelerde sayaç nabzının en büyük ek ölçeği.
  static const pulseScale = 0.25;

  /// Mega ihale kartının çerçevesi.
  static const megaBorderWidth = 2.0;

  /// Otomatik teklif şeridi.
  static const autoBidIcon = 20.0;

  static const titleText = 22.0;
  static const cardTitleText = 18.0;
  static const smallText = 13.0;
  static const valueText = 20.0;
  static const countdownText = 72.0;
  static const countdownBoxWidth = 140.0;
  static const countdownStripeWidth = 10.0;
  static const feedNameText = 15.0;
  static const feedAmountText = 20.0;
  static const gaugeLabelText = 30.0;
  static const gaugeBidText = 22.0;
  static const nextGaugeHeight = 40.0;
  static const cutButtonHeight = 72.0;
  static const cutButtonText = 30.0;
  static const resultText = 34.0;
  static const badgeRadius = 6.0;
  static const badgePadH = 8.0;
  static const badgePadV = 2.0;
  static const borderWidth = 3.0;
  static const overlayAlpha = 0.85;
}
