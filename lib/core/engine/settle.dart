// Ajan 1 — motorun ortak saf durum dönüşümleri (iş kapatma, eleman atama, şirket ilerlemesi).
// GameController ve çevrimdışı hesap (offline.dart) aynı kuralları buradan kullanır.
import 'dart:math' as math;

import '../config/balance.dart';
import '../contracts/economy.dart';
import '../models/models.dart';

/// Kazılan hacmi şirkete ve holding dönem hacmine (holding.runDugM3) ekler;
/// seviyeyi günceller. Aşama 6: sıralamaya bağlı ilçe açılması yok (Bölüm 15.1);
/// ilçeler yalnızca chooseHomeDistricts / openBranch ile eklenir.
GameState progressCompany(
  BalanceConfig balance,
  Economy economy,
  GameState s,
  double dug,
) {
  final c = s.company;
  final total = c.totalDugM3 + dug;
  final level = math.max(c.level, economy.companyLevelFor(total));
  return s.copyWith(
    company: c.copyWith(totalDugM3: total, level: level),
    holding: dug > 0
        ? s.holding.copyWith(runDugM3: s.holding.runDugM3 + dug)
        : null,
  );
}

/// Hakedişi alınan (inşaat dışı) bitmiş iş için İtibar (Economy.reputationForJob)
/// holding.reputation ve reputationEarned'e eklenir; job.clientId kayıtlı bir
/// işverense müdavimliği (loyalty) bir artar. collectPayment ve çevrimdışı tahsil kullanır.
GameState rewardFinishedJob(Economy economy, GameState s, Job job) {
  if (job.constructionId != null) return s;
  final rep = economy.reputationForJob(job, s);
  final h = s.holding;
  final clientId = job.clientId;
  final hasClient = clientId != null && s.clientById(clientId) != null;
  return s.copyWith(
    holding: rep > 0
        ? h.copyWith(
            reputation: h.reputation + rep,
            reputationEarned: h.reputationEarned + rep,
          )
        : null,
    clients: hasClient
        ? [
            for (final c in s.clients)
              c.id == clientId ? c.copyWith(loyalty: c.loyalty + 1) : c,
          ]
        : null,
  );
}

/// Bitmiş işi kapatır: leasing kesintisi borçlu araçlara dağıtılır, işin araçları
/// boşa çıkar, iş paid olur (eski paid işlerden yalnızca company.keepPaidJobs tutulur),
/// kasaya [cashDelta] eklenir (0'ın altına inmez), stats.jobsCompleted++.
/// [interstitial] true ise geçiş reklamı sayacı da artar (hakediş ekranı görülen işler).
GameState closeJob(
  BalanceConfig balance,
  GameState s,
  String jobId,
  PaymentBreakdown p, {
  required int cashDelta,
  bool interstitial = false,
}) {
  final i = s.jobs.indexWhere((j) => j.id == jobId);
  if (i < 0) return s;
  final job = s.jobs[i];

  var leaseLeft = p.leaseDeduction;
  final vehicles = <Vehicle>[];
  for (final v in s.vehicles) {
    var nv = v;
    if (leaseLeft > 0 && v.leaseRemaining > 0) {
      final take = math.min(leaseLeft, v.leaseRemaining);
      leaseLeft -= take;
      nv = nv.copyWith(leaseRemaining: v.leaseRemaining - take);
    }
    if (nv.jobId == job.id) nv = nv.copyWith(jobId: () => null);
    vehicles.add(nv);
  }

  final keep = balance.company.i('keepPaidJobs');
  final jobs = [...s.jobs]..[i] = job.copyWith(status: JobStatus.paid);
  var paidCount = jobs.where((j) => j.status == JobStatus.paid).length;
  jobs.removeWhere((j) {
    if (j.status != JobStatus.paid || paidCount <= keep) return false;
    paidCount--;
    return true;
  });

  final c = s.company;
  final stats = c.stats;
  return s.copyWith(
    vehicles: vehicles,
    jobs: jobs,
    jobsSinceInterstitial: interstitial
        ? s.jobsSinceInterstitial + 1
        : s.jobsSinceInterstitial,
    company: c.copyWith(
      cash: math.max<int>(0, c.cash + cashDelta),
      stats: stats.copyWith(
        jobsCompleted: stats.jobsCompleted + 1,
        totalEarned: stats.totalEarned + math.max<int>(0, cashDelta),
      ),
    ),
  );
}

