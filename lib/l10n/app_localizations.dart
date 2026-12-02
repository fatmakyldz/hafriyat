import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @coreJobTier1.
  ///
  /// In tr, this message translates to:
  /// **'Villa temeli'**
  String get coreJobTier1;

  /// No description provided for @coreJobTier2.
  ///
  /// In tr, this message translates to:
  /// **'Apartman temeli'**
  String get coreJobTier2;

  /// No description provided for @coreJobTier3.
  ///
  /// In tr, this message translates to:
  /// **'Site'**
  String get coreJobTier3;

  /// No description provided for @coreJobTier4.
  ///
  /// In tr, this message translates to:
  /// **'AVM / plaza'**
  String get coreJobTier4;

  /// No description provided for @coreJobTier5.
  ///
  /// In tr, this message translates to:
  /// **'Metro istasyonu'**
  String get coreJobTier5;

  /// No description provided for @coreJobTier6.
  ///
  /// In tr, this message translates to:
  /// **'Mega proje'**
  String get coreJobTier6;

  /// No description provided for @coreRegionKartal.
  ///
  /// In tr, this message translates to:
  /// **'Kartal'**
  String get coreRegionKartal;

  /// No description provided for @coreRegionPendik.
  ///
  /// In tr, this message translates to:
  /// **'Pendik'**
  String get coreRegionPendik;

  /// No description provided for @coreRegionMaltepe.
  ///
  /// In tr, this message translates to:
  /// **'Maltepe'**
  String get coreRegionMaltepe;

  /// No description provided for @coreRegionKadikoy.
  ///
  /// In tr, this message translates to:
  /// **'Kadıköy'**
  String get coreRegionKadikoy;

  /// No description provided for @coreRegionSisli.
  ///
  /// In tr, this message translates to:
  /// **'Şişli'**
  String get coreRegionSisli;

  /// No description provided for @coreVehicleTruck.
  ///
  /// In tr, this message translates to:
  /// **'Damperli kamyon'**
  String get coreVehicleTruck;

  /// No description provided for @coreVehicleTir.
  ///
  /// In tr, this message translates to:
  /// **'Tır'**
  String get coreVehicleTir;

  /// No description provided for @coreVehicleExcavator20.
  ///
  /// In tr, this message translates to:
  /// **'Ekskavatör 20t'**
  String get coreVehicleExcavator20;

  /// No description provided for @coreVehicleExcavator30.
  ///
  /// In tr, this message translates to:
  /// **'Ekskavatör 30t'**
  String get coreVehicleExcavator30;

  /// No description provided for @coreVehicleExcavator50.
  ///
  /// In tr, this message translates to:
  /// **'Ekskavatör 50t'**
  String get coreVehicleExcavator50;

  /// No description provided for @coreVehicleLoader.
  ///
  /// In tr, this message translates to:
  /// **'Loder'**
  String get coreVehicleLoader;

  /// No description provided for @coreVehicleDozer.
  ///
  /// In tr, this message translates to:
  /// **'Dozer'**
  String get coreVehicleDozer;

  /// No description provided for @coreStaffDriver.
  ///
  /// In tr, this message translates to:
  /// **'Şoför'**
  String get coreStaffDriver;

  /// No description provided for @coreStaffOperator.
  ///
  /// In tr, this message translates to:
  /// **'Operatör'**
  String get coreStaffOperator;

  /// No description provided for @coreManagerSiteChief.
  ///
  /// In tr, this message translates to:
  /// **'Şantiye Şefi'**
  String get coreManagerSiteChief;

  /// No description provided for @coreManagerAccountant.
  ///
  /// In tr, this message translates to:
  /// **'Muhasebeci'**
  String get coreManagerAccountant;

  /// No description provided for @coreManagerTenderExpert.
  ///
  /// In tr, this message translates to:
  /// **'İhale Uzmanı'**
  String get coreManagerTenderExpert;

  /// No description provided for @coreManagerLogisticsChief.
  ///
  /// In tr, this message translates to:
  /// **'Lojistik Şefi'**
  String get coreManagerLogisticsChief;

  /// No description provided for @coreBotCautious.
  ///
  /// In tr, this message translates to:
  /// **'Temkinli'**
  String get coreBotCautious;

  /// No description provided for @coreBotStubborn.
  ///
  /// In tr, this message translates to:
  /// **'İnatçı'**
  String get coreBotStubborn;

  /// No description provided for @coreBotBluffer.
  ///
  /// In tr, this message translates to:
  /// **'Blöfçü'**
  String get coreBotBluffer;

  /// No description provided for @corePlayerCompany.
  ///
  /// In tr, this message translates to:
  /// **'Senin Firman'**
  String get corePlayerCompany;

  /// No description provided for @coreCurrency.
  ///
  /// In tr, this message translates to:
  /// **'₺'**
  String get coreCurrency;

  /// No description provided for @coreMoneyThousand.
  ///
  /// In tr, this message translates to:
  /// **'Bin'**
  String get coreMoneyThousand;

  /// No description provided for @coreMoneyMillion.
  ///
  /// In tr, this message translates to:
  /// **'Mn'**
  String get coreMoneyMillion;

  /// No description provided for @coreMoneyBillion.
  ///
  /// In tr, this message translates to:
  /// **'Mr'**
  String get coreMoneyBillion;

  /// No description provided for @coreVolumeM3.
  ///
  /// In tr, this message translates to:
  /// **'{value} m³'**
  String coreVolumeM3(String value);

  /// No description provided for @coreDurationMinSec.
  ///
  /// In tr, this message translates to:
  /// **'{min} dk {sec} sn'**
  String coreDurationMinSec(int min, int sec);

  /// No description provided for @coreDurationSec.
  ///
  /// In tr, this message translates to:
  /// **'{sec} sn'**
  String coreDurationSec(int sec);

  /// No description provided for @coreRivalName1.
  ///
  /// In tr, this message translates to:
  /// **'Kepçe Kardeşler Hafriyat'**
  String get coreRivalName1;

  /// No description provided for @coreRivalName2.
  ///
  /// In tr, this message translates to:
  /// **'Toprakaltı Yapı'**
  String get coreRivalName2;

  /// No description provided for @coreRivalName3.
  ///
  /// In tr, this message translates to:
  /// **'Demirkova İnşaat'**
  String get coreRivalName3;

  /// No description provided for @coreRivalName4.
  ///
  /// In tr, this message translates to:
  /// **'Çukurbaşı Hafriyat'**
  String get coreRivalName4;

  /// No description provided for @coreRivalName5.
  ///
  /// In tr, this message translates to:
  /// **'Yamaç Kazı'**
  String get coreRivalName5;

  /// No description provided for @coreRivalName6.
  ///
  /// In tr, this message translates to:
  /// **'Bozkır Toprak İşleri'**
  String get coreRivalName6;

  /// No description provided for @coreRivalName7.
  ///
  /// In tr, this message translates to:
  /// **'Kırmızı Damper Lojistik'**
  String get coreRivalName7;

  /// No description provided for @coreRivalName8.
  ///
  /// In tr, this message translates to:
  /// **'Derinova Hafriyat'**
  String get coreRivalName8;

  /// No description provided for @coreRivalName9.
  ///
  /// In tr, this message translates to:
  /// **'Sarıkepçe Yapı'**
  String get coreRivalName9;

  /// No description provided for @coreRivalName10.
  ///
  /// In tr, this message translates to:
  /// **'Kayalı Tepe Kazı'**
  String get coreRivalName10;

  /// No description provided for @coreRivalName11.
  ///
  /// In tr, this message translates to:
  /// **'Altınkürek İnşaat'**
  String get coreRivalName11;

  /// No description provided for @coreRivalName12.
  ///
  /// In tr, this message translates to:
  /// **'Paletli Usta Hafriyat'**
  String get coreRivalName12;

  /// No description provided for @coreRivalName13.
  ///
  /// In tr, this message translates to:
  /// **'Dörtyol Toprak'**
  String get coreRivalName13;

  /// No description provided for @coreRivalName14.
  ///
  /// In tr, this message translates to:
  /// **'Mavi Kova Kazı'**
  String get coreRivalName14;

  /// No description provided for @coreRivalName15.
  ///
  /// In tr, this message translates to:
  /// **'Taşlıdere Hafriyat'**
  String get coreRivalName15;

  /// No description provided for @coreRivalName16.
  ///
  /// In tr, this message translates to:
  /// **'Gürkepçe Yapı'**
  String get coreRivalName16;

  /// No description provided for @coreRivalName17.
  ///
  /// In tr, this message translates to:
  /// **'Yokuşbaşı Hafriyat'**
  String get coreRivalName17;

  /// No description provided for @coreRivalName18.
  ///
  /// In tr, this message translates to:
  /// **'Tozduman Kazı'**
  String get coreRivalName18;

  /// No description provided for @coreRivalName19.
  ///
  /// In tr, this message translates to:
  /// **'Ufuk Damper'**
  String get coreRivalName19;

  /// No description provided for @coreAppTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hafriyat Patronu'**
  String get coreAppTitle;

  /// No description provided for @fleetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Filo'**
  String get fleetTitle;

  /// No description provided for @fleetWorkforceTitle.
  ///
  /// In tr, this message translates to:
  /// **'İş Gücü'**
  String get fleetWorkforceTitle;

  /// No description provided for @fleetOwnedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Filom'**
  String get fleetOwnedTitle;

  /// No description provided for @fleetOwnedEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz aracın yok.'**
  String get fleetOwnedEmpty;

  /// No description provided for @fleetShopTitle.
  ///
  /// In tr, this message translates to:
  /// **'Satın al'**
  String get fleetShopTitle;

  /// No description provided for @fleetRoleHaul.
  ///
  /// In tr, this message translates to:
  /// **'Taşıyıcı'**
  String get fleetRoleHaul;

  /// No description provided for @fleetRoleDig.
  ///
  /// In tr, this message translates to:
  /// **'Kazıcı'**
  String get fleetRoleDig;

  /// No description provided for @fleetRoleLoad.
  ///
  /// In tr, this message translates to:
  /// **'Yükleyici'**
  String get fleetRoleLoad;

  /// No description provided for @fleetRolePush.
  ///
  /// In tr, this message translates to:
  /// **'İtici'**
  String get fleetRolePush;

  /// No description provided for @fleetRoleLabel.
  ///
  /// In tr, this message translates to:
  /// **'Rolü'**
  String get fleetRoleLabel;

  /// No description provided for @fleetStatLabel.
  ///
  /// In tr, this message translates to:
  /// **'Katkı'**
  String get fleetStatLabel;

  /// No description provided for @fleetRateValue.
  ///
  /// In tr, this message translates to:
  /// **'{value} m³/sn'**
  String fleetRateValue(String value);

  /// No description provided for @fleetStatHaul.
  ///
  /// In tr, this message translates to:
  /// **'Taşıma {rate}'**
  String fleetStatHaul(String rate);

  /// No description provided for @fleetStatDig.
  ///
  /// In tr, this message translates to:
  /// **'Kazma {rate}'**
  String fleetStatDig(String rate);

  /// No description provided for @fleetStatHaulBoost.
  ///
  /// In tr, this message translates to:
  /// **'Kamyon beklemesi −%{pct}'**
  String fleetStatHaulBoost(String pct);

  /// No description provided for @fleetStatSiteBoost.
  ///
  /// In tr, this message translates to:
  /// **'Saha hızı +%{pct}'**
  String fleetStatSiteBoost(String pct);

  /// No description provided for @fleetStatLevelBonus.
  ///
  /// In tr, this message translates to:
  /// **'Seviye katkısı +%{pct}'**
  String fleetStatLevelBonus(String pct);

  /// No description provided for @fleetLevelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye'**
  String get fleetLevelLabel;

  /// No description provided for @fleetLevelValue.
  ///
  /// In tr, this message translates to:
  /// **'{level}/{max}'**
  String fleetLevelValue(int level, int max);

  /// No description provided for @fleetNextLevelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki seviye'**
  String get fleetNextLevelLabel;

  /// No description provided for @fleetCrewLabel.
  ///
  /// In tr, this message translates to:
  /// **'Eleman'**
  String get fleetCrewLabel;

  /// No description provided for @fleetCrewValue.
  ///
  /// In tr, this message translates to:
  /// **'{role} {stars}★'**
  String fleetCrewValue(String role, int stars);

  /// No description provided for @fleetNoCrew.
  ///
  /// In tr, this message translates to:
  /// **'Eleman yok'**
  String get fleetNoCrew;

  /// No description provided for @fleetJobLabel.
  ///
  /// In tr, this message translates to:
  /// **'İş'**
  String get fleetJobLabel;

  /// No description provided for @fleetIdle.
  ///
  /// In tr, this message translates to:
  /// **'Boşta'**
  String get fleetIdle;

  /// No description provided for @fleetOnJob.
  ///
  /// In tr, this message translates to:
  /// **'İşte: {job}'**
  String fleetOnJob(String job);

  /// No description provided for @fleetOwnershipLabel.
  ///
  /// In tr, this message translates to:
  /// **'Mülkiyet'**
  String get fleetOwnershipLabel;

  /// No description provided for @fleetOwnedValue.
  ///
  /// In tr, this message translates to:
  /// **'Sahipsin'**
  String get fleetOwnedValue;

  /// No description provided for @fleetRentedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Kiralık'**
  String get fleetRentedBadge;

  /// No description provided for @fleetLeaseBadge.
  ///
  /// In tr, this message translates to:
  /// **'Leasing'**
  String get fleetLeaseBadge;

  /// No description provided for @fleetRentedHint.
  ///
  /// In tr, this message translates to:
  /// **'Kiralık araç çalıştığı her saniye {amount} kira yazar. Satın alırsan kira biter. Kiradayken de yükseltebilirsin.'**
  String fleetRentedHint(String amount);

  /// No description provided for @fleetLeaseRemainingLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kalan leasing'**
  String get fleetLeaseRemainingLabel;

  /// No description provided for @fleetLeaseDeductionHint.
  ///
  /// In tr, this message translates to:
  /// **'Kalan tutar her hakedişten %{pct} kesilerek ödenir. Faiz yok.'**
  String fleetLeaseDeductionHint(String pct);

  /// No description provided for @fleetCrewNeededHint.
  ///
  /// In tr, this message translates to:
  /// **'Bu araç başında {role} olmadan çalışmaz.'**
  String fleetCrewNeededHint(String role);

  /// No description provided for @fleetGoWorkforceButton.
  ///
  /// In tr, this message translates to:
  /// **'Eleman gerekli → İş Gücü'**
  String get fleetGoWorkforceButton;

  /// No description provided for @fleetGoFleetButton.
  ///
  /// In tr, this message translates to:
  /// **'Araç al → Filo'**
  String get fleetGoFleetButton;

  /// No description provided for @fleetBuyOutButton.
  ///
  /// In tr, this message translates to:
  /// **'Satın al · {price}'**
  String fleetBuyOutButton(String price);

  /// No description provided for @fleetUpgradeButton.
  ///
  /// In tr, this message translates to:
  /// **'Yükselt · {price}'**
  String fleetUpgradeButton(String price);

  /// No description provided for @fleetMaxLevelButton.
  ///
  /// In tr, this message translates to:
  /// **'En üst seviye'**
  String get fleetMaxLevelButton;

  /// No description provided for @fleetMaxLevelReason.
  ///
  /// In tr, this message translates to:
  /// **'En üst seviyede.'**
  String get fleetMaxLevelReason;

  /// No description provided for @fleetBuyButton.
  ///
  /// In tr, this message translates to:
  /// **'Peşin al · {price}'**
  String fleetBuyButton(String price);

  /// No description provided for @fleetLeaseButton.
  ///
  /// In tr, this message translates to:
  /// **'Leasing · {price}'**
  String fleetLeaseButton(String price);

  /// No description provided for @fleetPriceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat'**
  String get fleetPriceLabel;

  /// No description provided for @fleetLeaseDownLabel.
  ///
  /// In tr, this message translates to:
  /// **'Leasing peşinatı'**
  String get fleetLeaseDownLabel;

  /// No description provided for @fleetLeaseRestLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hakedişlerden kesilecek'**
  String get fleetLeaseRestLabel;

  /// No description provided for @fleetLeaseHint.
  ///
  /// In tr, this message translates to:
  /// **'Leasing: %{down} peşinat, kalanı sonraki hakedişlerden %{cut} kesilerek ödenir. Faiz, gecikme, haciz yok.'**
  String fleetLeaseHint(String down, String cut);

  /// No description provided for @fleetBuyCrewHint.
  ///
  /// In tr, this message translates to:
  /// **'Çalışması için bir {role} gerekir; boşta varsa otomatik atanır.'**
  String fleetBuyCrewHint(String role);

  /// No description provided for @fleetLeaseOnlyHint.
  ///
  /// In tr, this message translates to:
  /// **'Peşine kasa yetmiyor, leasing ile alabilirsin.'**
  String get fleetLeaseOnlyHint;

  /// No description provided for @fleetNotEnoughCash.
  ///
  /// In tr, this message translates to:
  /// **'Kasa yetmiyor: {amount} eksik.'**
  String fleetNotEnoughCash(String amount);

  /// No description provided for @fleetActionFailed.
  ///
  /// In tr, this message translates to:
  /// **'İşlem yapılamadı.'**
  String get fleetActionFailed;

  /// No description provided for @fleetSummarySites.
  ///
  /// In tr, this message translates to:
  /// **'Şantiye: {active}/{max}'**
  String fleetSummarySites(int active, int max);

  /// No description provided for @fleetSummaryIdle.
  ///
  /// In tr, this message translates to:
  /// **'Boşta, elemanlı: {haul} taşıyıcı · {dig} kazıcı'**
  String fleetSummaryIdle(int haul, int dig);

  /// No description provided for @fleetSummaryCrewless.
  ///
  /// In tr, this message translates to:
  /// **'Elemansız araç: {count}'**
  String fleetSummaryCrewless(int count);

  /// No description provided for @fleetSummaryIdleStaff.
  ///
  /// In tr, this message translates to:
  /// **'Boşta eleman: {drivers} şoför · {operators} operatör'**
  String fleetSummaryIdleStaff(int drivers, int operators);

  /// No description provided for @fleetSummaryNextSite.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şantiye için boşta eksik: {haul} taşıyıcı · {dig} kazıcı'**
  String fleetSummaryNextSite(int haul, int dig);

  /// No description provided for @fleetSummaryTarget.
  ///
  /// In tr, this message translates to:
  /// **'{tier} için {haul} taşıyıcı + {dig} kazıcı gerekir (eksik: {missHaul} + {missDig})'**
  String fleetSummaryTarget(
    String tier,
    int haul,
    int dig,
    int missHaul,
    int missDig,
  );

  /// No description provided for @fleetCandidatesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Adaylar'**
  String get fleetCandidatesTitle;

  /// No description provided for @fleetCandidatesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Aday kalmadı. Yenileri yolda.'**
  String get fleetCandidatesEmpty;

  /// No description provided for @fleetCandidatesHint.
  ///
  /// In tr, this message translates to:
  /// **'Her yenilemede {count} aday gelir. Yıldız = hız.'**
  String fleetCandidatesHint(int count);

  /// No description provided for @fleetCandidatesNext.
  ///
  /// In tr, this message translates to:
  /// **'Yeni adaylar: {time} sonra'**
  String fleetCandidatesNext(String time);

  /// No description provided for @fleetCandidatesSoon.
  ///
  /// In tr, this message translates to:
  /// **'Yeni adaylar geliyor…'**
  String get fleetCandidatesSoon;

  /// No description provided for @fleetCandidatesAdButton.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izle, hemen yenile'**
  String get fleetCandidatesAdButton;

  /// No description provided for @fleetCandidatesAdFailed.
  ///
  /// In tr, this message translates to:
  /// **'Reklam hazır değil, biraz sonra tekrar dene.'**
  String get fleetCandidatesAdFailed;

  /// No description provided for @fleetStaffTitle.
  ///
  /// In tr, this message translates to:
  /// **'Elemanlarım'**
  String get fleetStaffTitle;

  /// No description provided for @fleetStaffEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz elemanın yok.'**
  String get fleetStaffEmpty;

  /// No description provided for @fleetStaffIdle.
  ///
  /// In tr, this message translates to:
  /// **'Boşta'**
  String get fleetStaffIdle;

  /// No description provided for @fleetStaffIdleHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygun bir araç alınca bu eleman otomatik atanır.'**
  String get fleetStaffIdleHint;

  /// No description provided for @fleetStarsLabel.
  ///
  /// In tr, this message translates to:
  /// **'{stars} yıldız'**
  String fleetStarsLabel(int stars);

  /// No description provided for @fleetStarsLabelShort.
  ///
  /// In tr, this message translates to:
  /// **'Yıldız'**
  String get fleetStarsLabelShort;

  /// No description provided for @fleetSpeedLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hız'**
  String get fleetSpeedLabel;

  /// No description provided for @fleetSpeedValue.
  ///
  /// In tr, this message translates to:
  /// **'×{mult}'**
  String fleetSpeedValue(String mult);

  /// No description provided for @fleetWageLabel.
  ///
  /// In tr, this message translates to:
  /// **'Maaş (çalışırken)'**
  String get fleetWageLabel;

  /// No description provided for @fleetPerSecValue.
  ///
  /// In tr, this message translates to:
  /// **'{amount}/sn'**
  String fleetPerSecValue(String amount);

  /// No description provided for @fleetHireCostLabel.
  ///
  /// In tr, this message translates to:
  /// **'İşe alma bedeli'**
  String get fleetHireCostLabel;

  /// No description provided for @fleetHireButton.
  ///
  /// In tr, this message translates to:
  /// **'İşe al · {price}'**
  String fleetHireButton(String price);

  /// No description provided for @fleetHireAutoAssign.
  ///
  /// In tr, this message translates to:
  /// **'İşe alınca boştaki uygun araca otomatik atanır.'**
  String get fleetHireAutoAssign;

  /// No description provided for @fleetHireNoSeat.
  ///
  /// In tr, this message translates to:
  /// **'{role} bekleyen boş araç yok; eleman araç alınana kadar boşta bekler.'**
  String fleetHireNoSeat(String role);

  /// No description provided for @fleetVehicleLabel.
  ///
  /// In tr, this message translates to:
  /// **'Araç'**
  String get fleetVehicleLabel;

  /// No description provided for @fleetManagersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici kartları'**
  String get fleetManagersTitle;

  /// No description provided for @fleetManagerLocked.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get fleetManagerLocked;

  /// No description provided for @fleetManagerNowLabel.
  ///
  /// In tr, this message translates to:
  /// **'Şimdiki etki'**
  String get fleetManagerNowLabel;

  /// No description provided for @fleetManagerOnBuyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Alınca'**
  String get fleetManagerOnBuyLabel;

  /// No description provided for @fleetManagerBuyButton.
  ///
  /// In tr, this message translates to:
  /// **'Al · {price}'**
  String fleetManagerBuyButton(String price);

  /// No description provided for @fleetManagerEffectSiteChief.
  ///
  /// In tr, this message translates to:
  /// **'Saha dokunmadan da tam hızda çalışır; oyun kapalıyken işler {hours} saate kadar ilerler.'**
  String fleetManagerEffectSiteChief(int hours);

  /// No description provided for @fleetManagerEffectAccountant.
  ///
  /// In tr, this message translates to:
  /// **'Hakediş kendiliğinden kasaya girer, giderler %{pct} düşer.'**
  String fleetManagerEffectAccountant(String pct);

  /// No description provided for @fleetManagerEffectTenderExpert.
  ///
  /// In tr, this message translates to:
  /// **'Belirlediğin asgari kâr marjıyla ihalelere otomatik girer.'**
  String get fleetManagerEffectTenderExpert;

  /// No description provided for @fleetManagerEffectLogistics.
  ///
  /// In tr, this message translates to:
  /// **'Kamyon tur süresi kısalır: taşıma +%{pct}.'**
  String fleetManagerEffectLogistics(String pct);

  /// No description provided for @fleetDumpSiteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Döküm sahası'**
  String get fleetDumpSiteTitle;

  /// No description provided for @fleetDumpSiteDescription.
  ///
  /// In tr, this message translates to:
  /// **'Her işte döküm gideri ({cost}/m³) sıfırlanır, başka firmaların dökümünden pasif gelir gelir.'**
  String fleetDumpSiteDescription(String cost);

  /// No description provided for @fleetQuarryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Taş ocağı'**
  String get fleetQuarryTitle;

  /// No description provided for @fleetQuarryDescription.
  ///
  /// In tr, this message translates to:
  /// **'Mıcır ve kum satar: her seviyede pasif gelir artar.'**
  String get fleetQuarryDescription;

  /// No description provided for @fleetPassiveIncomeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Pasif gelir'**
  String get fleetPassiveIncomeLabel;

  /// No description provided for @fleetTotalPassiveLabel.
  ///
  /// In tr, this message translates to:
  /// **'Toplam pasif gelir'**
  String get fleetTotalPassiveLabel;

  /// No description provided for @fleetPlotTitle.
  ///
  /// In tr, this message translates to:
  /// **'Arsa {number}'**
  String fleetPlotTitle(int number);

  /// No description provided for @fleetPlotSaleLabel.
  ///
  /// In tr, this message translates to:
  /// **'Satış bedeli'**
  String get fleetPlotSaleLabel;

  /// No description provided for @fleetPlotBlockSites.
  ///
  /// In tr, this message translates to:
  /// **'Şantiye sınırı dolu: önce bir işi bitir.'**
  String get fleetPlotBlockSites;

  /// No description provided for @fleetPlotBlockFleet.
  ///
  /// In tr, this message translates to:
  /// **'Boşta, elemanlı en az {haul} taşıyıcı ve {dig} kazıcı gerekli.'**
  String fleetPlotBlockFleet(int haul, int dig);

  /// No description provided for @fleetPhaseDugValue.
  ///
  /// In tr, this message translates to:
  /// **'Kazılan: %{pct}'**
  String fleetPhaseDugValue(String pct);

  /// No description provided for @fleetGoSiteButton.
  ///
  /// In tr, this message translates to:
  /// **'Şantiyeye git'**
  String get fleetGoSiteButton;

  /// No description provided for @fleetBuildRemaining.
  ///
  /// In tr, this message translates to:
  /// **'Kalan süre: {time}'**
  String fleetBuildRemaining(String time);

  /// No description provided for @fleetSellButton.
  ///
  /// In tr, this message translates to:
  /// **'Sat · {price}'**
  String fleetSellButton(String price);

  /// No description provided for @fleetVehiclesCapacity.
  ///
  /// In tr, this message translates to:
  /// **'Araçlar {used}/{max} (garaj)'**
  String fleetVehiclesCapacity(int used, int max);

  /// No description provided for @fleetStaffCapacity.
  ///
  /// In tr, this message translates to:
  /// **'Elemanlar {used}/{max} (ofis)'**
  String fleetStaffCapacity(int used, int max);

  /// No description provided for @fleetSitesCapacity.
  ///
  /// In tr, this message translates to:
  /// **'Şantiye {used}/{max} (ofis)'**
  String fleetSitesCapacity(int used, int max);

  /// No description provided for @fleetGarageFull.
  ///
  /// In tr, this message translates to:
  /// **'Garaj dolu: {used}/{max} araç. Yeni araç için garajı büyüt.'**
  String fleetGarageFull(int used, int max);

  /// No description provided for @fleetOfficeFull.
  ///
  /// In tr, this message translates to:
  /// **'Ofis dolu: {used}/{max} eleman. Yeni eleman için ofisi büyüt.'**
  String fleetOfficeFull(int used, int max);

  /// No description provided for @fleetGoGarageButton.
  ///
  /// In tr, this message translates to:
  /// **'Şirket → Garajı büyüt'**
  String get fleetGoGarageButton;

  /// No description provided for @fleetGoOfficeButton.
  ///
  /// In tr, this message translates to:
  /// **'Şirket → Ofisi büyüt'**
  String get fleetGoOfficeButton;

  /// No description provided for @fleetProjectsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Projeler'**
  String get fleetProjectsTitle;

  /// No description provided for @fleetMyProjectsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Projelerim'**
  String get fleetMyProjectsTitle;

  /// No description provided for @fleetNewProjectSection.
  ///
  /// In tr, this message translates to:
  /// **'Yeni proje'**
  String get fleetNewProjectSection;

  /// No description provided for @fleetProjectsEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlk konut projeni başlat'**
  String get fleetProjectsEmptyTitle;

  /// No description provided for @fleetProjectsEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Arsayı al, temeli kendi filonla kaz, katları çık, daireleri sat. Aşağıdan bir yapı türü seç.'**
  String get fleetProjectsEmptyBody;

  /// No description provided for @fleetProjectType.
  ///
  /// In tr, this message translates to:
  /// **'{type, select, villa{Villa} apartman{Apartman} site{Site} rezidans{Rezidans} other{Konut}}'**
  String fleetProjectType(String type);

  /// No description provided for @fleetStage.
  ///
  /// In tr, this message translates to:
  /// **'{phase, select, excavation{Hafriyat} foundation{Temel} structure{Kaba} finishing{İnce} sales{Satış} other{Bitti}}'**
  String fleetStage(String phase);

  /// No description provided for @fleetStageLong.
  ///
  /// In tr, this message translates to:
  /// **'{phase, select, excavation{Hafriyat} foundation{Temel} structure{Kaba inşaat} finishing{İnce işler} sales{Satış} other{Bitti}}'**
  String fleetStageLong(String phase);

  /// No description provided for @fleetStartPhaseButton.
  ///
  /// In tr, this message translates to:
  /// **'{phase, select, foundation{Temeli başlat} structure{Kaba inşaatı başlat} other{İnce işleri başlat}} · {price}'**
  String fleetStartPhaseButton(String phase, String price);

  /// No description provided for @fleetStartProjectButton.
  ///
  /// In tr, this message translates to:
  /// **'Projeyi başlat · {price}'**
  String fleetStartProjectButton(String price);

  /// No description provided for @fleetNewProjectTitle.
  ///
  /// In tr, this message translates to:
  /// **'{type} projesi'**
  String fleetNewProjectTitle(String type);

  /// No description provided for @fleetNewProjectHint.
  ///
  /// In tr, this message translates to:
  /// **'Arsa bedeli şimdi ödenir; her aşamanın bedeli o aşama başlarken. Hafriyat şantiye olarak açılır ve kendi filonla kazılır.'**
  String get fleetNewProjectHint;

  /// No description provided for @fleetProjectMoneyLine.
  ///
  /// In tr, this message translates to:
  /// **'Harcanan {spent} · Hasılat {revenue} · Tahmini kâr {profit}'**
  String fleetProjectMoneyLine(String spent, String revenue, String profit);

  /// No description provided for @fleetUnitsSold.
  ///
  /// In tr, this message translates to:
  /// **'{sold}/{total} konut satıldı'**
  String fleetUnitsSold(int sold, int total);

  /// No description provided for @fleetUnitsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} konut}}'**
  String fleetUnitsCount(int count);

  /// No description provided for @fleetClassLetter.
  ///
  /// In tr, this message translates to:
  /// **'{level, select, 1{H} 2{G} 3{F} 4{E} 5{D} 6{C} 7{B} other{A}}'**
  String fleetClassLetter(String level);

  /// No description provided for @fleetClassRequired.
  ///
  /// In tr, this message translates to:
  /// **'{cls} sınıfı gerekir'**
  String fleetClassRequired(String cls);

  /// No description provided for @fleetAwaitingBadge.
  ///
  /// In tr, this message translates to:
  /// **'Bedel bekliyor'**
  String get fleetAwaitingBadge;

  /// No description provided for @fleetAddressLabel.
  ///
  /// In tr, this message translates to:
  /// **'Adres'**
  String get fleetAddressLabel;

  /// No description provided for @fleetStageLabel.
  ///
  /// In tr, this message translates to:
  /// **'Aşama'**
  String get fleetStageLabel;

  /// No description provided for @fleetUnitsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Konut sayısı'**
  String get fleetUnitsLabel;

  /// No description provided for @fleetUnitPriceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Konut fiyatı'**
  String get fleetUnitPriceLabel;

  /// No description provided for @fleetSalesSpeedLabel.
  ///
  /// In tr, this message translates to:
  /// **'Satış hızı'**
  String get fleetSalesSpeedLabel;

  /// No description provided for @fleetSalesSpeedValue.
  ///
  /// In tr, this message translates to:
  /// **'≈ {rate} konut/gün'**
  String fleetSalesSpeedValue(String rate);

  /// No description provided for @fleetUnitsLeftLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kalan konut'**
  String get fleetUnitsLeftLabel;

  /// No description provided for @fleetSalesEtaLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini bitiş'**
  String get fleetSalesEtaLabel;

  /// No description provided for @fleetDaysValue.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} gün}}'**
  String fleetDaysValue(int count);

  /// No description provided for @fleetDaysApproxValue.
  ///
  /// In tr, this message translates to:
  /// **'≈ {count} gün'**
  String fleetDaysApproxValue(int count);

  /// No description provided for @fleetSpentLabel.
  ///
  /// In tr, this message translates to:
  /// **'Harcanan'**
  String get fleetSpentLabel;

  /// No description provided for @fleetRevenueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hasılat'**
  String get fleetRevenueLabel;

  /// No description provided for @fleetRemainingCostLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kalan aşama bedeli'**
  String get fleetRemainingCostLabel;

  /// No description provided for @fleetEstProfitLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini kâr'**
  String get fleetEstProfitLabel;

  /// No description provided for @fleetEstProfitValue.
  ///
  /// In tr, this message translates to:
  /// **'{profit} (%{pct})'**
  String fleetEstProfitValue(String profit, String pct);

  /// No description provided for @fleetPendingPhaseHint.
  ///
  /// In tr, this message translates to:
  /// **'Bedeli ödeyince süre işlemeye başlar.'**
  String get fleetPendingPhaseHint;

  /// No description provided for @fleetProjectDoneNote.
  ///
  /// In tr, this message translates to:
  /// **'Proje tamamlandı: tüm konutlar satıldı.'**
  String get fleetProjectDoneNote;

  /// No description provided for @fleetSalesHint.
  ///
  /// In tr, this message translates to:
  /// **'Konutlar ilçe fiyatına ve talebe göre zamanla satılır; hasılat kasaya girer.'**
  String get fleetSalesHint;

  /// No description provided for @fleetDistrictMultLabel.
  ///
  /// In tr, this message translates to:
  /// **'İlçe fiyat çarpanı'**
  String get fleetDistrictMultLabel;

  /// No description provided for @fleetMultValue.
  ///
  /// In tr, this message translates to:
  /// **'×{mult}'**
  String fleetMultValue(String mult);

  /// No description provided for @fleetLandCostLabel.
  ///
  /// In tr, this message translates to:
  /// **'Arsa bedeli'**
  String get fleetLandCostLabel;

  /// No description provided for @fleetExcavationLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hafriyat (kendi filon)'**
  String get fleetExcavationLabel;

  /// No description provided for @fleetTotalInvestmentLabel.
  ///
  /// In tr, this message translates to:
  /// **'Toplam yatırım'**
  String get fleetTotalInvestmentLabel;

  /// No description provided for @fleetEstRevenueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini hasılat'**
  String get fleetEstRevenueLabel;

  /// No description provided for @fleetBuildTimeLabel.
  ///
  /// In tr, this message translates to:
  /// **'İnşaat süresi'**
  String get fleetBuildTimeLabel;

  /// No description provided for @fleetProjectBlockDistrict.
  ///
  /// In tr, this message translates to:
  /// **'Bu ilçede çalışmıyorsun.'**
  String get fleetProjectBlockDistrict;

  /// No description provided for @metaWheelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Çark'**
  String get metaWheelTitle;

  /// No description provided for @metaWheelTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Günlük çark'**
  String get metaWheelTooltip;

  /// No description provided for @metaWheelSpinFree.
  ///
  /// In tr, this message translates to:
  /// **'Bedava çevir'**
  String get metaWheelSpinFree;

  /// No description provided for @metaWheelSpinAd.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izle, çevir'**
  String get metaWheelSpinAd;

  /// No description provided for @metaWheelFreeLeft.
  ///
  /// In tr, this message translates to:
  /// **'Bedava çevirme: {n}'**
  String metaWheelFreeLeft(int n);

  /// No description provided for @metaWheelAdLeft.
  ///
  /// In tr, this message translates to:
  /// **'Reklamlı çevirme: {n}'**
  String metaWheelAdLeft(int n);

  /// No description provided for @metaWheelNoSpins.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük hakların bitti. Yarın yine gel!'**
  String get metaWheelNoSpins;

  /// No description provided for @metaWheelWon.
  ///
  /// In tr, this message translates to:
  /// **'Şirket kasasına prim eklendi'**
  String get metaWheelWon;

  /// No description provided for @metaWheelNextFree.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki bedava çevirme: {time}'**
  String metaWheelNextFree(String time);

  /// No description provided for @metaAdNotReady.
  ///
  /// In tr, this message translates to:
  /// **'Reklam hazır değil, biraz sonra tekrar dene.'**
  String get metaAdNotReady;

  /// No description provided for @metaClose.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get metaClose;

  /// No description provided for @metaMissionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Görevler'**
  String get metaMissionsTitle;

  /// No description provided for @metaMissionsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Günlük görevler'**
  String get metaMissionsTooltip;

  /// No description provided for @metaMissionsHint.
  ///
  /// In tr, this message translates to:
  /// **'Görevi tamamla, ödülünü al. Her gün yeni görevler.'**
  String get metaMissionsHint;

  /// No description provided for @metaMissionsResetIn.
  ///
  /// In tr, this message translates to:
  /// **'Yeni görevler: {time}'**
  String metaMissionsResetIn(String time);

  /// No description provided for @metaMissionWinTenders.
  ///
  /// In tr, this message translates to:
  /// **'{n} ihale kazan'**
  String metaMissionWinTenders(int n);

  /// No description provided for @metaMissionDigM3.
  ///
  /// In tr, this message translates to:
  /// **'{volume} kaz'**
  String metaMissionDigM3(String volume);

  /// No description provided for @metaMissionReachCombo.
  ///
  /// In tr, this message translates to:
  /// **'x{n} komboya ulaş'**
  String metaMissionReachCombo(int n);

  /// No description provided for @metaMissionCompleteJobs.
  ///
  /// In tr, this message translates to:
  /// **'{n} iş tamamla'**
  String metaMissionCompleteJobs(int n);

  /// No description provided for @metaMissionGoldenBuckets.
  ///
  /// In tr, this message translates to:
  /// **'{n} altın kova yakala'**
  String metaMissionGoldenBuckets(int n);

  /// No description provided for @metaMissionProgress.
  ///
  /// In tr, this message translates to:
  /// **'{done} / {target}'**
  String metaMissionProgress(String done, String target);

  /// No description provided for @metaMissionClaim.
  ///
  /// In tr, this message translates to:
  /// **'Al'**
  String get metaMissionClaim;

  /// No description provided for @metaMissionClaimed.
  ///
  /// In tr, this message translates to:
  /// **'Alındı'**
  String get metaMissionClaimed;

  /// No description provided for @metaMissionReward.
  ///
  /// In tr, this message translates to:
  /// **'Ödül'**
  String get metaMissionReward;

  /// No description provided for @metaShopTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dükkân'**
  String get metaShopTitle;

  /// No description provided for @metaShopTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Dükkân'**
  String get metaShopTooltip;

  /// No description provided for @metaRemoveAdsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Reklamları Kaldır'**
  String get metaRemoveAdsTitle;

  /// No description provided for @metaRemoveAdsBody.
  ///
  /// In tr, this message translates to:
  /// **'Geçiş reklamları tamamen kalkar. Ödüllü reklamlar isteğe bağlı kalır: 2 kat hakediş gibi ödülleri yine izleyerek alabilirsin.'**
  String get metaRemoveAdsBody;

  /// No description provided for @metaRemoveAdsBuy.
  ///
  /// In tr, this message translates to:
  /// **'Satın al'**
  String get metaRemoveAdsBuy;

  /// No description provided for @metaRemoveAdsBuyPrice.
  ///
  /// In tr, this message translates to:
  /// **'Satın al · {price}'**
  String metaRemoveAdsBuyPrice(String price);

  /// No description provided for @metaRemoveAdsOwned.
  ///
  /// In tr, this message translates to:
  /// **'Reklamlar kaldırıldı'**
  String get metaRemoveAdsOwned;

  /// No description provided for @metaRestore.
  ///
  /// In tr, this message translates to:
  /// **'Satın alımları geri yükle'**
  String get metaRestore;

  /// No description provided for @metaRestoreDone.
  ///
  /// In tr, this message translates to:
  /// **'Satın alımın geri yüklendi.'**
  String get metaRestoreDone;

  /// No description provided for @metaRestoreNone.
  ///
  /// In tr, this message translates to:
  /// **'Geri yüklenecek satın alım bulunamadı.'**
  String get metaRestoreNone;

  /// No description provided for @metaBuyDone.
  ///
  /// In tr, this message translates to:
  /// **'Teşekkürler! Reklamlar kaldırıldı.'**
  String get metaBuyDone;

  /// No description provided for @metaBuyFailed.
  ///
  /// In tr, this message translates to:
  /// **'Satın alım tamamlanmadı.'**
  String get metaBuyFailed;

  /// No description provided for @metaPrivacyOptions.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik seçenekleri'**
  String get metaPrivacyOptions;

  /// No description provided for @metaOfflineTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sen yokken'**
  String get metaOfflineTitle;

  /// No description provided for @metaOfflineDuration.
  ///
  /// In tr, this message translates to:
  /// **'Geçen süre'**
  String get metaOfflineDuration;

  /// No description provided for @metaOfflineDug.
  ///
  /// In tr, this message translates to:
  /// **'Kazılan'**
  String get metaOfflineDug;

  /// No description provided for @metaOfflineEarned.
  ///
  /// In tr, this message translates to:
  /// **'Kazanç'**
  String get metaOfflineEarned;

  /// No description provided for @metaOfflineCollect.
  ///
  /// In tr, this message translates to:
  /// **'Topla'**
  String get metaOfflineCollect;

  /// No description provided for @metaOfflineDouble.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izle, {mult} katı'**
  String metaOfflineDouble(int mult);

  /// No description provided for @metaDurationHm.
  ///
  /// In tr, this message translates to:
  /// **'{h} sa {m} dk'**
  String metaDurationHm(int h, int m);

  /// No description provided for @metaDurationM.
  ///
  /// In tr, this message translates to:
  /// **'{m} dk'**
  String metaDurationM(int m);

  /// No description provided for @metaNotifJobDoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'İş bitti!'**
  String get metaNotifJobDoneTitle;

  /// No description provided for @metaNotifJobDoneBody.
  ///
  /// In tr, this message translates to:
  /// **'Şantiyede hakedişin seni bekliyor.'**
  String get metaNotifJobDoneBody;

  /// No description provided for @metaNotifWheelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çarkın hazır'**
  String get metaNotifWheelTitle;

  /// No description provided for @metaNotifWheelBody.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün bedava çevirmesi seni bekliyor.'**
  String get metaNotifWheelBody;

  /// No description provided for @metaAchievementsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başarımlar'**
  String get metaAchievementsTitle;

  /// No description provided for @metaAchievementsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Başarımlar'**
  String get metaAchievementsTooltip;

  /// No description provided for @metaAchievementUnlocked.
  ///
  /// In tr, this message translates to:
  /// **'Başarım açıldı'**
  String get metaAchievementUnlocked;

  /// No description provided for @metaAchievementsCount.
  ///
  /// In tr, this message translates to:
  /// **'{open} / {total} açık'**
  String metaAchievementsCount(String open, String total);

  /// No description provided for @metaAchievementsHint.
  ///
  /// In tr, this message translates to:
  /// **'Her başarım bir kez açılır ve ödülü kasana yatar.'**
  String get metaAchievementsHint;

  /// No description provided for @metaAchievementsGameCenter.
  ///
  /// In tr, this message translates to:
  /// **'Game Center\'da gör'**
  String get metaAchievementsGameCenter;

  /// No description provided for @metaAchievementsLeaderboard.
  ///
  /// In tr, this message translates to:
  /// **'Liderlik tablosu'**
  String get metaAchievementsLeaderboard;

  /// No description provided for @metaAchievementsPlayer.
  ///
  /// In tr, this message translates to:
  /// **'Game Center: {alias}'**
  String metaAchievementsPlayer(String alias);

  /// No description provided for @metaAchievementsOffline.
  ///
  /// In tr, this message translates to:
  /// **'Game Center\'a giriş yapılmadı; başarımlar yine oyunda açılır.'**
  String get metaAchievementsOffline;

  /// No description provided for @metaAchievementDone.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get metaAchievementDone;

  /// No description provided for @metaAchTendersWon.
  ///
  /// In tr, this message translates to:
  /// **'{count} ihale kazan'**
  String metaAchTendersWon(String count);

  /// No description provided for @metaAchTotalDugM3.
  ///
  /// In tr, this message translates to:
  /// **'{volume} kaz'**
  String metaAchTotalDugM3(String volume);

  /// No description provided for @metaAchJobsCompleted.
  ///
  /// In tr, this message translates to:
  /// **'{count} iş tamamla'**
  String metaAchJobsCompleted(String count);

  /// No description provided for @metaAchBestCombo.
  ///
  /// In tr, this message translates to:
  /// **'x{count} komboya ulaş'**
  String metaAchBestCombo(String count);

  /// No description provided for @metaAchGoldenBuckets.
  ///
  /// In tr, this message translates to:
  /// **'{count} altın kova yakala'**
  String metaAchGoldenBuckets(String count);

  /// No description provided for @metaAchPurchases.
  ///
  /// In tr, this message translates to:
  /// **'{count} alım yap'**
  String metaAchPurchases(String count);

  /// No description provided for @metaAchVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Filoda {count} araç'**
  String metaAchVehicles(String count);

  /// No description provided for @metaAchCompanyLevel.
  ///
  /// In tr, this message translates to:
  /// **'Şirket seviyesi {count}'**
  String metaAchCompanyLevel(String count);

  /// No description provided for @metaAchRank.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamada ilk {count}'**
  String metaAchRank(String count);

  /// No description provided for @metaAchRankFirst.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamada birinci ol'**
  String get metaAchRankFirst;

  /// No description provided for @metaAchReputationEarned.
  ///
  /// In tr, this message translates to:
  /// **'{count} İtibar kazan'**
  String metaAchReputationEarned(String count);

  /// No description provided for @metaAchCash.
  ///
  /// In tr, this message translates to:
  /// **'Kasada {money}'**
  String metaAchCash(String money);

  /// No description provided for @metaAchManagersOwned.
  ///
  /// In tr, this message translates to:
  /// **'{count} yönetici kartı'**
  String metaAchManagersOwned(String count);

  /// No description provided for @metaAchConstructionsSold.
  ///
  /// In tr, this message translates to:
  /// **'{count} bina sat'**
  String metaAchConstructionsSold(String count);

  /// No description provided for @siteEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktif şantiye yok'**
  String get siteEmptyTitle;

  /// No description provided for @siteEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'İhale kazan, kazı hemen başlasın.'**
  String get siteEmptyBody;

  /// No description provided for @siteGoToTenders.
  ///
  /// In tr, this message translates to:
  /// **'İhalelere git'**
  String get siteGoToTenders;

  /// No description provided for @siteBackToTenders.
  ///
  /// In tr, this message translates to:
  /// **'İhalelere dön'**
  String get siteBackToTenders;

  /// No description provided for @siteOpenPayment.
  ///
  /// In tr, this message translates to:
  /// **'Hakedişi al'**
  String get siteOpenPayment;

  /// No description provided for @siteProgressLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kazılan'**
  String get siteProgressLabel;

  /// No description provided for @siteProgressValue.
  ///
  /// In tr, this message translates to:
  /// **'{dug} / {total}'**
  String siteProgressValue(String dug, String total);

  /// No description provided for @siteTimeLeftLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kalan süre'**
  String get siteTimeLeftLabel;

  /// No description provided for @siteLateLabel.
  ///
  /// In tr, this message translates to:
  /// **'Gecikme'**
  String get siteLateLabel;

  /// No description provided for @siteLateValue.
  ///
  /// In tr, this message translates to:
  /// **'+{time}'**
  String siteLateValue(String time);

  /// No description provided for @siteAutoRateLabel.
  ///
  /// In tr, this message translates to:
  /// **'Dokunmadan hız'**
  String get siteAutoRateLabel;

  /// No description provided for @siteRateValue.
  ///
  /// In tr, this message translates to:
  /// **'{value} m³/sn'**
  String siteRateValue(String value);

  /// No description provided for @siteExpenseLabel.
  ///
  /// In tr, this message translates to:
  /// **'Anlık gider'**
  String get siteExpenseLabel;

  /// No description provided for @siteExpenseValue.
  ///
  /// In tr, this message translates to:
  /// **'{value}/sn'**
  String siteExpenseValue(String value);

  /// No description provided for @siteContractLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sözleşme bedeli'**
  String get siteContractLabel;

  /// No description provided for @siteTapHint.
  ///
  /// In tr, this message translates to:
  /// **'Dokun, kaz!'**
  String get siteTapHint;

  /// No description provided for @siteFinishedBanner.
  ///
  /// In tr, this message translates to:
  /// **'Kazı bitti!'**
  String get siteFinishedBanner;

  /// No description provided for @sitePaymentTitle.
  ///
  /// In tr, this message translates to:
  /// **'HAKEDİŞ'**
  String get sitePaymentTitle;

  /// No description provided for @sitePaymentGross.
  ///
  /// In tr, this message translates to:
  /// **'Sözleşme bedeli'**
  String get sitePaymentGross;

  /// No description provided for @sitePaymentEarlyBonus.
  ///
  /// In tr, this message translates to:
  /// **'Erken bitirme primi'**
  String get sitePaymentEarlyBonus;

  /// No description provided for @sitePaymentLateCut.
  ///
  /// In tr, this message translates to:
  /// **'Gecikme kesintisi'**
  String get sitePaymentLateCut;

  /// No description provided for @sitePaymentFuel.
  ///
  /// In tr, this message translates to:
  /// **'Yakıt'**
  String get sitePaymentFuel;

  /// No description provided for @sitePaymentWage.
  ///
  /// In tr, this message translates to:
  /// **'Maaş'**
  String get sitePaymentWage;

  /// No description provided for @sitePaymentRent.
  ///
  /// In tr, this message translates to:
  /// **'Kira'**
  String get sitePaymentRent;

  /// No description provided for @sitePaymentDump.
  ///
  /// In tr, this message translates to:
  /// **'Döküm'**
  String get sitePaymentDump;

  /// No description provided for @sitePaymentLease.
  ///
  /// In tr, this message translates to:
  /// **'Leasing kesintisi'**
  String get sitePaymentLease;

  /// No description provided for @sitePaymentBonusCash.
  ///
  /// In tr, this message translates to:
  /// **'İş sırasında kasaya giren'**
  String get sitePaymentBonusCash;

  /// No description provided for @sitePaymentNet.
  ///
  /// In tr, this message translates to:
  /// **'NET'**
  String get sitePaymentNet;

  /// No description provided for @sitePaymentCollect.
  ///
  /// In tr, this message translates to:
  /// **'Topla'**
  String get sitePaymentCollect;

  /// No description provided for @sitePaymentWatchAd.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izle, {mult} katını al'**
  String sitePaymentWatchAd(int mult);

  /// No description provided for @sitePaymentAdFailed.
  ///
  /// In tr, this message translates to:
  /// **'Reklam tamamlanmadı'**
  String get sitePaymentAdFailed;

  /// No description provided for @sitePaymentMultiplied.
  ///
  /// In tr, this message translates to:
  /// **'{mult} KAT!'**
  String sitePaymentMultiplied(int mult);

  /// No description provided for @siteComboLabel.
  ///
  /// In tr, this message translates to:
  /// **'KOMBO'**
  String get siteComboLabel;

  /// No description provided for @siteComboValue.
  ///
  /// In tr, this message translates to:
  /// **'x{mult}'**
  String siteComboValue(int mult);

  /// No description provided for @siteComboHint.
  ///
  /// In tr, this message translates to:
  /// **'Ritimle dokun, kombo doldur'**
  String get siteComboHint;

  /// No description provided for @siteGoldenBucketCash.
  ///
  /// In tr, this message translates to:
  /// **'+{amount}'**
  String siteGoldenBucketCash(String amount);

  /// No description provided for @siteInstantFinish.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izle, hemen bitir'**
  String get siteInstantFinish;

  /// No description provided for @siteRushLabel.
  ///
  /// In tr, this message translates to:
  /// **'Acele primi · {mult} kat'**
  String siteRushLabel(String mult);

  /// No description provided for @siteRainLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yağmur · %{pct} yavaş'**
  String siteRainLabel(int pct);

  /// No description provided for @siteAutoPaidTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hakediş kasaya girdi'**
  String get siteAutoPaidTitle;

  /// No description provided for @siteAutoPaidBody.
  ///
  /// In tr, this message translates to:
  /// **'{site} · Muhasebeci tahsil etti'**
  String siteAutoPaidBody(String site);

  /// No description provided for @siteAutoPaidCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} iş · Muhasebeci tahsil etti'**
  String siteAutoPaidCount(int count);

  /// No description provided for @siteChanceSkip.
  ///
  /// In tr, this message translates to:
  /// **'Geç'**
  String get siteChanceSkip;

  /// No description provided for @siteChanceExtraWorkTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ek iş'**
  String get siteChanceExtraWorkTitle;

  /// No description provided for @siteChanceExtraWorkBody.
  ///
  /// In tr, this message translates to:
  /// **'Yan parseli de kaz: +{volume}, sözleşme +{price}'**
  String siteChanceExtraWorkBody(String volume, String price);

  /// No description provided for @siteChanceExtraWorkAccept.
  ///
  /// In tr, this message translates to:
  /// **'Kaz'**
  String get siteChanceExtraWorkAccept;

  /// No description provided for @siteChanceRushTitle.
  ///
  /// In tr, this message translates to:
  /// **'Acele primi'**
  String get siteChanceRushTitle;

  /// No description provided for @siteChanceRushBody.
  ///
  /// In tr, this message translates to:
  /// **'{time} içinde bitir: hakediş {mult} katı!'**
  String siteChanceRushBody(String time, String mult);

  /// No description provided for @siteChanceRushAccept.
  ///
  /// In tr, this message translates to:
  /// **'Yetiştiririm'**
  String get siteChanceRushAccept;

  /// No description provided for @siteChanceFillTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dolgu alıcısı'**
  String get siteChanceFillTitle;

  /// No description provided for @siteChanceFillBody.
  ///
  /// In tr, this message translates to:
  /// **'Toprağı dolgu isteyene sat: +{cash}'**
  String siteChanceFillBody(String cash);

  /// No description provided for @siteChanceFillAccept.
  ///
  /// In tr, this message translates to:
  /// **'Sat'**
  String get siteChanceFillAccept;

  /// No description provided for @siteChanceRockTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaya damarı'**
  String get siteChanceRockTitle;

  /// No description provided for @siteChanceRockBody.
  ///
  /// In tr, this message translates to:
  /// **'Kırıcı kirala ({cost}), kayayı sat ({value}): net +{net}'**
  String siteChanceRockBody(String cost, String value, String net);

  /// No description provided for @siteChanceRockAccept.
  ///
  /// In tr, this message translates to:
  /// **'Kır, sat'**
  String get siteChanceRockAccept;

  /// No description provided for @siteChanceRainTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yağmur'**
  String get siteChanceRainTitle;

  /// No description provided for @siteChanceRainBody.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izle, branda çek: hiç etkilenme.'**
  String get siteChanceRainBody;

  /// No description provided for @siteChanceRainAccept.
  ///
  /// In tr, this message translates to:
  /// **'Branda çek'**
  String get siteChanceRainAccept;

  /// No description provided for @siteChanceRainSkip.
  ///
  /// In tr, this message translates to:
  /// **'Geç: {time} %{pct} yavaş'**
  String siteChanceRainSkip(String time, int pct);

  /// No description provided for @siteChanceScrapTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hurda çıktı'**
  String get siteChanceScrapTitle;

  /// No description provided for @siteChanceScrapBody.
  ///
  /// In tr, this message translates to:
  /// **'Topla, hurdacıya sat: +{cash}'**
  String siteChanceScrapBody(String cash);

  /// No description provided for @siteChanceScrapAccept.
  ///
  /// In tr, this message translates to:
  /// **'Topla'**
  String get siteChanceScrapAccept;

  /// No description provided for @siteSignDefaultTitle.
  ///
  /// In tr, this message translates to:
  /// **'HAFRİYAT'**
  String get siteSignDefaultTitle;

  /// No description provided for @siteSignDone.
  ///
  /// In tr, this message translates to:
  /// **'KAZI TAMAMLANDI'**
  String get siteSignDone;

  /// No description provided for @siteAddress.
  ///
  /// In tr, this message translates to:
  /// **'{neighborhood} Mah. · {district}'**
  String siteAddress(String neighborhood, String district);

  /// No description provided for @siteSoilSoft.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak zemin'**
  String get siteSoilSoft;

  /// No description provided for @siteSoilClay.
  ///
  /// In tr, this message translates to:
  /// **'Killi zemin'**
  String get siteSoilClay;

  /// No description provided for @siteSoilRock.
  ///
  /// In tr, this message translates to:
  /// **'Kayalık zemin'**
  String get siteSoilRock;

  /// No description provided for @sitePaymentClient.
  ///
  /// In tr, this message translates to:
  /// **'İşveren: {name}'**
  String sitePaymentClient(String name);

  /// No description provided for @sitePaymentReputation.
  ///
  /// In tr, this message translates to:
  /// **'+{amount} İtibar'**
  String sitePaymentReputation(String amount);

  /// No description provided for @sitePaymentReputationLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kazanılan itibar'**
  String get sitePaymentReputationLabel;

  /// No description provided for @tenderBoardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Açık ihaleler'**
  String get tenderBoardTitle;

  /// No description provided for @tenderRegionLabel.
  ///
  /// In tr, this message translates to:
  /// **'İlçe'**
  String get tenderRegionLabel;

  /// No description provided for @tenderVolumeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hacim'**
  String get tenderVolumeLabel;

  /// No description provided for @tenderDurationLabel.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get tenderDurationLabel;

  /// No description provided for @tenderEstimatedValueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini bedel'**
  String get tenderEstimatedValueLabel;

  /// No description provided for @tenderMinFleetLabel.
  ///
  /// In tr, this message translates to:
  /// **'Asgari filo'**
  String get tenderMinFleetLabel;

  /// No description provided for @tenderMinFleetValue.
  ///
  /// In tr, this message translates to:
  /// **'{haul} taşıyıcı · {dig} kazıcı'**
  String tenderMinFleetValue(int haul, int dig);

  /// No description provided for @tenderBidButton.
  ///
  /// In tr, this message translates to:
  /// **'Teklif ver'**
  String get tenderBidButton;

  /// No description provided for @tenderAcceptButton.
  ///
  /// In tr, this message translates to:
  /// **'Kabul et'**
  String get tenderAcceptButton;

  /// No description provided for @tenderBlockedFleet.
  ///
  /// In tr, this message translates to:
  /// **'Filo yetmiyor: boşta yeterli araç ya da eleman yok.'**
  String get tenderBlockedFleet;

  /// No description provided for @tenderBlockedSites.
  ///
  /// In tr, this message translates to:
  /// **'Şantiye sınırı dolu: bir işi bitir ya da ofisi büyüt.'**
  String get tenderBlockedSites;

  /// No description provided for @tenderNoVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Boşta araç yok, iş başlatılamadı.'**
  String get tenderNoVehicles;

  /// No description provided for @tenderAuctionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Canlı eksiltme'**
  String get tenderAuctionTitle;

  /// No description provided for @tenderWithdraw.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get tenderWithdraw;

  /// No description provided for @tenderStartPrice.
  ///
  /// In tr, this message translates to:
  /// **'Açılış bedeli: {amount}'**
  String tenderStartPrice(String amount);

  /// No description provided for @tenderRivalCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} firma yarışıyor'**
  String tenderRivalCount(int count);

  /// No description provided for @tenderFeedEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Firmalar hesap yapıyor…'**
  String get tenderFeedEmpty;

  /// No description provided for @tenderCutPercent.
  ///
  /// In tr, this message translates to:
  /// **'-%{percent}'**
  String tenderCutPercent(String percent);

  /// No description provided for @tenderExtended.
  ///
  /// In tr, this message translates to:
  /// **'+{sec} sn'**
  String tenderExtended(int sec);

  /// No description provided for @tenderLowestBid.
  ///
  /// In tr, this message translates to:
  /// **'En düşük teklif'**
  String get tenderLowestBid;

  /// No description provided for @tenderYourBid.
  ///
  /// In tr, this message translates to:
  /// **'Senin teklifin'**
  String get tenderYourBid;

  /// No description provided for @tenderNoBidYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz teklif vermedin'**
  String get tenderNoBidYet;

  /// No description provided for @tenderNextCut.
  ///
  /// In tr, this message translates to:
  /// **'Bir sonraki kırış'**
  String get tenderNextCut;

  /// No description provided for @tenderLeading.
  ///
  /// In tr, this message translates to:
  /// **'Öndesin!'**
  String get tenderLeading;

  /// No description provided for @tenderProfitProfit.
  ///
  /// In tr, this message translates to:
  /// **'Kârlı'**
  String get tenderProfitProfit;

  /// No description provided for @tenderProfitBreakEven.
  ///
  /// In tr, this message translates to:
  /// **'Başa baş'**
  String get tenderProfitBreakEven;

  /// No description provided for @tenderProfitLoss.
  ///
  /// In tr, this message translates to:
  /// **'Zarar'**
  String get tenderProfitLoss;

  /// No description provided for @tenderExpectedProfit.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini kâr: {amount}'**
  String tenderExpectedProfit(String amount);

  /// No description provided for @tenderCutButton.
  ///
  /// In tr, this message translates to:
  /// **'%{percent} KIR'**
  String tenderCutButton(String percent);

  /// No description provided for @tenderWon.
  ///
  /// In tr, this message translates to:
  /// **'İhaleyi kazandın!'**
  String get tenderWon;

  /// No description provided for @tenderLost.
  ///
  /// In tr, this message translates to:
  /// **'Kaybettin.'**
  String get tenderLost;

  /// No description provided for @tenderWonTitle.
  ///
  /// In tr, this message translates to:
  /// **'KAZANDIN!'**
  String get tenderWonTitle;

  /// No description provided for @tenderWonContract.
  ///
  /// In tr, this message translates to:
  /// **'Sözleşme bedeli'**
  String get tenderWonContract;

  /// No description provided for @tenderMegaBadge.
  ///
  /// In tr, this message translates to:
  /// **'MEGA İHALE'**
  String get tenderMegaBadge;

  /// No description provided for @tenderMegaHint.
  ///
  /// In tr, this message translates to:
  /// **'Dev iş: yalnızca sıralamanın üst sıralarındaki firmalara açılır.'**
  String get tenderMegaHint;

  /// No description provided for @tenderAutoBidTitle.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik teklif · İhale Uzmanı {level}. seviye'**
  String tenderAutoBidTitle(int level);

  /// No description provided for @tenderAutoBidMinMargin.
  ///
  /// In tr, this message translates to:
  /// **'Asgari marj %{percent}'**
  String tenderAutoBidMinMargin(String percent);

  /// No description provided for @tenderAutoBidWon.
  ///
  /// In tr, this message translates to:
  /// **'Uzman kazandı: {tender} · {amount}'**
  String tenderAutoBidWon(String tender, String amount);

  /// No description provided for @tenderAutoBidLost.
  ///
  /// In tr, this message translates to:
  /// **'Uzman kaybetti: {tender}'**
  String tenderAutoBidLost(String tender);

  /// No description provided for @tenderEstCostLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini gider (filonla)'**
  String get tenderEstCostLabel;

  /// No description provided for @tenderMarginLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini kâr'**
  String get tenderMarginLabel;

  /// No description provided for @tenderUnitPriceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Birim fiyat'**
  String get tenderUnitPriceLabel;

  /// No description provided for @tenderUnitPriceValue.
  ///
  /// In tr, this message translates to:
  /// **'{amount} ₺/m³'**
  String tenderUnitPriceValue(String amount);

  /// No description provided for @tenderCardCost.
  ///
  /// In tr, this message translates to:
  /// **'Gider {amount}'**
  String tenderCardCost(String amount);

  /// No description provided for @tenderMarginShort.
  ///
  /// In tr, this message translates to:
  /// **'Kâr %{percent}'**
  String tenderMarginShort(String percent);

  /// No description provided for @tenderLossShort.
  ///
  /// In tr, this message translates to:
  /// **'Zarar %{percent}'**
  String tenderLossShort(String percent);

  /// No description provided for @tenderProfitLine.
  ///
  /// In tr, this message translates to:
  /// **'Kâr: %{percent} · {amount}'**
  String tenderProfitLine(String percent, String amount);

  /// No description provided for @tenderLossLine.
  ///
  /// In tr, this message translates to:
  /// **'Zarar: %{percent} · {amount}'**
  String tenderLossLine(String percent, String amount);

  /// No description provided for @tenderBoardEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki ihale duyurusu bekleniyor'**
  String get tenderBoardEmpty;

  /// No description provided for @tenderBoardEmptyHint.
  ///
  /// In tr, this message translates to:
  /// **'İhaleler seyrek duyurulur. Bu arada işverenlerin doğrudan tekliflerine bak.'**
  String get tenderBoardEmptyHint;

  /// No description provided for @tenderNoDistricts.
  ///
  /// In tr, this message translates to:
  /// **'Önce çalışacağın ilçeleri seç.'**
  String get tenderNoDistricts;

  /// No description provided for @tenderOffersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Teklifler (ihalesiz)'**
  String get tenderOffersTitle;

  /// No description provided for @tenderOffersEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Şu an işveren teklifi yok; telefon çalınca burada görünür.'**
  String get tenderOffersEmpty;

  /// No description provided for @tenderAddressNeighborhood.
  ///
  /// In tr, this message translates to:
  /// **'{name} Mah.'**
  String tenderAddressNeighborhood(String name);

  /// No description provided for @tenderAddressParcel.
  ///
  /// In tr, this message translates to:
  /// **'Ada {ada} Parsel {parsel}'**
  String tenderAddressParcel(int ada, int parsel);

  /// No description provided for @tenderSoilSoft.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak'**
  String get tenderSoilSoft;

  /// No description provided for @tenderSoilClay.
  ///
  /// In tr, this message translates to:
  /// **'Killi'**
  String get tenderSoilClay;

  /// No description provided for @tenderSoilRock.
  ///
  /// In tr, this message translates to:
  /// **'Kayalı'**
  String get tenderSoilRock;

  /// No description provided for @tenderSoilLabel.
  ///
  /// In tr, this message translates to:
  /// **'Zemin'**
  String get tenderSoilLabel;

  /// No description provided for @tenderAddressLabel.
  ///
  /// In tr, this message translates to:
  /// **'Adres'**
  String get tenderAddressLabel;

  /// No description provided for @tenderNarrowStreet.
  ///
  /// In tr, this message translates to:
  /// **'Dar sokak: tır giremez'**
  String get tenderNarrowStreet;

  /// No description provided for @tenderDeadlineLeft.
  ///
  /// In tr, this message translates to:
  /// **'Son teklif {time}'**
  String tenderDeadlineLeft(String time);

  /// No description provided for @tenderOfferLeft.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli {time}'**
  String tenderOfferLeft(String time);

  /// No description provided for @tenderClientLabel.
  ///
  /// In tr, this message translates to:
  /// **'İşveren'**
  String get tenderClientLabel;

  /// No description provided for @tenderClientContractor.
  ///
  /// In tr, this message translates to:
  /// **'Müteahhit'**
  String get tenderClientContractor;

  /// No description provided for @tenderClientIndividual.
  ///
  /// In tr, this message translates to:
  /// **'Bireysel'**
  String get tenderClientIndividual;

  /// No description provided for @tenderClientCooperative.
  ///
  /// In tr, this message translates to:
  /// **'Kooperatif'**
  String get tenderClientCooperative;

  /// No description provided for @tenderLoyalBadge.
  ///
  /// In tr, this message translates to:
  /// **'{count}. iş'**
  String tenderLoyalBadge(int count);

  /// No description provided for @tenderSurveyBadge.
  ///
  /// In tr, this message translates to:
  /// **'Keşiften'**
  String get tenderSurveyBadge;

  /// No description provided for @tenderNegotiatedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Pazarlıklı'**
  String get tenderNegotiatedBadge;

  /// No description provided for @tenderAskedPriceLabel.
  ///
  /// In tr, this message translates to:
  /// **'İstenen bedel'**
  String get tenderAskedPriceLabel;

  /// No description provided for @tenderOfferHint.
  ///
  /// In tr, this message translates to:
  /// **'İşveren seni doğrudan aradı: eksiltme yok. Kabul et, reddet ya da bir kez pazarlık et.'**
  String get tenderOfferHint;

  /// No description provided for @tenderRejectButton.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get tenderRejectButton;

  /// No description provided for @tenderNegotiateButton.
  ///
  /// In tr, this message translates to:
  /// **'Pazarlık et'**
  String get tenderNegotiateButton;

  /// No description provided for @tenderCounterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Karşı teklif: {amount}'**
  String tenderCounterTitle(String amount);

  /// No description provided for @tenderCounterOver.
  ///
  /// In tr, this message translates to:
  /// **'İstenenin %{percent} üstü'**
  String tenderCounterOver(String percent);

  /// No description provided for @tenderCounterSend.
  ///
  /// In tr, this message translates to:
  /// **'Teklifi sun'**
  String get tenderCounterSend;

  /// No description provided for @tenderCounterAccepted.
  ///
  /// In tr, this message translates to:
  /// **'{client} karşı teklifini kabul etti.'**
  String tenderCounterAccepted(String client);

  /// No description provided for @tenderCounterRejected.
  ///
  /// In tr, this message translates to:
  /// **'{client} teklifini geri çekti.'**
  String tenderCounterRejected(String client);

  /// No description provided for @tenderNoticeOffer.
  ///
  /// In tr, this message translates to:
  /// **'Yeni teklif: {client} · {place}'**
  String tenderNoticeOffer(String client, String place);

  /// No description provided for @tenderNoticeTender.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ihale duyuruldu: {place}'**
  String tenderNoticeTender(String place);

  /// No description provided for @tenderNoticeShow.
  ///
  /// In tr, this message translates to:
  /// **'Göster'**
  String get tenderNoticeShow;

  /// No description provided for @tenderJobTypeLabel.
  ///
  /// In tr, this message translates to:
  /// **'İş türü'**
  String get tenderJobTypeLabel;

  /// No description provided for @tenderGrowOffice.
  ///
  /// In tr, this message translates to:
  /// **'Şirket → Ofisi büyüt'**
  String get tenderGrowOffice;

  /// No description provided for @tenderNextClassHint.
  ///
  /// In tr, this message translates to:
  /// **'Daha büyük işler için firma sınıfı: {cls}'**
  String tenderNextClassHint(String cls);

  /// No description provided for @tenderClassH.
  ///
  /// In tr, this message translates to:
  /// **'H'**
  String get tenderClassH;

  /// No description provided for @tenderClassG.
  ///
  /// In tr, this message translates to:
  /// **'G'**
  String get tenderClassG;

  /// No description provided for @tenderClassF.
  ///
  /// In tr, this message translates to:
  /// **'F'**
  String get tenderClassF;

  /// No description provided for @tenderClassE.
  ///
  /// In tr, this message translates to:
  /// **'E'**
  String get tenderClassE;

  /// No description provided for @tenderClassD.
  ///
  /// In tr, this message translates to:
  /// **'D'**
  String get tenderClassD;

  /// No description provided for @tenderClassC.
  ///
  /// In tr, this message translates to:
  /// **'C'**
  String get tenderClassC;

  /// No description provided for @tenderClassB.
  ///
  /// In tr, this message translates to:
  /// **'B'**
  String get tenderClassB;

  /// No description provided for @tenderClassA.
  ///
  /// In tr, this message translates to:
  /// **'A'**
  String get tenderClassA;

  /// No description provided for @uiStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get uiStart;

  /// No description provided for @uiEntryTagline.
  ///
  /// In tr, this message translates to:
  /// **'İhaleye gir, işi kap, kaz, hakedişi al, filonu büyüt.'**
  String get uiEntryTagline;

  /// No description provided for @uiTabTenders.
  ///
  /// In tr, this message translates to:
  /// **'İhaleler'**
  String get uiTabTenders;

  /// No description provided for @uiTabSites.
  ///
  /// In tr, this message translates to:
  /// **'Şantiyeler'**
  String get uiTabSites;

  /// No description provided for @uiTabFleet.
  ///
  /// In tr, this message translates to:
  /// **'Filo'**
  String get uiTabFleet;

  /// No description provided for @uiTabWorkforce.
  ///
  /// In tr, this message translates to:
  /// **'İş Gücü'**
  String get uiTabWorkforce;

  /// No description provided for @uiTabCompany.
  ///
  /// In tr, this message translates to:
  /// **'Şirket'**
  String get uiTabCompany;

  /// No description provided for @uiNewBadge.
  ///
  /// In tr, this message translates to:
  /// **'Yeni'**
  String get uiNewBadge;

  /// No description provided for @uiTopLevel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level}'**
  String uiTopLevel(int level);

  /// No description provided for @uiTopRank.
  ///
  /// In tr, this message translates to:
  /// **'Sıra {rank}/{total}'**
  String uiTopRank(int rank, int total);

  /// No description provided for @uiCompanyCash.
  ///
  /// In tr, this message translates to:
  /// **'Kasa'**
  String get uiCompanyCash;

  /// No description provided for @uiCompanyLevel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye'**
  String get uiCompanyLevel;

  /// No description provided for @uiCompanyRank.
  ///
  /// In tr, this message translates to:
  /// **'Sıra'**
  String get uiCompanyRank;

  /// No description provided for @uiCompanyTotalDug.
  ///
  /// In tr, this message translates to:
  /// **'Toplam kazı'**
  String get uiCompanyTotalDug;

  /// No description provided for @uiCompanyJobsDone.
  ///
  /// In tr, this message translates to:
  /// **'Biten iş'**
  String get uiCompanyJobsDone;

  /// No description provided for @uiRankOf.
  ///
  /// In tr, this message translates to:
  /// **'{rank}/{total}'**
  String uiRankOf(int rank, int total);

  /// No description provided for @uiRankingTitle.
  ///
  /// In tr, this message translates to:
  /// **'İstanbul\'un {count} hafriyatçısı'**
  String uiRankingTitle(int count);

  /// No description provided for @uiSettingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get uiSettingsTitle;

  /// No description provided for @uiSettingsLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get uiSettingsLanguage;

  /// No description provided for @uiLanguageSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get uiLanguageSystem;

  /// No description provided for @uiLanguageTurkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get uiLanguageTurkish;

  /// No description provided for @uiLanguageEnglish.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get uiLanguageEnglish;

  /// No description provided for @uiSettingsSound.
  ///
  /// In tr, this message translates to:
  /// **'Ses'**
  String get uiSettingsSound;

  /// No description provided for @uiSettingsHaptics.
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get uiSettingsHaptics;

  /// No description provided for @uiResetGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyunu sıfırla'**
  String get uiResetGame;

  /// No description provided for @uiResetConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyun sıfırlansın mı?'**
  String get uiResetConfirmTitle;

  /// No description provided for @uiResetConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Kasan, filon ve tüm ilerlemen silinir. Bu işlem geri alınamaz.'**
  String get uiResetConfirmBody;

  /// No description provided for @uiResetConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get uiResetConfirm;

  /// No description provided for @uiCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get uiCancel;

  /// No description provided for @uiComingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Yakında'**
  String get uiComingSoon;

  /// No description provided for @uiFleetSummary.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Filonda araç yok} other{Filonda {count} araç var}}'**
  String uiFleetSummary(int count);

  /// No description provided for @uiWorkforceSummary.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Kadronda kimse yok} other{Kadronda {count} kişi var}}'**
  String uiWorkforceSummary(int count);

  /// No description provided for @uiFleetComingSoonBody.
  ///
  /// In tr, this message translates to:
  /// **'Araç satın alma, leasing ve yükseltme bir sonraki güncellemeyle bu sekmede.'**
  String get uiFleetComingSoonBody;

  /// No description provided for @uiWorkforceComingSoonBody.
  ///
  /// In tr, this message translates to:
  /// **'Şoför ve operatör alma, yönetici kartları bir sonraki güncellemeyle bu sekmede.'**
  String get uiWorkforceComingSoonBody;

  /// No description provided for @uiRented.
  ///
  /// In tr, this message translates to:
  /// **'Kiralık'**
  String get uiRented;

  /// No description provided for @uiOnJob.
  ///
  /// In tr, this message translates to:
  /// **'İşte'**
  String get uiOnJob;

  /// No description provided for @uiIdle.
  ///
  /// In tr, this message translates to:
  /// **'Boşta'**
  String get uiIdle;

  /// No description provided for @uiNoCrew.
  ///
  /// In tr, this message translates to:
  /// **'Elemansız'**
  String get uiNoCrew;

  /// No description provided for @uiStars.
  ///
  /// In tr, this message translates to:
  /// **'{stars} yıldız'**
  String uiStars(int stars);

  /// No description provided for @uiTutorialStepOf.
  ///
  /// In tr, this message translates to:
  /// **'Adım {step}/{total}'**
  String uiTutorialStepOf(int step, int total);

  /// No description provided for @uiTutorialSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get uiTutorialSkip;

  /// No description provided for @uiTutorialGotIt.
  ///
  /// In tr, this message translates to:
  /// **'Anladım'**
  String get uiTutorialGotIt;

  /// No description provided for @uiTutorialTender.
  ///
  /// In tr, this message translates to:
  /// **'Bir ihale seç, sağ alttaki düğmeyle teklife gir. Kâr göstergesi yeşilse gönül rahatlığıyla kır!'**
  String get uiTutorialTender;

  /// No description provided for @uiTutorialGoTenders.
  ///
  /// In tr, this message translates to:
  /// **'İhaleler sekmesine geç, ilk işini kap.'**
  String get uiTutorialGoTenders;

  /// No description provided for @uiTutorialDig.
  ///
  /// In tr, this message translates to:
  /// **'Şantiyeye dokun: her dokunuş bir kova! Ritimle dokunursan kombo dolar.'**
  String get uiTutorialDig;

  /// No description provided for @uiTutorialGoSites.
  ///
  /// In tr, this message translates to:
  /// **'İşin başladı! Şantiyeler sekmesine geç.'**
  String get uiTutorialGoSites;

  /// No description provided for @uiTutorialPayment.
  ///
  /// In tr, this message translates to:
  /// **'Sağdaki ilerleme çubuğu dolunca kazı biter, hakediş gelir. Dokunarak hızlandır!'**
  String get uiTutorialPayment;

  /// No description provided for @uiTutorialPaymentReady.
  ///
  /// In tr, this message translates to:
  /// **'Kazı bitti! Hakedişini al, para kasaya sayarak girsin.'**
  String get uiTutorialPaymentReady;

  /// No description provided for @uiTutorialPurchase.
  ///
  /// In tr, this message translates to:
  /// **'Hakedişle filonu büyüt: Filo sekmesine geç, yeni bir araç al.'**
  String get uiTutorialPurchase;

  /// No description provided for @uiSiteBadgeHint.
  ///
  /// In tr, this message translates to:
  /// **'Hakediş hazır'**
  String get uiSiteBadgeHint;

  /// No description provided for @uiTutorialPurchaseFleet.
  ///
  /// In tr, this message translates to:
  /// **'Bir araç seç ve sağ alttaki düğmeyle satın al. Daha çok araç, daha büyük ihale!'**
  String get uiTutorialPurchaseFleet;

  /// No description provided for @uiFleetBadgeHint.
  ///
  /// In tr, this message translates to:
  /// **'Başında eleman olmayan araç var'**
  String get uiFleetBadgeHint;

  /// No description provided for @uiWorkforceBadgeHint.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün adayları geldi'**
  String get uiWorkforceBadgeHint;

  /// No description provided for @uiWorkforceIdleBadgeHint.
  ///
  /// In tr, this message translates to:
  /// **'Boşta eleman ve elemansız araç var'**
  String get uiWorkforceIdleBadgeHint;

  /// No description provided for @uiLevelProgressTitle.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {from} › {to}'**
  String uiLevelProgressTitle(int from, int to);

  /// No description provided for @uiLevelMaxTitle.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level} — en üst seviye'**
  String uiLevelMaxTitle(int level);

  /// No description provided for @uiProgressValue.
  ///
  /// In tr, this message translates to:
  /// **'{current} / {target}'**
  String uiProgressValue(String current, String target);

  /// No description provided for @uiCompanySites.
  ///
  /// In tr, this message translates to:
  /// **'Şantiye'**
  String get uiCompanySites;

  /// No description provided for @uiSitesOf.
  ///
  /// In tr, this message translates to:
  /// **'{open}/{max}'**
  String uiSitesOf(int open, int max);

  /// No description provided for @uiGoalLevel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level}: {volume} kaldı'**
  String uiGoalLevel(int level, String volume);

  /// No description provided for @uiGoalRank.
  ///
  /// In tr, this message translates to:
  /// **'Sıra {rank}: {volume} kaldı'**
  String uiGoalRank(int rank, String volume);

  /// No description provided for @uiGoalHint.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki hedef'**
  String get uiGoalHint;

  /// No description provided for @uiClose.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get uiClose;

  /// No description provided for @uiLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get uiLater;

  /// No description provided for @uiIdentityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Firma kimliği'**
  String get uiIdentityTitle;

  /// No description provided for @uiIdentityName.
  ///
  /// In tr, this message translates to:
  /// **'Firma adı'**
  String get uiIdentityName;

  /// No description provided for @uiIdentityNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Boş bırakırsan: {name}'**
  String uiIdentityNameHint(String name);

  /// No description provided for @uiIdentityLogo.
  ///
  /// In tr, this message translates to:
  /// **'Logo'**
  String get uiIdentityLogo;

  /// No description provided for @uiIdentityColor.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get uiIdentityColor;

  /// No description provided for @uiIdentityPreview.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme'**
  String get uiIdentityPreview;

  /// No description provided for @uiIdentitySave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get uiIdentitySave;

  /// No description provided for @uiIdentityEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get uiIdentityEdit;

  /// No description provided for @uiIdentitySection.
  ///
  /// In tr, this message translates to:
  /// **'Firma'**
  String get uiIdentitySection;

  /// No description provided for @uiIdentityInviteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Firmana isim ver'**
  String get uiIdentityInviteTitle;

  /// No description provided for @uiIdentityInviteBody.
  ///
  /// In tr, this message translates to:
  /// **'İlk hakedişin hayırlı olsun! Adını ve logonu seç, rakipler seni tanısın.'**
  String get uiIdentityInviteBody;

  /// No description provided for @uiIdentityLogoOption.
  ///
  /// In tr, this message translates to:
  /// **'Logo {index}'**
  String uiIdentityLogoOption(int index);

  /// No description provided for @uiIdentityColorOption.
  ///
  /// In tr, this message translates to:
  /// **'Renk {index}'**
  String uiIdentityColorOption(int index);

  /// No description provided for @uiHoldingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Holding'**
  String get uiHoldingTitle;

  /// No description provided for @uiHoldingOpen.
  ///
  /// In tr, this message translates to:
  /// **'Holding'**
  String get uiHoldingOpen;

  /// No description provided for @uiHoldingReputation.
  ///
  /// In tr, this message translates to:
  /// **'İtibar'**
  String get uiHoldingReputation;

  /// No description provided for @uiHoldingRepHint.
  ///
  /// In tr, this message translates to:
  /// **'Biten her işten İtibar kazanırsın; erken bitirmek ve pahalı ilçeler daha çok kazandırır.'**
  String get uiHoldingRepHint;

  /// No description provided for @uiHoldingInvestments.
  ///
  /// In tr, this message translates to:
  /// **'Holding yatırımları'**
  String get uiHoldingInvestments;

  /// No description provided for @uiPerkLevel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level}/{max}'**
  String uiPerkLevel(int level, int max);

  /// No description provided for @uiPerkCost.
  ///
  /// In tr, this message translates to:
  /// **'{cost} İtibar'**
  String uiPerkCost(int cost);

  /// No description provided for @uiPerkMax.
  ///
  /// In tr, this message translates to:
  /// **'En üst seviye'**
  String get uiPerkMax;

  /// No description provided for @uiPerkBuy.
  ///
  /// In tr, this message translates to:
  /// **'Yatır'**
  String get uiPerkBuy;

  /// No description provided for @uiPerkEffectPlus.
  ///
  /// In tr, this message translates to:
  /// **'+%{percent}'**
  String uiPerkEffectPlus(String percent);

  /// No description provided for @uiPerkEffectMinus.
  ///
  /// In tr, this message translates to:
  /// **'-%{percent}'**
  String uiPerkEffectMinus(String percent);

  /// No description provided for @uiPerkEffectNext.
  ///
  /// In tr, this message translates to:
  /// **'{current} › {next}'**
  String uiPerkEffectNext(String current, String next);

  /// No description provided for @uiPerkDigSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Kazı Hızı'**
  String get uiPerkDigSpeed;

  /// No description provided for @uiPerkDigSpeedDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kazıcılar daha hızlı kazar.'**
  String get uiPerkDigSpeedDesc;

  /// No description provided for @uiPerkHaulSpeed.
  ///
  /// In tr, this message translates to:
  /// **'Taşıma Hızı'**
  String get uiPerkHaulSpeed;

  /// No description provided for @uiPerkHaulSpeedDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kamyonlar daha hızlı taşır.'**
  String get uiPerkHaulSpeedDesc;

  /// No description provided for @uiPerkTenderEdge.
  ///
  /// In tr, this message translates to:
  /// **'İhale Avantajı'**
  String get uiPerkTenderEdge;

  /// No description provided for @uiPerkTenderEdgeDesc.
  ///
  /// In tr, this message translates to:
  /// **'Rakipler eksiltmede daha erken pes eder.'**
  String get uiPerkTenderEdgeDesc;

  /// No description provided for @uiPerkStartCash.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç Kasası'**
  String get uiPerkStartCash;

  /// No description provided for @uiPerkStartCashDesc.
  ///
  /// In tr, this message translates to:
  /// **'Her devirde daha dolu kasayla başlarsın.'**
  String get uiPerkStartCashDesc;

  /// No description provided for @uiPerkOfflineCap.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışı Tavanı'**
  String get uiPerkOfflineCap;

  /// No description provided for @uiPerkOfflineCapDesc.
  ///
  /// In tr, this message translates to:
  /// **'Sen yokken daha uzun süre kazanırsın.'**
  String get uiPerkOfflineCapDesc;

  /// No description provided for @uiPerkPassiveIncome.
  ///
  /// In tr, this message translates to:
  /// **'Pasif Gelir'**
  String get uiPerkPassiveIncome;

  /// No description provided for @uiPerkPassiveIncomeDesc.
  ///
  /// In tr, this message translates to:
  /// **'Döküm sahası ve taş ocağı daha çok kazandırır.'**
  String get uiPerkPassiveIncomeDesc;

  /// No description provided for @uiPerkManagerDiscount.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici İndirimi'**
  String get uiPerkManagerDiscount;

  /// No description provided for @uiPerkManagerDiscountDesc.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici kartları daha ucuza gelir.'**
  String get uiPerkManagerDiscountDesc;

  /// No description provided for @uiPerkGoldenChance.
  ///
  /// In tr, this message translates to:
  /// **'Altın Kova Şansı'**
  String get uiPerkGoldenChance;

  /// No description provided for @uiPerkGoldenChanceDesc.
  ///
  /// In tr, this message translates to:
  /// **'Altın kova daha sık çıkar.'**
  String get uiPerkGoldenChanceDesc;

  /// No description provided for @uiGoalPerk.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki yatırıma {reputation} İtibar'**
  String uiGoalPerk(int reputation);

  /// No description provided for @uiGoalPerkReady.
  ///
  /// In tr, this message translates to:
  /// **'Holding yatırımı yapabilirsin'**
  String get uiGoalPerkReady;

  /// No description provided for @uiGoalLeader.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamada liderisin'**
  String get uiGoalLeader;

  /// No description provided for @uiDistrictPickTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hangi ilçelerde çalışacaksın?'**
  String get uiDistrictPickTitle;

  /// No description provided for @uiDistrictPickBody.
  ///
  /// In tr, this message translates to:
  /// **'İstanbul\'da {count} ilçe seç. İhaleler ve teklifler yalnızca bu ilçelerden gelir; sonra şube açarak büyürsün.'**
  String uiDistrictPickBody(int count);

  /// No description provided for @uiDistrictSideEurope.
  ///
  /// In tr, this message translates to:
  /// **'Avrupa Yakası'**
  String get uiDistrictSideEurope;

  /// No description provided for @uiDistrictSideAnatolia.
  ///
  /// In tr, this message translates to:
  /// **'Anadolu Yakası'**
  String get uiDistrictSideAnatolia;

  /// No description provided for @uiDistrictBosphorus.
  ///
  /// In tr, this message translates to:
  /// **'BOĞAZ'**
  String get uiDistrictBosphorus;

  /// No description provided for @uiDistrictPriceTier1.
  ///
  /// In tr, this message translates to:
  /// **'₺'**
  String get uiDistrictPriceTier1;

  /// No description provided for @uiDistrictPriceTier2.
  ///
  /// In tr, this message translates to:
  /// **'₺₺'**
  String get uiDistrictPriceTier2;

  /// No description provided for @uiDistrictPriceTier3.
  ///
  /// In tr, this message translates to:
  /// **'₺₺₺'**
  String get uiDistrictPriceTier3;

  /// No description provided for @uiDistrictPriceLegend.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat seviyesi'**
  String get uiDistrictPriceLegend;

  /// No description provided for @uiSoilSoft.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak zemin'**
  String get uiSoilSoft;

  /// No description provided for @uiSoilClay.
  ///
  /// In tr, this message translates to:
  /// **'Killi zemin'**
  String get uiSoilClay;

  /// No description provided for @uiSoilRock.
  ///
  /// In tr, this message translates to:
  /// **'Kayalı zemin'**
  String get uiSoilRock;

  /// No description provided for @uiDistrictNarrow.
  ///
  /// In tr, this message translates to:
  /// **'Dar sokak'**
  String get uiDistrictNarrow;

  /// No description provided for @uiDistrictNarrowLegend.
  ///
  /// In tr, this message translates to:
  /// **'Dar sokak: tır giremez'**
  String get uiDistrictNarrowLegend;

  /// No description provided for @uiDistrictSuggested.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen'**
  String get uiDistrictSuggested;

  /// No description provided for @uiDistrictSuggest.
  ///
  /// In tr, this message translates to:
  /// **'Önerileni seç'**
  String get uiDistrictSuggest;

  /// No description provided for @uiDistrictConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu ilçelerde çalış'**
  String get uiDistrictConfirm;

  /// No description provided for @uiDistrictSlotEmpty.
  ///
  /// In tr, this message translates to:
  /// **'İlçe seç'**
  String get uiDistrictSlotEmpty;

  /// No description provided for @uiDistrictRemove.
  ///
  /// In tr, this message translates to:
  /// **'Seçimi kaldır'**
  String get uiDistrictRemove;

  /// No description provided for @uiMapAttribution.
  ///
  /// In tr, this message translates to:
  /// **'© OpenStreetMap'**
  String get uiMapAttribution;

  /// No description provided for @uiMapViewAll.
  ///
  /// In tr, this message translates to:
  /// **'Tüm İstanbul'**
  String get uiMapViewAll;

  /// No description provided for @uiMapViewCenter.
  ///
  /// In tr, this message translates to:
  /// **'Merkez'**
  String get uiMapViewCenter;

  /// No description provided for @uiBranchesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şubeler'**
  String get uiBranchesTitle;

  /// No description provided for @uiBranchesBody.
  ///
  /// In tr, this message translates to:
  /// **'İşler yalnızca çalıştığın ilçelerden gelir.'**
  String get uiBranchesBody;

  /// No description provided for @uiBranchOpen.
  ///
  /// In tr, this message translates to:
  /// **'Yeni ilçede şube aç'**
  String get uiBranchOpen;

  /// No description provided for @uiBranchCost.
  ///
  /// In tr, this message translates to:
  /// **'{cash} + {reputation} İtibar'**
  String uiBranchCost(String cash, int reputation);

  /// No description provided for @uiBranchPickTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şube'**
  String get uiBranchPickTitle;

  /// No description provided for @uiBranchPickBody.
  ///
  /// In tr, this message translates to:
  /// **'Şube açacağın ilçeyi seç. Açınca o ilçeden de iş gelir.'**
  String get uiBranchPickBody;

  /// No description provided for @uiBranchOwned.
  ///
  /// In tr, this message translates to:
  /// **'Şube var'**
  String get uiBranchOwned;

  /// No description provided for @uiBranchConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Şube aç'**
  String get uiBranchConfirm;

  /// No description provided for @uiBranchConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'{district} şubesi açılsın mı?'**
  String uiBranchConfirmTitle(String district);

  /// No description provided for @uiBranchConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Bedel: {cash} kasadan ve {reputation} İtibar.'**
  String uiBranchConfirmBody(String cash, int reputation);

  /// No description provided for @uiBranchShort.
  ///
  /// In tr, this message translates to:
  /// **'Kasa ya da İtibar yetmiyor'**
  String get uiBranchShort;

  /// No description provided for @uiGoalBranch.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şube için {reputation} İtibar'**
  String uiGoalBranch(int reputation);

  /// No description provided for @uiGoalBranchReady.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şube açabilirsin'**
  String get uiGoalBranchReady;

  /// No description provided for @uiTabDashboard.
  ///
  /// In tr, this message translates to:
  /// **'Merkez'**
  String get uiTabDashboard;

  /// No description provided for @uiTabProjects.
  ///
  /// In tr, this message translates to:
  /// **'Projeler'**
  String get uiTabProjects;

  /// No description provided for @uiClass0.
  ///
  /// In tr, this message translates to:
  /// **'H'**
  String get uiClass0;

  /// No description provided for @uiClass1.
  ///
  /// In tr, this message translates to:
  /// **'G'**
  String get uiClass1;

  /// No description provided for @uiClass2.
  ///
  /// In tr, this message translates to:
  /// **'F'**
  String get uiClass2;

  /// No description provided for @uiClass3.
  ///
  /// In tr, this message translates to:
  /// **'E'**
  String get uiClass3;

  /// No description provided for @uiClass4.
  ///
  /// In tr, this message translates to:
  /// **'D'**
  String get uiClass4;

  /// No description provided for @uiClass5.
  ///
  /// In tr, this message translates to:
  /// **'C'**
  String get uiClass5;

  /// No description provided for @uiClass6.
  ///
  /// In tr, this message translates to:
  /// **'B'**
  String get uiClass6;

  /// No description provided for @uiClass7.
  ///
  /// In tr, this message translates to:
  /// **'A'**
  String get uiClass7;

  /// No description provided for @uiTopClass.
  ///
  /// In tr, this message translates to:
  /// **'Sınıf {name}'**
  String uiTopClass(String name);

  /// No description provided for @uiClassTitle.
  ///
  /// In tr, this message translates to:
  /// **'Firma sınıfı'**
  String get uiClassTitle;

  /// No description provided for @uiClassNext.
  ///
  /// In tr, this message translates to:
  /// **'Sınıf {name} şartları'**
  String uiClassNext(String name);

  /// No description provided for @uiClassMax.
  ///
  /// In tr, this message translates to:
  /// **'En üst sınıf — tüm işler açık'**
  String get uiClassMax;

  /// No description provided for @uiClassReqM3.
  ///
  /// In tr, this message translates to:
  /// **'İş deneyimi'**
  String get uiClassReqM3;

  /// No description provided for @uiClassReqTurnover.
  ///
  /// In tr, this message translates to:
  /// **'Toplam ciro'**
  String get uiClassReqTurnover;

  /// No description provided for @uiClassReqReputation.
  ///
  /// In tr, this message translates to:
  /// **'Kazanılan İtibar'**
  String get uiClassReqReputation;

  /// No description provided for @uiClassUnlocks.
  ///
  /// In tr, this message translates to:
  /// **'Sınıf yükseldikçe büyük kademeler açılır: Kademe 4 → D, Kademe 5 → C, mega → A.'**
  String get uiClassUnlocks;

  /// No description provided for @uiGoalClassM3.
  ///
  /// In tr, this message translates to:
  /// **'Sınıf {name}: {volume} kaldı'**
  String uiGoalClassM3(String name, String volume);

  /// No description provided for @uiGoalClassTurnover.
  ///
  /// In tr, this message translates to:
  /// **'Sınıf {name}: {money} ciro kaldı'**
  String uiGoalClassTurnover(String name, String money);

  /// No description provided for @uiGoalClassReputation.
  ///
  /// In tr, this message translates to:
  /// **'Sınıf {name}: {count} İtibar kaldı'**
  String uiGoalClassReputation(String name, int count);

  /// No description provided for @uiDashDate.
  ///
  /// In tr, this message translates to:
  /// **'{month}. ay · {day}. gün'**
  String uiDashDate(int month, int day);

  /// No description provided for @uiKpiMonthIncome.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay ciro'**
  String get uiKpiMonthIncome;

  /// No description provided for @uiKpiMonthExpenses.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay gider'**
  String get uiKpiMonthExpenses;

  /// No description provided for @uiKpiMonthNet.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay net kâr'**
  String get uiKpiMonthNet;

  /// No description provided for @uiKpiMonthJobs.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay iş'**
  String get uiKpiMonthJobs;

  /// No description provided for @uiKpiTotalEarned.
  ///
  /// In tr, this message translates to:
  /// **'Toplam ciro'**
  String get uiKpiTotalEarned;

  /// No description provided for @uiKpiJobsDone.
  ///
  /// In tr, this message translates to:
  /// **'Toplam iş'**
  String get uiKpiJobsDone;

  /// No description provided for @uiKpiSites.
  ///
  /// In tr, this message translates to:
  /// **'Aktif şantiye'**
  String get uiKpiSites;

  /// No description provided for @uiKpiFleet.
  ///
  /// In tr, this message translates to:
  /// **'Filo kullanımı'**
  String get uiKpiFleet;

  /// No description provided for @uiCountOf.
  ///
  /// In tr, this message translates to:
  /// **'{count}/{total}'**
  String uiCountOf(int count, int total);

  /// No description provided for @uiChartTitle.
  ///
  /// In tr, this message translates to:
  /// **'Son {days} gün gelir – gider'**
  String uiChartTitle(int days);

  /// No description provided for @uiChartIncome.
  ///
  /// In tr, this message translates to:
  /// **'Gelir'**
  String get uiChartIncome;

  /// No description provided for @uiChartExpenses.
  ///
  /// In tr, this message translates to:
  /// **'Gider'**
  String get uiChartExpenses;

  /// No description provided for @uiChartNet.
  ///
  /// In tr, this message translates to:
  /// **'Net'**
  String get uiChartNet;

  /// No description provided for @uiChartEmpty.
  ///
  /// In tr, this message translates to:
  /// **'İlk günler: ilk hakedişle birlikte grafik dolmaya başlar.'**
  String get uiChartEmpty;

  /// No description provided for @uiChartDay.
  ///
  /// In tr, this message translates to:
  /// **'{day}. gün'**
  String uiChartDay(int day);

  /// No description provided for @uiChartToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get uiChartToday;

  /// No description provided for @uiDashSitesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktif şantiyeler'**
  String get uiDashSitesTitle;

  /// No description provided for @uiDashSitesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Şu an şantiye yok. İhalelerden ya da doğrudan tekliflerden iş al.'**
  String get uiDashSitesEmpty;

  /// No description provided for @uiDashSiteLeft.
  ///
  /// In tr, this message translates to:
  /// **'{time} kaldı'**
  String uiDashSiteLeft(String time);

  /// No description provided for @uiDashSiteLate.
  ///
  /// In tr, this message translates to:
  /// **'Süre aşıldı'**
  String get uiDashSiteLate;

  /// No description provided for @uiDashSitePaymentReady.
  ///
  /// In tr, this message translates to:
  /// **'Hakediş hazır'**
  String get uiDashSitePaymentReady;

  /// No description provided for @uiDashSiteProject.
  ///
  /// In tr, this message translates to:
  /// **'Konut hafriyatı'**
  String get uiDashSiteProject;

  /// No description provided for @uiDashSitesMore.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{+{count} şantiye daha}}'**
  String uiDashSitesMore(int count);

  /// No description provided for @uiDashPendingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyenler'**
  String get uiDashPendingTitle;

  /// No description provided for @uiDashPendingTenders.
  ///
  /// In tr, this message translates to:
  /// **'Açık ihale'**
  String get uiDashPendingTenders;

  /// No description provided for @uiDashPendingOffers.
  ///
  /// In tr, this message translates to:
  /// **'Doğrudan teklif'**
  String get uiDashPendingOffers;

  /// No description provided for @uiDashPendingPayments.
  ///
  /// In tr, this message translates to:
  /// **'Hakediş bekleyen'**
  String get uiDashPendingPayments;

  /// No description provided for @uiDashAlertsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uyarılar'**
  String get uiDashAlertsTitle;

  /// No description provided for @uiAlertNone.
  ///
  /// In tr, this message translates to:
  /// **'Her şey yolunda.'**
  String get uiAlertNone;

  /// No description provided for @uiAlertCrewless.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} araç elemansız duruyor}}'**
  String uiAlertCrewless(int count);

  /// No description provided for @uiAlertSitesFull.
  ///
  /// In tr, this message translates to:
  /// **'Şantiye kapasitesi dolu ({count}/{total}) — ofisi büyüt'**
  String uiAlertSitesFull(int count, int total);

  /// No description provided for @uiAlertGarageFull.
  ///
  /// In tr, this message translates to:
  /// **'Garaj dolu ({count}/{total}) — garajı büyüt'**
  String uiAlertGarageFull(int count, int total);

  /// No description provided for @uiAlertMissions.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} görev ödülü alınmayı bekliyor}}'**
  String uiAlertMissions(int count);

  /// No description provided for @uiAlertWheel.
  ///
  /// In tr, this message translates to:
  /// **'Günlük çark hazır — üst şeritten çevir'**
  String get uiAlertWheel;

  /// No description provided for @uiDashJobsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Son işler'**
  String get uiDashJobsTitle;

  /// No description provided for @uiDashJobsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz biten iş yok. Biten her iş burada listelenir.'**
  String get uiDashJobsEmpty;

  /// No description provided for @uiJobsColAddress.
  ///
  /// In tr, this message translates to:
  /// **'Adres'**
  String get uiJobsColAddress;

  /// No description provided for @uiJobsColClient.
  ///
  /// In tr, this message translates to:
  /// **'İşveren'**
  String get uiJobsColClient;

  /// No description provided for @uiJobsColPrice.
  ///
  /// In tr, this message translates to:
  /// **'Bedel'**
  String get uiJobsColPrice;

  /// No description provided for @uiJobsColNet.
  ///
  /// In tr, this message translates to:
  /// **'Net kâr'**
  String get uiJobsColNet;

  /// No description provided for @uiJobsColTime.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get uiJobsColTime;

  /// No description provided for @uiJobsTender.
  ///
  /// In tr, this message translates to:
  /// **'İhale'**
  String get uiJobsTender;

  /// No description provided for @uiJobsOnTime.
  ///
  /// In tr, this message translates to:
  /// **'Zamanında'**
  String get uiJobsOnTime;

  /// No description provided for @uiJobsLate.
  ///
  /// In tr, this message translates to:
  /// **'Gecikti'**
  String get uiJobsLate;

  /// No description provided for @uiDashAddress.
  ///
  /// In tr, this message translates to:
  /// **'{district} · {neighborhood}'**
  String uiDashAddress(String district, String neighborhood);

  /// No description provided for @uiOfficeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Merkez ofis'**
  String get uiOfficeTitle;

  /// No description provided for @uiGarageTitle.
  ///
  /// In tr, this message translates to:
  /// **'Garaj'**
  String get uiGarageTitle;

  /// No description provided for @uiFacilityLevel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level}/{max}'**
  String uiFacilityLevel(int level, int max);

  /// No description provided for @uiOfficeLimits.
  ///
  /// In tr, this message translates to:
  /// **'{sites} şantiye · {staff} eleman'**
  String uiOfficeLimits(int sites, int staff);

  /// No description provided for @uiGarageLimits.
  ///
  /// In tr, this message translates to:
  /// **'{count} araç'**
  String uiGarageLimits(int count);

  /// No description provided for @uiFacilityNext.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki: {value}'**
  String uiFacilityNext(String value);

  /// No description provided for @uiFacilityUpgrade.
  ///
  /// In tr, this message translates to:
  /// **'Büyüt'**
  String get uiFacilityUpgrade;

  /// No description provided for @uiFacilityMax.
  ///
  /// In tr, this message translates to:
  /// **'En üst seviye'**
  String get uiFacilityMax;

  /// No description provided for @uiFacilitiesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ofis ve garaj'**
  String get uiFacilitiesTitle;

  /// No description provided for @uiFacilitiesBody.
  ///
  /// In tr, this message translates to:
  /// **'Ofis aynı anda yürütülen şantiye ve eleman sınırını, garaj araç sınırını belirler.'**
  String get uiFacilitiesBody;

  /// No description provided for @uiMapExplorerTitle.
  ///
  /// In tr, this message translates to:
  /// **'İstanbul haritası'**
  String get uiMapExplorerTitle;

  /// No description provided for @uiMapExplorerHint.
  ///
  /// In tr, this message translates to:
  /// **'Yakınlaş, mahalleler görünsün. Mahalleye dokun: bilgi ve keşif.'**
  String get uiMapExplorerHint;

  /// No description provided for @uiMapExplorerOpen.
  ///
  /// In tr, this message translates to:
  /// **'İstanbul haritasını aç'**
  String get uiMapExplorerOpen;

  /// No description provided for @uiMapLegendWorked.
  ///
  /// In tr, this message translates to:
  /// **'Çalışılan ilçe'**
  String get uiMapLegendWorked;

  /// No description provided for @uiMapLegendSite.
  ///
  /// In tr, this message translates to:
  /// **'Şantiye'**
  String get uiMapLegendSite;

  /// No description provided for @uiMapLegendTender.
  ///
  /// In tr, this message translates to:
  /// **'İhale / teklif'**
  String get uiMapLegendTender;

  /// No description provided for @uiMapLegendProject.
  ///
  /// In tr, this message translates to:
  /// **'Proje'**
  String get uiMapLegendProject;

  /// No description provided for @uiMapLegendSurvey.
  ///
  /// In tr, this message translates to:
  /// **'Keşif'**
  String get uiMapLegendSurvey;

  /// No description provided for @uiMapPlace.
  ///
  /// In tr, this message translates to:
  /// **'{neighborhood} · {district}'**
  String uiMapPlace(String neighborhood, String district);

  /// No description provided for @uiMapSoil.
  ///
  /// In tr, this message translates to:
  /// **'Zemin'**
  String get uiMapSoil;

  /// No description provided for @uiMapSoilUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmiyor'**
  String get uiMapSoilUnknown;

  /// No description provided for @uiMapHere.
  ///
  /// In tr, this message translates to:
  /// **'Buradaki işler'**
  String get uiMapHere;

  /// No description provided for @uiMapHereNone.
  ///
  /// In tr, this message translates to:
  /// **'Burada işin yok'**
  String get uiMapHereNone;

  /// No description provided for @uiMapSurveyStart.
  ///
  /// In tr, this message translates to:
  /// **'Keşif yap · {cost}'**
  String uiMapSurveyStart(String cost);

  /// No description provided for @uiMapSurveyRunning.
  ///
  /// In tr, this message translates to:
  /// **'Keşif sürüyor · {time} kaldı'**
  String uiMapSurveyRunning(String time);

  /// No description provided for @uiMapSurveyOfferPending.
  ///
  /// In tr, this message translates to:
  /// **'Keşif teklifi yolda'**
  String get uiMapSurveyOfferPending;

  /// No description provided for @uiMapSurveyOfferArrived.
  ///
  /// In tr, this message translates to:
  /// **'Keşif teklifi geldi'**
  String get uiMapSurveyOfferArrived;

  /// No description provided for @uiMapSurveyBusy.
  ///
  /// In tr, this message translates to:
  /// **'Keşif ekipleri dolu (en çok {max})'**
  String uiMapSurveyBusy(int max);

  /// No description provided for @uiMapSurveyNoCash.
  ///
  /// In tr, this message translates to:
  /// **'Kasa yetmiyor'**
  String get uiMapSurveyNoCash;

  /// No description provided for @uiMapSurveyOutside.
  ///
  /// In tr, this message translates to:
  /// **'Çalışmadığın ilçe: keşif daha pahalı'**
  String get uiMapSurveyOutside;

  /// No description provided for @uiMapSurveyHint.
  ///
  /// In tr, this message translates to:
  /// **'Keşif zemini ortaya çıkarır ve primli bir teklif getirir.'**
  String get uiMapSurveyHint;

  /// No description provided for @uiMapPickNeighborhood.
  ///
  /// In tr, this message translates to:
  /// **'{district} · mahalle seç'**
  String uiMapPickNeighborhood(String district);

  /// No description provided for @uiKeyboardDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get uiKeyboardDone;

  /// No description provided for @uiKeyboardSpace.
  ///
  /// In tr, this message translates to:
  /// **'boşluk'**
  String get uiKeyboardSpace;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
