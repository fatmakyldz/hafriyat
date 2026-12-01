// Ajan 7 — denge simülasyonu (Bölüm 7). Gerçek motor + gerçek ihale/aday üreticileri
// üzerinde "makul oyuncu" politikasıyla oynar ve kilometre taşlarının zamanını raporlar.
// Başarısız olmaz: hedeflerden sapmayı yazdırır; Denetçi balance.json için öneri çıkarır.
//
// Çalıştır: flutter test test/sim --reporter expanded
//
// Oyuncu politikası (Aşama 3: ortalama kombo avgCombo; şans kartı, çark ve görev geliri yok):
// - Her ihale eksiltmesi auctionSec sürer; oyuncu tahmini giderin üstünde playerMargin
//   kârla kazanır (ilk ihale botları temkinli olduğu için daha yüksek kârla).
// - Aktif işlerde saniyede tapsPerSec dokunur (yalnızca ilk iş ekranda: tek şantiyeye).
// - Hakedişi hemen alır. Kasa elverdikçe: elemansız araca eleman, sonraki kademenin
//   filosu için kamyon/ekskavatör (peşin, yetmezse leasing), yönetici kartı, yükseltme.
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';
import 'package:hafriyat_patronu/tender/logic/tender_board.dart';
import 'package:hafriyat_patronu/tender/logic/tender_flow.dart';

var tapsPerSec = 2.0;

/// Oyuncunun eksiltmede kazandığı ortalama kâr marjı (botlar %7–25'te durur).
const playerMargin = 0.15;

/// Eksiltmeyi kazanma oranı ve doğrudan teklifte kabul edilen asgari marj.
const auctionWinRate = 0.6;
const offerMinMargin = 0.03;

/// Aşama 3: ritimli dokunuşla ortalama kombo çarpanı.
var avgCombo = 3;
const firstTenderMargin = 0.15;
const simSeconds = 20 * 3600;

class _Clock implements GameClock {
  int ms = DateTime(2026, 12, 1, 9).millisecondsSinceEpoch;
  @override
  int nowMs() => ms;
}

