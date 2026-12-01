// Ajan 5 — Merkez hesapları (lib/ui/dashboard/dashboard_stats.dart) ve sınıf hedefi.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/ui/dashboard/dashboard_stats.dart';
import 'package:hafriyat_patronu/ui/shell/next_goal.dart';

GameState _state({
  List<Vehicle> vehicles = const [],
  List<Staff> staff = const [],
  List<Job> jobs = const [],
  List<Tender> board = const [],
  List<DayRecord> ledger = const [],
  List<JobRecord> history = const [],
  int gameDay = 0,
  Company company = const Company(cash: 0),
  HoldingState holding = const HoldingState(),
  DailyState daily = const DailyState(),
}) => GameState(
  company: company,
  vehicles: vehicles,
  staff: staff,
  managers: const [],
  tenderBoard: board,
  jobs: jobs,
  rivals: const [],
  ledger: ledger,
  jobHistory: history,
  gameDay: gameDay,
  holding: holding,
  daily: daily,
);

Job _job(String id, JobStatus status, {double dug = 0, double volume = 100}) =>
    Job(
      id: id,
      tier: 1,
      regionId: 'kadikoy',
      volumeM3: volume,
      dugM3: dug,
      contractPrice: 1000,
      durationSec: 60,
      vehicleIds: const [],
      status: status,
    );

Tender _tender(String id, {bool invited = false}) => Tender(
  id: id,
  tier: 1,
  regionId: 'kadikoy',
  volumeM3: 100,
  durationSec: 60,
  estimatedValue: 1000,
  minHaul: 1,
  minDig: 1,
  invited: invited,
);

JobRecord _record(String id, int day) => JobRecord(
  jobId: id,
  tier: 1,
  regionId: 'kadikoy',
  contractPrice: 1000,
  net: 300,
  dugM3: 100,
  durationSec: 50,
  finishedDay: day,
);

