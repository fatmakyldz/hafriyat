// Ajan 2 — ihale ve doğrudan iş içeriği üretimi (Bölüm 15). Saf Dart: Flutter'a bağlı
// değil, testte doğrudan çağrılır. Akış (ne zaman duyurulur / kapanır) tender_flow.dart'ta.
import 'dart:math';

import '../../core/core.dart';

/// İşin geçtiği yer: İstanbul ilçesi (istanbul.json) ya da şehir verisi yoksa eski bölge.
class TenderPlace {
  const TenderPlace({
    required this.id,
    required this.priceMult,
    this.soilWeights = const {SoilType.clay: 1},
    this.neighborhoods = const [],
    this.narrowStreets = false,
  });

  factory TenderPlace.district(District d) => TenderPlace(
    id: d.id,
    priceMult: d.priceMult,
    soilWeights: d.soilWeights,
    neighborhoods: d.neighborhoods,
    narrowStreets: d.narrowStreets,
  );

  factory TenderPlace.region(RegionSpec r) =>
      TenderPlace(id: r.id, priceMult: r.priceMult);

  final String id;

  /// Verideki ilçe çarpanı (Economy verilmezse kullanılır).
  final double priceMult;
  final Map<SoilType, double> soilWeights;
  final List<String> neighborhoods;
  final bool narrowStreets;
}

class TenderBoardGenerator {
  TenderBoardGenerator(
    this.balance, {
    Random? random,
    this.rankOf,
    this.city,
    this.economy,
  }) : random = random ?? Random();

  final BalanceConfig balance;
  final Random random;

  /// Oyuncunun sıralamadaki yeri (economy.playerRank). Verilmezse mega ihale kapalıdır.
  final int Function(GameState state)? rankOf;

  /// İstanbul ilçeleri. Verilmezse (eski simülasyon) balance.json bölgeleri kullanılır.
  final CityConfig? city;

  /// İlçe ve zemin fiyat çarpanları. Verilmezse veri / balance.soil değerleri.
  final Economy? economy;

  // Tapu biçimi (gösterim): ada ve parsel aralığı.
  static const adaMin = 100; // num-ok
  static const adaMax = 3000; // num-ok
  static const parselMin = 1;
  static const parselMax = 60; // num-ok

  BalanceSection get _t => balance.tender;
  BalanceSection get _offers => balance.offers;

  // ── Fiyat ──────────────────────────────────────────────────────

  double districtMult(TenderPlace place) =>
      economy?.districtPriceMult(place.id) ?? place.priceMult;

  double soilMult(SoilType soil) =>
      economy?.soilPriceMult(soil) ??
      balance.soil.sub(soil.name).d('priceMult');

  /// hacim × birim fiyat × ilçe çarpanı × zemin çarpanı.
  int estimatedValue(
    TierSpec tier,
    TenderPlace place,
    double volumeM3,
    SoilType soil,
  ) => (volumeM3 * tier.unitPrice * districtMult(place) * soilMult(soil))
      .round();

  /// Doğrudan teklif bedeli: tahmini bedel × [priceMult] × (1 + müdavimlik bonusu).
  int offerPrice(int estimatedValue, double priceMult, {int loyalty = 0}) =>
      (estimatedValue * priceMult * (1 + loyaltyBonus(loyalty))).round();

  /// Müdavimlik fiyat bonusu: iş başına loyaltyPriceBonusPerJob, en fazla …Max.
  double loyaltyBonus(int loyalty) => min(
    max(loyalty, 0) * _offers.d('loyaltyPriceBonusPerJob'),
    _offers.d('loyaltyPriceBonusMax'),
  );

  // ── Kademe ve yer ──────────────────────────────────────────────

  int _crewed(GameState state, String role) => state.vehicles
      .where((v) => v.hasCrew && balance.vehicles[v.type]!.role == role)
      .length;

  /// Elemanlı filonun (meşgul olanlar dahil) ihalenin asgari filo şartını karşılayıp karşılamadığı.
  bool fleetCanMeet(GameState state, Tender t) =>
      _crewed(state, 'haul') >= t.minHaul && _crewed(state, 'dig') >= t.minDig;

  /// Mega kademe mi (balance.tender.megaTier ve üstü).
  bool isMega(int tier) => tier >= _t.i('megaTier');

