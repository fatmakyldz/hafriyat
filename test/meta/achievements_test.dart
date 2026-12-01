// Ajan 6 — başarım değerlendirici (tüm türler, sıra ters mantığı), liderlik skoru,
// bina satışı tespiti.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/new_game.dart';
import 'package:hafriyat_patronu/meta/logic/achievements.dart';

void main() {
  final balance = BalanceConfig.fromJsonString(
    File(BalanceConfig.assetPath).readAsStringSync(),
  );
  final economy = DefaultEconomy(balance);
  final defs = achievementDefs(balance);
  GameState fresh() => newGameState(balance, economy, 1000);
  AchievementInputs inputs(GameState s, {int? rank, int sold = 0}) =>
      AchievementInputs(
        state: s,
        rank: rank ?? economy.playerRank(s),
        constructionsSold: sold,
      );

  group('tanımlar', () {
    test('30+ başarım, benzersiz kimlik, her tür var, ödül > 0', () {
      expect(defs.length, greaterThanOrEqualTo(30));
      expect(defs.map((d) => d.id).toSet().length, defs.length);
      expect(defs.map((d) => d.type).toSet(), AchievementType.values.toSet());
      for (final d in defs) {
        expect(d.reward, greaterThan(0), reason: d.id);
        expect(d.target, greaterThan(0), reason: d.id);
      }
    });

    test('kademeler: aynı türde hedef ve ödül artar (sırada ters)', () {
      for (final t in AchievementType.values) {
        final list = defs.where((d) => d.type == t).toList();
        for (var i = 1; i < list.length; i++) {
          if (t == AchievementType.rank) {
            expect(list[i].target, lessThan(list[i - 1].target));
          } else {
            expect(list[i].target, greaterThan(list[i - 1].target));
          }
          expect(list[i].reward, greaterThanOrEqualTo(list[i - 1].reward));
        }
      }
    });

    test('Game Center kimliği önek + id', () {
      expect(
        gameCenterAchievementId(balance, 'first_tender'),
        '${balance.gameCenter.s('achievementPrefix')}first_tender',
      );
    });
  });

  group('değerlendirici', () {
    AchievementDef def(AchievementType t, int target) =>
        AchievementDef(id: 'x', type: t, target: target, reward: 1);

    test(
      'yeni oyunda hiçbir sayaç başarımı açık değil (filo/seviye hariç)',
      () {
        final reached = newlyReached(defs, inputs(fresh(), rank: 20), const []);
        for (final d in reached) {
          expect(
            d.type,
            anyOf(AchievementType.companyLevel, AchievementType.vehicles),
            reason: d.id,
          );
        }
      },
    );

    test('her tür kendi sayacını okur', () {
      final s0 = fresh();
      final stats = s0.company.stats.copyWith(
        tendersWon: 11,
        jobsCompleted: 12,
        bestCombo: 4,
        goldenBuckets: 13,
        purchases: 14,
      );
      final s = s0.copyWith(
        company: s0.company.copyWith(
          stats: stats,
          totalDugM3: 1500,
          level: 3,
          cash: 77,
        ),
        vehicles: [
          for (var i = 0; i < 6; i++)
            Vehicle(id: 'v$i', type: VehicleType.truck),
        ],
        managers: const [
          ManagerCard(type: ManagerType.siteChief, level: 1),
          ManagerCard(type: ManagerType.accountant, level: 2),
          ManagerCard(type: ManagerType.tenderExpert),
        ],
        holding: const HoldingState(reputationEarned: 42),
      );
      final input = inputs(s, rank: 7, sold: 3);
      final expected = {
        AchievementType.tendersWon: 11.0,
        AchievementType.totalDugM3: 1500.0,
        AchievementType.jobsCompleted: 12.0,
        AchievementType.bestCombo: 4.0,
        AchievementType.goldenBuckets: 13.0,
        AchievementType.purchases: 14.0,
        AchievementType.vehicles: 6.0,
        AchievementType.companyLevel: 3.0,
        AchievementType.rank: 7.0,
        AchievementType.reputationEarned: 42.0,
        AchievementType.cash: 77.0,
        AchievementType.managersOwned: 2.0,
        AchievementType.constructionsSold: 3.0,
      };
      expect(expected.keys.toSet(), AchievementType.values.toSet());
      for (final e in expected.entries) {
        expect(achievementValue(e.key, input), e.value, reason: e.key.name);
        // Eşik tam değerde açılır, bir fazlasında açılmaz.
        if (e.key == AchievementType.rank) continue;
        final v = e.value.round();
        expect(achievementReached(def(e.key, v), input), isTrue);
        expect(achievementReached(def(e.key, v + 1), input), isFalse);
        expect(
          achievementProgress(def(e.key, v * 2), input),
          closeTo(0.5, 1e-9),
        );
      }
    });

    test('sıra ters: hedef sıra ve üstü açılır', () {
      final top5 = def(AchievementType.rank, 5);
      final s = fresh();
      expect(achievementReached(top5, inputs(s, rank: 6)), isFalse);
      expect(achievementReached(top5, inputs(s, rank: 5)), isTrue);
      expect(achievementReached(top5, inputs(s, rank: 1)), isTrue);
      expect(achievementReached(top5, inputs(s, rank: 0)), isFalse);
      expect(
        achievementProgress(top5, inputs(s, rank: 20)),
        closeTo(0.25, 1e-9),
      );
      expect(achievementProgress(top5, inputs(s, rank: 3)), 1);
      final first = def(AchievementType.rank, 1);
      expect(achievementReached(first, inputs(s, rank: 2)), isFalse);
      expect(achievementReached(first, inputs(s, rank: 1)), isTrue);
    });

    test('açılmış olanlar tekrar dönmez; tanım sırası korunur', () {
      final s0 = fresh();
      final s = s0.copyWith(
        company: s0.company.copyWith(
          stats: s0.company.stats.copyWith(tendersWon: 10),
        ),
      );
      final ids = newlyReached(
        defs,
        inputs(s, rank: 20),
        const [],
      ).map((d) => d.id).toList();
      expect(ids, containsAllInOrder(['first_tender', 'tenders_10']));
      final again = newlyReached(defs, inputs(s, rank: 20), ids);
      expect(again, isEmpty);
    });
  });

  group('liderlik skoru', () {
    test('toplam kazılan hacim, yuvarlanmış', () {
      final s0 = fresh();
      final s = s0.copyWith(company: s0.company.copyWith(totalDugM3: 12345.4));
      expect(totalDugScore(s), 12345);
    });
  });

  group('bina satışı', () {
    const ready = ConstructionProject(
      id: 'c1',
      plotIndex: 0,
      jobId: 'j1',
      phase: ConstructionPhase.ready,
    );
    test('hazır proje listeden çıkınca 1 satış', () {
      final before = fresh().copyWith(constructions: const [ready]);
      final after = before.copyWith(constructions: const []);
      expect(soldBetween(before, after), 1);
      expect(soldBetween(before, before), 0);
    });
  });
}
