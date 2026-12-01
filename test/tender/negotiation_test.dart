// Ajan 2 — tek tur pazarlık: kabul olasılığı ve sonuçları.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/negotiation.dart';

import 'fakes.dart';

/// Hep aynı sayıyı veren Random (olasılık sınırlarını sınamak için).
class _FixedRandom implements Random {
  _FixedRandom(this.value);
  final double value;
  @override
  double nextDouble() => value;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
}

void main() {
  final balance = loadBalance();
  final o = balance.offers;
  final maxOver = o.d('counterMaxOver');

  const offer = Tender(
    id: 'o1',
    tier: 1,
    regionId: 'kadikoy',
    volumeM3: 500,
    durationSec: 90,
    estimatedValue: 200000,
    minHaul: 1,
    minDig: 1,
    invited: true,
    invitedPrice: 100000,
    clientId: 'c1',
  );
  const client = Client(
    id: 'c1',
    nameIndex: 0,
    type: ClientType.contractor,
    districtId: 'kadikoy',
    patience: 0.6,
  );

  group('kabul olasılığı', () {
    final n = Negotiation(balance);

    test('sabır × (1 − fazlalık / counterMaxOver)', () {
      expect(
        n.acceptChance(over: maxOver / 2, patience: 0.6),
        closeTo(0.3, 1e-9),
      );
      expect(n.acceptChance(over: maxOver, patience: 0.6), closeTo(0, 1e-9));
      expect(n.acceptChance(over: 0, patience: 0.1), 1);
      expect(n.acceptChance(over: maxOver * 2, patience: 1), 0);
    });

    test('müdavimlik etkisi eklenir, tavanlı, sonuç 0..1', () {
      final per = o.d('counterLoyaltyBonusPerJob');
      expect(
        n.acceptChance(over: maxOver / 2, patience: 0.6, loyalty: 2),
        closeTo(0.3 + 2 * per, 1e-9),
      );
      expect(n.loyaltyEffect(1000), o.d('counterLoyaltyBonusMax'));
      expect(n.acceptChance(over: maxOver / 10, patience: 1, loyalty: 1000), 1);
    });

    test('daha yüksek karşı teklif daha az kabul edilir', () {
      var prev = 2.0;
      for (var i = 1; i <= 10; i++) {
        final c = n.acceptChance(over: maxOver * i / 10, patience: 0.8);
        expect(c, lessThan(prev));
        prev = c;
      }
    });

    test('karşı teklif istenen bedelin en fazla counterMaxOver üstü', () {
      expect(n.maxCounter(100000), (100000 * (1 + maxOver)).round());
      expect(n.overOf(100000, 110000), closeTo(0.1, 1e-9));
    });
  });

  group('sonuçlar', () {
    test('kabul: invitedPrice güncellenir, negotiated = true', () {
      // Şans 0.3, zar 0.29 → kabul.
      final n = Negotiation(balance, random: _FixedRandom(0.29));
      final counter = (100000 * (1 + maxOver / 2)).round();
      final r = n.counter(offer: offer, counterPrice: counter, client: client);
      expect(r.accepted, isTrue);
      expect(r.tender!.invitedPrice, counter);
      expect(r.tender!.negotiated, isTrue);
      expect(r.tender!.id, offer.id);
      final board = Negotiation.apply([offer], offer.id, r);
      expect(board.single.invitedPrice, counter);
    });

    test('ret: işveren teklifini geri çeker, panodan düşer', () {
      final n = Negotiation(balance, random: _FixedRandom(0.31));
      final r = n.counter(
        offer: offer,
        counterPrice: (100000 * (1 + maxOver / 2)).round(),
        client: client,
      );
      expect(r.accepted, isFalse);
      expect(r.tender, isNull);
      final other = offer.copyWith(deadlineAtMs: 1);
      expect(Negotiation.apply([offer], offer.id, r), isEmpty);
      expect(
        Negotiation.apply(
          [offer, _withId(other, 'x')],
          offer.id,
          r,
        ).map((t) => t.id),
        ['x'],
      );
    });

    test('sınırın üstü istenirse sınıra çekilir', () {
      final n = Negotiation(balance, random: _FixedRandom(0));
      final r = n.counter(offer: offer, counterPrice: 10000000, client: client);
      // Sınırda şans 0: zar 0 bile kabul ettirmez.
      expect(r.accepted, isFalse);
    });

    test('pazarlık hakkı tek tur: ikinci deneme bir şey değiştirmez', () {
      final n = Negotiation(balance, random: _FixedRandom(0));
      final done = offer.copyWith(negotiated: true);
      final r = n.counter(offer: done, counterPrice: 120000, client: client);
      expect(r.accepted, isFalse);
      expect(r.tender, same(done));
    });

    test('olasılık istatistiksel olarak tutar (enjekte Random)', () {
      final n = Negotiation(balance, random: Random(42));
      var ok = 0;
      const runs = 4000;
      final counter = (100000 * (1 + maxOver / 2)).round();
      for (var i = 0; i < runs; i++) {
        if (n
            .counter(offer: offer, counterPrice: counter, client: client)
            .accepted) {
          ok++;
        }
      }
      expect(ok / runs, closeTo(0.3, 0.03));
    });

    test('reddet: teklif panodan çıkar', () {
      expect(Negotiation.without([offer], offer.id), isEmpty);
    });
  });
}

Tender _withId(Tender t, String id) => Tender(
  id: id,
  tier: t.tier,
  regionId: t.regionId,
  volumeM3: t.volumeM3,
  durationSec: t.durationSec,
  estimatedValue: t.estimatedValue,
  minHaul: t.minHaul,
  minDig: t.minDig,
);
