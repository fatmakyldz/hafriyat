// Ajan 0 — enum / kimlik → ARB metni eşlemesi. Koda gömülü metin yerine bunlar kullanılır.
import '../l10n/app_localizations.dart';
import 'models/enums.dart';

extension CoreNames on AppLocalizations {
  String jobTierName(int tier) => switch (tier) {
    1 => coreJobTier1,
    2 => coreJobTier2,
    3 => coreJobTier3,
    4 => coreJobTier4,
    5 => coreJobTier5,
    _ => coreJobTier6,
  };

  String regionName(String regionId) => switch (regionId) {
    'kartal' => coreRegionKartal,
    'pendik' => coreRegionPendik,
    'maltepe' => coreRegionMaltepe,
    'kadikoy' => coreRegionKadikoy,
    'sisli' => coreRegionSisli,
    _ => regionId,
  };

  String vehicleName(VehicleType type) => switch (type) {
    VehicleType.truck => coreVehicleTruck,
    VehicleType.tir => coreVehicleTir,
    VehicleType.excavator20 => coreVehicleExcavator20,
    VehicleType.excavator30 => coreVehicleExcavator30,
    VehicleType.excavator50 => coreVehicleExcavator50,
    VehicleType.loader => coreVehicleLoader,
    VehicleType.dozer => coreVehicleDozer,
  };

  String staffRoleName(StaffRole role) => switch (role) {
    StaffRole.driver => coreStaffDriver,
    StaffRole.operator => coreStaffOperator,
  };

  String managerName(ManagerType type) => switch (type) {
    ManagerType.siteChief => coreManagerSiteChief,
    ManagerType.accountant => coreManagerAccountant,
    ManagerType.tenderExpert => coreManagerTenderExpert,
    ManagerType.logisticsChief => coreManagerLogisticsChief,
  };

  String botPersonalityName(BotPersonality p) => switch (p) {
    BotPersonality.cautious => coreBotCautious,
    BotPersonality.stubborn => coreBotStubborn,
    BotPersonality.bluffer => coreBotBluffer,
  };

  /// Bot firma adı, 1..19. Adlar uydurmadır (Bölüm 4.5).
  String rivalName(int nameIndex) => switch (nameIndex) {
    1 => coreRivalName1,
    2 => coreRivalName2,
    3 => coreRivalName3,
    4 => coreRivalName4,
    5 => coreRivalName5,
    6 => coreRivalName6,
    7 => coreRivalName7,
    8 => coreRivalName8,
    9 => coreRivalName9,
    10 => coreRivalName10,
    11 => coreRivalName11,
    12 => coreRivalName12,
    13 => coreRivalName13,
    14 => coreRivalName14,
    15 => coreRivalName15,
    16 => coreRivalName16,
    17 => coreRivalName17,
    18 => coreRivalName18,
    19 => coreRivalName19,
    _ => corePlayerCompany,
  };
}
