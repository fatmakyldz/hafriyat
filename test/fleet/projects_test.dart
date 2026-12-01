// Ajan 4 — Projeler sekmesinin saf hesapları (sahte Economy değerleriyle).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/fleet/logic/projects.dart';

void main() {
  final balance = BalanceConfig.fromJsonString(
    File('assets/config/balance.json').readAsStringSync(),
  );

  ConstructionProject project({
    ConstructionPhase phase = ConstructionPhase.foundation,
    bool started = false,
    double elapsed = 0,
    String? type = 'apartman',
    int total = 12,
    int sold = 0,
    int revenue = 0,
    int spent = 0,
  }) => ConstructionProject(
    id: 'p',
    plotIndex: -1,
    jobId: 'j',
    phase: phase,
    buildElapsedSec: elapsed,
    buildingType: type,
    districtId: 'kadikoy',
    phaseStarted: started,
    unitsTotal: total,
    unitsSold: sold,
    revenue: revenue,
    spent: spent,
  );

  test('yapı türleri balance.json projects.types ile birebir', () {
    final raw = balance.projects.subList('types');
    final types = projectTypeSpecs(balance);
    expect(types.map((t) => t.id), raw.map((r) => r.s('id')));
    for (final (i, t) in types.indexed) {
      expect(t.units, raw[i].i('units'));
      expect(t.unlockLevel, raw[i].i('unlockLevel'));
      final phases = raw[i].sub('phases');
      for (final ph in projectPaidPhases) {
        expect(t.phaseSecs[ph], phases.dList(ph.name)[1].round());
      }
      expect(
        t.buildSec,
        projectPaidPhases.fold<int>(0, (a, ph) => a + t.phaseSecs[ph]!),
      );
    }
    expect(projectTypeSpec(balance, 'site')?.units, raw[2].i('units'));
    expect(projectTypeSpec(balance, null), isNull);
    expect(projectTypeSpec(balance, 'yok'), isNull);
  });

  test('yeni proje özeti: yatırım, hasılat, kâr, süre', () {
    const plan = ProjectPlan(
      landCost: 30000000,
      units: 12,
      unitPrice: 10000000,
      excavationCost: 2000000,
      phaseCosts: {
        ConstructionPhase.foundation: 9000000,
        ConstructionPhase.structure: 36000000,
        ConstructionPhase.finishing: 26000000,
      },
      phaseSecs: {
        ConstructionPhase.foundation: 360,
        ConstructionPhase.structure: 900,
        ConstructionPhase.finishing: 600,
      },
    );
    expect(plan.buildCost, 71000000);
    expect(plan.totalInvestment, 103000000);
    expect(plan.revenue, 120000000);
    expect(plan.profit, 17000000);
    expect(plan.returnOnInvestment, closeTo(17 / 103, 1e-9));
    expect(plan.buildSec, 1860);

    const empty = ProjectPlan(
      landCost: 0,
      units: 0,
      unitPrice: 0,
      excavationCost: 0,
      phaseCosts: {},
      phaseSecs: {},
    );
    expect(empty.returnOnInvestment, 0);
    expect(empty.profit, 0);
  });

  test('geçici proje Economy hesaplarına türü, ilçeyi ve daireyi taşır', () {
    final t = projectTypeSpec(balance, 'apartman')!;
    final p = previewProject(t, 'besiktas');
    expect(p.buildingType, 'apartman');
    expect(p.districtId, 'besiktas');
    expect(p.unitsTotal, t.units);
    expect(p.phase, ConstructionPhase.excavation);
    final probe = projectProbeTender(balance, t, 'besiktas');
    expect(probe.volumeM3, t.volumeM3);
    expect(probe.regionId, 'besiktas');
    expect(probe.minHaul, balance.tiers.first.minHaul);
    expect(probe.minDig, balance.tiers.first.minDig);
  });

  test('başlatamama nedeni önceliği: kilit → ilçe → kasa → şantiye → filo', () {
    ProjectBlock? r({
      bool unlocked = true,
      bool district = true,
      int cash = 100,
      int open = 0,
      int cap = 2,
      bool fleet = true,
    }) => projectBlockReason(
      typeUnlocked: unlocked,
      districtOpen: district,
      cash: cash,
      landCost: 100,
      openSites: open,
      siteCapacity: cap,
      fleetReady: fleet,
    );
    expect(r(), isNull);
    expect(
      r(unlocked: false, district: false, cash: 0, open: 2, fleet: false),
      ProjectBlock.locked,
    );
    expect(
      r(district: false, cash: 0, open: 2, fleet: false),
      ProjectBlock.district,
    );
    expect(r(cash: 99, open: 2, fleet: false), ProjectBlock.cash);
    expect(r(open: 2, fleet: false), ProjectBlock.sites);
    expect(r(fleet: false), ProjectBlock.fleet);
  });

  test('aşama sırası ve eski adların çevrilmesi', () {
    expect(stageIndex(ConstructionPhase.excavation), 0);
    expect(stageIndex(ConstructionPhase.done), projectStages.length - 1);
    expect(
      stageIndex(ConstructionPhase.building),
      stageIndex(ConstructionPhase.structure),
    );
    expect(
      stageIndex(ConstructionPhase.ready),
      stageIndex(ConstructionPhase.sales),
    );
  });

  test('bekleyen aşama: bedeli ödenmemiş temel / kaba / ince', () {
    expect(pendingPhase(project()), ConstructionPhase.foundation);
    expect(pendingPhase(project(started: true)), isNull);
    expect(
      pendingPhase(project(phase: ConstructionPhase.finishing)),
      ConstructionPhase.finishing,
    );
    expect(pendingPhase(project(phase: ConstructionPhase.excavation)), isNull);
    expect(pendingPhase(project(phase: ConstructionPhase.sales)), isNull);
    // Eski arsa projesinde bedel yok.
    expect(pendingPhase(project(type: null)), isNull);
  });

  test('eski arsa projesi satışa hazır: ready ya da türsüz sales', () {
    expect(
      legacyAwaitingSale(project(type: null, phase: ConstructionPhase.ready)),
      isTrue,
    );
    expect(
      legacyAwaitingSale(project(type: null, phase: ConstructionPhase.sales)),
      isTrue,
    );
    expect(
      legacyAwaitingSale(
        project(type: null, phase: ConstructionPhase.structure),
      ),
      isFalse,
    );
    expect(
      legacyAwaitingSale(project(phase: ConstructionPhase.sales)),
      isFalse,
    );
  });

  test('aşama ilerlemesi ve kalan süre', () {
    expect(
      phaseProgress(
        project(phase: ConstructionPhase.excavation),
        jobProgress: 0.4,
      ),
      0.4,
    );
    // Hafriyat işi bulunamazsa bitmiş sayılır.
    expect(phaseProgress(project(phase: ConstructionPhase.excavation)), 1);
    // Bedel ödenmeden süre işlemez.
    expect(phaseProgress(project(elapsed: 50), phaseSec: 100), 0);
    expect(
      phaseProgress(project(started: true, elapsed: 25), phaseSec: 100),
      0.25,
    );
    expect(
      phaseProgress(project(started: true, elapsed: 250), phaseSec: 100),
      1,
    );
    expect(
      phaseProgress(
        project(phase: ConstructionPhase.sales, sold: 3, total: 12),
      ),
      0.25,
    );
    expect(phaseProgress(project(phase: ConstructionPhase.done)), 1);
    expect(
      phaseProgress(
        project(type: null, phase: ConstructionPhase.building, elapsed: 30),
        phaseSec: 60,
      ),
      0.5,
    );
    expect(phaseRemainingSec(project(elapsed: 40.2), 100), 60);
    expect(phaseRemainingSec(project(elapsed: 140), 100), 0);
  });

  test('kalan aşama bedeli: içinde bulunulan (başlamadıysa) ve sonrakiler', () {
    int cost(ConstructionPhase ph) => switch (ph) {
      ConstructionPhase.foundation => 1,
      ConstructionPhase.structure => 10,
      ConstructionPhase.finishing => 100,
      _ => 1000,
    };
    expect(
      remainingPhaseCost(project(phase: ConstructionPhase.excavation), cost),
      111,
    );
    expect(remainingPhaseCost(project(), cost), 111);
    expect(remainingPhaseCost(project(started: true), cost), 110);
    expect(
      remainingPhaseCost(
        project(phase: ConstructionPhase.finishing, started: true),
        cost,
      ),
      0,
    );
    expect(
      remainingPhaseCost(project(phase: ConstructionPhase.sales), cost),
      0,
    );
  });

  test('tahmini kâr = hasılat + kalan konutlar − harcanan − kalan bedel', () {
    expect(
      projectEstimatedProfit(
        revenue: 30,
        unitsTotal: 12,
        unitsSold: 3,
        unitPrice: 10,
        spent: 70,
        remainingPhaseCost: 5,
      ),
      30 + 90 - 70 - 5,
    );
    // Satılan sayı toplamı aşsa da kalan konut negatif sayılmaz.
    expect(
      projectEstimatedProfit(
        revenue: 0,
        unitsTotal: 1,
        unitsSold: 2,
        unitPrice: 10,
        spent: 4,
        remainingPhaseCost: 0,
      ),
      -4,
    );
  });

  test('satış hızı ilçe çarpanıyla ve kalan gün', () {
    expect(
      salesPerDayFor(baseSalesPerDay: 2, districtMult: 1.5, exponent: 1),
      3,
    );
    expect(
      salesPerDayFor(baseSalesPerDay: 2, districtMult: 4, exponent: 0.5),
      4,
    );
    expect(salesDaysLeft(10, 3), 4);
    expect(salesDaysLeft(0, 3), 0);
    expect(salesDaysLeft(5, 0), isNull);
  });
}
