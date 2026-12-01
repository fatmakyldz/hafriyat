// Ajan 5 — Merkez (dashboard) hesapları (Bölüm 16.1). Saf fonksiyonlar; arayüz yalnızca
// metne ve çizime çevirir. Testler: test/ui/dashboard_stats_test.dart.
import '../../core/core.dart';

/// Bir dönemin (ör. son 30 gün) toplamları.
class PeriodTotals {
  const PeriodTotals({
    this.income = 0,
    this.expenses = 0,
    this.jobs = 0,
    this.dugM3 = 0,
  });

  final int income;
  final int expenses;
  final int jobs;
  final double dugM3;

  int get net => income - expenses;

  @override
  bool operator ==(Object other) =>
      other is PeriodTotals &&
      other.income == income &&
      other.expenses == expenses &&
      other.jobs == jobs &&
      other.dugM3 == dugM3;

  @override
  int get hashCode => Object.hash(income, expenses, jobs, dugM3);
}

/// [today] dahil son [days] oyun gününün toplamı (ledger'da olmayan gün 0 sayılır).
PeriodTotals periodTotals(
  List<DayRecord> ledger, {
  required int today,
  required int days,
}) {
  final from = today - days + 1;
  var income = 0, expenses = 0, jobs = 0;
  var dug = 0.0;
  for (final d in ledger) {
    if (d.day < from || d.day > today) continue;
    income += d.income;
    expenses += d.expenses;
    jobs += d.jobsCompleted;
    dug += d.dugM3;
  }
  return PeriodTotals(
    income: income,
    expenses: expenses,
    jobs: jobs,
    dugM3: dug,
  );
}

/// Grafik serisi: [today]'e kadar (dahil) son [days] gün, eskiden yeniye, boş günler
/// sıfırla doldurulmuş. Oyun [days] günden gençse yalnızca 0..today döner.
List<DayRecord> chartSeries(
  List<DayRecord> ledger, {
  required int today,
  required int days,
}) {
  final from = (today - days + 1) < 0 ? 0 : today - days + 1;
  final byDay = <int, DayRecord>{};
  for (final d in ledger) {
    if (d.day < from || d.day > today) continue;
    final prev = byDay[d.day];
    byDay[d.day] = prev == null
        ? d
        : prev.add(
            income: d.income,
            expenses: d.expenses,
            jobs: d.jobsCompleted,
            dug: d.dugM3,
            reputation: d.reputation,
          );
  }
  return [
    for (var day = from; day <= today; day++) byDay[day] ?? DayRecord(day: day),
  ];
}

/// Seride hiç para hareketi var mı (yoksa grafik "ilk günler" durumunu gösterir).
bool seriesHasActivity(List<DayRecord> series) =>
    series.any((d) => d.income != 0 || d.expenses != 0);

/// Filo kullanımı: işe atanmış araç / toplam araç.
({int busy, int total}) fleetUsage(List<Vehicle> vehicles) =>
    (busy: vehicles.where((v) => !v.isIdle).length, total: vehicles.length);

/// 0..1 oran; payda 0 ise 0.
double ratio(num part, num whole) =>
    whole <= 0 ? 0 : (part / whole).clamp(0, 1).toDouble();

/// Açık şantiye sayısı: ödenmemiş (kazısı süren + hakediş bekleyen) işler;
/// konut hafriyatı dahil (Economy.siteCapacity ile aynı kapsam).
int openSiteCount(GameState s) =>
    s.jobs.where((j) => j.status != JobStatus.paid).length;

/// Başında elemanı olmayan araç sayısı.
int crewlessVehicleCount(GameState s) =>
    s.vehicles.where((v) => !v.hasCrew).length;

/// Bekleyenler: panodaki ihaleler, doğrudan teklifler ve hakediş bekleyen işler.
({int tenders, int offers, int payments}) pendingCounts(GameState s) => (
  tenders: s.tenderBoard.where((t) => !t.invited).length,
  offers: s.tenderBoard.where((t) => t.invited).length,
  payments: s.finishedJobs.length,
);

/// Ödülü alınmamış, tamamlanmış günlük görev sayısı.
int unclaimedMissionCount(GameState s) =>
    s.daily.missions.where((m) => !m.claimed && missionComplete(m, s)).length;

