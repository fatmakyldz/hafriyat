// Ajan 4 — İş Gücü: günün adaylarının üretimi (saf Dart, rastgelelik enjekte edilir).
import 'dart:math';

import '../../core/core.dart';

/// Günün adaylarını üretir.
/// - Sayı: [count] (balance → staff.dailyCandidates).
/// - Yıldız: [starWeights] ağırlıklarıyla 1..starWeights.length
///   (balance → staff.candidateStarWeights; uzunluk staff.maxStars ile aynı).
/// - Rol: [driverShare] olasılıkla şoför, kalanı operatör
///   (balance → staff.candidateDriverShare); aday sayısı ≥ 2 ise her iki rolden
///   en az biri bulunur (oyuncu hem şoför hem operatör bulabilsin).
/// [newId] kayıtla çakışmayan kimlik verir (GameActions.newId).
/// Eski çağrı biçimi ([maxStars], ağırlıksız) eşit yıldız ve eşit rol olasılığıyla
/// çalışmaya devam eder; yeni kod [generateCandidatesFromBalance] kullanır.
List<Staff> generateCandidates({
  required int count,
  required Random random,
  required String Function(String prefix) newId,
  List<double>? starWeights,
  int? maxStars,
  double driverShare = 0.5,
}) {
  if (count <= 0) return const [];
  final weights =
      starWeights ?? List<double>.filled(max(1, maxStars ?? 1), 1);
  const roles = StaffRole.values;
  final picked = [
    for (var i = 0; i < count; i++)
      random.nextDouble() < driverShare ? StaffRole.driver : StaffRole.operator,
  ];
  if (count >= roles.length) {
    for (final role in roles) {
      if (picked.contains(role)) continue;
      // Eksik rolü, birden fazla tekrar eden bir rolün yerine koy.
      final counts = {
        for (final r in roles) r: picked.where((p) => p == r).length,
      };
      final donor = counts.entries.firstWhere((e) => e.value > 1).key;
      final slots = [
        for (var i = 0; i < picked.length; i++)
          if (picked[i] == donor) i,
      ];
      picked[slots[random.nextInt(slots.length)]] = role;
    }
  }
  return [
    for (final role in picked)
      Staff(
        id: newId(candidateIdPrefix),
        role: role,
        stars: pickWeightedStars(weights, random),
      ),
  ];
}

/// Ağırlıklara göre yıldız (1..weights.length). Ağırlıklar boş ya da toplamı
/// sıfırsa 1 yıldız.
int pickWeightedStars(List<double> weights, Random random) {
  final total = weights.fold<double>(0, (a, w) => a + max<double>(0, w));
  if (total <= 0) return 1;
  var roll = random.nextDouble() * total;
  for (var i = 0; i < weights.length; i++) {
    roll -= max<double>(0, weights[i]);
    if (roll < 0) return i + 1;
  }
  return weights.length;
}

/// balance → staff değerleriyle üretim (sekme yardımcısı ve testler aynı yolu kullanır).
List<Staff> generateCandidatesFromBalance(
  BalanceConfig balance, {
  required Random random,
  required String Function(String prefix) newId,
}) => generateCandidates(
  count: balance.staff.i('dailyCandidates'),
  starWeights: balance.staff.dList('candidateStarWeights'),
  driverShare: balance.staff.d('candidateDriverShare'),
  random: random,
  newId: newId,
);

/// Aday / eleman kimlik öneki.
const candidateIdPrefix = 'staff';

/// Bugünün adayları üretilmeli mi.
bool needsCandidates(GameState state, int today) =>
    state.candidatesDay != today;
