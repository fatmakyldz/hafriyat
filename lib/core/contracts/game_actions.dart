// Ajan 0 — dondurulmuş sözleşme. Uygulayan: Ajan 1 (core/engine/game_controller.dart).
import '../models/models.dart';

/// GameState'i değiştirmenin TEK yolu. Her çağrı durumu günceller ve
/// otomatik kaydı tetikler. Oyun saati (tick) motorun içindedir; modüller
/// tick çağırmaz.
///
/// Motorun tick içinde kendiliğinden yaptıkları:
/// - aktif işleri autoDigRate ile ilerletir, elapsedSec'i artırır
/// - dugM3 >= volumeM3 olunca işi [JobStatus.finished] yapar
/// - bot firmaları büyütür, şirket seviyesini ve açılan bölgeleri günceller
/// - playTimeSec'i artırır, periyodik kaydeder
/// - pasif geliri (döküm sahası, taş ocağı) kasaya ekler
/// - recordCombo'da daily.bestComboToday'i de günceller
/// - Şantiye Şefi varsa çevrimdışı süreyi işler ve pendingOffline yazar (açılış ve öne gelişte)
/// - Muhasebeci varsa biten işin hakedişini kendisi tahsil eder (collectPayment)
/// - inşaat projelerinin kaba inşaat sayacını ilerletir
/// - candidatesRefreshAtMs geldiyse adayları yeniler (Aşama 5; sekme açık olmasa da)
/// - holding.runDugM3'ü kazıldıkça artırır
/// - Aşama 7: oyun takvimini ilerletir (dayElapsedSec, clock.daySec'te gameDay++), her geliri ve
///   gideri o günün DayRecord'una işler (ledger, son dashboard.keepDays gün), biten her işi
///   jobHistory'ye yazar (son dashboard.keepJobs); sınıf (company.level) şartlar tutunca atlar;
///   proje aşama süresini işletir, satış aşamasında daireleri talebe göre satar.
/// - Aşama 6: collectPayment'ta İtibar kazandırır (Economy.reputationForJob) ve job.clientId
///   varsa işverenin müdavimliğini artırır; startJob tender.invited ise directJobsTaken++;
///   sellConstruction constructionsSold++. prestige() artık kullanılmaz (Bölüm 14).
abstract interface class GameActions {
  // ── İhale (Ajan 2) ──────────────────────────────────────────────

  /// Panoyu verilen listeyle değiştirir (eksilen ihaleleri tamamlamak için).
  void setTenderBoard(List<Tender> board);

  /// Kayıtla çakışmayan yeni kimlik: '${prefix}_$n'.
  String newId(String prefix);

  /// İhale kazanıldı ya da davetli iş kabul edildi. Economy.pickVehiclesFor ile
  /// araçları atar, ihaleyi panodan siler, stats.tendersWon'u artırır (davetli hariç).
  /// Dönüş: yeni Job id. Economy.canTake false ise null döner, durum değişmez.
  String? startJob(Tender tender, int contractPrice);

  /// İhale kaybedildi: panodan siler, stats.tendersLost'u artırır.
  void recordTenderLost(String tenderId);

  // ── Şantiye (Ajan 3) ────────────────────────────────────────────

  /// Dokun-kaz: tapBucketM3 × [combo] kadar kazar, stats.tapDigs++.
  /// Dönüş: gerçekten kazılan m³ (kalan hacimle sınırlı).
  double tapDig(String jobId, int combo);

  /// Altın kova / hurda / dolgu satışı gibi anlık nakit: kasaya ekler,
  /// job.bonusCash'e yazar. [goldenBucket] true ise stats.goldenBuckets++.
  void addJobBonusCash(String jobId, int amount, {bool goldenBucket = false});

  /// Ödüllü reklam "işi anında bitir": kalan hacmi kazılmış sayar, iş finished olur.
  /// Geçen süre değişmez (erken prim buna göre hesaplanır).
  void finishJobInstantly(String jobId);

