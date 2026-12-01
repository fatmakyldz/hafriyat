// Ajan 1 — balance.start'tan yeni oyun durumu.
import '../config/balance.dart';
import '../contracts/economy.dart';
import '../models/models.dart';

/// Yeni oyun: kasa, başlangıç araçları, araçlara otomatik atanmış elemanlar,
/// 4 yönetici kartı (level 0), 19 bot firma, başlangıç bölgesi. Pano boş (Ajan 2 doldurur).
/// Holding devri (prestige) aynı kurulumu kullanır: [cashMult] başlangıç kasası çarpanı
/// (1 + startCash yatırımı), [rivalScale] botların başlangıç hacmi çarpanı
/// (prestige.rivalScalePerReset ^ devir sayısı), [firstId] kimlik sayacının başlangıcı.
GameState newGameState(
  BalanceConfig balance,
  Economy economy,
  int nowMs, {
  double cashMult = 1,
  double rivalScale = 1,
  int firstId = 1,
}) {
  final start = balance.start;
  var nextId = firstId;
  String id(String prefix) => '${prefix}_${nextId++}';

  var vehicles = [
    for (final v in start.subList('vehicles'))
      Vehicle(
        id: id('veh'),
        type: VehicleType.values.byName(v.s('type')),
        rented: v.b('rented'),
      ),
  ];

  final staff = <Staff>[];
  for (final s in start.subList('staff')) {
    final role = StaffRole.values.byName(s.s('role'));
    final staffId = id('staff');
    final idx = vehicles.indexWhere(
      (v) => v.staffId == null && balance.vehicles[v.type]!.crew == role,
    );
    if (idx >= 0) {
      vehicles = [...vehicles]
        ..[idx] = vehicles[idx].copyWith(staffId: () => staffId);
    }
    staff.add(
      Staff(
        id: staffId,
        role: role,
        stars: s.i('stars'),
        vehicleId: idx >= 0 ? vehicles[idx].id : null,
      ),
    );
  }

  final r = balance.rivals;
  final initial = r.dList('initialM3');
  final growth = r.dList('growthPerSec');
  final rivals = [
    for (var i = 0; i < r.i('count'); i++)
      Rival(
        id: 'rival_${i + 1}',
        nameIndex: i + 1,
        totalDugM3: initial[i] * rivalScale,
        growthPerSec: growth[i],
      ),
  ];

  final draft = GameState(
    company: Company(
      cash: (start.i('cash') * cashMult).round(),
      level: economy.companyLevelFor(0),
      unlockedRegionIds: [start.s('regionId')],
    ),
    vehicles: vehicles,
    staff: staff,
    managers: [for (final t in ManagerType.values) ManagerCard(type: t)],
    tenderBoard: const [],
    jobs: const [],
    rivals: rivals,
    lastActiveAtMs: nowMs,
    nextId: nextId,
  );
  return draft.copyWith(
    company: draft.company.copyWith(
      unlockedRegionIds: mergeUnlockedRegions(
        balance,
        draft.company.unlockedRegionIds,
        economy.playerRank(draft),
      ),
    ),
  );
}

/// Açık bölgeler + sıralamayla yeni açılanlar (unlockRank ≥ rank). Kilit geri kapanmaz.
/// Değişiklik yoksa aynı liste nesnesini döndürür.
List<String> mergeUnlockedRegions(
  BalanceConfig balance,
  List<String> current,
  int rank,
) {
  List<String>? out;
  for (final region in balance.regions) {
    if (region.unlockRank >= rank && !current.contains(region.id)) {
      (out ??= [...current]).add(region.id);
    }
  }
  return out ?? current;
}
