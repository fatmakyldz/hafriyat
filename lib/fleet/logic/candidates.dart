// Ajan 4 — İş Gücü: günün adaylarının üretimi (saf Dart, rastgelelik enjekte edilir).
import 'dart:math';

import '../../core/core.dart';

/// Yerel takvim günü: epoch'tan bu yana gün sayısı (DailyState.dayIndex ile aynı ölçek).
/// Yerel gece yarısında değişir; yaz saati geçişinden etkilenmez.
int localDayIndex(int epochMs) {
  final local = DateTime.fromMillisecondsSinceEpoch(epochMs);
  final utcMidnight = DateTime.utc(local.year, local.month, local.day);
  return utcMidnight.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
}

/// Günün adaylarını üretir.
/// - Sayı: [count] (balance → staff.dailyCandidates).
/// - Yıldız: 1..[maxStars] eşit olasılık (balance → staff.maxStars).
/// - Rol: eşit olasılık; aday sayısı ≥ 2 ise her iki rolden en az biri bulunur
///   (oyuncu hem şoför hem operatör bulabilsin).
/// [newId] kayıtla çakışmayan kimlik verir (GameActions.newId).
List<Staff> generateCandidates({
  required int count,
  required int maxStars,
  required Random random,
  required String Function(String prefix) newId,
}) {
  if (count <= 0) return const [];
  const roles = StaffRole.values;
  final picked = [
    for (var i = 0; i < count; i++) roles[random.nextInt(roles.length)],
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
        stars: 1 + random.nextInt(maxStars < 1 ? 1 : maxStars),
      ),
  ];
}

/// Aday / eleman kimlik öneki.
const candidateIdPrefix = 'staff';

/// Bugünün adayları üretilmeli mi.
bool needsCandidates(GameState state, int today) =>
    state.candidatesDay != today;