void main() {
  for (final (name, taps, combo) in const [
    ('aktif', 2.0, 3),
    ('rahat', 0.5, 2),
  ]) {
    test('denge simülasyonu ($name) — Bölüm 7 kilometre taşları', () {
      tapsPerSec = taps;
      avgCombo = combo;
      _run(name);
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}

void _run(String profile) {
  {
    final balance = BalanceConfig.fromJsonString(
      File(BalanceConfig.assetPath).readAsStringSync(),
    );
    final clock = _Clock();
    final container = ProviderContainer(
      overrides: <Override>[
        balanceProvider.overrideWithValue(balance),
        initialGameStateProvider.overrideWithValue(null),
        saveRepositoryProvider.overrideWithValue(InMemorySaveRepository()),
        clockProvider.overrideWithValue(clock),
        gameEngineRuntimeProvider.overrideWithValue(false),
        economyProvider.overrideWith((ref) => DefaultEconomy(balance)),
        gameStateProvider.overrideWith(
          (ref) => ref.watch(gameControllerProvider),
        ),
        gameActionsProvider.overrideWith(
          (ref) => ref.watch(gameControllerProvider.notifier),
        ),
      ],
    );
    addTearDown(container.dispose);

    final engine = container.read(gameControllerProvider.notifier);
    final actions = container.read(gameActionsProvider);
    final economy = container.read(economyProvider);
    GameState st() => container.read(gameStateProvider);

    final rnd = Random(7);
    final city = CityConfig.fromJsonString(
      File(CityConfig.assetPath).readAsStringSync(),
    );
    final names = ClientNames.fromJsonString(
      File(ClientNames.assetPath).readAsStringSync(),
    );
    // Aşama 6: oyuncu 3 ilçe seçer; ihaleler seyrek duyurulur, işverenler teklif getirir.
    actions.chooseHomeDistricts(const ['kartal', 'maltepe', 'kadikoy']);
    final flow = TenderFlow(
      TenderBoardGenerator(balance, random: rnd, city: city, economy: economy),
      clientNames: names,
    );
    final auctionSec = balance.tender.d('auctionSec');
    final milestones = <String, double>{};
    void mark(String key, double t) => milestones.putIfAbsent(key, () => t);

    final startRank = economy.playerRank(st());
    double t = 0;
    double auctionBusyUntil = 0;
    var tapCarry = 0.0;
    var maxConcurrent = 0;
    final snapshots = StringBuffer();
    var lastPurchases = 0, lastLevel = 1, lastRank = 99;
    double lastProgressT = 0, maxGap = 0, maxGapAt = 0;
    void progressEvent() {
      if (t > 3600 && t - lastProgressT > maxGap) {
        maxGap = t - lastProgressT;
        maxGapAt = t;
      }
      lastProgressT = t;
    }

    while (t < simSeconds) {
      var s = st();

      // Pano: duyurular, süresi dolanlar, işveren teklifleri
      final stepRes = flow.step(st(), clock.ms, actions.newId);
      for (final c in stepRes.newClients) {
        actions.addClient(c);
      }
      if (stepRes.board != null) actions.setTenderBoard(stepRes.board!);

      // Hakediş
      for (final j in st().finishedJobs) {
        actions.collectPayment(j.id);
      }
      if (st().company.stats.jobsCompleted > 0) mark('ilk hakediş', t);

      // İhale: en yüksek kademeli alınabilir ihaleye gir (eksiltme süresince meşgul)
      s = st();
      if (t >= auctionBusyUntil) {
        final takeable =
            s.tenderBoard.where((x) => economy.canTake(x, s)).toList()
              ..sort((a, b) => b.tier.compareTo(a.tier));
        if (takeable.isNotEmpty) {
          final tender = takeable.first;
          final first = s.company.stats.tendersWon == 0;
          final cost = economy.estimateCost(tender, s);
          final price = tender.invited
              ? tender.invitedPrice!
              : min(
                  tender.estimatedValue,
                  (cost / (1 - (first ? firstTenderMargin : playerMargin)))
                      .round(),
                );
          if (!tender.invited) {
            auctionBusyUntil = t + auctionSec;
          }
          final margin = (price - cost) / price;
          final win = tender.invited
              ? margin >= offerMinMargin
              : (first || rnd.nextDouble() < auctionWinRate);
          if (!win) {
            if (tender.invited) {
              actions.setTenderBoard([
                for (final x in st().tenderBoard)
                  if (x.id != tender.id) x,
              ]);
            } else {
              actions.recordTenderLost(tender.id);
            }
          }
          final id = win ? actions.startJob(tender, price) : null;
          if (id != null) {
            if (!tender.invited) mark('ilk ihale kazanıldı', t + auctionSec);
            if (tender.tier >= 2) mark('Kademe 2 iş alındı', t);
            if (tender.tier >= 3) mark('Kademe 3 iş alındı', t);
            if (tender.tier >= 5) mark('Kademe 5 iş alındı', t);
          }
        }
      }

      // Satın alma politikası
      s = st();
      final cash = s.company.cash;
      // 1) elemansız araç varsa aday al
      final uncrewed = s.vehicles.where((v) => !v.hasCrew).toList();
      for (final v in uncrewed) {
        final spec = balance.vehicles[v.type]!;
        final cand = st().candidates.where((c) => c.role == spec.crew).toList();
        if (cand.isNotEmpty && actions.hireStaff(cand.first.id)) {
          mark('ilk alım', t);
        }
      }
      // 2) filo: şantiye sınırı dolmamışken boştaki filo en iyi ihaleyi alamıyorsa
      //    eksik rolü al (peşin; yetmezse leasing).
      final open = st().activeJobs.length + st().finishedJobs.length;
      final maxSites = economy.siteCapacity(st());
      final best =
          (st().tenderBoard.where((x) => !x.invited).toList()
                ..sort((a, b) => b.tier.compareTo(a.tier)))
              .firstOrNull;
      if (best != null &&
          open < maxSites &&
          !economy.canTake(best, st()) &&
          st().vehicles.every((v) => v.hasCrew)) {
        final idleHaul = _idle(st(), balance, 'haul');
        final type = idleHaul < best.minHaul
            ? VehicleType.truck
            : VehicleType.excavator20;
        final price = economy.vehiclePrice(type);
        final reserve = (price * 0.2).round();
        if (cash > price + reserve) {
          if (actions.buyVehicle(type)) mark('ilk alım', t);
        } else if (cash > economy.leaseDownPayment(type) + reserve) {
          if (actions.buyVehicle(type, lease: true)) mark('ilk alım', t);
        }
      }
      // 3) yönetici kartı (önce muhasebeci, sonra şantiye şefi)
      for (final m in [ManagerType.accountant, ManagerType.siteChief]) {
        final c = economy.managerUpgradeCost(m, st());
        if (c != null &&
            st().manager(m).level == 0 &&
            st().company.stats.jobsCompleted >= 3 &&
            st().company.cash >
                c + economy.vehiclePrice(VehicleType.truck) * 1.5) {
          if (actions.upgradeManager(m)) mark('ilk yönetici kartı', t);
        }
      }
      // 4) yükseltme: kasa bol ise en ucuz yükseltme
      final ups = [
        for (final v in st().vehicles)
          if (!v.rented && economy.upgradeCost(v) != null)
            (v, economy.upgradeCost(v)!),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
      if (ups.isNotEmpty && st().company.cash > ups.first.$2 * 4) {
        if (actions.upgradeVehicle(ups.first.$1.id)) mark('ilk alım', t);
      }

      // 4b) ofis / garaj: kapasite dolduysa ve kasa bedelin 1,5 katıysa büyüt
      final openNow = st().activeJobs.length + st().finishedJobs.length;
      final oc = economy.officeUpgradeCost(st());
      if (oc != null &&
          (openNow >= economy.siteCapacity(st()) ||
              st().staff.length >= economy.staffCapacity(st())) &&
          st().company.cash > oc * 1.5) {
        if (actions.upgradeOffice()) {
          mark('ofis büyütüldü', t);
          progressEvent();
        }
      }
      final gc = economy.garageUpgradeCost(st());
      if (gc != null &&
          st().vehicles.length >= economy.vehicleCapacity(st()) &&
          st().company.cash > gc * 1.5) {
        if (actions.upgradeGarage()) progressEvent();
      }
      // 4c) konut projesi: açık en büyük tür; kasa arsa + aşamaların 1,3 katıyken başlat,
      //     bekleyen aşamayı kasa yetince başlat.
      for (final pr in st().constructions) {
        if (pr.buildingType != null &&
            !pr.phaseStarted &&
            (pr.phase == ConstructionPhase.foundation ||
                pr.phase == ConstructionPhase.structure ||
                pr.phase == ConstructionPhase.finishing) &&
            st().company.cash > economy.projectPhaseCost(pr, pr.phase) * 1.2) {
          if (actions.startProjectPhase(pr.id)) progressEvent();
        }
        if (pr.phase == ConstructionPhase.done)
          mark('ilk konut projesi bitti', t);
      }
      final activeProjects = st().constructions
          .where((c) => c.phase != ConstructionPhase.done)
          .length;
      if (activeProjects < 2) {
        final types = (balance.projects.subList('types').reversed)
            .map((x) => x.s('id'))
            .where((id) => economy.projectTypeUnlocked(id, st()))
            .toList();
        final district = st().company.unlockedRegionIds.first;
        for (final type in types) {
          final land = economy.projectLandCost(type, district);
          if (st().company.cash > land * 3) {
            if (actions.startProject(type, district) != null) {
              mark('ilk konut projesi', t);
              progressEvent();
            }
            break;
          }
        }
      }
      // 5) şube: kasa ve İtibar yetiyorsa yeni ilçe aç (bedelin 2 katı kasa varken)
      final bCash = economy.branchCashCost(st());
      final bRep = economy.branchReputationCost(st());
      if (st().company.cash > bCash * 2 &&
          st().holding.reputation >= bRep + 10) {
        final free = city.districts
            .map((d) => d.id)
            .where((id) => !st().company.unlockedRegionIds.contains(id))
            .toList();
        if (free.isNotEmpty &&
            actions.openBranch(free[rnd.nextInt(free.length)])) {
          mark('ilk şube', t);
          progressEvent();
        }
      }
      // 6) holding yatırımları (İtibar işlerden gelir; sıfırlama yok)
      while (true) {
        final opts = [
          for (final pk in HoldingPerk.values)
            if (economy.perkCost(pk, st().holding.perk(pk)) case final c?)
              (pk, c),
        ]..sort((a, b) => a.$2.compareTo(b.$2));
        if (opts.isEmpty || st().holding.reputation < opts.first.$2) break;
        if (!actions.buyPerk(opts.first.$1)) break;
        mark('ilk holding yatırımı', t);
        progressEvent();
      }

      // İlerleme olayları (durgunluk ölçümü): alım, seviye, sıra.
      final s2 = st();
      if (s2.company.stats.purchases != lastPurchases ||
          s2.company.level != lastLevel ||
          economy.playerRank(s2) != lastRank) {
        lastPurchases = s2.company.stats.purchases;
        lastLevel = s2.company.level;
        lastRank = economy.playerRank(s2);
        progressEvent();
      }

      // Dokun-kaz: ilk aktif işe
      final active = st().activeJobs;
      maxConcurrent = max(
        maxConcurrent,
        active.length + st().finishedJobs.length,
      );
      if (maxConcurrent >= 2) mark('ikinci şantiye açıldı', t);
      if (st().company.level >= 2) mark('(seviye 2)', t);
      if (st().company.level >= 3) mark('(seviye 3)', t);
      if (st().company.level >= 3) mark('sınıf F', t);
      if (st().company.level >= 5) mark('sınıf D', t);
      if (st().company.level >= 7) mark('sınıf B', t);
      if (active.isNotEmpty) {
        tapCarry += tapsPerSec;
        while (tapCarry >= 1) {
          actions.tapDig(active.first.id, avgCombo);
          tapCarry -= 1;
        }
      }

      if (t % 7200 == 0) {
        final x = st();
        snapshots.writeln(
          '  t=${(t ~/ 60).toString().padLeft(3)}dk kasa ${x.company.cash.toString().padLeft(10)} '
          'sv ${x.company.level} m3 ${x.company.totalDugM3.round()} iş ${x.company.stats.jobsCompleted} '
          'aktif ${x.activeJobs.map((j) => 'K${j.tier}:${(j.progress * 100).round()}%').join(',')} '
          'araç ${x.vehicles.length} eleman ${x.staff.length} borç ${x.vehicles.fold<int>(0, (a, v) => a + v.leaseRemaining)}',
        );
      }
      engine.advance(1);
      clock.ms += 1000;
      t += 1;

      final rank = economy.playerRank(st());
      if (startRank - rank >= 5) mark('sıralamada 5 basamak', t);
      if (st().company.unlockedRegionIds.length >= 4) mark('ilk şube', t);
    }

    String fmt(double? sec) {
      if (sec == null) return '—';
      final m = sec ~/ 60, s = (sec % 60).round();
      return '${m.toString().padLeft(3)}:${s.toString().padLeft(2, '0')}';
    }

    final targets = <String, String>{
      'ilk ihale kazanıldı': '0:30',
      'ilk hakediş': '1:30',
      'ilk alım': '3:00',
      'ikinci şantiye açıldı': '10:00',
      'Kademe 2 iş alındı': '10:00',
      'ilk yönetici kartı': '30:00',
      'sıralamada 5 basamak': '30:00',
      '(seviye 2)': '—',
      '(seviye 3)': '—',
      'Kademe 3 iş alındı': '1. gün',
      'ilk şube': '1. gün',
      'Kademe 5 iş alındı': '1. hafta',
      'ofis büyütüldü': '—',
      'ilk konut projesi': '—',
      'ilk konut projesi bitti': '—',
      'sınıf F': '—',
      'sınıf D': '—',
      'sınıf B': '—',
      'ilk holding yatırımı': '—',
    };
    final out = StringBuffer(
      '\nDENGE SİMÜLASYONU [$profile] (${simSeconds ~/ 3600} sa, dokunuş $tapsPerSec/sn, kombo x$avgCombo)\n',
    );
    targets.forEach((k, v) {
      out.writeln(
        '  ${k.padRight(24)} hedef ${v.padLeft(7)}   sim ${fmt(milestones[k])}',
      );
    });
    final end = st();
    out.writeln(
      '  en uzun durgunluk (1. saatten sonra): ${fmt(maxGap)} (bitiş ${fmt(maxGapAt)})\n'
      '  şube ${end.company.unlockedRegionIds.length - 3}, İtibar toplam ${end.holding.reputationEarned}, '
      'yatırım ${end.holding.perks.values.fold<int>(0, (a, b) => a + b)}\n'
      '  bitiş: kasa ${end.company.cash}, seviye ${end.company.level}, '
      'sıra ${economy.playerRank(end)}, araç ${end.vehicles.length}, '
      'iş ${end.company.stats.jobsCompleted}',
    );
    out.write(snapshots);
    // ignore: avoid_print
    print(out);
    File('build/balance_sim_$profile.txt')
      ..createSync(recursive: true)
      ..writeAsStringSync(out.toString());
  }
}

int _idle(GameState s, BalanceConfig b, String role) => s.vehicles
    .where((v) => v.hasCrew && v.isIdle && b.vehicles[v.type]!.role == role)
    .length;
