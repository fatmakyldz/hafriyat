// Ajan 6 — reklam kuralı, çark ödülü, görev üretimi, çevrimdışı 2x, bildirim planı.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/new_game.dart';
import 'package:hafriyat_patronu/meta/logic/interstitial_policy.dart';
import 'package:hafriyat_patronu/meta/logic/missions_gen.dart';
import 'package:hafriyat_patronu/meta/logic/notification_plan.dart';
import 'package:hafriyat_patronu/meta/logic/rewards.dart';

void main() {
  final balance = BalanceConfig.fromJsonString(
    File(BalanceConfig.assetPath).readAsStringSync(),
  );
  final economy = DefaultEconomy(balance);
  GameState fresh() => newGameState(balance, economy, 1000);

  group('InterstitialPolicy', () {
    final policy = InterstitialPolicy.fromBalance(balance);
    final every = balance.ads.i('interstitialEveryJobs');
    final grace = balance.ads.d('interstitialGraceSec');

    test('Bölüm 5 değerleri: 3 işte 1, ilk 10 dk', () {
      expect(every, 3);
      expect(grace, 600);
    });

    test('her N işte en fazla 1', () {
      for (var jobs = 0; jobs < every; jobs++) {
        expect(
          policy.shouldShow(
            jobsSinceInterstitial: jobs,
            playTimeSec: grace * 2,
            removeAds: false,
          ),
          isFalse,
          reason: '$jobs iş',
        );
      }
      expect(
        policy.shouldShow(
          jobsSinceInterstitial: every,
          playTimeSec: grace * 2,
          removeAds: false,
        ),
        isTrue,
      );
    });

    test('ilk grace saniyede hiç', () {
      expect(
        policy.shouldShow(
          jobsSinceInterstitial: every * 5,
          playTimeSec: grace - 1,
          removeAds: false,
        ),
        isFalse,
      );
      expect(
        policy.shouldShow(
          jobsSinceInterstitial: every,
          playTimeSec: grace,
          removeAds: false,
        ),
        isTrue,
      );
    });

    test('reklamlar kaldırıldıysa asla', () {
      expect(
        policy.shouldShow(
          jobsSinceInterstitial: every * 5,
          playTimeSec: grace * 10,
          removeAds: true,
        ),
        isFalse,
      );
    });

    test('GameState üzerinden', () {
      final s = fresh().copyWith(jobsSinceInterstitial: every, playTimeSec: 0);
      expect(policy.shouldShowFor(s), isFalse);
      expect(policy.shouldShowFor(s.copyWith(playTimeSec: grace)), isTrue);
    });
  });

  group('çark', () {
    test('tipik iş değeri: başlangıç filosuyla kademe 1, ilk bölge', () {
      final s = fresh();
      final t1 = balance.tier(1);
      final region = balance.region(balance.start.s('regionId'));
      final expected =
          (t1.volumeM3 *
                  t1.unitPrice *
                  region.priceMult *
                  balance.wheel.d('typicalJobFraction'))
              .round();
      expect(typicalJobValue(balance, s), expected);
      expect(expected, greaterThan(0));
    });

    test('daha yüksek seviye ama yetersiz filo: kademe yükselmez', () {
      final s = fresh();
      final leveled = s.copyWith(company: s.company.copyWith(level: 5));
      expect(typicalJobValue(balance, leveled), typicalJobValue(balance, s));
    });

    test('daha pahalı bölge açılınca değer artar', () {
      final s = fresh();
      final best = balance.regions.reduce(
        (a, b) => a.priceMult >= b.priceMult ? a : b,
      );
      final richer = s.copyWith(
        company: s.company.copyWith(
          unlockedRegionIds: [...s.company.unlockedRegionIds, best.id],
        ),
      );
      expect(
        typicalJobValue(balance, richer),
        greaterThan(typicalJobValue(balance, s)),
      );
    });

    test('ödüller = rewardsAsJobsWorth × tipik değer', () {
      final factors = balance.wheel.dList('rewardsAsJobsWorth');
      final rewards = wheelRewards(balance, 100000);
      expect(rewards.length, factors.length);
      for (var i = 0; i < factors.length; i++) {
        expect(rewards[i], (factors[i] * 100000).round());
      }
      expect(
        balance.wheel.dList('weights').length,
        factors.length,
        reason: 'her dilimin ağırlığı olmalı',
      );
    });

    test('ağırlıklı seçim sınırları', () {
      const w = [3.0, 1.0, 0.0, 4.0];
      expect(pickWeighted(w, 0), 0);
      expect(pickWeighted(w, 0.374), 0);
      expect(pickWeighted(w, 0.375), 1);
      expect(pickWeighted(w, 0.49), 1);
      expect(pickWeighted(w, 0.5), 3, reason: 'sıfır ağırlık seçilmez');
      expect(pickWeighted(w, 0.999999), 3);
    });

    test('ağırlıklı seçim dağılımı ağırlıklara uyar', () {
      final weights = balance.wheel.dList('weights');
      final total = weights.reduce((a, b) => a + b);
      final r = math.Random(7);
      const n = 200000;
      final counts = List.filled(weights.length, 0);
      for (var i = 0; i < n; i++) {
        counts[pickWeighted(weights, r.nextDouble())]++;
      }
      for (var i = 0; i < weights.length; i++) {
        expect(counts[i] / n, closeTo(weights[i] / total, 0.01));
      }
    });

    test('kalan haklar', () {
      const d = DailyState(dayIndex: 1, freeSpinsUsed: 1, adSpinsUsed: 1);
      expect(freeSpinsLeft(balance, d), balance.wheel.i('freeSpinsPerDay') - 1);
      expect(adSpinsLeft(balance, d), balance.wheel.i('adSpinsPerDay') - 1);
      const over = DailyState(freeSpinsUsed: 99, adSpinsUsed: 99);
      expect(freeSpinsLeft(balance, over), 0);
      expect(adSpinsLeft(balance, over), 0);
    });
  });

  group('görev üretimi', () {
    GameState progressed() {
      final s = fresh();
      return s.copyWith(
        company: s.company.copyWith(
          totalDugM3: 12345,
          stats: s.company.stats.copyWith(
            tendersWon: 7,
            jobsCompleted: 5,
            goldenBuckets: 3,
          ),
        ),
      );
    }

    test('perDay farklı tür, hedef aralıkta, baseline = sayaç, ödül', () {
      final s = progressed();
      final pool = balance.missions.sub('pool');
      final reward =
          (balance.missions.d('rewardAsJobsWorth') *
                  typicalJobValue(balance, s))
              .round();
      for (var seed = 0; seed < 50; seed++) {
        final ms = generateMissions(
          balance: balance,
          state: s,
          dayIndex: 20000,
          random: math.Random(seed),
        );
        expect(ms.length, balance.missions.i('perDay'));
        expect(ms.map((m) => m.type).toSet().length, ms.length);
        expect(ms.map((m) => m.id).toSet().length, ms.length);
        for (final m in ms) {
          final p = pool.sub(m.type.name);
          expect(
            m.target,
            inInclusiveRange(p.i('targetMin'), p.i('targetMax')),
          );
          if (p.has('targetStep')) {
            expect((m.target - p.i('targetMin')) % p.i('targetStep'), 0);
          }
          expect(m.baseline, missionCounter(m.type, s));
          expect(m.reward, reward);
          expect(m.claimed, isFalse);
          expect(missionProgress(m, s), 0, reason: 'yeni görev sıfırdan');
        }
      }
    });

    test('baseline değerleri', () {
      final s = progressed();
      expect(missionCounter(MissionType.winTenders, s), 7);
      expect(missionCounter(MissionType.digM3, s), 12345);
      expect(missionCounter(MissionType.completeJobs, s), 5);
      expect(missionCounter(MissionType.goldenBuckets, s), 3);
      expect(missionCounter(MissionType.reachCombo, s), 0);
    });

    test('yeni gün: sayaçlar sıfır, gün yazılır', () {
      final d = newDailyState(
        balance: balance,
        state: progressed(),
        dayIndex: 20001,
        random: math.Random(1),
      );
      expect(d.dayIndex, 20001);
      expect(d.freeSpinsUsed, 0);
      expect(d.adSpinsUsed, 0);
      expect(d.bestComboToday, 0);
      expect(d.notificationsToday, 0);
      expect(d.missions.length, balance.missions.i('perDay'));
    });
  });

  group('çevrimdışı 2x', () {
    const report = OfflineReport(seconds: 3600, cash: 250000, dugM3: 900);
    test('tutar', () {
      final mult = balance.payment.i('rewardedAdMultiplier');
      expect(offlinePayout(report, 1), 250000);
      expect(offlinePayout(report, mult), 250000 * mult);
      expect(offlinePayout(report, 0), 250000, reason: 'çarpan en az 1');
    });
  });

  group('bildirim planı', () {
    final max = balance.notifications.i('maxPerDay');
    final hour = balance.notifications.i('wheelReadyHour');
    final noon = DateTime(2026, 3, 10, 12).millisecondsSinceEpoch;
    int at(int day, int h, [int m = 0]) =>
        DateTime(2026, 3, day, h, m).millisecondsSinceEpoch;

    test('iki tür de kurulur', () {
      final plan = planNotifications(
        nowMs: noon,
        maxPerDay: max,
        notificationsToday: 0,
        jobDoneIn: const Duration(minutes: 5),
        wheelReadyIn: untilWheelReminder(noon, hour),
      );
      expect(plan.map((p) => p.kind), [
        MetaNotificationKind.jobDone,
        MetaNotificationKind.wheelReady,
      ]);
    });

    test('bugünkü tavan doluysa bugünkü bildirim yok, yarınki kalır', () {
      final plan = planNotifications(
        nowMs: noon,
        maxPerDay: max,
        notificationsToday: max,
        jobDoneIn: const Duration(minutes: 5),
        wheelReadyIn: untilWheelReminder(noon, hour),
      );
      expect(plan.map((p) => p.kind), [MetaNotificationKind.wheelReady]);
    });

    test('süre yoksa plan boş', () {
      expect(
        planNotifications(nowMs: noon, maxPerDay: max, notificationsToday: 0),
        isEmpty,
      );
    });

    test('çark hatırlatması gece yarısı değil, ertesi gün sabah saatinde', () {
      expect(hour, greaterThan(0), reason: 'balance: gece yarısı olmamalı');
      for (final now in [at(10, 0, 5), noon, at(10, 23, 59)]) {
        final fire = DateTime.fromMillisecondsSinceEpoch(
          now + untilWheelReminder(now, hour).inMilliseconds,
        );
        expect(fire, DateTime(2026, 3, 11, hour));
      }
    });

    test('gece yarısını geçen iş bildirimi kurulmaz', () {
      final plan = planNotifications(
        nowMs: at(10, 23),
        maxPerDay: max,
        notificationsToday: 0,
        jobDoneIn: const Duration(hours: 2),
        wheelReadyIn: untilWheelReminder(at(10, 23), hour),
      );
      expect(plan.map((p) => p.kind), [MetaNotificationKind.wheelReady]);
    });

    test('bugüne düşenler kurulurken sayılır, yarınki sayılmaz', () {
      final plan = planNotifications(
        nowMs: noon,
        maxPerDay: max,
        notificationsToday: 0,
        jobDoneIn: const Duration(minutes: 5),
        wheelReadyIn: untilWheelReminder(noon, hour),
      );
      expect(reservedToday(plan, noon), 1);
    });

    test('öne gelişte yalnızca çalmamış bugünkü bildirim iade edilir', () {
      final plan = planNotifications(
        nowMs: noon,
        maxPerDay: max,
        notificationsToday: 0,
        jobDoneIn: const Duration(minutes: 5),
        wheelReadyIn: untilWheelReminder(noon, hour),
      );
      final before = noon + const Duration(minutes: 1).inMilliseconds;
      final after = noon + const Duration(minutes: 10).inMilliseconds;
      expect(
        refundOnResume(planned: plan, plannedAtMs: noon, nowMs: before),
        1,
      );
      expect(refundOnResume(planned: plan, plannedAtMs: noon, nowMs: after), 0);
      expect(
        refundOnResume(planned: plan, plannedAtMs: noon, nowMs: at(11, 9)),
        0,
        reason: 'gün değişti: sayaç zaten sıfırlandı',
      );
    });

    test('yeni gün: dünkü çark hatırlatması saati geçtiyse sayılır', () {
      final yesterday = localDayIndex(noon);
      expect(
        carriedOverNotifications(
          previousDayIndex: yesterday,
          nowMs: at(11, hour - 1),
          wheelHour: hour,
        ),
        0,
        reason: 'saatinden önce açıldı: iptal edilir, çalmadı',
      );
      expect(
        carriedOverNotifications(
          previousDayIndex: yesterday,
          nowMs: at(11, hour),
          wheelHour: hour,
        ),
        1,
      );
      expect(
        carriedOverNotifications(
          previousDayIndex: yesterday - 1,
          nowMs: at(11, hour + 1),
          wheelHour: hour,
        ),
        0,
        reason: 'daha eski günün planı geçmişte kaldı',
      );
    });

    test('uygulama kapatılsa da günde en fazla maxPerDay bildirim', () {
      // Her oturum: aç → arka plana at (plan) → iş bildirimi çalar → uygulama
      // tamamen kapatılır (bellekteki plan kaybolur, iade yok).
      final day = localDayIndex(noon);
      var counter = carriedOverNotifications(
        previousDayIndex: day - 1,
        nowMs: at(10, hour + 1),
        wheelHour: hour,
      );
      var delivered = counter; // sabah çalan çark hatırlatması
      for (var h = hour + 1; h < 23; h++) {
        final now = at(10, h);
        final plan = planNotifications(
          nowMs: now,
          maxPerDay: max,
          notificationsToday: counter,
          jobDoneIn: const Duration(minutes: 5),
          wheelReadyIn: untilWheelReminder(now, hour),
        );
        counter += reservedToday(plan, now);
        delivered += plan.where((p) => localDayIndex(p.fireAtMs) == day).length;
      }
      expect(delivered, max);
      expect(counter, max);
    });

    test('Şantiye Şefi yoksa iş bildirimi süresi yok', () {
      final s = fresh();
      expect(
        earliestJobDoneIn(state: s, economy: economy, offlineCapSec: 14400),
        isNull,
      );
    });
  });
}
