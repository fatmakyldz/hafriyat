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
  String get tenderBoardTitle => 'Açık ihaleler';

  @override
  String get tenderBoardLoading => 'Yeni ihaleler geliyor…';

  @override
  String get tenderInvitedBadge => 'Davetli iş';

  @override
  String get tenderInvitedHint => 'Eksiltmesiz alınır, kârı düşüktür.';

  @override
  String get tenderRegionLabel => 'Bölge';

  @override
  String get tenderVolumeLabel => 'Hacim';

  @override
  String get tenderDurationLabel => 'Süre';

  @override
  String get tenderEstimatedValueLabel => 'Tahmini bedel';

  @override
  String get tenderInvitedPriceLabel => 'Davetli bedel';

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
  String get tenderBlockedSites => 'Şantiye sınırı dolu: önce bir işi bitir.';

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
  String get tenderLost => 'Kaybettin. Panoya yeni ihale geldi.';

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
      'Kazı bitince hakedişini al; para kasaya sayarak girer.';

  @override
  String get uiTutorialPurchase =>
      'Hakedişle filonu büyüt: araç alımı Filo sekmesinde yakında.';

  @override
  String get uiSiteBadgeHint => 'Hakediş hazır';
}
