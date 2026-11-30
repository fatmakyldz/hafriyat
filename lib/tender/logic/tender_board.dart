// Ajan 2 — ihale panosu üretimi. Saf Dart: Flutter'a bağlı değil, testte doğrudan çağrılır.
import 'dart:math';

import '../../core/core.dart';

/// Panoyu balance.tender.boardSize normal ihale + invitedCount davetli işle tamamlar.
class TenderBoardGenerator {
  TenderBoardGenerator(this.balance, {Random? random})
    : random = random ?? Random();

  final BalanceConfig balance;
  final Random random;

  BalanceSection get _t => balance.tender;
  int get boardSize => _t.i('boardSize');
  int get invitedCount => _t.i('invitedCount');

  /// Pano eksik mi (normal ya da davetli).
  bool needsFill(List<Tender> board) =>
      board.where((t) => !t.invited).length < boardSize ||
      board.where((t) => t.invited).length < invitedCount;

  /// Eksikleri üretip yeni panoyu döndürür: önce normal ihaleler, sonra davetliler.
  /// Var olan ihaleler korunur. Eksik yoksa aynı içerik döner.
  List<Tender> fill(GameState state, String Function(String prefix) newId) {
    final normals = [
      for (final t in state.tenderBoard)
        if (!t.invited) t,
    ];
    final invited = [
      for (final t in state.tenderBoard)
        if (t.invited) t,
    ];
    while (normals.length < boardSize) {
      normals.add(generate(state, newId('tender')));
    }
    while (invited.length < invitedCount) {
      invited.add(
        generate(
          state,
          newId('tender'),
          invited: true,
          tier: feasibleTier(state),
        ),
      );
    }
    // Akış asla durmaz (Bölüm 3.1): filonun karşılayabildiği en az bir normal ihale olsun.
    // Yoksa en eskisi, karşılanabilir kademeden yenisiyle değiştirilir (Ajan 7 düzeltmesi).
    final feasible = feasibleTier(state);
    final canMeetAny =
        feasible.minHaul <= _crewed(state, 'haul') &&
        feasible.minDig <= _crewed(state, 'dig');
    if (canMeetAny &&
        normals.isNotEmpty &&
        !normals.any((t) => fleetCanMeet(state, t))) {
      normals[0] = generate(state, newId('tender'), tier: feasible);
    }
    return [...normals, ...invited];
  }

  int _crewed(GameState state, String role) => state.vehicles
      .where((v) => v.hasCrew && balance.vehicles[v.type]!.role == role)
      .length;

  /// Elemanlı filonun (meşgul olanlar dahil) ihalenin asgari filo şartını karşılayıp karşılamadığı.
  bool fleetCanMeet(GameState state, Tender t) =>
      _crewed(state, 'haul') >= t.minHaul && _crewed(state, 'dig') >= t.minDig;

  /// Açılmış kademeler içinde elemanlı filonun karşılayabildiği en yüksek kademe
  /// (hiçbiri yoksa ilk kademe).
  TierSpec feasibleTier(GameState state) {
    final haul = _crewed(state, 'haul'), dig = _crewed(state, 'dig');
    final ok = [
      for (final t in unlockedTiers(state.company))
        if (t.minHaul <= haul && t.minDig <= dig) t,
    ];
    return ok.isEmpty ? balance.tiers.first : ok.last;
  }

  /// Açılmış kademeler: unlockLevel ≤ şirket seviyesi.
  List<TierSpec> unlockedTiers(Company company) {
    final open = [
      for (final t in balance.tiers)
        if (t.unlockLevel <= company.level) t,
    ];
    return open.isEmpty ? [balance.tiers.first] : open;
  }

  /// Açılmış bölgeler (balance.json'da tanımlı olanlar). Hiç yoksa başlangıç bölgesi.
  List<RegionSpec> unlockedRegions(Company company) {
    final open = [
      for (final r in balance.regions)
        if (company.unlockedRegionIds.contains(r.id)) r,
    ];
    return open.isEmpty ? [balance.region(balance.start.s('regionId'))] : open;
  }

  Tender generate(
    GameState state,
    String id, {
    bool invited = false,
    TierSpec? tier,
  }) {
    final tiers = unlockedTiers(state.company);
    final regions = unlockedRegions(state.company);
    tier ??= tiers[random.nextInt(tiers.length)];
    final region = regions[random.nextInt(regions.length)];
    final jitter = _t.d('volumeJitter');
    final volume =
        (tier.volumeM3 * (1 + jitter * (2 * random.nextDouble() - 1)))
            .roundToDouble();
    return build(
      tier: tier,
      region: region,
      volumeM3: volume,
      id: id,
      invited: invited,
    );
  }

  /// Bedel ve süre hesabı (test edilir).
  Tender build({
    required TierSpec tier,
    required RegionSpec region,
    required double volumeM3,
    required String id,
    bool invited = false,
  }) {
    final value = estimatedValue(tier, region, volumeM3);
    return Tender(
      id: id,
      tier: tier.tier,
      regionId: region.id,
      volumeM3: volumeM3,
      durationSec: (tier.durationSec * volumeM3 / tier.volumeM3).round(),
      estimatedValue: value,
      minHaul: tier.minHaul,
      minDig: tier.minDig,
      invited: invited,
      invitedPrice: invited ? invitedPrice(value) : null,
    );
  }

  /// hacim × birim fiyat × bölge çarpanı.
  int estimatedValue(TierSpec tier, RegionSpec region, double volumeM3) =>
      (volumeM3 * tier.unitPrice * region.priceMult).round();

  /// Davetli iş bedeli: tahmini bedel × invitedPriceMult.
  int invitedPrice(int estimatedValue) =>
      (estimatedValue * _t.d('invitedPriceMult')).round();
}
