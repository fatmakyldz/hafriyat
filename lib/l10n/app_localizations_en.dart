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
  String get tenderBoardTitle => 'Open tenders';

  @override
  String get tenderBoardLoading => 'New tenders on the way…';

  @override
  String get tenderInvitedBadge => 'Invited job';

  @override
  String get tenderInvitedHint => 'Taken without bidding, lower profit.';

  @override
  String get tenderRegionLabel => 'Region';

  @override
  String get tenderVolumeLabel => 'Volume';

  @override
  String get tenderDurationLabel => 'Duration';

  @override
  String get tenderEstimatedValueLabel => 'Estimated value';

  @override
  String get tenderInvitedPriceLabel => 'Invited price';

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
  String get tenderBlockedSites => 'Site limit reached: finish a job first.';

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
  String get tenderLost => 'You lost. A new tender is on the board.';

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
  String get uiCompanyTotalDug => 'Total dug';

  @override
  String get uiCompanyJobsDone => 'Jobs done';

  @override
  String uiRankOf(int rank, int total) {
    return '$rank/$total';
  }

  @override
  String uiRankingTitle(int count) {
    return 'Istanbul\'s top $count excavators';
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
    return '$stars stars';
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
      'Pick a tender and bid with the button at the bottom right. If the profit meter is green, cut away!';

  @override
  String get uiTutorialGoTenders =>
      'Go to the Tenders tab and grab your first job.';

  @override
  String get uiTutorialDig =>
      'Tap the site: every tap digs a bucket! Keep a rhythm to build a combo.';

  @override
  String get uiTutorialGoSites => 'Your job has started! Go to the Sites tab.';

  @override
  String get uiTutorialPayment =>
      'When digging is done, collect your payment and watch the cash count up.';

  @override
  String get uiTutorialPurchase =>
      'Grow your fleet with your earnings: buying vehicles is coming soon on the Fleet tab.';

  @override
  String get uiSiteBadgeHint => 'Payment ready';
}
