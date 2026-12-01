// Ajan 0 — dondurulmuş sözleşme. Uygulayan: Ajan 1 (core/engine/default_economy.dart).
import '../models/models.dart';

/// Saf hesap motoru: durumu DEĞİŞTİRMEZ, yalnızca hesaplar.
/// Tüm sayılar balance.json'dan gelir. Para hesabı yapan her metodun birim testi zorunludur.
abstract interface class Economy {
  /// İşe atanmış araçlarla (dokunmadan) kazı hızı, m³/sn.
  /// = min(kazıcı toplamı, taşıyıcı toplamı) × eleman yıldız hızı × yükseltme × yağmur.
  /// Başında elemanı olmayan araç sayılmaz.
  double autoDigRate(Job job, GameState state);

  /// Tek dokunuşta kazılan m³ (kombo çarpanı HARİÇ; çağıran çarpar).
  double tapBucketM3(Job job, GameState state);

  /// İş sürerken saniyelik gider (yakıt + maaş + kira), ₺/sn.
  double expensePerSec(Job job, GameState state);

  /// [tender] şu anki boştaki filoyla alınırsa tahmini toplam gider (₺).
  /// Süre = hacim / autoDigRate (dokunmadan). Döküm gideri dahil.
  /// İhale kâr göstergesi bununla hesaplanır; [computePayment] ile aynı formülü
  /// kullanmak zorundadır (Aşama 1 kabul: gösterge rengi gerçek kârla tutarlı).
  int estimateCost(Tender tender, GameState state);

  /// (teklif - gider) / teklif. teklif 0 ise -1.
  double profitMargin(int bid, int estimatedCost);

  /// Marj eşikleri balance.json → tender.profitGreenMinMargin / profitYellowMinMargin.
  ProfitLevel profitLevel(int bid, int estimatedCost);

  /// Biten işin hakediş dökümü (erken prim / geç kesinti, giderler, leasing kesintisi).
  PaymentBreakdown computePayment(Job job, GameState state);

  /// [tender] için atanacak boştaki, elemanlı araçlar. Şart sağlanmıyorsa boş liste.
  List<Vehicle> pickVehiclesFor(Tender tender, GameState state);

  /// Filo şartı sağlanıyor ve şantiye sınırı dolmamış mı.
  bool canTake(Tender tender, GameState state);

  /// Toplam kazılan hacme göre şirket seviyesi (1..5).
  int companyLevelFor(double totalDugM3);

  /// Seviyeye göre aynı anda yürütülebilecek şantiye sayısı.
  int maxConcurrentSites(int level);

  /// Oyuncunun sıralamadaki yeri, 1 = birinci.
  int playerRank(GameState state);

  // ── Aşama 2 eki ──────────────────────────────────────────────────

  int vehiclePrice(VehicleType type);

  /// Leasing peşinatı.
  int leaseDownPayment(VehicleType type);

  /// Bir sonraki seviyenin bedeli; azami seviyede null.
  int? upgradeCost(Vehicle vehicle);

  int hireCost(int stars);

  /// Kartın bir sonraki seviyesinin bedeli; azami seviyede null.
  int? managerUpgradeCost(ManagerType type, GameState state);

  int dumpSitePrice();

  /// Taş ocağı için bir sonraki seviye bedeli; azami seviyede null.
  int? quarryUpgradeCost(int currentLevel);

  /// Döküm sahası + taş ocağı pasif geliri, ₺/sn.
  double passiveIncomePerSec(GameState state);

  /// Müteahhitlik Belgesi açık mı (sıralamada construction.licenseRank ve üstü).
  bool contractorLicensed(GameState state);

  // ── Aşama 5 eki (v1.1) ───────────────────────────────────────────

  /// Holding devri şartı (prestige.minLevel ve prestige.maxRank).
  bool canPrestige(GameState state);

  /// Şimdi devredilse kazanılacak İtibar.
  int reputationFor(GameState state);

  /// Yatırımın bir sonraki seviyesinin İtibar bedeli; azamide null.
  int? perkCost(HoldingPerk perk, int currentLevel);

  /// Yatırımın şu anki etkisi (oran; ör. 0.10 = %10). Diğer Economy hesapları bunu uygular.
  double perkEffect(HoldingPerk perk, GameState state);

  /// Şu anki şirket seviyesinde gelen aday sayısı.
  int candidateCount(GameState state);

  // ── Aşama 6 eki (semtler, zemin, İtibar) ─────────────────────────

  /// İlçe fiyat çarpanı (istanbul.json); bilinmeyen ilçe 1.0.
  double districtPriceMult(String districtId);

  /// Zemin kazı hızı çarpanı (balance.json → soil.TÜR.speedMult). autoDigRate ve
  /// estimateCost bunu ve ilçenin döküm uzaklığını (dökümde km başına ek gider) uygular;
  /// dar sokaklı ilçede pickVehiclesFor tır seçmez.
  double soilSpeedMult(SoilType soil);

  /// Zeminin birim fiyat çarpanı (kayada daha yüksek bedel).
  double soilPriceMult(SoilType soil);

  /// Biten iş için kazanılan İtibar (balance.json → reputation).
  int reputationForJob(Job job, GameState state);

  /// Bir sonraki şubenin bedeli (balance.json → branches; açılmış ilçe sayısına göre artar).
  int branchCashCost(GameState state);
  int branchReputationCost(GameState state);

  // ── Aşama 7 eki (Bölüm 16) ───────────────────────────────────────

  /// Aynı anda yürütülebilecek şantiye sayısı (ofis seviyesinden; konut hafriyatı dahil).
  /// maxConcurrentSites(level) eski hesaptır; canTake ve arayüz bunu kullanır.
  int siteCapacity(GameState state);

  /// Garajın izin verdiği azami araç ve ofisin izin verdiği azami eleman.
  int vehicleCapacity(GameState state);
  int staffCapacity(GameState state);

  int? officeUpgradeCost(GameState state);
  int? garageUpgradeCost(GameState state);

  /// Firma sınıfı adı için indeks: company.level − 1 (0 = H … 7 = A).
  /// Bir sonraki sınıfın şartları; azami sınıfta null.
  ({double dugM3, int turnover, int reputation})? nextClassRequirements(
    GameState state,
  );

  /// Konut projesi hesapları (balance.json → projects).
  int projectLandCost(String buildingTypeId, String districtId);
  int projectPhaseCost(ConstructionProject project, ConstructionPhase phase);
  int projectUnitPrice(ConstructionProject project);
  bool projectTypeUnlocked(String buildingTypeId, GameState state);

  // ── Aşama 8 eki ──────────────────────────────────────────────────

  /// Keşif bedeli (çalışılmayan ilçede balance.survey.outsideMult katı).
  int surveyCost(GameState state, String districtId);
}
