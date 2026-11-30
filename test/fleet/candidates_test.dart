// Ajan 4 — günün adaylarının üretimi (saf mantık).
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/fleet/logic/candidates.dart';

void main() {
  final balance = BalanceConfig.fromJsonString(
    File('assets/config/balance.json').readAsStringSync(),
  );
  final count = balance.staff.i('dailyCandidates');
  final maxStars = balance.staff.i('maxStars');

  String Function(String) ids() {
    var n = 0;
    return (prefix) => '${prefix}_${n++}';
  }

  test('sayı, yıldız aralığı ve benzersiz kimlik', () {
    for (var seed = 0; seed < 200; seed++) {
      final list = generateCandidatesFromBalance(
        balance,
        random: Random(seed),
        newId: ids(),
      );
      expect(list, hasLength(count));
      expect(list.map((s) => s.id).toSet(), hasLength(count));
      for (final s in list) {
        expect(s.stars, inInclusiveRange(1, maxStars));
        expect(s.vehicleId, isNull);
      }
    }
  });

  test('aday sayısı ≥ 2 ise iki rol de bulunur', () {
    for (var seed = 0; seed < 200; seed++) {
      final roles = generateCandidatesFromBalance(
        balance,
        random: Random(seed),
        newId: ids(),
      ).map((s) => s.role).toSet();
      expect(roles, StaffRole.values.toSet());
    }
  });

  test('her yıldız sayısı çıkabiliyor', () {
    final seen = <int>{};
    for (var seed = 0; seed < 100; seed++) {
      seen.addAll(
        generateCandidatesFromBalance(
          balance,
          random: Random(seed),
          newId: ids(),
        ).map((s) => s.stars),
      );
    }
    expect(seen, {for (var s = 1; s <= maxStars; s++) s});
  });

  test('yıldız ağırlıkları balance ile uyumlu, uzunluk = maxStars', () {
    final weights = balance.staff.dList('candidateStarWeights');
    expect(weights, hasLength(maxStars));
    final total = weights.reduce((a, b) => a + b);
    const n = 20000;
    final counts = List.filled(weights.length, 0);
    final random = Random(7);
    for (var i = 0; i < n; i++) {
      counts[pickWeightedStars(weights, random) - 1]++;
    }
    for (var i = 0; i < weights.length; i++) {
      expect(counts[i] / n, closeTo(weights[i] / total, 0.02));
    }
  });

  test('ağırlığı sıfır olan yıldız çıkmaz; ağırlık yoksa 1 yıldız', () {
    final random = Random(3);
    for (var i = 0; i < 500; i++) {
      expect(pickWeightedStars(const [0, 1, 0], random), 2);
    }
    expect(pickWeightedStars(const [], random), 1);
    expect(pickWeightedStars(const [0, 0], random), 1);
  });

  test('şoför payı uygulanır (iki rol garantisi tek adaylıkta yok)', () {
    final share = balance.staff.d('candidateDriverShare');
    const n = 20000;
    var drivers = 0;
    final random = Random(11);
    final newId = ids();
    for (var i = 0; i < n; i++) {
      final c = generateCandidates(
        count: 1,
        starWeights: const [1],
        driverShare: share,
        random: random,
        newId: newId,
      ).single;
      if (c.role == StaffRole.driver) drivers++;
    }
    expect(drivers / n, closeTo(share, 0.02));
    final allDrivers = generateCandidates(
      count: 1,
      starWeights: const [1],
      driverShare: 1,
      random: random,
      newId: newId,
    );
    expect(allDrivers.single.role, StaffRole.driver);
  });

  test('yerel gün: aynı gün içinde sabit, ertesi gün +1', () {
    final morning = DateTime(2026, 3, 10, 0, 5).millisecondsSinceEpoch;
    final night = DateTime(2026, 3, 10, 23, 55).millisecondsSinceEpoch;
    final next = DateTime(2026, 3, 11, 0, 5).millisecondsSinceEpoch;
    expect(localDayIndex(morning), localDayIndex(night));
    expect(localDayIndex(next), localDayIndex(morning) + 1);
  });

  test('needsCandidates gün değişince true', () {
    const state = GameState(
      company: Company(cash: 0),
      vehicles: [],
      staff: [],
      managers: [],
      tenderBoard: [],
      jobs: [],
      rivals: [],
      candidatesDay: 5,
    );
    expect(needsCandidates(state, 5), isFalse);
    expect(needsCandidates(state, 6), isTrue);
  });
}
