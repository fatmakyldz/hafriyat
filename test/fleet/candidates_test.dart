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
      final list = generateCandidates(
        count: count,
        maxStars: maxStars,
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
      final roles = generateCandidates(
        count: count,
        maxStars: maxStars,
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
        generateCandidates(
          count: count,
          maxStars: maxStars,
          random: Random(seed),
          newId: ids(),
        ).map((s) => s.stars),
      );
    }
    expect(seen, {for (var s = 1; s <= maxStars; s++) s});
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