  /// En iyi komboyu kaydeder (stats.bestCombo = max).
  void recordCombo(int combo);

  /// Şans kartı alanlarını değiştirir: volumeM3, contractPrice, paymentMult,
  /// rushDeadlineSec, slowUntilSec, slowMult, chanceCardShown. Diğer alanlara
  /// dokunan güncelleme motor tarafından yok sayılır.
  void modifyJob(String jobId, Job Function(Job job) update);

  /// Bitmiş işin hakedişini kasaya yatırır, araçları serbest bırakır, işi paid yapar,
  /// leasing kesintisini uygular. [multiplier] ödüllü reklam 2 katı içindir;
  /// yalnızca pozitif net'e uygulanır. Dönüş: uygulanan döküm.
  PaymentBreakdown collectPayment(String jobId, {int multiplier = 1});

  // ── Filo ve iş gücü (Ajan 4, Aşama 2) ───────────────────────────
  // Hepsi kasa yetmezse ya da şart sağlanmazsa false döner ve durumu değiştirmez.
  // Başarılı her alım stats.purchases++.

  /// Araç satın alır. [lease] true ise yalnızca peşinat (lease.downPaymentFraction)
  /// ödenir, kalanı leaseRemaining olur (faiz yok). Boştaki uygun eleman varsa otomatik atanır.
  bool buyVehicle(VehicleType type, {bool lease = false});

  /// Aracın seviyesini bir artırır (upgrades.maxLevel'e kadar).
  bool upgradeVehicle(String vehicleId);

  /// Kiralık aracı satın alıp sahiplenir (kira gideri biter, fiyat tam ödenir).
  bool buyOutRental(String vehicleId);

  /// Günün adaylarını yazar.
  void setCandidates(List<Staff> candidates, int dayIndex);

  /// Adayı işe alır (hireCost), adaylardan çıkarır, boştaki uygun araca otomatik atar.
  bool hireStaff(String candidateId);

  /// Yönetici kartını alır ya da bir seviye yükseltir (managers.maxLevel'e kadar).
  bool upgradeManager(ManagerType type);

  /// Döküm sahasını satın alır.
  bool buyDumpSite();

  /// Taş ocağını alır (0→1) ya da yükseltir.
  bool upgradeQuarry();

  /// İhale Uzmanı otomatik teklif ayarı.
  void setAutoBid({required bool enabled, required double minMargin});

  // ── Arayüz (Ajan 5) ─────────────────────────────────────────────

  void setTutorialStep(int step, {bool done = false});
  void updateSettings(GameSettings settings);

  // ── Gelir / bağlılık (Ajan 6, Aşama 3) ──────────────────────────

  void addCash(int amount);
  void setRemoveAds(bool value);
  void resetInterstitialCounter();

  /// Gün değişince yeni günlük durum (çark hakları, görevler) yazar.
  void setDaily(DailyState daily);

  /// Çark çevrildi: [ad] false ise freeSpinsUsed++, true ise adSpinsUsed++.
  /// Ödül ayrıca addCash ile verilir.
  void recordSpin({required bool ad});

  /// Tamamlanmış görevin ödülünü kasaya ekler, claimed yapar. Tamamlanmamışsa false.
  bool claimMission(String missionId);

  /// Bekleyen çevrimdışı özeti kasaya geçirir ([multiplier] ödüllü reklam 2 katı) ve siler.
  OfflineReport? takeOfflineReport({int multiplier = 1});

  void recordNotification();

  // ── Aşama 5 (v1.1) ──────────────────────────────────────────────

  /// Firma adı / logo / renk (Ajan 5). [asked] true: kimlik sorusu bir daha sorulmaz.
  void setIdentity(CompanyIdentity identity);

  /// Adayları hemen yeniler (ödüllü reklam — Ajan 4). Bir sonraki otomatik yenileme
  /// zamanı da baştan kurulur.
  void refreshCandidates();

