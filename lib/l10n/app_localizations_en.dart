// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get coreJobTier1 => 'Villa foundation';

  @override
  String get coreJobTier2 => 'Apartment foundation';

  @override
  String get coreJobTier3 => 'Housing estate';

  @override
  String get coreJobTier4 => 'Mall / plaza';

  @override
  String get coreJobTier5 => 'Metro station';

  @override
  String get coreJobTier6 => 'Mega project';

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
  String get coreVehicleTruck => 'Dump truck';

  @override
  String get coreVehicleTir => 'Semi dump trailer';

  @override
  String get coreVehicleExcavator20 => 'Excavator 20t';

  @override
  String get coreVehicleExcavator30 => 'Excavator 30t';

  @override
  String get coreVehicleExcavator50 => 'Excavator 50t';

  @override
  String get coreVehicleLoader => 'Loader';

  @override
  String get coreVehicleDozer => 'Dozer';

  @override
  String get coreStaffDriver => 'Driver';

  @override
  String get coreStaffOperator => 'Operator';

  @override
  String get coreManagerSiteChief => 'Site Chief';

  @override
  String get coreManagerAccountant => 'Accountant';

  @override
  String get coreManagerTenderExpert => 'Tender Expert';

  @override
  String get coreManagerLogisticsChief => 'Logistics Chief';

  @override
  String get coreBotCautious => 'Cautious';

  @override
  String get coreBotStubborn => 'Stubborn';

  @override
  String get coreBotBluffer => 'Bluffer';

  @override
  String get corePlayerCompany => 'Your Company';

  @override
  String get coreCurrency => '₺';

  @override
  String get coreMoneyThousand => 'K';

  @override
  String get coreMoneyMillion => 'M';

  @override
  String get coreMoneyBillion => 'B';

  @override
  String coreVolumeM3(String value) {
    return '$value m³';
  }

  @override
  String coreDurationMinSec(int min, int sec) {
    return '${min}m ${sec}s';
  }

  @override
  String coreDurationSec(int sec) {
    return '${sec}s';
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
  String get coreAppTitle => 'Excavation Boss';

  @override
  String get fleetTitle => 'Fleet';

  @override
  String get fleetWorkforceTitle => 'Workforce';

  @override
  String get fleetOwnedTitle => 'My fleet';

  @override
  String get fleetOwnedEmpty => 'No vehicles yet.';

  @override
  String get fleetShopTitle => 'Buy';

  @override
  String get fleetRoleHaul => 'Hauler';

  @override
  String get fleetRoleDig => 'Digger';

  @override
  String get fleetRoleLoad => 'Loader';

  @override
  String get fleetRolePush => 'Pusher';

  @override
  String get fleetRoleLabel => 'Role';

  @override
  String get fleetStatLabel => 'Output';

  @override
  String fleetRateValue(String value) {
    return '$value m³/s';
  }

  @override
  String fleetStatHaul(String rate) {
    return 'Haul $rate';
  }

  @override
  String fleetStatDig(String rate) {
    return 'Dig $rate';
  }

  @override
  String fleetStatHaulBoost(String pct) {
    return 'Truck wait −$pct%';
  }

  @override
  String fleetStatSiteBoost(String pct) {
    return 'Site speed +$pct%';
  }

  @override
  String fleetStatLevelBonus(String pct) {
    return 'Level bonus +$pct%';
  }

  @override
  String get fleetLevelLabel => 'Level';

  @override
  String fleetLevelValue(int level, int max) {
    return '$level/$max';
  }

  @override
  String get fleetNextLevelLabel => 'Next level';

  @override
  String get fleetCrewLabel => 'Crew';

  @override
  String fleetCrewValue(String role, int stars) {
    return '$role $stars★';
  }

  @override
  String get fleetNoCrew => 'No crew';

  @override
  String get fleetJobLabel => 'Job';

  @override
  String get fleetIdle => 'Idle';

  @override
  String fleetOnJob(String job) {
    return 'On job: $job';
  }

  @override
  String get fleetOwnershipLabel => 'Ownership';

  @override
  String get fleetOwnedValue => 'Owned';

  @override
  String get fleetRentedBadge => 'Rented';

  @override
  String get fleetLeaseBadge => 'Lease';

  @override
  String fleetRentedHint(String amount) {
    return 'Rent: $amount per working second. Buy it out to stop paying. Upgrades work while rented too.';
  }

  @override
  String get fleetLeaseRemainingLabel => 'Lease remaining';

  @override
  String fleetLeaseDeductionHint(String pct) {
    return 'Paid off with $pct% of each payment. No interest.';
  }

  @override
  String fleetCrewNeededHint(String role) {
    return 'Won\'t run without a $role.';
  }

  @override
  String get fleetGoWorkforceButton => 'Crew needed → Workforce';

  @override
  String get fleetGoFleetButton => 'Buy a vehicle → Fleet';

  @override
  String fleetBuyOutButton(String price) {
    return 'Buy out · $price';
  }

  @override
  String fleetUpgradeButton(String price) {
    return 'Upgrade · $price';
  }

  @override
  String get fleetMaxLevelButton => 'Max level';

  @override
  String get fleetMaxLevelReason => 'Already at max level.';

  @override
  String fleetBuyButton(String price) {
    return 'Buy · $price';
  }

  @override
  String fleetLeaseButton(String price) {
    return 'Lease · $price';
  }

  @override
  String get fleetPriceLabel => 'Price';

  @override
  String get fleetLeaseDownLabel => 'Lease down payment';

  @override
  String get fleetLeaseRestLabel => 'Deducted from payments';

  @override
  String fleetLeaseHint(String down, String cut) {
    return 'Lease: $down% down, the rest comes out of later payments at $cut% each. No interest, no late fees, no repo.';
  }

  @override
  String fleetBuyCrewHint(String role) {
    return 'Needs a $role. An idle one hops in automatically.';
  }

  @override
  String get fleetLeaseOnlyHint =>
      'Not enough cash to buy outright, but you can lease it.';

  @override
  String fleetNotEnoughCash(String amount) {
    return 'Not enough cash: $amount short.';
  }

  @override
  String get fleetActionFailed => 'Could not complete that.';

  @override
  String fleetSummarySites(int active, int max) {
    return 'Sites: $active/$max';
  }

  @override
  String fleetSummaryIdle(int haul, int dig) {
    return 'Idle with crew: $haul haulers · $dig diggers';
  }

  @override
  String fleetSummaryCrewless(int count) {
    return 'Vehicles without crew: $count';
  }

  @override
  String fleetSummaryIdleStaff(int drivers, int operators) {
    return 'Idle crew: $drivers drivers · $operators operators';
  }

  @override
  String fleetSummaryNextSite(int haul, int dig) {
    return 'Short for a new site (idle): $haul haulers · $dig diggers';
  }

  @override
  String fleetSummaryTarget(
    String tier,
    int haul,
    int dig,
    int missHaul,
    int missDig,
  ) {
    return '$tier needs $haul haulers + $dig diggers (short $missHaul + $missDig)';
  }

  @override
  String get fleetCandidatesTitle => 'Candidates';

  @override
  String get fleetCandidatesEmpty => 'No one left. New faces are on the way.';

  @override
  String fleetCandidatesHint(int count) {
    return '$count candidates per refresh. More stars = faster.';
  }

  @override
  String fleetCandidatesNext(String time) {
    return 'New candidates in $time';
  }

  @override
  String get fleetCandidatesSoon => 'New candidates arriving…';

  @override
  String get fleetCandidatesAdButton => 'Watch ad, refresh now';

  @override
  String get fleetCandidatesAdFailed =>
      'Ad isn\'t ready yet. Try again in a moment.';

  @override
  String get fleetStaffTitle => 'My crew';

  @override
  String get fleetStaffEmpty => 'No crew yet.';

  @override
  String get fleetStaffIdle => 'Idle';

  @override
  String get fleetStaffIdleHint =>
      'Hops into the next matching vehicle you get.';

  @override
  String fleetStarsLabel(int stars) {
    return '$stars stars';
  }

  @override
  String get fleetStarsLabelShort => 'Stars';

  @override
  String get fleetSpeedLabel => 'Speed';

  @override
  String fleetSpeedValue(String mult) {
    return '×$mult';
  }

  @override
  String get fleetWageLabel => 'Wage (on the job)';

  @override
  String fleetPerSecValue(String amount) {
    return '$amount/s';
  }

  @override
  String get fleetHireCostLabel => 'Hiring cost';

  @override
  String fleetHireButton(String price) {
    return 'Hire · $price';
  }

  @override
  String get fleetHireAutoAssign =>
      'Hops into a matching idle vehicle right away.';

  @override
  String fleetHireNoSeat(String role) {
    return 'No vehicle needs a $role right now. They\'ll wait until you get one.';
  }

  @override
  String get fleetVehicleLabel => 'Vehicle';

  @override
  String get fleetManagersTitle => 'Manager cards';

  @override
  String get fleetManagerLocked => 'Not owned';

  @override
  String get fleetManagerNowLabel => 'Current effect';

  @override
  String get fleetManagerOnBuyLabel => 'When bought';

  @override
  String fleetManagerBuyButton(String price) {
    return 'Buy · $price';
  }

  @override
  String fleetManagerEffectSiteChief(int hours) {
    return 'Sites run at full speed without tapping and keep digging for up to $hours h while you\'re away.';
  }

  @override
  String fleetManagerEffectAccountant(String pct) {
    return 'Collects payments for you and cuts expenses by $pct%.';
  }

  @override
  String get fleetManagerEffectTenderExpert =>
      'Bids for you automatically, never below the margin you set.';

  @override
  String fleetManagerEffectLogistics(String pct) {
    return 'Faster truck rounds: haul +$pct%.';
  }

  @override
  String get fleetDumpSiteTitle => 'Dump site';

  @override
  String fleetDumpSiteDescription(String cost) {
    return 'No dumping fees ($cost/m³) on your jobs, and other firms pay to dump here: passive income.';
  }

  @override
  String get fleetQuarryTitle => 'Quarry';

  @override
  String get fleetQuarryDescription =>
      'Sells gravel and sand. Passive income grows with each level.';

  @override
  String get fleetPassiveIncomeLabel => 'Passive income';

  @override
  String get fleetTotalPassiveLabel => 'Total passive income';

  @override
  String fleetPlotTitle(int number) {
    return 'Plot $number';
  }

  @override
  String get fleetPlotSaleLabel => 'Sale price';

  @override
  String get fleetPlotBlockSites =>
      'All site slots are busy. Finish a job first.';

  @override
  String fleetPlotBlockFleet(int haul, int dig) {
    return 'Needs at least $haul idle hauler(s) and $dig digger(s) with crew.';
  }

  @override
  String fleetPhaseDugValue(String pct) {
    return 'Dug: $pct%';
  }

  @override
  String get fleetGoSiteButton => 'Go to site';

  @override
  String fleetBuildRemaining(String time) {
    return '$time left';
  }

  @override
  String fleetSellButton(String price) {
    return 'Sell · $price';
  }

  @override
  String fleetVehiclesCapacity(int used, int max) {
    return 'Vehicles $used/$max (garage)';
  }

  @override
  String fleetStaffCapacity(int used, int max) {
    return 'Staff $used/$max (office)';
  }

  @override
  String fleetSitesCapacity(int used, int max) {
    return 'Sites $used/$max (office)';
  }

  @override
  String fleetGarageFull(int used, int max) {
    return 'Garage full: $used/$max vehicles. Expand the garage to add more.';
  }

  @override
  String fleetOfficeFull(int used, int max) {
    return 'Office full: $used/$max staff. Expand the office to hire more.';
  }

  @override
  String get fleetGoGarageButton => 'Company → Expand garage';

  @override
  String get fleetGoOfficeButton => 'Company → Expand office';

  @override
  String get fleetProjectsTitle => 'Projects';

  @override
  String get fleetMyProjectsTitle => 'My projects';

  @override
  String get fleetNewProjectSection => 'New project';

  @override
  String get fleetProjectsEmptyTitle => 'Start your first housing project';

  @override
  String get fleetProjectsEmptyBody =>
      'Buy the land, dig the foundation with your own fleet, raise the floors and sell the units. Pick a building type below.';

  @override
  String fleetProjectType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'villa': 'Villa',
      'apartman': 'Apartment block',
      'site': 'Housing estate',
      'rezidans': 'Residence tower',
      'other': 'Housing',
    });
    return '$_temp0';
  }

  @override
  String fleetStage(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'excavation': 'Excavation',
      'foundation': 'Foundation',
      'structure': 'Frame',
      'finishing': 'Finishing',
      'sales': 'Sales',
      'other': 'Done',
    });
    return '$_temp0';
  }

  @override
  String fleetStageLong(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'excavation': 'Excavation',
      'foundation': 'Foundation',
      'structure': 'Frame',
      'finishing': 'Finishing works',
      'sales': 'Sales',
      'other': 'Done',
    });
    return '$_temp0';
  }

  @override
  String fleetStartPhaseButton(String phase, String price) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'foundation': 'Start foundation',
      'structure': 'Start frame',
      'other': 'Start finishing',
    });
    return '$_temp0 · $price';
  }

  @override
  String fleetStartProjectButton(String price) {
    return 'Start project · $price';
  }

  @override
  String fleetNewProjectTitle(String type) {
    return '$type project';
  }

  @override
  String get fleetNewProjectHint =>
      'The land is paid now, each phase when it starts. Excavation opens as a site and is dug by your own fleet.';

  @override
  String fleetProjectMoneyLine(String spent, String revenue, String profit) {
    return 'Spent $spent · Revenue $revenue · Est. profit $profit';
  }

  @override
  String fleetUnitsSold(int sold, int total) {
    return '$sold/$total units sold';
  }

  @override
  String fleetUnitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count homes',
      one: '1 home',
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
    return 'Requires class $cls';
  }

  @override
  String get fleetAwaitingBadge => 'Awaiting payment';

  @override
  String get fleetAddressLabel => 'Address';

  @override
  String get fleetStageLabel => 'Phase';

  @override
  String get fleetUnitsLabel => 'Units';

  @override
  String get fleetUnitPriceLabel => 'Unit price';

  @override
  String get fleetSalesSpeedLabel => 'Sales pace';

  @override
  String fleetSalesSpeedValue(String rate) {
    return '≈ $rate units/day';
  }

  @override
  String get fleetUnitsLeftLabel => 'Units left';

  @override
  String get fleetSalesEtaLabel => 'Est. sell-out';

  @override
  String fleetDaysValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String fleetDaysApproxValue(int count) {
    return '≈ $count days';
  }

  @override
  String get fleetSpentLabel => 'Spent';

  @override
  String get fleetRevenueLabel => 'Revenue';

  @override
  String get fleetRemainingCostLabel => 'Remaining phase cost';

  @override
  String get fleetEstProfitLabel => 'Est. profit';

  @override
  String fleetEstProfitValue(String profit, String pct) {
    return '$profit ($pct%)';
  }

  @override
  String get fleetPendingPhaseHint =>
      'The clock starts once you pay for the phase.';

  @override
  String get fleetProjectDoneNote => 'Project complete: every unit is sold.';

  @override
  String get fleetSalesHint =>
      'Units sell over time based on district price and demand; revenue goes to your cash.';

  @override
  String get fleetDistrictMultLabel => 'District price multiplier';

  @override
  String fleetMultValue(String mult) {
    return '×$mult';
  }

  @override
  String get fleetLandCostLabel => 'Land cost';

  @override
  String get fleetExcavationLabel => 'Excavation (own fleet)';

  @override
  String get fleetTotalInvestmentLabel => 'Total investment';

  @override
  String get fleetEstRevenueLabel => 'Est. revenue';

  @override
  String get fleetBuildTimeLabel => 'Build time';

  @override
  String get fleetProjectBlockDistrict =>
      'You don\'t operate in this district.';

  @override
  String get metaWheelTitle => 'Daily Wheel';

  @override
  String get metaWheelTooltip => 'Daily wheel';

  @override
  String get metaWheelSpinFree => 'Free spin';

  @override
  String get metaWheelSpinAd => 'Watch an ad to spin';

  @override
  String metaWheelFreeLeft(int n) {
    return 'Free spins: $n';
  }

  @override
  String metaWheelAdLeft(int n) {
    return 'Ad spins: $n';
  }

  @override
  String get metaWheelNoSpins => 'No spins left today. Come back tomorrow.';

  @override
  String get metaWheelWon => 'Bonus added to company cash';

  @override
  String metaWheelNextFree(String time) {
    return 'Next free spin: $time';
  }

  @override
  String get metaAdNotReady => 'Ad isn\'t ready yet. Try again in a moment.';

  @override
  String get metaClose => 'Close';

  @override
  String get metaMissionsTitle => 'Daily Missions';

  @override
  String get metaMissionsTooltip => 'Daily missions';

  @override
  String get metaMissionsHint =>
      'Finish a mission to claim its reward. New missions every day.';

  @override
  String metaMissionsResetIn(String time) {
    return 'New missions in: $time';
  }

  @override
  String metaMissionWinTenders(int n) {
    return 'Win $n tenders';
  }

  @override
  String metaMissionDigM3(String volume) {
    return 'Dig $volume';
  }

  @override
  String metaMissionReachCombo(int n) {
    return 'Reach a x$n combo';
  }

  @override
  String metaMissionCompleteJobs(int n) {
    return 'Complete $n jobs';
  }

  @override
  String metaMissionGoldenBuckets(int n) {
    return 'Catch $n golden buckets';
  }

  @override
  String metaMissionProgress(String done, String target) {
    return '$done / $target';
  }

  @override
  String get metaMissionClaim => 'Claim';

  @override
  String get metaMissionClaimed => 'Claimed';

  @override
  String get metaMissionReward => 'Reward';

  @override
  String get metaShopTitle => 'Shop';

  @override
  String get metaShopTooltip => 'Shop';

  @override
  String get metaRemoveAdsTitle => 'Remove Ads';

  @override
  String get metaRemoveAdsBody =>
      'Removes interstitial ads for good. Rewarded ads stay optional, so you can still watch one for bonuses like double payment.';

  @override
  String get metaRemoveAdsBuy => 'Buy';

  @override
  String metaRemoveAdsBuyPrice(String price) {
    return 'Buy · $price';
  }

  @override
  String get metaRemoveAdsOwned => 'Ads removed';

  @override
  String get metaRestore => 'Restore purchases';

  @override
  String get metaRestoreDone => 'Purchase restored.';

  @override
  String get metaRestoreNone => 'No purchases found to restore.';

  @override
  String get metaBuyDone => 'Thank you! Ads removed.';

  @override
  String get metaBuyFailed => 'Purchase not completed.';

  @override
  String get metaPrivacyOptions => 'Privacy options';

  @override
  String get metaOfflineTitle => 'While you were away';

  @override
  String get metaOfflineDuration => 'Time away';

  @override
  String get metaOfflineDug => 'Dug';

  @override
  String get metaOfflineEarned => 'Earnings';

  @override
  String get metaOfflineCollect => 'Collect';

  @override
  String metaOfflineDouble(int mult) {
    return 'Watch an ad, get ${mult}x';
  }

  @override
  String metaDurationHm(int h, int m) {
    return '$h h $m min';
  }

  @override
  String metaDurationM(int m) {
    return '$m min';
  }

  @override
  String get metaNotifJobDoneTitle => 'Job done!';

  @override
  String get metaNotifJobDoneBody => 'Your payment is ready to collect.';

  @override
  String get metaNotifWheelTitle => 'Your wheel is ready';

  @override
  String get metaNotifWheelBody => 'Today\'s free spin is ready.';

  @override
  String get metaAchievementsTitle => 'Achievements';

  @override
  String get metaAchievementsTooltip => 'Achievements';

  @override
  String get metaAchievementUnlocked => 'Achievement unlocked';

  @override
  String metaAchievementsCount(String open, String total) {
    return '$open / $total unlocked';
  }

  @override
  String get metaAchievementsHint =>
      'Each achievement unlocks once and pays its reward to your cash.';

  @override
  String get metaAchievementsGameCenter => 'View in Game Center';

  @override
  String get metaAchievementsLeaderboard => 'Leaderboards';

  @override
  String metaAchievementsPlayer(String alias) {
    return 'Game Center: $alias';
  }

  @override
  String get metaAchievementsOffline =>
      'Not signed in to Game Center; achievements still unlock in the game.';

  @override
  String get metaAchievementDone => 'Unlocked';

  @override
  String metaAchTendersWon(String count) {
    return 'Win $count tenders';
  }

  @override
  String metaAchTotalDugM3(String volume) {
    return 'Dig $volume';
  }

  @override
  String metaAchJobsCompleted(String count) {
    return 'Complete $count jobs';
  }

  @override
  String metaAchBestCombo(String count) {
    return 'Reach an x$count combo';
  }

  @override
  String metaAchGoldenBuckets(String count) {
    return 'Catch $count golden buckets';
  }

  @override
  String metaAchPurchases(String count) {
    return 'Make $count purchases';
  }

  @override
  String metaAchVehicles(String count) {
    return '$count vehicles in the fleet';
  }

  @override
  String metaAchCompanyLevel(String count) {
    return 'Company level $count';
  }

  @override
  String metaAchRank(String count) {
    return 'Top $count in the ranking';
  }

  @override
  String get metaAchRankFirst => 'Reach first place';

  @override
  String metaAchReputationEarned(String count) {
    return 'Earn $count Reputation';
  }

  @override
  String metaAchCash(String money) {
    return '$money in cash';
  }

  @override
  String metaAchManagersOwned(String count) {
    return '$count manager cards';
  }

  @override
  String metaAchConstructionsSold(String count) {
    return 'Sell $count buildings';
  }

  @override
  String get siteEmptyTitle => 'No active sites';

  @override
  String get siteEmptyBody => 'Win a tender and digging starts right away.';

  @override
  String get siteGoToTenders => 'Go to tenders';

  @override
  String get siteBackToTenders => 'Back to tenders';

  @override
  String get siteOpenPayment => 'Collect payment';

  @override
  String get siteProgressLabel => 'Dug';

  @override
  String siteProgressValue(String dug, String total) {
    return '$dug / $total';
  }

  @override
  String get siteTimeLeftLabel => 'Time left';

  @override
  String get siteLateLabel => 'Overdue';

  @override
  String siteLateValue(String time) {
    return '+$time';
  }

  @override
  String get siteAutoRateLabel => 'Idle speed';

  @override
  String siteRateValue(String value) {
    return '$value m³/s';
  }

  @override
  String get siteExpenseLabel => 'Running cost';

  @override
  String siteExpenseValue(String value) {
    return '$value/s';
  }

  @override
  String get siteContractLabel => 'Contract value';

  @override
  String get siteTapHint => 'Tap to dig!';

  @override
  String get siteFinishedBanner => 'Dig complete!';

  @override
  String get sitePaymentTitle => 'PAYMENT';

  @override
  String get sitePaymentGross => 'Contract value';

  @override
  String get sitePaymentEarlyBonus => 'Early finish bonus';

  @override
  String get sitePaymentLateCut => 'Late deduction';

  @override
  String get sitePaymentFuel => 'Fuel';

  @override
  String get sitePaymentWage => 'Wages';

  @override
  String get sitePaymentRent => 'Rent';

  @override
  String get sitePaymentDump => 'Dumping';

  @override
  String get sitePaymentLease => 'Lease deduction';

  @override
  String get sitePaymentBonusCash => 'Collected during the job';

  @override
  String get sitePaymentNet => 'NET';

  @override
  String get sitePaymentCollect => 'Collect';

  @override
  String sitePaymentWatchAd(int mult) {
    return 'Watch an ad, get ${mult}x';
  }

  @override
  String get sitePaymentAdFailed => 'The ad did not finish';

  @override
  String sitePaymentMultiplied(int mult) {
    return '${mult}x!';
  }

  @override
  String get siteComboLabel => 'COMBO';

  @override
  String siteComboValue(int mult) {
    return 'x$mult';
  }

  @override
  String get siteComboHint => 'Tap in rhythm to build a combo';

  @override
  String siteGoldenBucketCash(String amount) {
    return '+$amount';
  }

  @override
  String get siteInstantFinish => 'Watch ad, finish now';

  @override
  String siteRushLabel(String mult) {
    return 'Rush bonus · ${mult}x';
  }

  @override
  String siteRainLabel(int pct) {
    return 'Rain · $pct% slower';
  }

  @override
  String get siteAutoPaidTitle => 'Payment deposited';

  @override
  String siteAutoPaidBody(String site) {
    return '$site · collected by your accountant';
  }

  @override
  String siteAutoPaidCount(int count) {
    return '$count jobs · collected by your accountant';
  }

  @override
  String get siteChanceSkip => 'Skip';

  @override
  String get siteChanceExtraWorkTitle => 'Extra work';

  @override
  String siteChanceExtraWorkBody(String volume, String price) {
    return 'Dig the next plot too: +$volume, contract +$price';
  }

  @override
  String get siteChanceExtraWorkAccept => 'Dig it';

  @override
  String get siteChanceRushTitle => 'Rush bonus';

  @override
  String siteChanceRushBody(String time, String mult) {
    return 'Finish within $time: ${mult}x payment!';
  }

  @override
  String get siteChanceRushAccept => 'I\'m on it';

  @override
  String get siteChanceFillTitle => 'Fill buyer';

  @override
  String siteChanceFillBody(String cash) {
    return 'Sell the soil as fill: +$cash';
  }

  @override
  String get siteChanceFillAccept => 'Sell';

  @override
  String get siteChanceRockTitle => 'Rock vein';

  @override
  String siteChanceRockBody(String cost, String value, String net) {
    return 'Rent a breaker ($cost), sell the rock ($value): net +$net';
  }

  @override
  String get siteChanceRockAccept => 'Break & sell';

  @override
  String get siteChanceRainTitle => 'Rain';

  @override
  String get siteChanceRainBody => 'Watch an ad, pull the tarp: no slowdown.';

  @override
  String get siteChanceRainAccept => 'Pull the tarp';

  @override
  String siteChanceRainSkip(String time, int pct) {
    return 'Skip: $pct% slower for $time';
  }

  @override
  String get siteChanceScrapTitle => 'Scrap found';

  @override
  String siteChanceScrapBody(String cash) {
    return 'Collect and sell it: +$cash';
  }

  @override
  String get siteChanceScrapAccept => 'Collect';

  @override
  String get siteSignDefaultTitle => 'EXCAVATION';

  @override
  String get siteSignDone => 'EXCAVATION COMPLETE';

  @override
  String siteAddress(String neighborhood, String district) {
    return '$neighborhood · $district';
  }

  @override
  String get siteSoilSoft => 'Soft ground';

  @override
  String get siteSoilClay => 'Clay ground';

  @override
  String get siteSoilRock => 'Rocky ground';

  @override
  String sitePaymentClient(String name) {
    return 'Client: $name';
  }

  @override
  String sitePaymentReputation(String amount) {
    return '+$amount Reputation';
  }

  @override
  String get sitePaymentReputationLabel => 'Reputation earned';

  @override
  String get tenderBoardTitle => 'Open tenders';

  @override
  String get tenderRegionLabel => 'District';

  @override
  String get tenderVolumeLabel => 'Volume';

  @override
  String get tenderDurationLabel => 'Duration';

  @override
  String get tenderEstimatedValueLabel => 'Estimated value';

  @override
  String get tenderMinFleetLabel => 'Minimum fleet';

  @override
  String tenderMinFleetValue(int haul, int dig) {
    return '$haul haulers · $dig diggers';
  }

  @override
  String get tenderBidButton => 'Place bid';

  @override
  String get tenderAcceptButton => 'Accept';

  @override
  String get tenderBlockedFleet =>
      'Fleet too small: not enough idle vehicles or crew.';

  @override
  String get tenderBlockedSites =>
      'Site limit reached: finish a job or expand the office.';

  @override
  String get tenderNoVehicles => 'No idle vehicles, the job could not start.';

  @override
  String get tenderAuctionTitle => 'Live auction';

  @override
  String get tenderWithdraw => 'Withdraw';

  @override
  String tenderStartPrice(String amount) {
    return 'Opening price: $amount';
  }

  @override
  String tenderRivalCount(int count) {
    return '$count companies bidding';
  }

  @override
  String get tenderFeedEmpty => 'Companies are crunching numbers…';

  @override
  String tenderCutPercent(String percent) {
    return '-$percent%';
  }

  @override
  String tenderExtended(int sec) {
    return '+${sec}s';
  }

  @override
  String get tenderLowestBid => 'Lowest bid';

  @override
  String get tenderYourBid => 'Your bid';

  @override
  String get tenderNoBidYet => 'You have not bid yet';

  @override
  String get tenderNextCut => 'Next cut';

  @override
  String get tenderLeading => 'You lead!';

  @override
  String get tenderProfitProfit => 'Profitable';

  @override
  String get tenderProfitBreakEven => 'Break-even';

  @override
  String get tenderProfitLoss => 'Loss';

  @override
  String tenderExpectedProfit(String amount) {
    return 'Expected profit: $amount';
  }

  @override
  String tenderCutButton(String percent) {
    return 'CUT $percent%';
  }

  @override
  String get tenderWon => 'You won the tender!';

  @override
  String get tenderLost => 'You lost.';

  @override
  String get tenderWonTitle => 'YOU WON!';

  @override
  String get tenderWonContract => 'Contract price';

  @override
  String get tenderMegaBadge => 'MEGA TENDER';

  @override
  String get tenderMegaHint =>
      'Giant job: open only to firms at the top of the ranking.';

  @override
  String tenderAutoBidTitle(int level) {
    return 'Auto bid · Tender Expert level $level';
  }

  @override
  String tenderAutoBidMinMargin(String percent) {
    return 'Min. margin $percent%';
  }

  @override
  String tenderAutoBidWon(String tender, String amount) {
    return 'Expert won: $tender · $amount';
  }

  @override
  String tenderAutoBidLost(String tender) {
    return 'Expert lost: $tender';
  }

  @override
  String get tenderEstCostLabel => 'Est. cost (your fleet)';

  @override
  String get tenderMarginLabel => 'Est. profit';

  @override
  String get tenderUnitPriceLabel => 'Unit price';

  @override
  String tenderUnitPriceValue(String amount) {
    return '₺$amount/m³';
  }

  @override
  String tenderCardCost(String amount) {
    return 'Cost $amount';
  }

  @override
  String tenderMarginShort(String percent) {
    return 'Profit $percent%';
  }

  @override
  String tenderLossShort(String percent) {
    return 'Loss $percent%';
  }

  @override
  String tenderProfitLine(String percent, String amount) {
    return 'Profit: $percent% · $amount';
  }

  @override
  String tenderLossLine(String percent, String amount) {
    return 'Loss: $percent% · $amount';
  }

  @override
  String get tenderBoardEmpty => 'Waiting for the next tender announcement';

  @override
  String get tenderBoardEmptyHint =>
      'Tenders are announced now and then. Meanwhile, check direct offers from clients.';

  @override
  String get tenderNoDistricts => 'Pick the districts you work in first.';

  @override
  String get tenderOffersTitle => 'Offers (no bidding)';

  @override
  String get tenderOffersEmpty =>
      'No client offers right now; they show up here when the phone rings.';

  @override
  String tenderAddressNeighborhood(String name) {
    return '$name Nbhd.';
  }

  @override
  String tenderAddressParcel(int ada, int parsel) {
    return 'Block $ada Parcel $parsel';
  }

  @override
  String get tenderSoilSoft => 'Soft';

  @override
  String get tenderSoilClay => 'Clay';

  @override
  String get tenderSoilRock => 'Rocky';

  @override
  String get tenderSoilLabel => 'Soil';

  @override
  String get tenderAddressLabel => 'Address';

  @override
  String get tenderNarrowStreet => 'Narrow street: no trailer trucks';

  @override
  String tenderDeadlineLeft(String time) {
    return 'Closes in $time';
  }

  @override
  String tenderOfferLeft(String time) {
    return 'Valid $time';
  }

  @override
  String get tenderClientLabel => 'Client';

  @override
  String get tenderClientContractor => 'Contractor';

  @override
  String get tenderClientIndividual => 'Individual';

  @override
  String get tenderClientCooperative => 'Cooperative';

  @override
  String tenderLoyalBadge(int count) {
    return 'Job #$count';
  }

  @override
  String get tenderSurveyBadge => 'From survey';

  @override
  String get tenderNegotiatedBadge => 'Negotiated';

  @override
  String get tenderAskedPriceLabel => 'Asking price';

  @override
  String get tenderOfferHint =>
      'The client called you directly: no bidding. Accept, decline or negotiate once.';

  @override
  String get tenderRejectButton => 'Decline';

  @override
  String get tenderNegotiateButton => 'Negotiate';

  @override
  String tenderCounterTitle(String amount) {
    return 'Counter-offer: $amount';
  }

  @override
  String tenderCounterOver(String percent) {
    return '$percent% above asking';
  }

  @override
  String get tenderCounterSend => 'Make offer';

  @override
  String tenderCounterAccepted(String client) {
    return '$client accepted your counter-offer.';
  }

  @override
  String tenderCounterRejected(String client) {
    return '$client withdrew the offer.';
  }

  @override
  String tenderNoticeOffer(String client, String place) {
    return 'New offer: $client · $place';
  }

  @override
  String tenderNoticeTender(String place) {
    return 'New tender announced: $place';
  }

  @override
  String get tenderNoticeShow => 'Show';

  @override
  String get tenderJobTypeLabel => 'Job type';

  @override
  String get tenderGrowOffice => 'Company → Expand office';

  @override
  String tenderNextClassHint(String cls) {
    return 'Bigger jobs need company class: $cls';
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
  String get uiStart => 'Start';

  @override
  String get uiEntryTagline => 'Bid, win, dig, get paid, grow your fleet.';

  @override
  String get uiTabTenders => 'Tenders';

  @override
  String get uiTabSites => 'Sites';

  @override
  String get uiTabFleet => 'Fleet';

  @override
  String get uiTabWorkforce => 'Workforce';

  @override
  String get uiTabCompany => 'Company';

  @override
  String get uiNewBadge => 'New';

  @override
  String uiTopLevel(int level) {
    return 'Level $level';
  }

  @override
  String uiTopRank(int rank, int total) {
    return 'Rank $rank/$total';
  }

  @override
  String get uiCompanyCash => 'Cash';

  @override
  String get uiCompanyLevel => 'Level';

  @override
  String get uiCompanyRank => 'Rank';

  @override
  String get uiCompanyTotalDug => 'Total excavated';

  @override
  String get uiCompanyJobsDone => 'Jobs done';

  @override
  String uiRankOf(int rank, int total) {
    return '$rank/$total';
  }

  @override
  String uiRankingTitle(int count) {
    return 'Istanbul\'s top $count excavation firms';
  }

  @override
  String get uiSettingsTitle => 'Settings';

  @override
  String get uiSettingsLanguage => 'Language';

  @override
  String get uiLanguageSystem => 'System';

  @override
  String get uiLanguageTurkish => 'Türkçe';

  @override
  String get uiLanguageEnglish => 'English';

  @override
  String get uiSettingsSound => 'Sound';

  @override
  String get uiSettingsHaptics => 'Vibration';

  @override
  String get uiResetGame => 'Reset game';

  @override
  String get uiResetConfirmTitle => 'Reset the game?';

  @override
  String get uiResetConfirmBody =>
      'Your cash, fleet and all progress will be deleted. This cannot be undone.';

  @override
  String get uiResetConfirm => 'Reset';

  @override
  String get uiCancel => 'Cancel';

  @override
  String get uiComingSoon => 'Coming soon';

  @override
  String uiFleetSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vehicles in your fleet',
      one: '1 vehicle in your fleet',
      zero: 'No vehicles in your fleet',
    );
    return '$_temp0';
  }

  @override
  String uiWorkforceSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people on your crew',
      one: '1 person on your crew',
      zero: 'Nobody on your crew',
    );
    return '$_temp0';
  }

  @override
  String get uiFleetComingSoonBody =>
      'Buying, leasing and upgrading vehicles arrives on this tab in the next update.';

  @override
  String get uiWorkforceComingSoonBody =>
      'Hiring drivers and operators and manager cards arrive on this tab in the next update.';

  @override
  String get uiRented => 'Rented';

  @override
  String get uiOnJob => 'On a job';

  @override
  String get uiIdle => 'Idle';

  @override
  String get uiNoCrew => 'No crew';

  @override
  String uiStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String uiTutorialStepOf(int step, int total) {
    return 'Step $step/$total';
  }

  @override
  String get uiTutorialSkip => 'Skip';

  @override
  String get uiTutorialGotIt => 'Got it';

  @override
  String get uiTutorialTender =>
      'Pick a tender and bid with the button at the bottom right. While the profit meter is green, keep cutting!';

  @override
  String get uiTutorialGoTenders =>
      'Go to the Tenders tab and grab your first job.';

  @override
  String get uiTutorialDig =>
      'Tap the site: every tap digs a bucket! Keep a steady rhythm to build your combo.';

  @override
  String get uiTutorialGoSites => 'Your job has started! Go to the Sites tab.';

  @override
  String get uiTutorialPayment =>
      'When the progress bar on the right fills up, the job is done and you get paid. Tap to speed it up!';

  @override
  String get uiTutorialPaymentReady =>
      'Digging\'s done! Collect your payment and watch the cash roll in.';

  @override
  String get uiTutorialPurchase =>
      'Use your payment to grow the fleet: go to the Fleet tab and buy a new vehicle.';

  @override
  String get uiSiteBadgeHint => 'Payment ready';

  @override
  String get uiTutorialPurchaseFleet =>
      'Pick a vehicle and buy it with the button at the bottom right. More vehicles, bigger tenders!';

  @override
  String get uiFleetBadgeHint => 'A vehicle has no crew';

  @override
  String get uiWorkforceBadgeHint => 'Today\'s candidates are here';

  @override
  String get uiWorkforceIdleBadgeHint => 'Idle crew and a vehicle with no crew';

  @override
  String uiLevelProgressTitle(int from, int to) {
    return 'Level $from › $to';
  }

  @override
  String uiLevelMaxTitle(int level) {
    return 'Level $level — max level';
  }

  @override
  String uiProgressValue(String current, String target) {
    return '$current / $target';
  }

  @override
  String get uiCompanySites => 'Sites';

  @override
  String uiSitesOf(int open, int max) {
    return '$open/$max';
  }

  @override
  String uiGoalLevel(int level, String volume) {
    return 'Level $level: $volume to go';
  }

  @override
  String uiGoalRank(int rank, String volume) {
    return 'Rank $rank: $volume to go';
  }

  @override
  String get uiGoalHint => 'Next goal';

  @override
  String get uiClose => 'Close';

  @override
  String get uiLater => 'Later';

  @override
  String get uiIdentityTitle => 'Company identity';

  @override
  String get uiIdentityName => 'Company name';

  @override
  String uiIdentityNameHint(String name) {
    return 'Leave empty for: $name';
  }

  @override
  String get uiIdentityLogo => 'Logo';

  @override
  String get uiIdentityColor => 'Color';

  @override
  String get uiIdentityPreview => 'Preview';

  @override
  String get uiIdentitySave => 'Save';

  @override
  String get uiIdentityEdit => 'Edit';

  @override
  String get uiIdentitySection => 'Company';

  @override
  String get uiIdentityInviteTitle => 'Name your company';

  @override
  String get uiIdentityInviteBody =>
      'Congrats on your first payment! Pick a name and logo so rivals know you.';

  @override
  String uiIdentityLogoOption(int index) {
    return 'Logo $index';
  }

  @override
  String uiIdentityColorOption(int index) {
    return 'Color $index';
  }

  @override
  String get uiHoldingTitle => 'Holding';

  @override
  String get uiHoldingOpen => 'Holding';

  @override
  String get uiHoldingReputation => 'Reputation';

  @override
  String get uiHoldingRepHint =>
      'Every finished job earns Reputation; finishing early and pricey districts earn more.';

  @override
  String get uiHoldingInvestments => 'Holding investments';

  @override
  String uiPerkLevel(int level, int max) {
    return 'Level $level/$max';
  }

  @override
  String uiPerkCost(int cost) {
    return '$cost Reputation';
  }

  @override
  String get uiPerkMax => 'Max level';

  @override
  String get uiPerkBuy => 'Invest';

  @override
  String uiPerkEffectPlus(String percent) {
    return '+$percent%';
  }

  @override
  String uiPerkEffectMinus(String percent) {
    return '-$percent%';
  }

  @override
  String uiPerkEffectNext(String current, String next) {
    return '$current › $next';
  }

  @override
  String get uiPerkDigSpeed => 'Dig Speed';

  @override
  String get uiPerkDigSpeedDesc => 'Diggers dig faster.';

  @override
  String get uiPerkHaulSpeed => 'Haul Speed';

  @override
  String get uiPerkHaulSpeedDesc => 'Trucks haul faster.';

  @override
  String get uiPerkTenderEdge => 'Tender Edge';

  @override
  String get uiPerkTenderEdgeDesc => 'Rivals give up earlier in auctions.';

  @override
  String get uiPerkStartCash => 'Starting Cash';

  @override
  String get uiPerkStartCashDesc => 'Start every run with more cash.';

  @override
  String get uiPerkOfflineCap => 'Offline Cap';

  @override
  String get uiPerkOfflineCapDesc => 'Earn for longer while you are away.';

  @override
  String get uiPerkPassiveIncome => 'Passive Income';

  @override
  String get uiPerkPassiveIncomeDesc => 'Dump site and quarry earn more.';

  @override
  String get uiPerkManagerDiscount => 'Manager Discount';

  @override
  String get uiPerkManagerDiscountDesc => 'Manager cards cost less.';

  @override
  String get uiPerkGoldenChance => 'Golden Bucket Chance';

  @override
  String get uiPerkGoldenChanceDesc => 'Golden buckets appear more often.';

  @override
  String uiGoalPerk(int reputation) {
    return 'Next investment: $reputation Reputation to go';
  }

  @override
  String get uiGoalPerkReady => 'You can make a holding investment';

  @override
  String get uiGoalLeader => 'You lead the ranking';

  @override
  String get uiDistrictPickTitle => 'Which districts will you work in?';

  @override
  String uiDistrictPickBody(int count) {
    return 'Pick $count districts in Istanbul. Tenders and offers come only from these; later you grow by opening branches.';
  }

  @override
  String get uiDistrictSideEurope => 'European side';

  @override
  String get uiDistrictSideAnatolia => 'Asian side';

  @override
  String get uiDistrictBosphorus => 'BOSPHORUS';

  @override
  String get uiDistrictPriceTier1 => '₺';

  @override
  String get uiDistrictPriceTier2 => '₺₺';

  @override
  String get uiDistrictPriceTier3 => '₺₺₺';

  @override
  String get uiDistrictPriceLegend => 'Price level';

  @override
  String get uiSoilSoft => 'Soft soil';

  @override
  String get uiSoilClay => 'Clay soil';

  @override
  String get uiSoilRock => 'Rocky soil';

  @override
  String get uiDistrictNarrow => 'Narrow streets';

  @override
  String get uiDistrictNarrowLegend => 'Narrow streets: no trucks';

  @override
  String get uiDistrictSuggested => 'Suggested';

  @override
  String get uiDistrictSuggest => 'Pick suggested';

  @override
  String get uiDistrictConfirm => 'Work in these districts';

  @override
  String get uiDistrictSlotEmpty => 'Pick a district';

  @override
  String get uiDistrictRemove => 'Remove';

  @override
  String get uiMapAttribution => '© OpenStreetMap';

  @override
  String get uiMapViewAll => 'All Istanbul';

  @override
  String get uiMapViewCenter => 'Centre';

  @override
  String get uiBranchesTitle => 'Branches';

  @override
  String get uiBranchesBody => 'Jobs come only from the districts you work in.';

  @override
  String get uiBranchOpen => 'Open a branch in a new district';

  @override
  String uiBranchCost(String cash, int reputation) {
    return '$cash + $reputation Reputation';
  }

  @override
  String get uiBranchPickTitle => 'New branch';

  @override
  String get uiBranchPickBody =>
      'Pick a district for the branch. Jobs will come from there too.';

  @override
  String get uiBranchOwned => 'Branch open';

  @override
  String get uiBranchConfirm => 'Open branch';

  @override
  String uiBranchConfirmTitle(String district) {
    return 'Open a branch in $district?';
  }

  @override
  String uiBranchConfirmBody(String cash, int reputation) {
    return 'Cost: $cash cash and $reputation Reputation.';
  }

  @override
  String get uiBranchShort => 'Not enough cash or Reputation';

  @override
  String uiGoalBranch(int reputation) {
    return '$reputation Reputation to a new branch';
  }

  @override
  String get uiGoalBranchReady => 'You can open a new branch';

  @override
  String get uiTabDashboard => 'HQ';

  @override
  String get uiTabProjects => 'Projects';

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
    return 'Class $name';
  }

  @override
  String get uiClassTitle => 'Company class';

  @override
  String uiClassNext(String name) {
    return 'Class $name requirements';
  }

  @override
  String get uiClassMax => 'Top class — every job unlocked';

  @override
  String get uiClassReqM3 => 'Experience';

  @override
  String get uiClassReqTurnover => 'Total revenue';

  @override
  String get uiClassReqReputation => 'Reputation earned';

  @override
  String get uiClassUnlocks =>
      'Bigger tiers open as your class rises: Tier 4 → D, Tier 5 → C, mega → A.';

  @override
  String uiGoalClassM3(String name, String volume) {
    return 'Class $name: $volume to go';
  }

  @override
  String uiGoalClassTurnover(String name, String money) {
    return 'Class $name: $money revenue to go';
  }

  @override
  String uiGoalClassReputation(String name, int count) {
    return 'Class $name: $count Reputation to go';
  }

  @override
  String uiDashDate(int month, int day) {
    return 'Month $month · Day $day';
  }

  @override
  String get uiKpiMonthIncome => 'Revenue (30d)';

  @override
  String get uiKpiMonthExpenses => 'Expenses (30d)';

  @override
  String get uiKpiMonthNet => 'Net profit (30d)';

  @override
  String get uiKpiMonthJobs => 'Jobs (30d)';

  @override
  String get uiKpiTotalEarned => 'Total revenue';

  @override
  String get uiKpiJobsDone => 'Total jobs';

  @override
  String get uiKpiSites => 'Active sites';

  @override
  String get uiKpiFleet => 'Fleet in use';

  @override
  String uiCountOf(int count, int total) {
    return '$count/$total';
  }

  @override
  String uiChartTitle(int days) {
    return 'Income vs expenses, last $days days';
  }

  @override
  String get uiChartIncome => 'Income';

  @override
  String get uiChartExpenses => 'Expenses';

  @override
  String get uiChartNet => 'Net';

  @override
  String get uiChartEmpty =>
      'Early days: the chart fills up with your first payment.';

  @override
  String uiChartDay(int day) {
    return 'Day $day';
  }

  @override
  String get uiChartToday => 'Today';

  @override
  String get uiDashSitesTitle => 'Active sites';

  @override
  String get uiDashSitesEmpty =>
      'No active sites. Win a tender or take a direct offer.';

  @override
  String uiDashSiteLeft(String time) {
    return '$time left';
  }

  @override
  String get uiDashSiteLate => 'Overdue';

  @override
  String get uiDashSitePaymentReady => 'Payment ready';

  @override
  String get uiDashSiteProject => 'Housing dig';

  @override
  String uiDashSitesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more sites',
      one: '+1 more site',
    );
    return '$_temp0';
  }

  @override
  String get uiDashPendingTitle => 'Pending';

  @override
  String get uiDashPendingTenders => 'Open tenders';

  @override
  String get uiDashPendingOffers => 'Direct offers';

  @override
  String get uiDashPendingPayments => 'Awaiting payment';

  @override
  String get uiDashAlertsTitle => 'Alerts';

  @override
  String get uiAlertNone => 'All clear.';

  @override
  String uiAlertCrewless(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vehicles have no crew',
      one: '1 vehicle has no crew',
    );
    return '$_temp0';
  }

  @override
  String uiAlertSitesFull(int count, int total) {
    return 'Site capacity full ($count/$total) — expand the office';
  }

  @override
  String uiAlertGarageFull(int count, int total) {
    return 'Garage full ($count/$total) — expand the garage';
  }

  @override
  String uiAlertMissions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mission rewards to claim',
      one: '1 mission reward to claim',
    );
    return '$_temp0';
  }

  @override
  String get uiAlertWheel => 'Daily wheel ready — spin it from the top bar';

  @override
  String get uiDashJobsTitle => 'Recent jobs';

  @override
  String get uiDashJobsEmpty =>
      'No finished jobs yet. Every finished job is listed here.';

  @override
  String get uiJobsColAddress => 'Address';

  @override
  String get uiJobsColClient => 'Client';

  @override
  String get uiJobsColPrice => 'Price';

  @override
  String get uiJobsColNet => 'Net profit';

  @override
  String get uiJobsColTime => 'Time';

  @override
  String get uiJobsTender => 'Tender';

  @override
  String get uiJobsOnTime => 'On time';

  @override
  String get uiJobsLate => 'Late';

  @override
  String uiDashAddress(String district, String neighborhood) {
    return '$district · $neighborhood';
  }

  @override
  String get uiOfficeTitle => 'Head office';

  @override
  String get uiGarageTitle => 'Garage';

  @override
  String uiFacilityLevel(int level, int max) {
    return 'Level $level/$max';
  }

  @override
  String uiOfficeLimits(int sites, int staff) {
    return '$sites sites · $staff staff';
  }

  @override
  String uiGarageLimits(int count) {
    return '$count vehicles';
  }

  @override
  String uiFacilityNext(String value) {
    return 'Next: $value';
  }

  @override
  String get uiFacilityUpgrade => 'Expand';

  @override
  String get uiFacilityMax => 'Max level';

  @override
  String get uiFacilitiesTitle => 'Office and garage';

  @override
  String get uiFacilitiesBody =>
      'The office sets how many sites you run at once and your staff limit; the garage sets your vehicle limit.';

  @override
  String get uiMapExplorerTitle => 'Istanbul map';

  @override
  String get uiMapExplorerHint =>
      'Zoom in to see neighbourhoods. Tap one for info and surveys.';

  @override
  String get uiMapExplorerOpen => 'Open the Istanbul map';

  @override
  String get uiMapLegendWorked => 'Your district';

  @override
  String get uiMapLegendSite => 'Site';

  @override
  String get uiMapLegendTender => 'Tender / offer';

  @override
  String get uiMapLegendProject => 'Project';

  @override
  String get uiMapLegendSurvey => 'Survey';

  @override
  String uiMapPlace(String neighborhood, String district) {
    return '$neighborhood · $district';
  }

  @override
  String get uiMapSoil => 'Soil';

  @override
  String get uiMapSoilUnknown => 'Unknown';

  @override
  String get uiMapHere => 'Work here';

  @override
  String get uiMapHereNone => 'No work here';

  @override
  String uiMapSurveyStart(String cost) {
    return 'Survey · $cost';
  }

  @override
  String uiMapSurveyRunning(String time) {
    return 'Surveying · $time left';
  }

  @override
  String get uiMapSurveyOfferPending => 'Survey offer on its way';

  @override
  String get uiMapSurveyOfferArrived => 'Survey offer arrived';

  @override
  String uiMapSurveyBusy(int max) {
    return 'Survey crews busy (max $max)';
  }

  @override
  String get uiMapSurveyNoCash => 'Not enough cash';

  @override
  String get uiMapSurveyOutside => 'Not your district: survey costs more';

  @override
  String get uiMapSurveyHint =>
      'A survey reveals the soil and brings a bonus offer.';

  @override
  String uiMapPickNeighborhood(String district) {
    return '$district · pick a neighbourhood';
  }

  @override
  String get uiKeyboardDone => 'Done';

  @override
  String get uiKeyboardSpace => 'space';
}