  /// Mega ihale yalnızca sıralamada ilk megaUnlockRank içindeyken açılır.
  bool megaUnlocked(GameState state) {
    final rank = rankOf;
    return rank != null && rank(state) <= _t.i('megaUnlockRank');
  }

  /// Henüz açılmamış ilk kademenin unlockLevel'i (firma sınıfı); hepsi açıksa null.
  int? nextUnlockLevel(Company company) {
    int? next;
    for (final t in balance.tiers) {
      if (t.unlockLevel > company.level &&
          (next == null || t.unlockLevel < next)) {
        next = t.unlockLevel;
      }
    }
    return next;
  }

  /// Açılmış kademeler: unlockLevel ≤ şirket seviyesi.
  List<TierSpec> unlockedTiers(Company company) {
    final open = [
      for (final t in balance.tiers)
        if (t.unlockLevel <= company.level) t,
    ];
    return open.isEmpty ? [balance.tiers.first] : open;
  }

  /// Duyurulabilecek kademeler: açılmış kademeler, mega kilidi uygulanmış.
  List<TierSpec> availableTiers(GameState state) {
    final open = unlockedTiers(state.company);
    if (megaUnlocked(state)) return open;
    final normal = [
      for (final t in open)
        if (!isMega(t.tier)) t,
    ];
    return normal.isEmpty ? [balance.tiers.first] : normal;
  }

  /// Elemanlı filonun karşılayabildiği kademeler (doğrudan teklifler bunlardan gelir).
  List<TierSpec> feasibleTiers(GameState state) {
    final haul = _crewed(state, 'haul'), dig = _crewed(state, 'dig');
    return [
      for (final t in availableTiers(state))
        if (t.minHaul <= haul && t.minDig <= dig) t,
    ];
  }

  /// Karşılanabilen en yüksek kademe (hiçbiri yoksa ilk kademe).
  TierSpec feasibleTier(GameState state) {
    final ok = feasibleTiers(state);
    return ok.isEmpty ? balance.tiers.first : ok.last;
  }

  /// Kademe seçimi: küçük işler daha sık (ağırlık = tierWeightDecay^sıra).
  TierSpec pickTier(List<TierSpec> tiers) {
    final decay = _t.sub('arrival').d('tierWeightDecay');
    final weights = [for (var i = 0; i < tiers.length; i++) pow(decay, i)];
    final total = weights.fold<double>(0, (a, b) => a + b);
    var r = random.nextDouble() * total;
    for (var i = 0; i < tiers.length; i++) {
      r -= weights[i];
      if (r < 0) return tiers[i];
    }
    return tiers.last;
  }

  /// Oyuncunun çalıştığı yerler: company.unlockedRegionIds içindeki ilçeler.
  /// Şehir verisi varken seçilmiş ilçe yoksa boş (ilçe seçimi bekleniyor).
  List<TenderPlace> places(Company company) {
    final c = city;
    if (c != null) {
      return [
        for (final id in company.unlockedRegionIds)
          if (c.byId(id) case final d?) TenderPlace.district(d),
      ];
    }
    final open = [
      for (final r in balance.regions)
        if (company.unlockedRegionIds.contains(r.id)) TenderPlace.region(r),
    ];
    return open.isEmpty
        ? [TenderPlace.region(balance.region(balance.start.s('regionId')))]
        : open;
  }

  TenderPlace? placeById(Company company, String id) =>
      places(company).where((p) => p.id == id).firstOrNull;

  /// İlçenin zemin ağırlıklarından zemin seçer.
  SoilType pickSoil(TenderPlace place) {
    final total = place.soilWeights.values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return SoilType.clay;
    var r = random.nextDouble() * total;
    for (final s in SoilType.values) {
      r -= place.soilWeights[s] ?? 0;
      if (r < 0) return s;
    }
    return SoilType.clay;
  }

  int _between(int lo, int hi) => lo + random.nextInt(hi - lo + 1);

  double _uniform(double lo, double hi) => lo + (hi - lo) * random.nextDouble();

  // ── Üretim ─────────────────────────────────────────────────────

