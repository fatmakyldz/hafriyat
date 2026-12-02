// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get coreJobTier1 => 'Villa temeli';

  @override
  String get coreJobTier2 => 'Apartman temeli';

  @override
  String get coreJobTier3 => 'Site';

  @override
  String get coreJobTier4 => 'AVM / plaza';

  @override
  String get coreJobTier5 => 'Metro istasyonu';

  @override
  String get coreJobTier6 => 'Mega proje';

  @override
  String get coreRegionKartal => 'Kartal';

  @override
  String get coreRegionPendik => 'Pendik';

  @override
  String get coreRegionMaltepe => 'Maltepe';

  @override
  String get coreRegionKadikoy => 'Kadıköy';

  @override
  String get coreRegionSisli => 'Şişli';

  @override
  String get coreVehicleTruck => 'Damperli kamyon';

  @override
  String get coreVehicleTir => 'Tır';

  @override
  String get coreVehicleExcavator20 => 'Ekskavatör 20t';

  @override
  String get coreVehicleExcavator30 => 'Ekskavatör 30t';

  @override
  String get coreVehicleExcavator50 => 'Ekskavatör 50t';

  @override
  String get coreVehicleLoader => 'Loder';

  @override
  String get coreVehicleDozer => 'Dozer';

  @override
  String get coreStaffDriver => 'Şoför';

  @override
  String get coreStaffOperator => 'Operatör';

  @override
  String get coreManagerSiteChief => 'Şantiye Şefi';

  @override
  String get coreManagerAccountant => 'Muhasebeci';

  @override
  String get coreManagerTenderExpert => 'İhale Uzmanı';

  @override
  String get coreManagerLogisticsChief => 'Lojistik Şefi';

  @override
  String get coreBotCautious => 'Temkinli';

  @override
  String get coreBotStubborn => 'İnatçı';

  @override
  String get coreBotBluffer => 'Blöfçü';

  @override
  String get corePlayerCompany => 'Senin Firman';

  @override
  String get coreCurrency => '₺';

  @override
  String get coreMoneyThousand => 'Bin';

  @override
  String get coreMoneyMillion => 'Mn';

  @override
  String get coreMoneyBillion => 'Mr';

  @override
  String coreVolumeM3(String value) {
    return '$value m³';
  }

  @override
  String coreDurationMinSec(int min, int sec) {
    return '$min dk $sec sn';
  }

  @override
  String coreDurationSec(int sec) {
    return '$sec sn';
  }

  @override
  String get coreRivalName1 => 'Kepçe Kardeşler Hafriyat';

  @override
  String get coreRivalName2 => 'Toprakaltı Yapı';

  @override
  String get coreRivalName3 => 'Demirkova İnşaat';

  @override
  String get coreRivalName4 => 'Çukurbaşı Hafriyat';

  @override
  String get coreRivalName5 => 'Yamaç Kazı';

  @override
  String get coreRivalName6 => 'Bozkır Toprak İşleri';

  @override
  String get coreRivalName7 => 'Kırmızı Damper Lojistik';

  @override
  String get coreRivalName8 => 'Derinova Hafriyat';

  @override
  String get coreRivalName9 => 'Sarıkepçe Yapı';

  @override
  String get coreRivalName10 => 'Kayalı Tepe Kazı';

  @override
  String get coreRivalName11 => 'Altınkürek İnşaat';

  @override
  String get coreRivalName12 => 'Paletli Usta Hafriyat';

  @override
  String get coreRivalName13 => 'Dörtyol Toprak';

  @override
  String get coreRivalName14 => 'Mavi Kova Kazı';

  @override
  String get coreRivalName15 => 'Taşlıdere Hafriyat';

  @override
  String get coreRivalName16 => 'Gürkepçe Yapı';

  @override
  String get coreRivalName17 => 'Yokuşbaşı Hafriyat';

  @override
  String get coreRivalName18 => 'Tozduman Kazı';

  @override
  String get coreRivalName19 => 'Ufuk Damper';

  @override
  String get coreAppTitle => 'Hafriyat Patronu';

  @override
  String get fleetTitle => 'Filo';

  @override
  String get fleetWorkforceTitle => 'İş Gücü';

  @override
  String get fleetOwnedTitle => 'Filom';

  @override
  String get fleetOwnedEmpty => 'Henüz aracın yok.';

  @override
  String get fleetShopTitle => 'Satın al';

  @override
  String get fleetRoleHaul => 'Taşıyıcı';

  @override
  String get fleetRoleDig => 'Kazıcı';

  @override
  String get fleetRoleLoad => 'Yükleyici';

  @override
  String get fleetRolePush => 'İtici';

  @override
  String get fleetRoleLabel => 'Rolü';

  @override
  String get fleetStatLabel => 'Katkı';

  @override
  String fleetRateValue(String value) {
    return '$value m³/sn';
  }

  @override
  String fleetStatHaul(String rate) {
    return 'Taşıma $rate';
  }

  @override
  String fleetStatDig(String rate) {
    return 'Kazma $rate';
  }

  @override
  String fleetStatHaulBoost(String pct) {
    return 'Kamyon beklemesi −%$pct';
  }

  @override
  String fleetStatSiteBoost(String pct) {
    return 'Saha hızı +%$pct';
  }

  @override
  String fleetStatLevelBonus(String pct) {
    return 'Seviye katkısı +%$pct';
  }

  @override
  String get fleetLevelLabel => 'Seviye';

  @override
  String fleetLevelValue(int level, int max) {
    return '$level/$max';
  }

  @override
  String get fleetNextLevelLabel => 'Sonraki seviye';

  @override
  String get fleetCrewLabel => 'Eleman';

  @override
  String fleetCrewValue(String role, int stars) {
    return '$role $stars★';
  }

  @override
  String get fleetNoCrew => 'Eleman yok';

  @override
  String get fleetJobLabel => 'İş';

  @override
  String get fleetIdle => 'Boşta';

  @override
  String fleetOnJob(String job) {
    return 'İşte: $job';
  }

  @override
  String get fleetOwnershipLabel => 'Mülkiyet';

  @override
  String get fleetOwnedValue => 'Sahipsin';

  @override
  String get fleetRentedBadge => 'Kiralık';

  @override
  String get fleetLeaseBadge => 'Leasing';

  @override
  String fleetRentedHint(String amount) {
    return 'Kiralık araç çalıştığı her saniye $amount kira yazar. Satın alırsan kira biter. Kiradayken de yükseltebilirsin.';
  }

  @override
  String get fleetLeaseRemainingLabel => 'Kalan leasing';

  @override
  String fleetLeaseDeductionHint(String pct) {
    return 'Kalan tutar her hakedişten %$pct kesilerek ödenir. Faiz yok.';
  }

  @override
  String fleetCrewNeededHint(String role) {
    return 'Bu araç başında $role olmadan çalışmaz.';
  }

  @override
  String get fleetGoWorkforceButton => 'Eleman gerekli → İş Gücü';

  @override
  String get fleetGoFleetButton => 'Araç al → Filo';

  @override
  String fleetBuyOutButton(String price) {
    return 'Satın al · $price';
  }

  @override
  String fleetUpgradeButton(String price) {
    return 'Yükselt · $price';
  }

  @override
  String get fleetMaxLevelButton => 'En üst seviye';

  @override
  String get fleetMaxLevelReason => 'En üst seviyede.';

  @override
  String fleetBuyButton(String price) {
    return 'Peşin al · $price';
  }

  @override
  String fleetLeaseButton(String price) {
    return 'Leasing · $price';
  }

  @override
  String get fleetPriceLabel => 'Fiyat';

  @override
  String get fleetLeaseDownLabel => 'Leasing peşinatı';

  @override
  String get fleetLeaseRestLabel => 'Hakedişlerden kesilecek';

  @override
  String fleetLeaseHint(String down, String cut) {
    return 'Leasing: %$down peşinat, kalanı sonraki hakedişlerden %$cut kesilerek ödenir. Faiz, gecikme, haciz yok.';
  }

  @override
  String fleetBuyCrewHint(String role) {
    return 'Çalışması için bir $role gerekir; boşta varsa otomatik atanır.';
  }

  @override
  String get fleetLeaseOnlyHint =>
      'Peşine kasa yetmiyor, leasing ile alabilirsin.';

  @override
  String fleetNotEnoughCash(String amount) {
    return 'Kasa yetmiyor: $amount eksik.';
  }

  @override
  String get fleetActionFailed => 'İşlem yapılamadı.';

  @override
  String fleetSummarySites(int active, int max) {
    return 'Şantiye: $active/$max';
  }

  @override
  String fleetSummaryIdle(int haul, int dig) {
    return 'Boşta, elemanlı: $haul taşıyıcı · $dig kazıcı';
  }

  @override
  String fleetSummaryCrewless(int count) {
    return 'Elemansız araç: $count';
  }

  @override
  String fleetSummaryIdleStaff(int drivers, int operators) {
    return 'Boşta eleman: $drivers şoför · $operators operatör';
  }

  @override
  String fleetSummaryNextSite(int haul, int dig) {
    return 'Yeni şantiye için boşta eksik: $haul taşıyıcı · $dig kazıcı';
  }

  @override
  String fleetSummaryTarget(
    String tier,
    int haul,
    int dig,
    int missHaul,
    int missDig,
  ) {
    return '$tier için $haul taşıyıcı + $dig kazıcı gerekir (eksik: $missHaul + $missDig)';
  }

  @override
  String get fleetCandidatesTitle => 'Adaylar';

  @override
  String get fleetCandidatesEmpty => 'Aday kalmadı. Yenileri yolda.';

  @override
  String fleetCandidatesHint(int count) {
    return 'Her yenilemede $count aday gelir. Yıldız = hız.';
  }

  @override
  String fleetCandidatesNext(String time) {
    return 'Yeni adaylar: $time sonra';
  }

  @override
  String get fleetCandidatesSoon => 'Yeni adaylar geliyor…';

  @override
  String get fleetCandidatesAdButton => 'Reklam izle, hemen yenile';

  @override
  String get fleetCandidatesAdFailed =>
      'Reklam hazır değil, biraz sonra tekrar dene.';

  @override
  String get fleetStaffTitle => 'Elemanlarım';

  @override
  String get fleetStaffEmpty => 'Henüz elemanın yok.';

  @override
  String get fleetStaffIdle => 'Boşta';

  @override
  String get fleetStaffIdleHint =>
      'Uygun bir araç alınca bu eleman otomatik atanır.';

  @override
  String fleetStarsLabel(int stars) {
    return '$stars yıldız';
  }

  @override
  String get fleetStarsLabelShort => 'Yıldız';

  @override
  String get fleetSpeedLabel => 'Hız';

  @override
  String fleetSpeedValue(String mult) {
    return '×$mult';
  }

  @override
  String get fleetWageLabel => 'Maaş (çalışırken)';

  @override
  String fleetPerSecValue(String amount) {
    return '$amount/sn';
  }

  @override
  String get fleetHireCostLabel => 'İşe alma bedeli';

  @override
  String fleetHireButton(String price) {
    return 'İşe al · $price';
  }

  @override
  String get fleetHireAutoAssign =>
      'İşe alınca boştaki uygun araca otomatik atanır.';

  @override
  String fleetHireNoSeat(String role) {
    return '$role bekleyen boş araç yok; eleman araç alınana kadar boşta bekler.';
  }

  @override
  String get fleetVehicleLabel => 'Araç';

  @override
  String get fleetManagersTitle => 'Yönetici kartları';

  @override
  String get fleetManagerLocked => 'Yok';

  @override
  String get fleetManagerNowLabel => 'Şimdiki etki';

  @override
  String get fleetManagerOnBuyLabel => 'Alınca';

  @override
  String fleetManagerBuyButton(String price) {
    return 'Al · $price';
  }

  @override
  String fleetManagerEffectSiteChief(int hours) {
    return 'Saha dokunmadan da tam hızda çalışır; oyun kapalıyken işler $hours saate kadar ilerler.';
  }

  @override
  String fleetManagerEffectAccountant(String pct) {
    return 'Hakediş kendiliğinden kasaya girer, giderler %$pct düşer.';
  }

  @override
  String get fleetManagerEffectTenderExpert =>
      'Belirlediğin asgari kâr marjıyla ihalelere otomatik girer.';

  @override
  String fleetManagerEffectLogistics(String pct) {
    return 'Kamyon tur süresi kısalır: taşıma +%$pct.';
  }

  @override
  String get fleetDumpSiteTitle => 'Döküm sahası';

  @override
  String fleetDumpSiteDescription(String cost) {
    return 'Her işte döküm gideri ($cost/m³) sıfırlanır, başka firmaların dökümünden pasif gelir gelir.';
  }

  @override
  String get fleetQuarryTitle => 'Taş ocağı';

  @override
  String get fleetQuarryDescription =>
      'Mıcır ve kum satar: her seviyede pasif gelir artar.';

  @override
  String get fleetPassiveIncomeLabel => 'Pasif gelir';

  @override
  String get fleetTotalPassiveLabel => 'Toplam pasif gelir';

  @override
  String fleetPlotTitle(int number) {
    return 'Arsa $number';
  }

  @override
  String get fleetPlotSaleLabel => 'Satış bedeli';

  @override
  String get fleetPlotBlockSites => 'Şantiye sınırı dolu: önce bir işi bitir.';

  @override
  String fleetPlotBlockFleet(int haul, int dig) {
    return 'Boşta, elemanlı en az $haul taşıyıcı ve $dig kazıcı gerekli.';
  }

  @override
  String fleetPhaseDugValue(String pct) {
    return 'Kazılan: %$pct';
  }

  @override
  String get fleetGoSiteButton => 'Şantiyeye git';

  @override
  String fleetBuildRemaining(String time) {
    return 'Kalan süre: $time';
  }

  @override
  String fleetSellButton(String price) {
    return 'Sat · $price';
  }

  @override
  String fleetVehiclesCapacity(int used, int max) {
    return 'Araçlar $used/$max (garaj)';
  }

  @override
  String fleetStaffCapacity(int used, int max) {
    return 'Elemanlar $used/$max (ofis)';
  }

  @override
  String fleetSitesCapacity(int used, int max) {
    return 'Şantiye $used/$max (ofis)';
  }

  @override
  String fleetGarageFull(int used, int max) {
    return 'Garaj dolu: $used/$max araç. Yeni araç için garajı büyüt.';
  }

  @override
  String fleetOfficeFull(int used, int max) {
    return 'Ofis dolu: $used/$max eleman. Yeni eleman için ofisi büyüt.';
  }

  @override
  String get fleetGoGarageButton => 'Şirket → Garajı büyüt';

  @override
  String get fleetGoOfficeButton => 'Şirket → Ofisi büyüt';

  @override
  String get fleetProjectsTitle => 'Projeler';

  @override
  String get fleetMyProjectsTitle => 'Projelerim';

  @override
  String get fleetNewProjectSection => 'Yeni proje';

  @override
  String get fleetProjectsEmptyTitle => 'İlk konut projeni başlat';

  @override
  String get fleetProjectsEmptyBody =>
      'Arsayı al, temeli kendi filonla kaz, katları çık, daireleri sat. Aşağıdan bir yapı türü seç.';

  @override
  String fleetProjectType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'villa': 'Villa',
      'apartman': 'Apartman',
      'site': 'Site',
      'rezidans': 'Rezidans',
      'other': 'Konut',
    });
    return '$_temp0';
  }

  @override
  String fleetStage(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'excavation': 'Hafriyat',
      'foundation': 'Temel',
      'structure': 'Kaba',
      'finishing': 'İnce',
      'sales': 'Satış',
      'other': 'Bitti',
    });
    return '$_temp0';
  }

  @override
  String fleetStageLong(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'excavation': 'Hafriyat',
      'foundation': 'Temel',
      'structure': 'Kaba inşaat',
      'finishing': 'İnce işler',
      'sales': 'Satış',
      'other': 'Bitti',
    });
    return '$_temp0';
  }

  @override
  String fleetStartPhaseButton(String phase, String price) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'foundation': 'Temeli başlat',
      'structure': 'Kaba inşaatı başlat',
      'other': 'İnce işleri başlat',
    });
    return '$_temp0 · $price';
  }

  @override
  String fleetStartProjectButton(String price) {
    return 'Projeyi başlat · $price';
  }

  @override
  String fleetNewProjectTitle(String type) {
    return '$type projesi';
  }

  @override
  String get fleetNewProjectHint =>
      'Arsa bedeli şimdi ödenir; her aşamanın bedeli o aşama başlarken. Hafriyat şantiye olarak açılır ve kendi filonla kazılır.';

  @override
  String fleetProjectMoneyLine(String spent, String revenue, String profit) {
    return 'Harcanan $spent · Hasılat $revenue · Tahmini kâr $profit';
  }

  @override
  String fleetUnitsSold(int sold, int total) {
    return '$sold/$total konut satıldı';
  }

  @override
  String fleetUnitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count konut',
    );
    return '$_temp0';
  }

  @override
  String fleetClassLetter(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '1': 'H',
      '2': 'G',
      '3': 'F',
      '4': 'E',
      '5': 'D',
      '6': 'C',
      '7': 'B',
      'other': 'A',
    });
    return '$_temp0';
  }

  @override
  String fleetClassRequired(String cls) {
    return '$cls sınıfı gerekir';
  }

  @override
  String get fleetAwaitingBadge => 'Bedel bekliyor';

  @override
  String get fleetAddressLabel => 'Adres';

  @override
  String get fleetStageLabel => 'Aşama';

  @override
  String get fleetUnitsLabel => 'Konut sayısı';

  @override
  String get fleetUnitPriceLabel => 'Konut fiyatı';

  @override
  String get fleetSalesSpeedLabel => 'Satış hızı';

  @override
  String fleetSalesSpeedValue(String rate) {
    return '≈ $rate konut/gün';
  }

  @override
  String get fleetUnitsLeftLabel => 'Kalan konut';

  @override
  String get fleetSalesEtaLabel => 'Tahmini bitiş';

  @override
  String fleetDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String fleetDaysApproxValue(int count) {
    return '≈ $count gün';
  }

  @override
  String get fleetSpentLabel => 'Harcanan';

  @override
  String get fleetRevenueLabel => 'Hasılat';

  @override
  String get fleetRemainingCostLabel => 'Kalan aşama bedeli';

  @override
  String get fleetEstProfitLabel => 'Tahmini kâr';

  @override
  String fleetEstProfitValue(String profit, String pct) {
    return '$profit (%$pct)';
  }

  @override
  String get fleetPendingPhaseHint => 'Bedeli ödeyince süre işlemeye başlar.';

  @override
  String get fleetProjectDoneNote => 'Proje tamamlandı: tüm konutlar satıldı.';

  @override
  String get fleetSalesHint =>
      'Konutlar ilçe fiyatına ve talebe göre zamanla satılır; hasılat kasaya girer.';

  @override
  String get fleetDistrictMultLabel => 'İlçe fiyat çarpanı';

  @override
  String fleetMultValue(String mult) {
    return '×$mult';
  }

  @override
  String get fleetLandCostLabel => 'Arsa bedeli';

  @override
  String get fleetExcavationLabel => 'Hafriyat (kendi filon)';

  @override
  String get fleetTotalInvestmentLabel => 'Toplam yatırım';

  @override
  String get fleetEstRevenueLabel => 'Tahmini hasılat';

  @override
  String get fleetBuildTimeLabel => 'İnşaat süresi';

  @override
  String get fleetProjectBlockDistrict => 'Bu ilçede çalışmıyorsun.';

  @override
  String get metaWheelTitle => 'Günlük Çark';

  @override
  String get metaWheelTooltip => 'Günlük çark';

  @override
  String get metaWheelSpinFree => 'Bedava çevir';

  @override
  String get metaWheelSpinAd => 'Reklam izle, çevir';

  @override
  String metaWheelFreeLeft(int n) {
    return 'Bedava çevirme: $n';
  }

  @override
  String metaWheelAdLeft(int n) {
    return 'Reklamlı çevirme: $n';
  }

  @override
  String get metaWheelNoSpins => 'Bugünlük hakların bitti. Yarın yine gel!';

  @override
  String get metaWheelWon => 'Şirket kasasına prim eklendi';

  @override
  String metaWheelNextFree(String time) {
    return 'Sıradaki bedava çevirme: $time';
  }

  @override
  String get metaAdNotReady => 'Reklam hazır değil, biraz sonra tekrar dene.';

  @override
  String get metaClose => 'Kapat';

  @override
  String get metaMissionsTitle => 'Günlük Görevler';

  @override
  String get metaMissionsTooltip => 'Günlük görevler';

  @override
  String get metaMissionsHint =>
      'Görevi tamamla, ödülünü al. Her gün yeni görevler.';

  @override
  String metaMissionsResetIn(String time) {
    return 'Yeni görevler: $time';
  }

  @override
  String metaMissionWinTenders(int n) {
    return '$n ihale kazan';
  }

  @override
  String metaMissionDigM3(String volume) {
    return '$volume kaz';
  }

  @override
  String metaMissionReachCombo(int n) {
    return 'x$n komboya ulaş';
  }

  @override
  String metaMissionCompleteJobs(int n) {
    return '$n iş tamamla';
  }

  @override
  String metaMissionGoldenBuckets(int n) {
    return '$n altın kova yakala';
  }

  @override
  String metaMissionProgress(String done, String target) {
    return '$done / $target';
  }

  @override
  String get metaMissionClaim => 'Al';

  @override
  String get metaMissionClaimed => 'Alındı';

  @override
  String get metaMissionReward => 'Ödül';

  @override
  String get metaShopTitle => 'Dükkân';

  @override
  String get metaShopTooltip => 'Dükkân';

  @override
  String get metaRemoveAdsTitle => 'Reklamları Kaldır';

  @override
  String get metaRemoveAdsBody =>
      'Geçiş reklamları tamamen kalkar. Ödüllü reklamlar isteğe bağlı kalır: 2 kat hakediş gibi ödülleri yine izleyerek alabilirsin.';

  @override
  String get metaRemoveAdsBuy => 'Satın al';

  @override
  String metaRemoveAdsBuyPrice(String price) {
    return 'Satın al · $price';
  }

  @override
  String get metaRemoveAdsOwned => 'Reklamlar kaldırıldı';

  @override
  String get metaRestore => 'Satın alımları geri yükle';

  @override
  String get metaRestoreDone => 'Satın alımın geri yüklendi.';

  @override
  String get metaRestoreNone => 'Geri yüklenecek satın alım bulunamadı.';

  @override
  String get metaBuyDone => 'Teşekkürler! Reklamlar kaldırıldı.';

  @override
  String get metaBuyFailed => 'Satın alım tamamlanmadı.';

  @override
  String get metaPrivacyOptions => 'Gizlilik seçenekleri';

  @override
  String get metaOfflineTitle => 'Sen yokken';

  @override
  String get metaOfflineDuration => 'Geçen süre';

  @override
  String get metaOfflineDug => 'Kazılan';

  @override
  String get metaOfflineEarned => 'Kazanç';

  @override
  String get metaOfflineCollect => 'Topla';

  @override
  String metaOfflineDouble(int mult) {
    return 'Reklam izle, $mult katı';
  }

  @override
  String metaDurationHm(int h, int m) {
    return '$h sa $m dk';
  }

  @override
  String metaDurationM(int m) {
    return '$m dk';
  }

  @override
  String get metaNotifJobDoneTitle => 'İş bitti!';

  @override
  String get metaNotifJobDoneBody => 'Şantiyede hakedişin seni bekliyor.';

  @override
  String get metaNotifWheelTitle => 'Çarkın hazır';

  @override
  String get metaNotifWheelBody => 'Bugünün bedava çevirmesi seni bekliyor.';

  @override
  String get metaAchievementsTitle => 'Başarımlar';

  @override
  String get metaAchievementsTooltip => 'Başarımlar';

  @override
  String get metaAchievementUnlocked => 'Başarım açıldı';

  @override
  String metaAchievementsCount(String open, String total) {
    return '$open / $total açık';
  }

  @override
  String get metaAchievementsHint =>
      'Her başarım bir kez açılır ve ödülü kasana yatar.';

  @override
  String get metaAchievementsGameCenter => 'Game Center\'da gör';

  @override
  String get metaAchievementsLeaderboard => 'Liderlik tablosu';

  @override
  String metaAchievementsPlayer(String alias) {
    return 'Game Center: $alias';
  }

  @override
  String get metaAchievementsOffline =>
      'Game Center\'a giriş yapılmadı; başarımlar yine oyunda açılır.';

  @override
  String get metaAchievementDone => 'Açık';

  @override
  String metaAchTendersWon(String count) {
    return '$count ihale kazan';
  }

  @override
  String metaAchTotalDugM3(String volume) {
    return '$volume kaz';
  }

  @override
  String metaAchJobsCompleted(String count) {
    return '$count iş tamamla';
  }

  @override
  String metaAchBestCombo(String count) {
    return 'x$count komboya ulaş';
  }

  @override
  String metaAchGoldenBuckets(String count) {
    return '$count altın kova yakala';
  }

  @override
  String metaAchPurchases(String count) {
    return '$count alım yap';
  }

  @override
  String metaAchVehicles(String count) {
    return 'Filoda $count araç';
  }

  @override
  String metaAchCompanyLevel(String count) {
    return 'Şirket seviyesi $count';
  }

  @override
  String metaAchRank(String count) {
    return 'Sıralamada ilk $count';
  }

  @override
  String get metaAchRankFirst => 'Sıralamada birinci ol';

  @override
  String metaAchReputationEarned(String count) {
    return '$count İtibar kazan';
  }

  @override
  String metaAchCash(String money) {
    return 'Kasada $money';
  }

  @override
  String metaAchManagersOwned(String count) {
    return '$count yönetici kartı';
  }

  @override
  String metaAchConstructionsSold(String count) {
    return '$count bina sat';
  }

  @override
  String get siteEmptyTitle => 'Aktif şantiye yok';

  @override
  String get siteEmptyBody => 'İhale kazan, kazı hemen başlasın.';

  @override
  String get siteGoToTenders => 'İhalelere git';

  @override
  String get siteBackToTenders => 'İhalelere dön';

  @override
  String get siteOpenPayment => 'Hakedişi al';

  @override
  String get siteProgressLabel => 'Kazılan';

  @override
  String siteProgressValue(String dug, String total) {
    return '$dug / $total';
  }

  @override
  String get siteTimeLeftLabel => 'Kalan süre';

  @override
  String get siteLateLabel => 'Gecikme';

  @override
  String siteLateValue(String time) {
    return '+$time';
  }

  @override
  String get siteAutoRateLabel => 'Dokunmadan hız';

  @override
  String siteRateValue(String value) {
    return '$value m³/sn';
  }

  @override
  String get siteExpenseLabel => 'Anlık gider';

  @override
  String siteExpenseValue(String value) {
    return '$value/sn';
  }

  @override
  String get siteContractLabel => 'Sözleşme bedeli';

  @override
  String get siteTapHint => 'Dokun, kaz!';

  @override
  String get siteFinishedBanner => 'Kazı bitti!';

  @override
  String get sitePaymentTitle => 'HAKEDİŞ';

  @override
  String get sitePaymentGross => 'Sözleşme bedeli';

  @override
  String get sitePaymentEarlyBonus => 'Erken bitirme primi';

  @override
  String get sitePaymentLateCut => 'Gecikme kesintisi';

  @override
  String get sitePaymentFuel => 'Yakıt';

  @override
  String get sitePaymentWage => 'Maaş';

  @override
  String get sitePaymentRent => 'Kira';

  @override
  String get sitePaymentDump => 'Döküm';

  @override
  String get sitePaymentLease => 'Leasing kesintisi';

  @override
  String get sitePaymentBonusCash => 'İş sırasında kasaya giren';

  @override
  String get sitePaymentNet => 'NET';

  @override
  String get sitePaymentCollect => 'Topla';

  @override
  String sitePaymentWatchAd(int mult) {
    return 'Reklam izle, $mult katını al';
  }

  @override
  String get sitePaymentAdFailed => 'Reklam tamamlanmadı';

  @override
  String sitePaymentMultiplied(int mult) {
    return '$mult KAT!';
  }

  @override
  String get siteComboLabel => 'KOMBO';

  @override
  String siteComboValue(int mult) {
    return 'x$mult';
  }

  @override
  String get siteComboHint => 'Ritimle dokun, kombo doldur';

  @override
  String siteGoldenBucketCash(String amount) {
    return '+$amount';
  }

  @override
  String get siteInstantFinish => 'Reklam izle, hemen bitir';

  @override
  String siteRushLabel(String mult) {
    return 'Acele primi · $mult kat';
  }

  @override
  String siteRainLabel(int pct) {
    return 'Yağmur · %$pct yavaş';
  }

  @override
  String get siteAutoPaidTitle => 'Hakediş kasaya girdi';

  @override
  String siteAutoPaidBody(String site) {
    return '$site · Muhasebeci tahsil etti';
  }

  @override
  String siteAutoPaidCount(int count) {
    return '$count iş · Muhasebeci tahsil etti';
  }

  @override
  String get siteChanceSkip => 'Geç';

  @override
  String get siteChanceExtraWorkTitle => 'Ek iş';

  @override
  String siteChanceExtraWorkBody(String volume, String price) {
    return 'Yan parseli de kaz: +$volume, sözleşme +$price';
  }

  @override
  String get siteChanceExtraWorkAccept => 'Kaz';

  @override
  String get siteChanceRushTitle => 'Acele primi';

  @override
  String siteChanceRushBody(String time, String mult) {
    return '$time içinde bitir: hakediş $mult katı!';
  }

  @override
  String get siteChanceRushAccept => 'Yetiştiririm';

  @override
  String get siteChanceFillTitle => 'Dolgu alıcısı';

  @override
  String siteChanceFillBody(String cash) {
    return 'Toprağı dolgu isteyene sat: +$cash';
  }

  @override
  String get siteChanceFillAccept => 'Sat';

  @override
  String get siteChanceRockTitle => 'Kaya damarı';

  @override
  String siteChanceRockBody(String cost, String value, String net) {
    return 'Kırıcı kirala ($cost), kayayı sat ($value): net +$net';
  }

  @override
  String get siteChanceRockAccept => 'Kır, sat';

  @override
  String get siteChanceRainTitle => 'Yağmur';

  @override
  String get siteChanceRainBody => 'Reklam izle, branda çek: hiç etkilenme.';

  @override
  String get siteChanceRainAccept => 'Branda çek';

  @override
  String siteChanceRainSkip(String time, int pct) {
    return 'Geç: $time %$pct yavaş';
  }

  @override
  String get siteChanceScrapTitle => 'Hurda çıktı';

  @override
  String siteChanceScrapBody(String cash) {
    return 'Topla, hurdacıya sat: +$cash';
  }

  @override
  String get siteChanceScrapAccept => 'Topla';

  @override
  String get siteSignDefaultTitle => 'HAFRİYAT';

  @override
  String get siteSignDone => 'KAZI TAMAMLANDI';

  @override
  String siteAddress(String neighborhood, String district) {
    return '$neighborhood Mah. · $district';
  }

  @override
  String get siteSoilSoft => 'Yumuşak zemin';

  @override
  String get siteSoilClay => 'Killi zemin';

  @override
  String get siteSoilRock => 'Kayalık zemin';

  @override
  String sitePaymentClient(String name) {
    return 'İşveren: $name';
  }

  @override
  String sitePaymentReputation(String amount) {
    return '+$amount İtibar';
  }

  @override
  String get sitePaymentReputationLabel => 'Kazanılan itibar';

  @override
  String get tenderBoardTitle => 'Açık ihaleler';

  @override
  String get tenderRegionLabel => 'İlçe';

  @override
  String get tenderVolumeLabel => 'Hacim';

  @override
  String get tenderDurationLabel => 'Süre';

  @override
  String get tenderEstimatedValueLabel => 'Tahmini bedel';

  @override
  String get tenderMinFleetLabel => 'Asgari filo';

  @override
  String tenderMinFleetValue(int haul, int dig) {
    return '$haul taşıyıcı · $dig kazıcı';
  }

  @override
  String get tenderBidButton => 'Teklif ver';

  @override
  String get tenderAcceptButton => 'Kabul et';

  @override
  String get tenderBlockedFleet =>
      'Filo yetmiyor: boşta yeterli araç ya da eleman yok.';

  @override
  String get tenderBlockedSites =>
      'Şantiye sınırı dolu: bir işi bitir ya da ofisi büyüt.';

  @override
  String get tenderNoVehicles => 'Boşta araç yok, iş başlatılamadı.';

  @override
  String get tenderAuctionTitle => 'Canlı eksiltme';

  @override
  String get tenderWithdraw => 'Vazgeç';

  @override
  String tenderStartPrice(String amount) {
    return 'Açılış bedeli: $amount';
  }

  @override
  String tenderRivalCount(int count) {
    return '$count firma yarışıyor';
  }

  @override
  String get tenderFeedEmpty => 'Firmalar hesap yapıyor…';

  @override
  String tenderCutPercent(String percent) {
    return '-%$percent';
  }

  @override
  String tenderExtended(int sec) {
    return '+$sec sn';
  }

  @override
  String get tenderLowestBid => 'En düşük teklif';

  @override
  String get tenderYourBid => 'Senin teklifin';

  @override
  String get tenderNoBidYet => 'Henüz teklif vermedin';

  @override
  String get tenderNextCut => 'Bir sonraki kırış';

  @override
  String get tenderLeading => 'Öndesin!';

  @override
  String get tenderProfitProfit => 'Kârlı';

  @override
  String get tenderProfitBreakEven => 'Başa baş';

  @override
  String get tenderProfitLoss => 'Zarar';

  @override
  String tenderExpectedProfit(String amount) {
    return 'Tahmini kâr: $amount';
  }

  @override
  String tenderCutButton(String percent) {
    return '%$percent KIR';
  }

  @override
  String get tenderWon => 'İhaleyi kazandın!';

  @override
  String get tenderLost => 'Kaybettin.';

  @override
  String get tenderWonTitle => 'KAZANDIN!';

  @override
  String get tenderWonContract => 'Sözleşme bedeli';

  @override
  String get tenderMegaBadge => 'MEGA İHALE';

  @override
  String get tenderMegaHint =>
      'Dev iş: yalnızca sıralamanın üst sıralarındaki firmalara açılır.';

  @override
  String tenderAutoBidTitle(int level) {
    return 'Otomatik teklif · İhale Uzmanı $level. seviye';
  }

  @override
  String tenderAutoBidMinMargin(String percent) {
    return 'Asgari marj %$percent';
  }

  @override
  String tenderAutoBidWon(String tender, String amount) {
    return 'Uzman kazandı: $tender · $amount';
  }

  @override
  String tenderAutoBidLost(String tender) {
    return 'Uzman kaybetti: $tender';
  }

  @override
  String get tenderEstCostLabel => 'Tahmini gider (filonla)';

  @override
  String get tenderMarginLabel => 'Tahmini kâr';

  @override
  String get tenderUnitPriceLabel => 'Birim fiyat';

  @override
  String tenderUnitPriceValue(String amount) {
    return '$amount ₺/m³';
  }

  @override
  String tenderCardCost(String amount) {
    return 'Gider $amount';
  }

  @override
  String tenderMarginShort(String percent) {
    return 'Kâr %$percent';
  }

  @override
  String tenderLossShort(String percent) {
    return 'Zarar %$percent';
  }

  @override
  String tenderProfitLine(String percent, String amount) {
    return 'Kâr: %$percent · $amount';
  }

  @override
  String tenderLossLine(String percent, String amount) {
    return 'Zarar: %$percent · $amount';
  }

  @override
  String get tenderBoardEmpty => 'Sıradaki ihale duyurusu bekleniyor';

  @override
  String get tenderBoardEmptyHint =>
      'İhaleler seyrek duyurulur. Bu arada işverenlerin doğrudan tekliflerine bak.';

  @override
  String get tenderNoDistricts => 'Önce çalışacağın ilçeleri seç.';

  @override
  String get tenderOffersTitle => 'Teklifler (ihalesiz)';

  @override
  String get tenderOffersEmpty =>
      'Şu an işveren teklifi yok; telefon çalınca burada görünür.';

  @override
  String tenderAddressNeighborhood(String name) {
    return '$name Mah.';
  }

  @override
  String tenderAddressParcel(int ada, int parsel) {
    return 'Ada $ada Parsel $parsel';
  }

  @override
  String get tenderSoilSoft => 'Yumuşak';

  @override
  String get tenderSoilClay => 'Killi';

  @override
  String get tenderSoilRock => 'Kayalı';

  @override
  String get tenderSoilLabel => 'Zemin';

  @override
  String get tenderAddressLabel => 'Adres';

  @override
  String get tenderNarrowStreet => 'Dar sokak: tır giremez';

  @override
  String tenderDeadlineLeft(String time) {
    return 'Son teklif $time';
  }

  @override
  String tenderOfferLeft(String time) {
    return 'Geçerli $time';
  }

  @override
  String get tenderClientLabel => 'İşveren';

  @override
  String get tenderClientContractor => 'Müteahhit';

  @override
  String get tenderClientIndividual => 'Bireysel';

  @override
  String get tenderClientCooperative => 'Kooperatif';

  @override
  String tenderLoyalBadge(int count) {
    return '$count. iş';
  }

  @override
  String get tenderSurveyBadge => 'Keşiften';

  @override
  String get tenderNegotiatedBadge => 'Pazarlıklı';

  @override
  String get tenderAskedPriceLabel => 'İstenen bedel';

  @override
  String get tenderOfferHint =>
      'İşveren seni doğrudan aradı: eksiltme yok. Kabul et, reddet ya da bir kez pazarlık et.';

  @override
  String get tenderRejectButton => 'Reddet';

  @override
  String get tenderNegotiateButton => 'Pazarlık et';

  @override
  String tenderCounterTitle(String amount) {
    return 'Karşı teklif: $amount';
  }

  @override
  String tenderCounterOver(String percent) {
    return 'İstenenin %$percent üstü';
  }

  @override
  String get tenderCounterSend => 'Teklifi sun';

  @override
  String tenderCounterAccepted(String client) {
    return '$client karşı teklifini kabul etti.';
  }

  @override
  String tenderCounterRejected(String client) {
    return '$client teklifini geri çekti.';
  }

  @override
  String tenderNoticeOffer(String client, String place) {
    return 'Yeni teklif: $client · $place';
  }

  @override
  String tenderNoticeTender(String place) {
    return 'Yeni ihale duyuruldu: $place';
  }

  @override
  String get tenderNoticeShow => 'Göster';

  @override
  String get tenderJobTypeLabel => 'İş türü';

  @override
  String get tenderGrowOffice => 'Şirket → Ofisi büyüt';

  @override
  String tenderNextClassHint(String cls) {
    return 'Daha büyük işler için firma sınıfı: $cls';
  }

  @override
  String get tenderClassH => 'H';

  @override
  String get tenderClassG => 'G';

  @override
  String get tenderClassF => 'F';

  @override
  String get tenderClassE => 'E';

  @override
  String get tenderClassD => 'D';

  @override
  String get tenderClassC => 'C';

  @override
  String get tenderClassB => 'B';

  @override
  String get tenderClassA => 'A';

  @override
  String get uiStart => 'Başla';

  @override
  String get uiEntryTagline =>
      'İhaleye gir, işi kap, kaz, hakedişi al, filonu büyüt.';

  @override
  String get uiTabTenders => 'İhaleler';

  @override
  String get uiTabSites => 'Şantiyeler';

  @override
  String get uiTabFleet => 'Filo';

  @override
  String get uiTabWorkforce => 'İş Gücü';

  @override
  String get uiTabCompany => 'Şirket';

  @override
  String get uiNewBadge => 'Yeni';

  @override
  String uiTopLevel(int level) {
    return 'Seviye $level';
  }

  @override
  String uiTopRank(int rank, int total) {
    return 'Sıra $rank/$total';
  }

  @override
  String get uiCompanyCash => 'Kasa';

  @override
  String get uiCompanyLevel => 'Seviye';

  @override
  String get uiCompanyRank => 'Sıra';

  @override
  String get uiCompanyTotalDug => 'Toplam kazı';

  @override
  String get uiCompanyJobsDone => 'Biten iş';

  @override
  String uiRankOf(int rank, int total) {
    return '$rank/$total';
  }

  @override
  String uiRankingTitle(int count) {
    return 'İstanbul\'un $count hafriyatçısı';
  }

  @override
  String get uiSettingsTitle => 'Ayarlar';

  @override
  String get uiSettingsLanguage => 'Dil';

  @override
  String get uiLanguageSystem => 'Sistem';

  @override
  String get uiLanguageTurkish => 'Türkçe';

  @override
  String get uiLanguageEnglish => 'English';

  @override
  String get uiSettingsSound => 'Ses';

  @override
  String get uiSettingsHaptics => 'Titreşim';

  @override
  String get uiResetGame => 'Oyunu sıfırla';

  @override
  String get uiResetConfirmTitle => 'Oyun sıfırlansın mı?';

  @override
  String get uiResetConfirmBody =>
      'Kasan, filon ve tüm ilerlemen silinir. Bu işlem geri alınamaz.';

  @override
  String get uiResetConfirm => 'Sıfırla';

  @override
  String get uiCancel => 'Vazgeç';

  @override
  String get uiComingSoon => 'Yakında';

  @override
  String uiFleetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filonda $count araç var',
      zero: 'Filonda araç yok',
    );
    return '$_temp0';
  }

  @override
  String uiWorkforceSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kadronda $count kişi var',
      zero: 'Kadronda kimse yok',
    );
    return '$_temp0';
  }

  @override
  String get uiFleetComingSoonBody =>
      'Araç satın alma, leasing ve yükseltme bir sonraki güncellemeyle bu sekmede.';

  @override
  String get uiWorkforceComingSoonBody =>
      'Şoför ve operatör alma, yönetici kartları bir sonraki güncellemeyle bu sekmede.';

  @override
  String get uiRented => 'Kiralık';

  @override
  String get uiOnJob => 'İşte';

  @override
  String get uiIdle => 'Boşta';

  @override
  String get uiNoCrew => 'Elemansız';

  @override
  String uiStars(int stars) {
    return '$stars yıldız';
  }

  @override
  String uiTutorialStepOf(int step, int total) {
    return 'Adım $step/$total';
  }

  @override
  String get uiTutorialSkip => 'Atla';

  @override
  String get uiTutorialGotIt => 'Anladım';

  @override
  String get uiTutorialTender =>
      'Bir ihale seç, sağ alttaki düğmeyle teklife gir. Kâr göstergesi yeşilse gönül rahatlığıyla kır!';

  @override
  String get uiTutorialGoTenders => 'İhaleler sekmesine geç, ilk işini kap.';

  @override
  String get uiTutorialDig =>
      'Şantiyeye dokun: her dokunuş bir kova! Ritimle dokunursan kombo dolar.';

  @override
  String get uiTutorialGoSites => 'İşin başladı! Şantiyeler sekmesine geç.';

  @override
  String get uiTutorialPayment =>
      'Sağdaki ilerleme çubuğu dolunca kazı biter, hakediş gelir. Dokunarak hızlandır!';

  @override
  String get uiTutorialPaymentReady =>
      'Kazı bitti! Hakedişini al, para kasaya sayarak girsin.';

  @override
  String get uiTutorialPurchase =>
      'Hakedişle filonu büyüt: Filo sekmesine geç, yeni bir araç al.';

  @override
  String get uiSiteBadgeHint => 'Hakediş hazır';

  @override
  String get uiTutorialPurchaseFleet =>
      'Bir araç seç ve sağ alttaki düğmeyle satın al. Daha çok araç, daha büyük ihale!';

  @override
  String get uiFleetBadgeHint => 'Başında eleman olmayan araç var';

  @override
  String get uiWorkforceBadgeHint => 'Bugünün adayları geldi';

  @override
  String get uiWorkforceIdleBadgeHint => 'Boşta eleman ve elemansız araç var';

  @override
  String uiLevelProgressTitle(int from, int to) {
    return 'Seviye $from › $to';
  }

  @override
  String uiLevelMaxTitle(int level) {
    return 'Seviye $level — en üst seviye';
  }

  @override
  String uiProgressValue(String current, String target) {
    return '$current / $target';
  }

  @override
  String get uiCompanySites => 'Şantiye';

  @override
  String uiSitesOf(int open, int max) {
    return '$open/$max';
  }

  @override
  String uiGoalLevel(int level, String volume) {
    return 'Seviye $level: $volume kaldı';
  }

  @override
  String uiGoalRank(int rank, String volume) {
    return 'Sıra $rank: $volume kaldı';
  }

  @override
  String get uiGoalHint => 'Sonraki hedef';

  @override
  String get uiClose => 'Kapat';

  @override
  String get uiLater => 'Sonra';

  @override
  String get uiIdentityTitle => 'Firma kimliği';

  @override
  String get uiIdentityName => 'Firma adı';

  @override
  String uiIdentityNameHint(String name) {
    return 'Boş bırakırsan: $name';
  }

  @override
  String get uiIdentityLogo => 'Logo';

  @override
  String get uiIdentityColor => 'Renk';

  @override
  String get uiIdentityPreview => 'Önizleme';

  @override
  String get uiIdentitySave => 'Kaydet';

  @override
  String get uiIdentityEdit => 'Düzenle';

  @override
  String get uiIdentitySection => 'Firma';

  @override
  String get uiIdentityInviteTitle => 'Firmana isim ver';

  @override
  String get uiIdentityInviteBody =>
      'İlk hakedişin hayırlı olsun! Adını ve logonu seç, rakipler seni tanısın.';

  @override
  String uiIdentityLogoOption(int index) {
    return 'Logo $index';
  }

  @override
  String uiIdentityColorOption(int index) {
    return 'Renk $index';
  }

  @override
  String get uiHoldingTitle => 'Holding';

  @override
  String get uiHoldingOpen => 'Holding';

  @override
  String get uiHoldingReputation => 'İtibar';

  @override
  String get uiHoldingRepHint =>
      'Biten her işten İtibar kazanırsın; erken bitirmek ve pahalı ilçeler daha çok kazandırır.';

  @override
  String get uiHoldingInvestments => 'Holding yatırımları';

  @override
  String uiPerkLevel(int level, int max) {
    return 'Seviye $level/$max';
  }

  @override
  String uiPerkCost(int cost) {
    return '$cost İtibar';
  }

  @override
  String get uiPerkMax => 'En üst seviye';

  @override
  String get uiPerkBuy => 'Yatır';

  @override
  String uiPerkEffectPlus(String percent) {
    return '+%$percent';
  }

  @override
  String uiPerkEffectMinus(String percent) {
    return '-%$percent';
  }

  @override
  String uiPerkEffectNext(String current, String next) {
    return '$current › $next';
  }

  @override
  String get uiPerkDigSpeed => 'Kazı Hızı';

  @override
  String get uiPerkDigSpeedDesc => 'Kazıcılar daha hızlı kazar.';

  @override
  String get uiPerkHaulSpeed => 'Taşıma Hızı';

  @override
  String get uiPerkHaulSpeedDesc => 'Kamyonlar daha hızlı taşır.';

  @override
  String get uiPerkTenderEdge => 'İhale Avantajı';

  @override
  String get uiPerkTenderEdgeDesc => 'Rakipler eksiltmede daha erken pes eder.';

  @override
  String get uiPerkStartCash => 'Başlangıç Kasası';

  @override
  String get uiPerkStartCashDesc => 'Her devirde daha dolu kasayla başlarsın.';

  @override
  String get uiPerkOfflineCap => 'Çevrimdışı Tavanı';

  @override
  String get uiPerkOfflineCapDesc => 'Sen yokken daha uzun süre kazanırsın.';

  @override
  String get uiPerkPassiveIncome => 'Pasif Gelir';

  @override
  String get uiPerkPassiveIncomeDesc =>
      'Döküm sahası ve taş ocağı daha çok kazandırır.';

  @override
  String get uiPerkManagerDiscount => 'Yönetici İndirimi';

  @override
  String get uiPerkManagerDiscountDesc => 'Yönetici kartları daha ucuza gelir.';

  @override
  String get uiPerkGoldenChance => 'Altın Kova Şansı';

  @override
  String get uiPerkGoldenChanceDesc => 'Altın kova daha sık çıkar.';

  @override
  String uiGoalPerk(int reputation) {
    return 'Sonraki yatırıma $reputation İtibar';
  }

  @override
  String get uiGoalPerkReady => 'Holding yatırımı yapabilirsin';

  @override
  String get uiGoalLeader => 'Sıralamada liderisin';

  @override
  String get uiDistrictPickTitle => 'Hangi ilçelerde çalışacaksın?';

  @override
  String uiDistrictPickBody(int count) {
    return 'İstanbul\'da $count ilçe seç. İhaleler ve teklifler yalnızca bu ilçelerden gelir; sonra şube açarak büyürsün.';
  }

  @override
  String get uiDistrictSideEurope => 'Avrupa Yakası';

  @override
  String get uiDistrictSideAnatolia => 'Anadolu Yakası';

  @override
  String get uiDistrictBosphorus => 'BOĞAZ';

  @override
  String get uiDistrictPriceTier1 => '₺';

  @override
  String get uiDistrictPriceTier2 => '₺₺';

  @override
  String get uiDistrictPriceTier3 => '₺₺₺';

  @override
  String get uiDistrictPriceLegend => 'Fiyat seviyesi';

  @override
  String get uiSoilSoft => 'Yumuşak zemin';

  @override
  String get uiSoilClay => 'Killi zemin';

  @override
  String get uiSoilRock => 'Kayalı zemin';

  @override
  String get uiDistrictNarrow => 'Dar sokak';

  @override
  String get uiDistrictNarrowLegend => 'Dar sokak: tır giremez';

  @override
  String get uiDistrictSuggested => 'Önerilen';

  @override
  String get uiDistrictSuggest => 'Önerileni seç';

  @override
  String get uiDistrictConfirm => 'Bu ilçelerde çalış';

  @override
  String get uiDistrictSlotEmpty => 'İlçe seç';

  @override
  String get uiDistrictRemove => 'Seçimi kaldır';

  @override
  String get uiMapAttribution => '© OpenStreetMap';

  @override
  String get uiMapViewAll => 'Tüm İstanbul';

  @override
  String get uiMapViewCenter => 'Merkez';

  @override
  String get uiBranchesTitle => 'Şubeler';

  @override
  String get uiBranchesBody => 'İşler yalnızca çalıştığın ilçelerden gelir.';

  @override
  String get uiBranchOpen => 'Yeni ilçede şube aç';

  @override
  String uiBranchCost(String cash, int reputation) {
    return '$cash + $reputation İtibar';
  }

  @override
  String get uiBranchPickTitle => 'Yeni şube';

  @override
  String get uiBranchPickBody =>
      'Şube açacağın ilçeyi seç. Açınca o ilçeden de iş gelir.';

  @override
  String get uiBranchOwned => 'Şube var';

  @override
  String get uiBranchConfirm => 'Şube aç';

  @override
  String uiBranchConfirmTitle(String district) {
    return '$district şubesi açılsın mı?';
  }

  @override
  String uiBranchConfirmBody(String cash, int reputation) {
    return 'Bedel: $cash kasadan ve $reputation İtibar.';
  }

  @override
  String get uiBranchShort => 'Kasa ya da İtibar yetmiyor';

  @override
  String uiGoalBranch(int reputation) {
    return 'Yeni şube için $reputation İtibar';
  }

  @override
  String get uiGoalBranchReady => 'Yeni şube açabilirsin';

  @override
  String get uiTabDashboard => 'Merkez';

  @override
  String get uiTabProjects => 'Projeler';

  @override
  String get uiClass0 => 'H';

  @override
  String get uiClass1 => 'G';

  @override
  String get uiClass2 => 'F';

  @override
  String get uiClass3 => 'E';

  @override
  String get uiClass4 => 'D';

  @override
  String get uiClass5 => 'C';

  @override
  String get uiClass6 => 'B';

  @override
  String get uiClass7 => 'A';

  @override
  String uiTopClass(String name) {
    return 'Sınıf $name';
  }

  @override
  String get uiClassTitle => 'Firma sınıfı';

  @override
  String uiClassNext(String name) {
    return 'Sınıf $name şartları';
  }

  @override
  String get uiClassMax => 'En üst sınıf — tüm işler açık';

  @override
  String get uiClassReqM3 => 'İş deneyimi';

  @override
  String get uiClassReqTurnover => 'Toplam ciro';

  @override
  String get uiClassReqReputation => 'Kazanılan İtibar';

  @override
  String get uiClassUnlocks =>
      'Sınıf yükseldikçe büyük kademeler açılır: Kademe 4 → D, Kademe 5 → C, mega → A.';

  @override
  String uiGoalClassM3(String name, String volume) {
    return 'Sınıf $name: $volume kaldı';
  }

  @override
  String uiGoalClassTurnover(String name, String money) {
    return 'Sınıf $name: $money ciro kaldı';
  }

  @override
  String uiGoalClassReputation(String name, int count) {
    return 'Sınıf $name: $count İtibar kaldı';
  }

  @override
  String uiDashDate(int month, int day) {
    return '$month. ay · $day. gün';
  }

  @override
  String get uiKpiMonthIncome => 'Bu ay ciro';

  @override
  String get uiKpiMonthExpenses => 'Bu ay gider';

  @override
  String get uiKpiMonthNet => 'Bu ay net kâr';

  @override
  String get uiKpiMonthJobs => 'Bu ay iş';

  @override
  String get uiKpiTotalEarned => 'Toplam ciro';

  @override
  String get uiKpiJobsDone => 'Toplam iş';

  @override
  String get uiKpiSites => 'Aktif şantiye';

  @override
  String get uiKpiFleet => 'Filo kullanımı';

  @override
  String uiCountOf(int count, int total) {
    return '$count/$total';
  }

  @override
  String uiChartTitle(int days) {
    return 'Son $days gün gelir – gider';
  }

  @override
  String get uiChartIncome => 'Gelir';

  @override
  String get uiChartExpenses => 'Gider';

  @override
  String get uiChartNet => 'Net';

  @override
  String get uiChartEmpty =>
      'İlk günler: ilk hakedişle birlikte grafik dolmaya başlar.';

  @override
  String uiChartDay(int day) {
    return '$day. gün';
  }

  @override
  String get uiChartToday => 'Bugün';

  @override
  String get uiDashSitesTitle => 'Aktif şantiyeler';

  @override
  String get uiDashSitesEmpty =>
      'Şu an şantiye yok. İhalelerden ya da doğrudan tekliflerden iş al.';

  @override
  String uiDashSiteLeft(String time) {
    return '$time kaldı';
  }

  @override
  String get uiDashSiteLate => 'Süre aşıldı';

  @override
  String get uiDashSitePaymentReady => 'Hakediş hazır';

  @override
  String get uiDashSiteProject => 'Konut hafriyatı';

  @override
  String uiDashSitesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count şantiye daha',
    );
    return '$_temp0';
  }

  @override
  String get uiDashPendingTitle => 'Bekleyenler';

  @override
  String get uiDashPendingTenders => 'Açık ihale';

  @override
  String get uiDashPendingOffers => 'Doğrudan teklif';

  @override
  String get uiDashPendingPayments => 'Hakediş bekleyen';

  @override
  String get uiDashAlertsTitle => 'Uyarılar';

  @override
  String get uiAlertNone => 'Her şey yolunda.';

  @override
  String uiAlertCrewless(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count araç elemansız duruyor',
    );
    return '$_temp0';
  }

  @override
  String uiAlertSitesFull(int count, int total) {
    return 'Şantiye kapasitesi dolu ($count/$total) — ofisi büyüt';
  }

  @override
  String uiAlertGarageFull(int count, int total) {
    return 'Garaj dolu ($count/$total) — garajı büyüt';
  }

  @override
  String uiAlertMissions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count görev ödülü alınmayı bekliyor',
    );
    return '$_temp0';
  }

  @override
  String get uiAlertWheel => 'Günlük çark hazır — üst şeritten çevir';

  @override
  String get uiDashJobsTitle => 'Son işler';

  @override
  String get uiDashJobsEmpty =>
      'Henüz biten iş yok. Biten her iş burada listelenir.';

  @override
  String get uiJobsColAddress => 'Adres';

  @override
  String get uiJobsColClient => 'İşveren';

  @override
  String get uiJobsColPrice => 'Bedel';

  @override
  String get uiJobsColNet => 'Net kâr';

  @override
  String get uiJobsColTime => 'Süre';

  @override
  String get uiJobsTender => 'İhale';

  @override
  String get uiJobsOnTime => 'Zamanında';

  @override
  String get uiJobsLate => 'Gecikti';

  @override
  String uiDashAddress(String district, String neighborhood) {
    return '$district · $neighborhood';
  }

  @override
  String get uiOfficeTitle => 'Merkez ofis';

  @override
  String get uiGarageTitle => 'Garaj';

  @override
  String uiFacilityLevel(int level, int max) {
    return 'Seviye $level/$max';
  }

  @override
  String uiOfficeLimits(int sites, int staff) {
    return '$sites şantiye · $staff eleman';
  }

  @override
  String uiGarageLimits(int count) {
    return '$count araç';
  }

  @override
  String uiFacilityNext(String value) {
    return 'Sonraki: $value';
  }

  @override
  String get uiFacilityUpgrade => 'Büyüt';

  @override
  String get uiFacilityMax => 'En üst seviye';

  @override
  String get uiFacilitiesTitle => 'Ofis ve garaj';

  @override
  String get uiFacilitiesBody =>
      'Ofis aynı anda yürütülen şantiye ve eleman sınırını, garaj araç sınırını belirler.';

  @override
  String get uiMapExplorerTitle => 'İstanbul haritası';

  @override
  String get uiMapExplorerHint =>
      'Yakınlaş, mahalleler görünsün. Mahalleye dokun: bilgi ve keşif.';

  @override
  String get uiMapExplorerOpen => 'İstanbul haritasını aç';

  @override
  String get uiMapLegendWorked => 'Çalışılan ilçe';

  @override
  String get uiMapLegendSite => 'Şantiye';

  @override
  String get uiMapLegendTender => 'İhale / teklif';

  @override
  String get uiMapLegendProject => 'Proje';

  @override
  String get uiMapLegendSurvey => 'Keşif';

  @override
  String uiMapPlace(String neighborhood, String district) {
    return '$neighborhood · $district';
  }

  @override
  String get uiMapSoil => 'Zemin';

  @override
  String get uiMapSoilUnknown => 'Bilinmiyor';

  @override
  String get uiMapHere => 'Buradaki işler';

  @override
  String get uiMapHereNone => 'Burada işin yok';

  @override
  String uiMapSurveyStart(String cost) {
    return 'Keşif yap · $cost';
  }

  @override
  String uiMapSurveyRunning(String time) {
    return 'Keşif sürüyor · $time kaldı';
  }

  @override
  String get uiMapSurveyOfferPending => 'Keşif teklifi yolda';

  @override
  String get uiMapSurveyOfferArrived => 'Keşif teklifi geldi';

  @override
  String uiMapSurveyBusy(int max) {
    return 'Keşif ekipleri dolu (en çok $max)';
  }

  @override
  String get uiMapSurveyNoCash => 'Kasa yetmiyor';

  @override
  String get uiMapSurveyOutside => 'Çalışmadığın ilçe: keşif daha pahalı';

  @override
  String get uiMapSurveyHint =>
      'Keşif zemini ortaya çıkarır ve primli bir teklif getirir.';

  @override
  String uiMapPickNeighborhood(String district) {
    return '$district · mahalle seç';
  }

  @override
  String get uiKeyboardDone => 'Tamam';

  @override
  String get uiKeyboardSpace => 'boşluk';
}
