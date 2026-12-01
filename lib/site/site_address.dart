// Ajan 3 — işin gerçek adresi ve işveren adı (Aşama 6, Bölüm 15.2). İlçe/mahalle ve
// işveren adları özel addır: veri dosyasından (cityProvider, clientNamesProvider) gelir.
import '../core/core.dart';
import '../l10n/app_localizations.dart';

/// İlçe adı; veri dosyasında yoksa (eski bölge kimliği) ARB adı.
String siteDistrictName(AppLocalizations l, CityConfig city, String regionId) =>
    city.byId(regionId)?.name ?? l.regionName(regionId);

/// "Caddebostan Mah. · Kadıköy"; mahalle yoksa yalnızca ilçe.
String siteAddress(AppLocalizations l, CityConfig city, Job job) {
  final district = siteDistrictName(l, city, job.regionId);
  final hood = job.neighborhood;
  return hood == null || hood.isEmpty
      ? district
      : l.siteAddress(hood, district);
}

/// Doğrudan (ihalesiz) işte işverenin adı; ihale işinde ya da işveren yoksa null.
String? siteClientName(GameState state, List<ClientName> names, Job job) {
  final id = job.clientId;
  if (!job.invited || id == null) return null;
  final client = state.clientById(id);
  if (client == null) return null;
  final i = client.nameIndex;
  return i >= 0 && i < names.length ? names[i].name : null;
}
