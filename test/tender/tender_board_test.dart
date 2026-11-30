import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/tender_board.dart';

import 'fakes.dart';

void main() {
  final balance = loadBalance();
  final t = balance.tender;

  test('bedel = hacim × birim fiyat × bölge çarpanı; davetli bedel', () {
    final gen = TenderBoardGenerator(balance, random: Random(1));
    final tier = balance.tier(2);
    final region = balance.region('pendik');
    final normal = gen.build(
      tier: tier,
      region: region,
      volumeM3: 3100,
      id: 'a',
    );
    expect(
      normal.estimatedValue,
      (3100 * tier.unitPrice * region.priceMult).round(),
    );
    expect(normal.invited, isFalse);
    expect(normal.invitedPrice, isNull);
    expect(normal.minHaul, tier.minHaul);
    expect(normal.minDig, tier.minDig);
    expect(
      normal.durationSec,
      (tier.durationSec * 3100 / tier.volumeM3).round(),
    );

    final inv = gen.build(
      tier: tier,
      region: region,
      volumeM3: 3100,
      id: 'b',
      invited: true,
    );
    expect(inv.invited, isTrue);
    expect(
      inv.invitedPrice,
      (inv.estimatedValue * t.d('invitedPriceMult')).round(),
    );
    expect(inv.invitedPrice, lessThan(inv.estimatedValue));
  });

  test('pano boardSize normal + invitedCount davetliyle dolar', () {
    final gen = TenderBoardGenerator(balance, random: Random(2));
    final ids = IdCounter();
    final board = gen.fill(stateWith(), ids.call);
    expect(board.where((x) => !x.invited).length, t.i('boardSize'));
    expect(board.where((x) => x.invited).length, t.i('invitedCount'));
    expect(board.first.invited, isFalse, reason: 'ilk ihale normal olmalı');
    expect(board.map((x) => x.id).toSet().length, board.length);
    expect(board.every((x) => x.id.startsWith('tender_')), isTrue);
    expect(gen.needsFill(board), isFalse);
  });

  test('eksik pano tamamlanır, var olanlar korunur', () {
    final gen = TenderBoardGenerator(balance, random: Random(3));
    final ids = IdCounter();
    final full = gen.fill(stateWith(), ids.call);
    final missing = [...full]..removeAt(1);
    expect(gen.needsFill(missing), isTrue);
    final refilled = gen.fill(stateWith(board: missing), ids.call);
    expect(refilled.length, full.length);
    for (final x in missing) {
      expect(refilled.map((y) => y.id), contains(x.id));
    }
  });

  test('yalnızca açılmış kademe ve bölge; hacim volumeJitter içinde', () {
    final gen = TenderBoardGenerator(balance, random: Random(4));
    final ids = IdCounter();
    final jitter = t.d('volumeJitter');
    for (final level in [1, 2, 3]) {
      final state = stateWith(level: level, regions: ['kartal', 'pendik']);
      for (var i = 0; i < 200; i++) {
        final x = gen.generate(state, ids('tender'));
        final tier = balance.tier(x.tier);
        final region = balance.region(x.regionId);
        expect(tier.unlockLevel, lessThanOrEqualTo(level));
        expect(['kartal', 'pendik'], contains(x.regionId));
        expect(
          x.volumeM3,
          greaterThanOrEqualTo((tier.volumeM3 * (1 - jitter)).floorToDouble()),
        );
        expect(
          x.volumeM3,
          lessThanOrEqualTo((tier.volumeM3 * (1 + jitter)).ceilToDouble()),
        );
        expect(
          x.estimatedValue,
          (x.volumeM3 * tier.unitPrice * region.priceMult).round(),
        );
      }
    }
  });

  test('bölge açılmamışsa başlangıç bölgesi', () {
    final gen = TenderBoardGenerator(balance, random: Random(5));
    final x = gen.generate(stateWith(regions: const []), 'x');
    expect(x.regionId, balance.start.s('regionId'));
  });

  test('akış durmaz: filonun karşılayabildiği ihale panoda kalır (Ajan 7)', () {
    final gen = TenderBoardGenerator(balance, random: Random(5));
    final ids = IdCounter();
    // Seviye 5, ama filo yalnızca 1 kamyon + 1 ekskavatör (elemanlı).
    final base = stateWith(level: 5);
    final fleet = base.copyWith(
      vehicles: const [
        Vehicle(id: 'v1', type: VehicleType.truck, staffId: 's1'),
        Vehicle(id: 'v2', type: VehicleType.excavator20, staffId: 's2'),
      ],
    );
    final tier5 = balance.tiers.last;
    final big = [
      for (var i = 0; i < t.i('boardSize'); i++)
        gen.build(
          tier: tier5,
          region: balance.regions.first,
          volumeM3: tier5.volumeM3,
          id: 'big_$i',
        ),
    ];
    final board = gen.fill(fleet.copyWith(tenderBoard: big), ids.call);
    expect(
      board.where((x) => !x.invited).any((x) => gen.fleetCanMeet(fleet, x)),
      isTrue,
    );
    final invited = board.firstWhere((x) => x.invited);
    expect(gen.fleetCanMeet(fleet, invited), isTrue);
  });
}
