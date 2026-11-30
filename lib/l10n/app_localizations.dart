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
