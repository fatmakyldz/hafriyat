// Ajan 6 — günlük görev üretimi (saf, birim testli).
import 'dart:math' as math;

import '../../core/core.dart';
import 'rewards.dart';

/// [dayIndex] günü için `missions.perDay` farklı türde görev üretir.
/// Hedef havuzdaki [targetMin, targetMax] aralığından (varsa targetStep katı),
/// baseline = missionCounter(type, state), ödül = rewardAsJobsWorth × tipik iş değeri.
List<Mission> generateMissions({
  required BalanceConfig balance,
  required GameState state,
  required int dayIndex,
  required math.Random random,
}) {
  final cfg = balance.missions;
  final pool = cfg.sub('pool');
  final types = [
    for (final t in MissionType.values)
      if (pool.has(t.name)) t,
  ]..shuffle(random);
  final count = math.min(cfg.i('perDay'), types.length);
  final reward = (cfg.d('rewardAsJobsWorth') * typicalJobValue(balance, state))
      .round();
  return [
    for (var i = 0; i < count; i++)
      Mission(
        id: 'mission_${dayIndex}_$i',
        type: types[i],
        target: _target(pool.sub(types[i].name), random),
        baseline: missionCounter(types[i], state),
        reward: reward,
      ),
  ];
}

int _target(BalanceSection s, math.Random random) {
  final lo = s.i('targetMin'), hi = s.i('targetMax');
  final step = s.has('targetStep') ? s.i('targetStep') : 1;
  final steps = (hi - lo) ~/ step;
  return lo + random.nextInt(steps + 1) * step;
}

/// Yeni günün durumu: çark hakları, en iyi kombo ve bildirim sayacı sıfırlanır.
DailyState newDailyState({
  required BalanceConfig balance,
  required GameState state,
  required int dayIndex,
  required math.Random random,
}) => DailyState(
  dayIndex: dayIndex,
  missions: generateMissions(
    balance: balance,
    state: state,
    dayIndex: dayIndex,
    random: random,
  ),
);

/// Holding devrinden sonraki günlük durum (devir günlük durumu sıfırlamaz).
/// Devir günlük olmayan sayaçları başa aldığı için görev baseline'ları yeni sayaca göre
/// kaydırılır: devirden önceki ilerleme korunur, görev kilitlenmez. Motor günlük durumu
/// da sıfırladıysa önceki günün durumu (çark hakları, görevler) geri yazılır.
/// Devir olmadıysa ya da korunacak gün yoksa null.
DailyState? dailyAfterPrestige({
  required GameState before,
  required GameState after,
}) {
  if (after.holding.resets <= before.holding.resets) return null;
  final base = after.daily.dayIndex == before.daily.dayIndex
      ? after.daily
      : before.daily;
  if (base.dayIndex < 0) return null;
  return base.copyWith(
    missions: [
      for (final m in base.missions)
        m.type == MissionType.reachCombo
            ? m
            : Mission(
                id: m.id,
                type: m.type,
                target: m.target,
                baseline:
                    missionCounter(m.type, after) - missionProgress(m, before),
                reward: m.reward,
                claimed: m.claimed,
              ),
    ],
  );
}