  /// Holding devri (Ajan 5 arayüzü çağırır). Economy.canPrestige false ise false.
  /// Kazanılan İtibar holding.reputation'a eklenir; kasa, filo, eleman, işler, pano,
  /// şirket ilerlemesi ve günlük olmayan sayaçlar başlangıca döner (balance.start +
  /// startCash yatırımı); rakipler prestige.rivalScalePerReset ile güçlenir.
  /// Kimlik, ayarlar, başarımlar, satın alımlar (removeAds), holding korunur.
  bool prestige();

  /// Holding yatırımını bir seviye artırır (İtibar ile). Yetmezse/azamideyse false.
  bool buyPerk(HoldingPerk perk);

  /// Başarımı açar ve balance.json → achievements[id].reward ödülünü kasaya ekler.
  /// Zaten açıksa ya da tanımsızsa false (Ajan 6 çağırır).
  bool unlockAchievement(String id);

  // ── Aşama 6: semtler ve işverenler ──────────────────────────────

  /// İlk açılışta oyuncunun seçtiği çalışma ilçeleri (Ajan 5 seçim ekranı).
  /// company.unlockedRegionIds'i bunlarla kurar. Zaten seçilmişse değiştirmez, false döner.
  bool chooseHomeDistricts(List<String> districtIds);

  /// Yeni ilçede şube açar (Economy.branchCashCost + branchReputationCost). Yetmezse false.
  bool openBranch(String districtId);

  /// Yeni işvereni kaydeder (Ajan 2 doğrudan teklif üretirken). Aynı id varsa değiştirmez.
  void addClient(Client client);

  // ── Aşama 7: ofis, garaj, konut projeleri (Bölüm 16) ────────────

  /// Merkez ofisi bir seviye büyütür (Economy.officeUpgradeCost). Yetmezse/azamideyse false.
  bool upgradeOffice();

  /// Garajı bir seviye büyütür (Economy.garageUpgradeCost).
  bool upgradeGarage();

  /// Konut projesi başlatır: arsa bedelini öder (Economy.projectLandCost), hafriyat işini
  /// (constructionId'li Job) açar. Tür sınıfla kilitliyse, ilçe açık değilse, filo/kapasite
  /// yetmezse null. Dönüş: proje kimliği.
  String? startProject(String buildingTypeId, String districtId);

  /// Bekleyen aşamayı (temel / kaba / ince) başlatır: bedeli öder, süre işlemeye başlar.
  /// Hafriyat bitince proje foundation'a geçer ama bedel ödenene kadar beklemede kalır.
  bool startProjectPhase(String projectId);

  // ── Aşama 8: hafriyat keşfi ─────────────────────────────────────

  /// Mahalleye keşif ekibi gönderir (Economy.surveyCost; süre balance.survey.durationSec).
  /// Aynı mahallede süren ya da teklifi kullanılmamış keşif varsa, eşzamanlı keşif sınırı
  /// doluysa ya da kasa yetmezse false. Motor süre dolunca zemini (ilçe ağırlığıyla) yazar.
  bool startSurvey(String districtId, String neighborhood);

  /// Keşif teklifi üretildi (Ajan 2): offerUsed = true.
  void markSurveyOfferUsed(String districtId, String neighborhood);

  // ── Müteahhitlik (Ajan 4, Aşama 4, kesilebilir) ─────────────────

  /// Arsayı satın alır ve temel kazısı işini açar (filo şartı: canTake gibi).
  /// Dönüş: proje kimliği ya da null.
  String? buyPlot(int plotIndex);

  /// ready durumundaki projeyi satar, kasaya ekler.
  bool sellConstruction(String projectId);

  // ── Yaşam döngüsü ───────────────────────────────────────────────

  /// Bekletmeden kaydeder (uygulama arka plana geçerken).
  Future<void> flush();

  /// Kaydı siler, yeni oyun başlatır (Şirket → Ayarlar).
  Future<void> resetGame();
}