/// Bugün ücretsiz çark hakkı var mı. [today] yerel takvim günü (localDayIndex).
bool freeSpinReady(GameState s, {required int today, required int freePerDay}) {
  final used = s.daily.dayIndex == today ? s.daily.freeSpinsUsed : 0;
  return used < freePerDay;
}

enum DashboardAlertKind { crewless, sitesFull, garageFull, missions, wheel }

class DashboardAlert {
  const DashboardAlert(this.kind, {this.count = 0, this.total = 0});

  final DashboardAlertKind kind;
  final int count;
  final int total;

  /// Dokununca gidilecek sekme; null ise üst şeritteki simgeden açılır.
  ShellTab? get tab => switch (kind) {
    DashboardAlertKind.crewless => ShellTab.fleet,
    DashboardAlertKind.sitesFull ||
    DashboardAlertKind.garageFull => ShellTab.company,
    DashboardAlertKind.missions || DashboardAlertKind.wheel => null,
  };

  @override
  bool operator ==(Object other) =>
      other is DashboardAlert &&
      other.kind == kind &&
      other.count == count &&
      other.total == total;

  @override
  int get hashCode => Object.hash(kind, count, total);
}

/// Merkez uyarıları, önem sırasıyla.
List<DashboardAlert> dashboardAlerts(
  GameState s, {
  required int siteCapacity,
  required int vehicleCapacity,
  required bool wheelReady,
}) {
  final crewless = crewlessVehicleCount(s);
  final open = openSiteCount(s);
  final missions = unclaimedMissionCount(s);
  return [
    if (crewless > 0)
      DashboardAlert(DashboardAlertKind.crewless, count: crewless),
    if (open >= siteCapacity)
      DashboardAlert(
        DashboardAlertKind.sitesFull,
        count: open,
        total: siteCapacity,
      ),
    if (s.vehicles.length >= vehicleCapacity)
      DashboardAlert(
        DashboardAlertKind.garageFull,
        count: s.vehicles.length,
        total: vehicleCapacity,
      ),
    if (missions > 0)
      DashboardAlert(DashboardAlertKind.missions, count: missions),
    if (wheelReady) const DashboardAlert(DashboardAlertKind.wheel),
  ];
}

/// Firma sınıfı şartlarından birinin durumu.
class ClassRequirement {
  const ClassRequirement(this.current, this.target);

  final double current;
  final double target;

  bool get met => current >= target;
  double get progress => ratio(current, target);
  double get remaining => met ? 0 : target - current;
}

/// Bir sonraki sınıfa üç şart (m³, ciro, İtibar). [req] Economy.nextClassRequirements;
/// null ise (en üst sınıf) null döner. Ciro stats.totalEarned, İtibar
/// holding.reputationEarned (harcanan İtibar sınıf düşürmez).
({
  ClassRequirement dug,
  ClassRequirement turnover,
  ClassRequirement reputation,
})?
classRequirements(
  GameState s,
  ({double dugM3, int turnover, int reputation})? req,
) {
  if (req == null) return null;
  return (
    dug: ClassRequirement(s.company.totalDugM3, req.dugM3),
    turnover: ClassRequirement(
      s.company.stats.totalEarned.toDouble(),
      req.turnover.toDouble(),
    ),
    reputation: ClassRequirement(
      s.holding.reputationEarned.toDouble(),
      req.reputation.toDouble(),
    ),
  );
}

/// Son işler, en yeni üstte, en fazla [limit] kayıt.
List<JobRecord> recentJobs(List<JobRecord> history, {int? limit}) {
  final list = history.reversed.toList();
  return limit == null || list.length <= limit ? list : list.sublist(0, limit);
}

/// Aktif şantiyeler: kazısı sürenler önce (bitişe en yakın üstte), sonra hakediş bekleyenler.
List<Job> openSitesSorted(GameState s) {
  final list = s.jobs.where((j) => j.status != JobStatus.paid).toList();
  int rank(Job j) => j.status == JobStatus.finished ? 1 : 0;
  list.sort((a, b) {
    final r = rank(a).compareTo(rank(b));
    if (r != 0) return r;
    return ratio(b.dugM3, b.volumeM3).compareTo(ratio(a.dugM3, a.volumeM3));
  });
  return list;
}