void main() {
  group('periodTotals (bu ay = son monthDays gün)', () {
    final ledger = [
      const DayRecord(day: 3, income: 999, expenses: 1),
      const DayRecord(day: 10, income: 500, expenses: 200, jobsCompleted: 1),
      const DayRecord(day: 20, income: 300, expenses: 400, dugM3: 50),
      const DayRecord(day: 39, income: 100, expenses: 50, jobsCompleted: 2),
    ];

    test('pencere dışındaki günler sayılmaz, bugün dahil', () {
      final t = periodTotals(ledger, today: 39, days: 30);
      expect(t.income, 900);
      expect(t.expenses, 650);
      expect(t.net, 250);
      expect(t.jobs, 3);
      expect(t.dugM3, 50);
    });

    test('net negatif olabilir', () {
      final t = periodTotals(ledger, today: 20, days: 5);
      expect(t.net, -100);
    });

    test('boş ledger sıfır', () {
      expect(periodTotals(const [], today: 0, days: 30), const PeriodTotals());
    });
  });

  group('chartSeries', () {
    test('eksik günler sıfırla dolar, eskiden yeniye, en fazla days gün', () {
      final s = chartSeries(
        const [
          DayRecord(day: 1, income: 10),
          DayRecord(day: 4, expenses: 7),
        ],
        today: 5,
        days: 30,
      );
      expect(s.map((d) => d.day), [0, 1, 2, 3, 4, 5]);
      expect(s[1].income, 10);
      expect(s[4].expenses, 7);
      expect(seriesHasActivity(s), isTrue);
    });

    test('uzun oyunda son days gün', () {
      final s = chartSeries(const [], today: 100, days: 30);
      expect(s.length, 30);
      expect(s.first.day, 71);
      expect(s.last.day, 100);
      expect(seriesHasActivity(s), isFalse);
    });
  });

  group('kullanım ve sayılar', () {
    test('filo kullanımı: işe atanmış / toplam', () {
      const vehicles = [
        Vehicle(id: 'a', type: VehicleType.truck, jobId: 'j1'),
        Vehicle(id: 'b', type: VehicleType.truck),
        Vehicle(id: 'c', type: VehicleType.excavator20, jobId: 'j1'),
      ];
      final u = fleetUsage(vehicles);
      expect(u.busy, 2);
      expect(u.total, 3);
      expect(fleetUsage(const []).total, 0);
      expect(ratio(2, 0), 0);
      expect(ratio(3, 2), 1);
    });

    test('açık şantiye ve bekleyenler', () {
      final s = _state(
        jobs: [
          _job('a', JobStatus.active, dug: 10),
          _job('b', JobStatus.finished, dug: 100),
          _job('c', JobStatus.paid),
          _job('d', JobStatus.active, dug: 80),
        ],
        board: [_tender('t1'), _tender('t2'), _tender('o1', invited: true)],
      );
      expect(openSiteCount(s), 3);
      final p = pendingCounts(s);
      expect((p.tenders, p.offers, p.payments), (2, 1, 1));
      // Kazısı sürenler önce (en ilerlemiş üstte), hakediş bekleyen sonda.
      expect(openSitesSorted(s).map((j) => j.id), ['d', 'a', 'b']);
    });

    test('son işler en yeni üstte, sınırlı', () {
      final h = [_record('1', 1), _record('2', 2), _record('3', 3)];
      expect(recentJobs(h).map((r) => r.jobId), ['3', '2', '1']);
      expect(recentJobs(h, limit: 2).map((r) => r.jobId), ['3', '2']);
    });
  });

  group('uyarılar', () {
    test('elemansız araç, kapasite ve garaj dolu, çark', () {
      final s = _state(
        vehicles: const [
          Vehicle(id: 'a', type: VehicleType.truck, staffId: 's1'),
          Vehicle(id: 'b', type: VehicleType.truck),
        ],
        jobs: [_job('j', JobStatus.active)],
      );
      final alerts = dashboardAlerts(
        s,
        siteCapacity: 1,
        vehicleCapacity: 2,
        wheelReady: true,
      );
      expect(alerts.map((a) => a.kind), [
        DashboardAlertKind.crewless,
        DashboardAlertKind.sitesFull,
        DashboardAlertKind.garageFull,
        DashboardAlertKind.wheel,
      ]);
      expect(alerts.first.count, 1);
      expect(alerts[1].tab, ShellTab.company);
      expect(alerts.last.tab, isNull);
      expect(
        dashboardAlerts(
          _state(),
          siteCapacity: 1,
          vehicleCapacity: 4,
          wheelReady: false,
        ),
        isEmpty,
      );
    });

    test('ücretsiz çark günü', () {
      final used = _state(
        daily: const DailyState(dayIndex: 5, freeSpinsUsed: 1),
      );
      expect(freeSpinReady(used, today: 5, freePerDay: 1), isFalse);
      expect(freeSpinReady(used, today: 6, freePerDay: 1), isTrue);
    });
  });

  group('firma sınıfı', () {
    final balance = BalanceConfig.fromJsonString(
      File(BalanceConfig.assetPath).readAsStringSync(),
    );

    test('classRequirements üç şart; en üstte null', () {
      final s = _state(
        company: const Company(
          cash: 0,
          totalDugM3: 2500,
          stats: CompanyStats(totalEarned: 3000000),
        ),
        holding: const HoldingState(reputation: 1, reputationEarned: 5),
      );
      final r = classRequirements(s, (
        dugM3: 5000,
        turnover: 2000000,
        reputation: 10,
      ))!;
      expect(r.dug.progress, 0.5);
      expect(r.turnover.met, isTrue);
      expect(r.reputation.remaining, 5);
      expect(classRequirements(s, null), isNull);
    });

    test('sonraki hedef en geride kalan şartı gösterir', () {
      final c = balance.company;
      final m3 = c.dList('levelThresholdsM3')[1];
      final turnover = c.iList('levelTurnover')[1];
      final rep = c.iList('levelReputation')[1];
      final s = _state(
        company: Company(
          cash: 0,
          totalDugM3: m3 * 0.9,
          stats: CompanyStats(totalEarned: turnover ~/ 10),
        ),
        holding: HoldingState(reputationEarned: rep),
      );
      final goal = nextGoalFor(s, balance, 2);
      expect(goal.kind, NextGoalKind.level);
      expect(goal.target, 2);
      expect(goal.need, ClassNeed.turnover);
      expect(goal.remaining, (turnover - turnover ~/ 10).toDouble());
    });
  });
}
