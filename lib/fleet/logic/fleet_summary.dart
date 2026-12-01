// Ajan 4 — Filo / İş Gücü ekranlarındaki "ne eksik" özeti (saf Dart, para hesabı yok).
import '../../core/core.dart';

/// balance.json → `vehicles.<tip>.role` değerleri.
const roleHaul = 'haul';
const roleDig = 'dig';

class FleetSummary {
  const FleetSummary({
    required this.idleHaul,
    required this.idleDig,
    required this.crewedHaul,
    required this.crewedDig,
    required this.crewlessVehicles,
    required this.idleDrivers,
    required this.idleOperators,
    required this.activeSites,
    required this.maxSites,
    required this.nextSiteTier,
    required this.targetTier,
  });

  /// Boşta ve elemanlı taşıyıcı / kazıcı (yeni işe hemen atanabilir).
  final int idleHaul;
  final int idleDig;

  /// Elemanlı tüm taşıyıcı / kazıcılar (işte ya da boşta).
  final int crewedHaul;
  final int crewedDig;

  /// Başında elemanı olmayan araç sayısı.
  final int crewlessVehicles;
  final int idleDrivers;
  final int idleOperators;
  final int activeSites;
  final int maxSites;

  /// Ek şantiye açılabiliyorsa ilk kademenin şartı (boştaki filoyla karşılaştırılır).
  final TierSpec? nextSiteTier;

  /// Elemanlı filonun henüz yetmediği ilk kademe (açık ya da bir sonraki seviyede açılacak).
  final TierSpec? targetTier;

  bool get canOpenAnotherSite => activeSites < maxSites;

  int get missingIdleHaul =>
      nextSiteTier == null ? 0 : _gap(nextSiteTier!.minHaul, idleHaul);
  int get missingIdleDig =>
      nextSiteTier == null ? 0 : _gap(nextSiteTier!.minDig, idleDig);

  int get missingTargetHaul =>
      targetTier == null ? 0 : _gap(targetTier!.minHaul, crewedHaul);
  int get missingTargetDig =>
      targetTier == null ? 0 : _gap(targetTier!.minDig, crewedDig);

  static int _gap(int need, int have) => need > have ? need - have : 0;

  static FleetSummary of(
    GameState state,
    BalanceConfig balance,
    Economy economy,
  ) {
    var idleHaul = 0, idleDig = 0, crewedHaul = 0, crewedDig = 0, crewless = 0;
    for (final v in state.vehicles) {
      if (!v.hasCrew) {
        crewless++;
        continue;
      }
      final role = balance.vehicles[v.type]!.role;
      if (role == roleHaul) {
        crewedHaul++;
        if (v.isIdle) idleHaul++;
      } else if (role == roleDig) {
        crewedDig++;
        if (v.isIdle) idleDig++;
      }
    }
    final idleStaff = state.staff.where((s) => s.vehicleId == null);
    final level = state.company.level;
    final tiers = [...balance.tiers]..sort((a, b) => a.tier.compareTo(b.tier));
    final target = tiers
        .where((t) => t.unlockLevel <= level + 1)
        .where((t) => t.minHaul > crewedHaul || t.minDig > crewedDig)
        .firstOrNull;
    // Şantiye kapasitesi merkez ofisten gelir (Bölüm 16.4).
    final maxSites = economy.siteCapacity(state);
    final active = state.activeJobs.length;
    return FleetSummary(
      idleHaul: idleHaul,
      idleDig: idleDig,
      crewedHaul: crewedHaul,
      crewedDig: crewedDig,
      crewlessVehicles: crewless,
      idleDrivers: idleStaff.where((s) => s.role == StaffRole.driver).length,
      idleOperators: idleStaff
          .where((s) => s.role == StaffRole.operator)
          .length,
      activeSites: active,
      maxSites: maxSites,
      nextSiteTier: active < maxSites ? tiers.firstOrNull : null,
      targetTier: target,
    );
  }
}

/// Garaj (araç) / ofis (eleman) doluluğu.
class CapacityUse {
  const CapacityUse(this.used, this.max);

  /// Garaj: sahip olunan + kiralık tüm araçlar.
  factory CapacityUse.vehicles(GameState state, Economy economy) =>
      CapacityUse(state.vehicles.length, economy.vehicleCapacity(state));

  /// Ofis: işe alınmış tüm elemanlar.
  factory CapacityUse.staff(GameState state, Economy economy) =>
      CapacityUse(state.staff.length, economy.staffCapacity(state));

  final int used;
  final int max;

  bool get full => used >= max;
}