  /// Seçili ilçelerden birinde rastgele ihale ya da teklif. Yer yoksa null.
  /// [deadlineAtMs] son teklif / teklif geçerlilik anı. [soil] ve [neighborhood]
  /// verilirse (keşif teklifi) rastgele seçilmez.
  Tender? generate(
    GameState state,
    String id, {
    TierSpec? tier,
    TenderPlace? place,
    int nowMs = 0,
    int deadlineAtMs = 0,
    bool invited = false,
    double? offerPriceMult,
    int loyalty = 0,
    String? clientId,
    SoilType? soil,
    String? neighborhood,
  }) {
    final all = places(state.company);
    place ??= all.isEmpty ? null : all[random.nextInt(all.length)];
    if (place == null) return null;
    tier ??= pickTier(availableTiers(state));
    final jitter = _t.d('volumeJitter');
    final volume =
        (tier.volumeM3 * (1 + jitter * (2 * random.nextDouble() - 1)))
            .roundToDouble();
    final pickedSoil = soil ?? pickSoil(place);
    final value = estimatedValue(tier, place, volume, pickedSoil);
    return build(
      tier: tier,
      place: place,
      volumeM3: volume,
      soil: pickedSoil,
      id: id,
      neighborhood:
          neighborhood ??
          (place.neighborhoods.isEmpty
              ? null
              : place.neighborhoods[random.nextInt(
                  place.neighborhoods.length,
                )]),
      ada: _between(adaMin, adaMax),
      parsel: _between(parselMin, parselMax),
      announcedAtMs: nowMs,
      deadlineAtMs: deadlineAtMs,
      invitedPrice: invited
          ? offerPrice(
              value,
              offerPriceMult ??
                  _uniform(
                    _offers.d('priceMultMin'),
                    _offers.d('priceMultMax'),
                  ),
              loyalty: loyalty,
            )
          : null,
      clientId: clientId,
    );
  }

  /// Bedel ve süre hesabı (test edilir). [invitedPrice] verilirse doğrudan iş teklifidir.
  Tender build({
    required TierSpec tier,
    required TenderPlace place,
    required double volumeM3,
    required String id,
    SoilType soil = SoilType.clay,
    String? neighborhood,
    int ada = 0,
    int parsel = 0,
    int announcedAtMs = 0,
    int deadlineAtMs = 0,
    int? invitedPrice,
    String? clientId,
  }) => Tender(
    id: id,
    tier: tier.tier,
    regionId: place.id,
    volumeM3: volumeM3,
    durationSec: (tier.durationSec * volumeM3 / tier.volumeM3).round(),
    estimatedValue: estimatedValue(tier, place, volumeM3, soil),
    minHaul: tier.minHaul,
    minDig: tier.minDig,
    invited: invitedPrice != null,
    invitedPrice: invitedPrice,
    neighborhood: neighborhood,
    ada: ada,
    parsel: parsel,
    soil: soil,
    announcedAtMs: announcedAtMs,
    deadlineAtMs: deadlineAtMs,
    clientId: clientId,
  );

  // ── Simülasyon yardımcısı (test/sim; oyunda akış tender_flow.dart'tadır) ──

  int get _maxTenders => _t.sub('arrival').i('maxOpen');
  int get _maxOffers => _offers.i('maxOpen');

  /// Pano en fazla açık ihale / teklif sayısının altında mı.
  bool needsFill(List<Tender> board) =>
      board.where((t) => !t.invited).length < _maxTenders ||
      board.where((t) => t.invited).length < _maxOffers;

  /// Panoyu üst sınırlara kadar süresiz ihale ve tekliflerle doldurur (yalnızca denge
  /// simülasyonu kullanır; oyunda ihaleler seyrek duyurulur).
  List<Tender> fill(GameState state, String Function(String prefix) newId) {
    final normals = [
      for (final t in state.tenderBoard)
        if (!t.invited) t,
    ];
    final offers = [
      for (final t in state.tenderBoard)
        if (t.invited) t,
    ];
    while (normals.length < _maxTenders) {
      final t = generate(state, newId('tender'));
      if (t == null) break;
      normals.add(t);
    }
    while (offers.length < _maxOffers) {
      final t = generate(
        state,
        newId('tender'),
        invited: true,
        tier: feasibleTier(state),
      );
      if (t == null) break;
      offers.add(t);
    }
    return [...normals, ...offers];
  }
}