/// construction.plots[plotIndex].buildSec
double buildSecFor(BalanceConfig balance, int plotIndex) =>
    balance.construction.subList('plots')[plotIndex].d('buildSec');

/// Müteahhitlik temel kazısı bitti: hakediş yok, giderler kasadan düşer, araçlar
/// boşalır, iş paid olur ve proje building'e geçer. [buildHeadStartSec] bitişten
/// sonra geçen süredir (çevrimdışı); kaba inşaat sayacına eklenir.
GameState closeConstructionJob(
  BalanceConfig balance,
  Economy economy,
  GameState s,
  String jobId, {
  double buildHeadStartSec = 0,
}) {
  final job = s.jobById(jobId);
  if (job == null || job.constructionId == null) return s;
  final p = economy.computePayment(job, s);
  var next = closeJob(balance, s, jobId, p, cashDelta: p.net);
  next = next.copyWith(
    constructions: [
      for (final c in next.constructions)
        if (c.id == job.constructionId)
          advanceBuilding(
            balance,
            c.copyWith(phase: ConstructionPhase.building, buildElapsedSec: 0),
            buildHeadStartSec,
          )
        else
          c,
    ],
  );
  return next;
}

/// Kaba inşaat sayacını ilerletir; buildSec'e varınca ready.
ConstructionProject advanceBuilding(
  BalanceConfig balance,
  ConstructionProject c,
  double dtSec,
) {
  if (c.phase != ConstructionPhase.building || dtSec <= 0) return c;
  final buildSec = buildSecFor(balance, c.plotIndex);
  final elapsed = math.min(buildSec, c.buildElapsedSec + dtSec);
  return c.copyWith(
    buildElapsedSec: elapsed,
    phase: elapsed >= buildSec ? ConstructionPhase.ready : null,
  );
}

/// Boştaki elemanları (vehicleId null) rolü eşleşen elemansız araçlara atar.
/// Önce boştaki araçlar, sonra işteki araçlar doldurulur. Değişiklik yoksa [s] döner.
GameState autoAssignCrew(BalanceConfig balance, GameState s) {
  var vehicles = s.vehicles;
  var staff = s.staff;
  var changed = false;
  for (var si = 0; si < staff.length; si++) {
    final st = staff[si];
    if (st.vehicleId != null) continue;
    int find(bool idle) => vehicles.indexWhere(
      (v) =>
          v.staffId == null &&
          v.isIdle == idle &&
          balance.vehicles[v.type]!.crew == st.role,
    );
    var vi = find(true);
    if (vi < 0) vi = find(false);
    if (vi < 0) continue;
    if (!changed) {
      vehicles = [...vehicles];
      staff = [...staff];
      changed = true;
    }
    vehicles[vi] = vehicles[vi].copyWith(staffId: () => st.id);
    staff[si] = st.copyWith(vehicleId: () => vehicles[vi].id);
  }
  return changed ? s.copyWith(vehicles: vehicles, staff: staff) : s;
}

/// Hacme uygun en büyük kademe (volumeM3 ≤ [volumeM3]); hiçbiri değilse ilk kademe.
int tierForVolume(BalanceConfig balance, double volumeM3) {
  var best = balance.tiers.first.tier;
  for (final t in balance.tiers) {
    if (t.volumeM3 <= volumeM3) best = t.tier;
  }
  return best;
}
