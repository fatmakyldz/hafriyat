// Ajan 1 — Aşama 5 (v1.1): aday yenileme, holding devri, yatırımlar, başarımlar,
// kimlik ve eski kayıt uyumu.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/candidates_gen.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
import 'package:hafriyat_patronu/core/save/hive_save_repository.dart';

import 'helpers.dart';

const _minute = Duration.millisecondsPerMinute;

void main() {
  final b = loadBalance();
  final eco = DefaultEconomy(b);
  final refreshMs = (b.staff.d('candidateRefreshMin') * _minute).round();

  ({ProviderContainer c, FakeClock clock}) setup({
    GameState? initial,
    BalanceConfig? balance,
    int nowMs = 1000,
  }) {
    final clock = FakeClock(nowMs);
    final c = makeContainer(
      balance: balance ?? b,
      repo: InMemorySaveRepository(),
      initial: initial,
      clock: clock,
    );
    addTearDown(c.dispose);
    return (c: c, clock: clock);
  }

  GameState read(ProviderContainer c) => c.read(gameControllerProvider);
  GameActions act(ProviderContainer c) => c.read(gameActionsProvider);
  GameController ctl(ProviderContainer c) =>
      c.read(gameControllerProvider.notifier);

  /// Seviye 5, sıralamada ilk 10'da, bu dönem [runM3] kazmış durum.
  GameState prestigeReady({double runM3 = 400000}) {
    final s = freshState(b);
    return s.copyWith(
      company: s.company.copyWith(level: 5, totalDugM3: 1200000),
      holding: s.holding.copyWith(runDugM3: runM3),
    );
  }

  group('aday yenileme', () {
    test('yeni oyunda ilk adaylar hemen, süre candidateRefreshMin', () {
      final t = setup();
      final s = read(t.c);
      expect(s.candidates.length, eco.candidateCount(s));
      expect(s.candidates.length, b.staff.iList('candidateCountByLevel')[0]);
      expect(s.candidatesRefreshAtMs, 1000 + refreshMs);
      expect(s.candidates.map((x) => x.role).toSet(), StaffRole.values.toSet());
      final ids = s.candidates.map((x) => x.id).toSet();
      expect(ids.length, s.candidates.length);
      for (final x in s.candidates) {
        expect(s.staffById(x.id), isNull);
      }
    });

    test('süre dolmadan tick yenilemez, dolunca yeniler ve süreyi kurar', () {
      final t = setup();
      final first = read(t.c).candidates.map((x) => x.id).toList();
      t.clock.ms = 1000 + refreshMs - 1;
      ctl(t.c).advance(0.2);
      expect(read(t.c).candidates.map((x) => x.id).toList(), first);

      t.clock.ms = 1000 + refreshMs;
      ctl(t.c).advance(0.2);
      final s = read(t.c);
      expect(s.candidates.map((x) => x.id), isNot(containsAll(first)));
      expect(s.candidatesRefreshAtMs, 1000 + 2 * refreshMs);
    });

    test('aday sayısı şirket seviyesiyle artar', () {
      final counts = b.staff.iList('candidateCountByLevel');
      final s = freshState(b);
      for (var level = 1; level <= counts.length; level++) {
        final at = s.copyWith(company: s.company.copyWith(level: level));
        expect(eco.candidateCount(at), counts[level - 1]);
      }
      final top = s.copyWith(company: s.company.copyWith(level: 5));
      final t = setup(initial: top);
      expect(read(t.c).candidates.length, counts[4]);
    });

    test('refreshCandidates hemen yeniler ve süreyi baştan kurar', () {
      final t = setup();
      final first = read(t.c).candidates.map((x) => x.id).toSet();
      t.clock.ms = 1000 + 5 * _minute;
      act(t.c).refreshCandidates();
      final s = read(t.c);
      expect(s.candidates.length, eco.candidateCount(s));
      expect(
        s.candidates.map((x) => x.id).toSet().intersection(first),
        isEmpty,
      );
      expect(s.candidatesRefreshAtMs, 1000 + 5 * _minute + refreshMs);
    });

    test('üretici ağırlıkları: sıfır ağırlıklı yıldız gelmez', () {
      final r = math.Random(7);
      for (var i = 0; i < 200; i++) {
        expect(weightedStars([0, 1, 0], r), 2);
      }
      final gen = generateEngineCandidates(
        balance: b,
        count: 4,
        random: r,
        nextId: 50,
      );
      expect(gen.nextId, 54);
      expect(gen.candidates.first.id, 'staff_50');
    });
  });

  group('holding devri', () {
    test('şart: seviye ve sıralama', () {
      final ok = prestigeReady();
      expect(eco.canPrestige(ok), isTrue);
      expect(
        eco.canPrestige(ok.copyWith(company: ok.company.copyWith(level: 4))),
        isFalse,
      );
      final strongRivals = ok.copyWith(
        rivals: [for (final r in ok.rivals) r.copyWith(totalDugM3: 9e9)],
      );
      expect(eco.playerRank(strongRivals), greaterThan(10));
      expect(eco.canPrestige(strongRivals), isFalse);

      final t = setup(initial: freshState(b));
      expect(act(t.c).prestige(), isFalse);
      expect(read(t.c).holding.resets, 0);
    });

    test('İtibar = floor(k × √runDugM3)', () {
      final k = b.prestige.d('reputationPerSqrtM3');
      expect(eco.reputationFor(freshState(b)), 0);
      expect(
        eco.reputationFor(prestigeReady(runM3: 400000)),
        (k * math.sqrt(400000)).floor(),
      );
      // Mevcut katsayıyla ilk devir (400 bin m³) ilk yatırımları alacak kadar.
      final firstRun = eco.reputationFor(prestigeReady(runM3: 400000));
      final level1Total = HoldingPerk.values.fold<int>(
        0,
        (a, p) => a + eco.perkCost(p, 0)!,
      );
      expect(firstRun, greaterThanOrEqualTo(level1Total));
    });

    test('sıfırlananlar ve korunanlar', () {
      var start = prestigeReady();
      start = start.copyWith(
        company: start.company.copyWith(cash: 99999999, removeAds: true),
        identity: const CompanyIdentity(name: 'Kepçe AŞ', logoId: 3),
        achievements: const ['first_job'],
        settings: const GameSettings(soundOn: false),
        tutorialDone: true,
        dumpSiteOwned: true,
        quarryLevel: 2,
        holding: start.holding.copyWith(
          reputation: 4,
          reputationEarned: 4,
          perks: const {HoldingPerk.digSpeed: 1},
        ),
      );
      final t = setup(initial: start, nowMs: 5000);
      final rep = eco.reputationFor(start);
      expect(act(t.c).prestige(), isTrue);
      final s = read(t.c);

      // Holding.
      expect(s.holding.resets, 1);
      expect(s.holding.reputation, 4 + rep);
      expect(s.holding.reputationEarned, 4 + rep);
      expect(s.holding.runDugM3, 0);
      expect(s.holding.perk(HoldingPerk.digSpeed), 1);
      // Korunanlar.
      expect(s.identity.name, 'Kepçe AŞ');
      expect(s.achievements, ['first_job']);
      expect(s.company.removeAds, isTrue);
      expect(s.settings.soundOn, isFalse);
      expect(s.tutorialDone, isTrue);
      // Sıfırlananlar.
      expect(s.company.cash, b.start.i('cash'));
      expect(s.company.totalDugM3, 0);
      expect(s.company.level, 1);
      expect(s.vehicles.length, b.start.subList('vehicles').length);
      expect(s.staff.length, b.start.subList('staff').length);
      expect(s.jobs, isEmpty);
      expect(s.dumpSiteOwned, isFalse);
      expect(s.quarryLevel, 0);
      expect(s.managers.every((m) => !m.owned), isTrue);
      expect(s.candidates.length, eco.candidateCount(s));
      expect(s.candidatesRefreshAtMs, 5000 + refreshMs);
      // Rakipler güçlenir.
      final scale = b.prestige.d('rivalScalePerReset');
      expect(
        s.rivals.first.totalDugM3,
        closeTo(b.rivals.dList('initialM3').first * scale, 1e-6),
      );
      // Kimlikler eski kayıtla çakışmaz.
      expect(s.nextId, greaterThan(start.nextId));
    });

    test('startCash yatırımı başlangıç kasasını çarpar', () {
      var start = prestigeReady();
      start = start.copyWith(
        holding: start.holding.copyWith(
          perks: const {HoldingPerk.startCash: 2},
        ),
      );
      final eff = b.perks.sub('startCash').dList('effectByLevel')[1];
      final t = setup(initial: start);
      expect(act(t.c).prestige(), isTrue);
      expect(read(t.c).company.cash, (b.start.i('cash') * (1 + eff)).round());
    });

    test('runDugM3 tick ve tapDig ile artar', () {
      final t = setup(initial: freshState(b));
      final jobId = act(t.c).startJob(tenderForTier(b, 1), 200000)!;
      final tapped = act(t.c).tapDig(jobId, 1);
      expect(read(t.c).holding.runDugM3, closeTo(tapped, 1e-9));
      ctl(t.c).advance(1);
      final s = read(t.c);
      expect(s.holding.runDugM3, closeTo(s.company.totalDugM3, 1e-9));
      expect(s.holding.runDugM3, greaterThan(tapped));
    });
  });

  group('yatırımlar', () {
    test('bedel ve buyPerk', () {
      final costs = b.perks.sub('digSpeed').iList('costByLevel');
      expect(eco.perkCost(HoldingPerk.digSpeed, 0), costs[0]);
      expect(eco.perkCost(HoldingPerk.digSpeed, 4), costs[4]);
      expect(eco.perkCost(HoldingPerk.digSpeed, b.perks.i('maxLevel')), isNull);

      final s = freshState(b);
      final t = setup(
        initial: s.copyWith(
          holding: s.holding.copyWith(reputation: costs[0] + 1),
        ),
      );
      expect(act(t.c).buyPerk(HoldingPerk.digSpeed), isTrue);
      var h = read(t.c).holding;
      expect(h.perk(HoldingPerk.digSpeed), 1);
      expect(h.reputation, 1);
      expect(act(t.c).buyPerk(HoldingPerk.digSpeed), isFalse);
      h = read(t.c).holding;
      expect(h.perk(HoldingPerk.digSpeed), 1);

      final maxed = s.copyWith(
        holding: s.holding.copyWith(
          reputation: 9999,
          perks: {HoldingPerk.digSpeed: b.perks.i('maxLevel')},
        ),
      );
      final t2 = setup(initial: maxed);
      expect(act(t2.c).buyPerk(HoldingPerk.digSpeed), isFalse);
      expect(read(t2.c).holding.reputation, 9999);
    });

    test('perkEffect seviyeye göre', () {
      final s = freshState(b);
      expect(eco.perkEffect(HoldingPerk.tenderEdge, s), 0);
      final at = s.copyWith(
        holding: s.holding.copyWith(perks: const {HoldingPerk.tenderEdge: 3}),
      );
      expect(
        eco.perkEffect(HoldingPerk.tenderEdge, at),
        b.perks.sub('tenderEdge').dList('effectByLevel')[2],
      );
    });

    test('kazı + taşıma hızı autoDigRate\'i artırır', () {
      final s = freshState(b);
      final job = jobWithAllVehicles(s);
      final base = eco.autoDigRate(job, s);
      expect(base, greaterThan(0));
      final both = s.copyWith(
        holding: s.holding.copyWith(
          perks: const {HoldingPerk.digSpeed: 5, HoldingPerk.haulSpeed: 5},
        ),
      );
      final eff = b.perks.sub('digSpeed').dList('effectByLevel')[4];
      expect(eco.autoDigRate(job, both), closeTo(base * (1 + eff), 1e-9));
      final digOnly = s.copyWith(
        holding: s.holding.copyWith(perks: const {HoldingPerk.digSpeed: 5}),
      );
      expect(eco.autoDigRate(job, digOnly), greaterThanOrEqualTo(base));
    });

    test('pasif gelir çarpanı', () {
      final s = freshState(b).copyWith(dumpSiteOwned: true);
      final base = eco.passiveIncomePerSec(s);
      expect(base, greaterThan(0));
      final boosted = s.copyWith(
        holding: s.holding.copyWith(
          perks: const {HoldingPerk.passiveIncome: 3},
        ),
      );
      final eff = b.perks.sub('passiveIncome').dList('effectByLevel')[2];
      expect(eco.passiveIncomePerSec(boosted), closeTo(base * (1 + eff), 1e-9));
    });

    test('yönetici indirimi', () {
      final s = freshState(b);
      final base = eco.managerUpgradeCost(ManagerType.siteChief, s)!;
      final disc = s.copyWith(
        holding: s.holding.copyWith(
          perks: const {HoldingPerk.managerDiscount: 2},
        ),
      );
      final eff = b.perks.sub('managerDiscount').dList('effectByLevel')[1];
      expect(
        eco.managerUpgradeCost(ManagerType.siteChief, disc),
        (base * (1 - eff)).round(),
      );
    });

    test('çevrimdışı tavanı genişler', () {
      final cap = b.clock.d('offlineCapSec');
      final eff = b.perks.sub('offlineCap').dList('effectByLevel')[0];
      final s = freshState(b);
      final initial = s.copyWith(
        lastActiveAtMs: 1000,
        holding: s.holding.copyWith(perks: const {HoldingPerk.offlineCap: 1}),
      );
      final farFuture = 1000 + ((cap * 10) * 1000).round();
      final t = setup(initial: initial, nowMs: farFuture);
      expect(ctl(t.c).lastOfflineSec, closeTo(cap * (1 + eff), 1e-6));
      final t2 = setup(
        initial: s.copyWith(lastActiveAtMs: 1000),
        nowMs: farFuture,
      );
      expect(ctl(t2.c).lastOfflineSec, closeTo(cap, 1e-6));
    });
  });

  group('başarımlar ve kimlik', () {
    BalanceConfig withAchievements() {
      final json = (jsonDecode(
        File(BalanceConfig.assetPath).readAsStringSync(),
      ) as Map).cast<String, dynamic>();
      json['achievements'] = {
        'list': [
          {'id': 'dig_1k', 'type': 'digM3', 'target': 1000, 'reward': 25000},
        ],
      };
      return BalanceConfig(json);
    }

    test('ödül kasaya bir kez, tanımsız false', () {
      final bal = withAchievements();
      final t = setup(initial: freshState(bal), balance: bal);
      final cash = read(t.c).company.cash;
      expect(act(t.c).unlockAchievement('dig_1k'), isTrue);
      expect(read(t.c).company.cash, cash + 25000);
      expect(read(t.c).achievements, ['dig_1k']);
      expect(act(t.c).unlockAchievement('dig_1k'), isFalse);
      expect(read(t.c).company.cash, cash + 25000);
      expect(act(t.c).unlockAchievement('nope'), isFalse);
      expect(read(t.c).achievements, ['dig_1k']);
    });

    test('setIdentity', () {
      final t = setup();
      act(t.c).setIdentity(
        const CompanyIdentity(
          name: 'Toprak',
          logoId: 5,
          colorIndex: 2,
          asked: true,
        ),
      );
      final id = read(t.c).identity;
      expect(id.name, 'Toprak');
      expect(id.logoId, 5);
      expect(id.colorIndex, 2);
      expect(id.asked, isTrue);
    });
  });

  group('kayıt uyumu', () {
    test('eski kayıt (yeni alanlar yok) varsayılanlarla yüklenir', () {
      final s = freshState(b)
          .copyWith(company: freshState(b).company.copyWith(totalDugM3: 30000));
      final json = s.toJson()
        ..remove('identity')
        ..remove('holding')
        ..remove('achievements')
        ..remove('candidatesRefreshAtMs');
      final decoded = (jsonDecode(jsonEncode(json)) as Map)
          .cast<String, dynamic>();
      final loaded = restoreV11Fields(GameState.fromJson(decoded), decoded);
      expect(loaded.identity.name, isNull);
      expect(loaded.identity.asked, isFalse);
      expect(loaded.holding.resets, 0);
      expect(loaded.holding.reputation, 0);
      expect(loaded.holding.perks, isEmpty);
      expect(loaded.achievements, isEmpty);
      expect(loaded.candidatesRefreshAtMs, 0);

      // Motor: adaylar hemen gelir, dönem hacmi şirket toplamından başlar.
      final t = setup(initial: loaded, nowMs: 2000);
      final st = read(t.c);
      expect(st.candidates.length, eco.candidateCount(st));
      expect(st.candidatesRefreshAtMs, 2000 + refreshMs);
      expect(st.holding.runDugM3, 30000);
    });

    test('yeni alanlar kayıttan geri gelir', () {
      final s = freshState(b).copyWith(
        identity: const CompanyIdentity(name: 'X', logoId: 9, asked: true),
        holding: const HoldingState(
          resets: 2,
          reputation: 7,
          reputationEarned: 40,
          perks: {HoldingPerk.goldenChance: 3},
          runDugM3: 123,
        ),
        achievements: const ['a', 'b'],
        candidatesRefreshAtMs: 777,
      );
      final decoded = (jsonDecode(jsonEncode(s.toJson())) as Map)
          .cast<String, dynamic>();
      final loaded = restoreV11Fields(GameState.fromJson(decoded), decoded);
      expect(loaded.identity.name, 'X');
      expect(loaded.identity.logoId, 9);
      expect(loaded.holding.resets, 2);
      expect(loaded.holding.reputationEarned, 40);
      expect(loaded.holding.perk(HoldingPerk.goldenChance), 3);
      expect(loaded.holding.runDugM3, 123);
      expect(loaded.achievements, ['a', 'b']);
      expect(loaded.candidatesRefreshAtMs, 777);
    });
  });
}
