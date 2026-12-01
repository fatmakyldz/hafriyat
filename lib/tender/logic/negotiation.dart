// Ajan 2 — doğrudan iş teklifinde tek tur pazarlık (Bölüm 15.4). Saf Dart; Random enjekte.
import 'dart:math';

import '../../core/core.dart';

/// Pazarlık sonucu: kabulde güncellenmiş teklif (negotiated = true), retteyse null
/// (işveren teklifini geri çeker, panodan düşer).
class NegotiationResult {
  const NegotiationResult({required this.accepted, this.tender});

  final bool accepted;
  final Tender? tender;
}

class Negotiation {
  Negotiation(this.balance, {Random? random}) : random = random ?? Random();

  final BalanceConfig balance;
  final Random random;

  BalanceSection get _o => balance.offers;

  /// İstenen bedelin en fazla bu oranı kadar üstü istenebilir.
  double get maxOver => _o.d('counterMaxOver');

  /// Karşı teklifin üst sınırı (₺).
  int maxCounter(int askedPrice) => (askedPrice * (1 + maxOver)).round();

  /// Karşı teklifin istenen bedele göre fazlalık oranı (0..counterMaxOver).
  double overOf(int askedPrice, int counter) =>
      askedPrice <= 0 ? 0 : (counter - askedPrice) / askedPrice;

  /// Müdavimlik etkisi: iş başına counterLoyaltyBonusPerJob, en fazla …Max.
  double loyaltyEffect(int loyalty) => min(
    max(loyalty, 0) * _o.d('counterLoyaltyBonusPerJob'),
    _o.d('counterLoyaltyBonusMax'),
  );

  /// Kabul olasılığı = sabır × (1 − fazlalık / counterMaxOver) + müdavimlik etkisi,
  /// 0..1 aralığında. Fazlalık yoksa kesin kabul; sınırın üstü kesin ret.
  double acceptChance({
    required double over,
    required double patience,
    int loyalty = 0,
  }) {
    if (over <= 0) return 1;
    if (over > maxOver + 1e-9) return 0; // num-ok
    final base = patience * (1 - over / maxOver);
    return (base + loyaltyEffect(loyalty)).clamp(0.0, 1.0);
  }

  /// Karşı teklifi işverene sunar. Pazarlık hakkı kullanılmışsa ya da teklif davetli
  /// değilse değişiklik yapmaz (accepted: false, tender: aynısı).
  NegotiationResult counter({
    required Tender offer,
    required int counterPrice,
    Client? client,
  }) {
    final asked = offer.invitedPrice ?? offer.estimatedValue;
    if (!offer.invited || offer.negotiated) {
      return NegotiationResult(accepted: false, tender: offer);
    }
    final price = min(counterPrice, maxCounter(asked));
    final chance = acceptChance(
      over: overOf(asked, price),
      patience: client?.patience ?? _o.d('patienceMin'),
      loyalty: client?.loyalty ?? 0,
    );
    if (random.nextDouble() < chance) {
      return NegotiationResult(
        accepted: true,
        tender: offer.copyWith(invitedPrice: price, negotiated: true),
      );
    }
    return const NegotiationResult(accepted: false);
  }

  /// Pazarlık sonucunu panoya uygular: kabulde teklif değişir, retteyse panodan düşer.
  static List<Tender> apply(
    List<Tender> board,
    String offerId,
    NegotiationResult r,
  ) => [
    for (final t in board)
      if (t.id != offerId) t else if (r.tender != null) r.tender!,
  ];

  /// Teklifi reddet: panodan çıkar.
  static List<Tender> without(List<Tender> board, String id) => [
    for (final t in board)
      if (t.id != id) t,
  ];
}
