// Ajan 2 — ihale ekranlarında ortak metin / renk yardımcıları.
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../logic/tender_quote.dart';
import '../tender_tokens.dart';

const int _secPerMin = 60; // num-ok

String formatVolume(BuildContext context, double m3) {
  final locale = Localizations.localeOf(context).toString();
  return AppLocalizations.of(context)
      .coreVolumeM3(NumberFormat.decimalPattern(locale).format(m3.round()));
}

String formatDuration(BuildContext context, int sec) {
  final l = AppLocalizations.of(context);
  if (sec < _secPerMin) return l.coreDurationSec(sec);
  return l.coreDurationMinSec(sec ~/ _secPerMin, sec % _secPerMin);
}

String formatPercent(BuildContext context, double fraction) {
  final locale = Localizations.localeOf(context).toString();
  return NumberFormat('#,##0.#', locale).format(fraction * 100);
}

/// Kâr marjı yüzdesi tam sayı olarak, işaretsiz ("14"). Zarar metinleri ayrı anahtardır.
String formatMarginPercent(BuildContext context, double margin) {
  final locale = Localizations.localeOf(context).toString();
  return NumberFormat('#,##0', locale).format((margin * 100).abs());
}

/// Piyasa dili birim fiyat: "412 ₺/m³".
String formatUnitPrice(BuildContext context, double perM3) {
  final locale = Localizations.localeOf(context).toString();
  return AppLocalizations.of(context)
      .tenderUnitPriceValue(NumberFormat('#,##0', locale).format(perM3));
}

/// Kâr satırı: "Kâr: %14 · 26 Bin ₺" ya da "Zarar: %5 · 3 Bin ₺".
String profitLine(BuildContext context, TenderQuote q) {
  final l = AppLocalizations.of(context);
  final percent = formatMarginPercent(context, q.margin);
  final amount = formatMoney(context, q.profit.abs());
  return q.profit < 0
      ? l.tenderLossLine(percent, amount)
      : l.tenderProfitLine(percent, amount);
}

/// Kısa marj: "Kâr %14" / "Zarar %5".
String marginShort(BuildContext context, TenderQuote q) {
  final l = AppLocalizations.of(context);
  final percent = formatMarginPercent(context, q.margin);
  return q.profit < 0
      ? l.tenderLossShort(percent)
      : l.tenderMarginShort(percent);
}

String profitLabel(AppLocalizations l, ProfitLevel level) => switch (level) {
  ProfitLevel.profit => l.tenderProfitProfit,
  ProfitLevel.breakEven => l.tenderProfitBreakEven,
  ProfitLevel.loss => l.tenderProfitLoss,
};

Color profitColor(ProfitLevel level) => switch (level) {
  ProfitLevel.profit => AppColors.profit,
  ProfitLevel.breakEven => AppColors.yellow,
  ProfitLevel.loss => AppColors.loss,
};

/// İlçe adı: istanbul.json'dan (özel ad), yoksa eski bölge adı (ARB).
String districtName(AppLocalizations l, CityConfig city, String id) =>
    city.byId(id)?.name ?? l.regionName(id);

/// Tapu biçimli adres: "Kadıköy · Caddebostan Mah. · Ada 482 Parsel 7".
String addressLine(AppLocalizations l, CityConfig city, Tender t) => [
  districtName(l, city, t.regionId),
  if (t.neighborhood case final n?) l.tenderAddressNeighborhood(n),
  if (t.ada > 0) l.tenderAddressParcel(t.ada, t.parsel),
].join(' · ');

/// İlçe dar sokaklı mı (tır giremez).
bool narrowStreets(CityConfig city, Tender t) =>
    city.byId(t.regionId)?.narrowStreets ?? false;

String soilName(AppLocalizations l, SoilType soil) => switch (soil) {
  SoilType.soft => l.tenderSoilSoft,
  SoilType.clay => l.tenderSoilClay,
  SoilType.rock => l.tenderSoilRock,
};

Color soilColor(SoilType soil) => switch (soil) {
  SoilType.soft => AppColors.soilLight,
  SoilType.clay => AppColors.soilDark,
  SoilType.rock => AppColors.steel,
};

String clientTypeName(AppLocalizations l, ClientType type) => switch (type) {
  ClientType.contractor => l.tenderClientContractor,
  ClientType.individual => l.tenderClientIndividual,
  ClientType.cooperative => l.tenderClientCooperative,
};

/// İşveren adı (clients.json; özel ad). Bilinmiyorsa null.
String? clientName(List<ClientName> names, Client? client) {
  if (client == null) return null;
  final i = client.nameIndex;
  return i >= 0 && i < names.length ? names[i].name : null;
}

/// Geri sayım "m:ss".
String formatClock(double sec) {
  final s = sec.ceil();
  return '${s ~/ _secPerMin}:${(s % _secPerMin).toString().padLeft(2, '0')}';
}

/// Şantiye kapasitesi (merkez ofis, Bölüm 16) dolu mu.
bool sitesFull(Economy economy, GameState state) =>
    state.jobs.where((j) => j.status != JobStatus.paid).length >=
    economy.siteCapacity(state);

/// Neden alınamıyor: şantiye sınırı mı, filo mu. Alınabiliyorsa null.
String? blockedReason(
  AppLocalizations l,
  Economy economy,
  Tender tender,
  GameState state,
) {
  if (economy.canTake(tender, state)) return null;
  if (sitesFull(economy, state)) return l.tenderBlockedSites;
  return l.tenderBlockedFleet;
}

/// Firma sınıfı harfi (Bölüm 16.3): seviye 1 → H … seviye 8 → A.
String companyClassLetter(AppLocalizations l, int level) => switch (level) {
  <= 1 => l.tenderClassH,
  2 => l.tenderClassG,
  3 => l.tenderClassF,
  4 => l.tenderClassE,
  5 => l.tenderClassD,
  6 => l.tenderClassC,
  7 => l.tenderClassB,
  _ => l.tenderClassA,
};

class TenderBadge extends StatelessWidget {
  const TenderBadge(
    this.text, {
    super.key,
    this.color = AppColors.yellow,
    this.textColor = AppColors.asphalt,
  });

  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(TenderTokens.badgeRadius),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: TenderTokens.badgePadH,
        vertical: TenderTokens.badgePadV,
      ),
      child: Text(
        text,
        style: displayStyle(TenderTokens.badgeText, color: textColor),
      ),
    ),
  );
}
