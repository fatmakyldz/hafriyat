// Ajan 1 — aday üretimi (saf; rastgelelik enjekte edilir). Motor bunu tick'te,
// yeni oyunda, devirde ve refreshCandidates'te kullanır (HAFRIYAT_PATRONU.md 14.3).
import 'dart:math' as math;

import '../config/balance.dart';
import '../models/models.dart';

/// Aday / eleman kimlik öneki (hireStaff çakışmada aynı öneki kullanır).
const engineCandidateIdPrefix = 'staff';

/// Ağırlıklara göre yıldız (1..weights.length). Ağırlıklar boş ya da toplamı
/// sıfırsa 1 yıldız.
int weightedStars(List<double> weights, math.Random random) {
  final total = weights.fold<double>(0, (a, w) => a + math.max<double>(0, w));
  if (total <= 0) return 1;
  var roll = random.nextDouble() * total;
  for (var i = 0; i < weights.length; i++) {
    roll -= math.max<double>(0, weights[i]);
    if (roll < 0) return i + 1;
  }
  return weights.length;
}

/// [count] aday üretir: yıldız staff.candidateStarWeights ağırlıklarıyla, rol
/// staff.candidateDriverShare olasılıkla şoför (kalanı operatör). Aday sayısı ≥ 2 ise
/// her iki rolden en az biri bulunur. Kimlikler `staff_<n>`, [nextId]'den başlar.
/// Dönüş: adaylar ve kullanılmamış ilk kimlik sayacı.
({List<Staff> candidates, int nextId}) generateEngineCandidates({
  required BalanceConfig balance,
  required int count,
  required math.Random random,
  required int nextId,
}) {
  if (count <= 0) return (candidates: const <Staff>[], nextId: nextId);
  final staff = balance.staff;
  final weights = staff.dList('candidateStarWeights');
  final driverShare = staff.d('candidateDriverShare');
  const roles = StaffRole.values;
  final picked = [
    for (var i = 0; i < count; i++)
      random.nextDouble() < driverShare ? StaffRole.driver : StaffRole.operator,
  ];
  if (count >= roles.length) {
    for (final role in roles) {
      if (picked.contains(role)) continue;
      // Eksik rolü, tekrar eden bir rolün rastgele bir yerine koy.
      final donor = roles.firstWhere(
        (r) => picked.where((p) => p == r).length > 1,
      );
      final slots = [
        for (var i = 0; i < picked.length; i++)
          if (picked[i] == donor) i,
      ];
      picked[slots[random.nextInt(slots.length)]] = role;
    }
  }
  var n = nextId;
  final list = [
    for (final role in picked)
      Staff(
        id: '${engineCandidateIdPrefix}_${n++}',
        role: role,
        stars: weightedStars(weights, random),
      ),
  ];
  return (candidates: List<Staff>.unmodifiable(list), nextId: n);
}

/// Adayları yeniler: economy'nin verdiği [count] kadar yeni aday yazar ve bir sonraki
/// yenileme anını `nowMs + staff.candidateRefreshMin dk` kurar.
GameState refreshCandidatesState({
  required BalanceConfig balance,
  required GameState state,
  required int count,
  required math.Random random,
  required int nowMs,
}) {
  final gen = generateEngineCandidates(
    balance: balance,
    count: count,
    random: random,
    nextId: state.nextId,
  );
  final minutes = balance.staff.d('candidateRefreshMin');
  return state.copyWith(
    candidates: gen.candidates,
    nextId: gen.nextId,
    candidatesRefreshAtMs:
        nowMs + (minutes * Duration.millisecondsPerMinute).round(),
  );
}
