// Ajan 6 — meta sayfalarının ortak küçük parçaları.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../meta_tokens.dart';

/// "3 sa 12 dk" / "12 dk".
String formatMetaDuration(AppLocalizations l, Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(Duration.minutesPerHour);
  return h > 0 ? l.metaDurationHm(h, m) : l.metaDurationM(m);
}

/// "12.500 m³"
String formatVolume(BuildContext context, double m3) {
  final locale = Localizations.localeOf(context).toString();
  return AppLocalizations.of(context)
      .coreVolumeM3(NumberFormat.decimalPattern(locale).format(m3.round()));
}

String formatCount(BuildContext context, num n) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
        .format(n.round());

void showMetaSnack(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Tam ekran meta sayfalarında sol üstte kapat düğmesi.
class MetaCloseButton extends StatelessWidget {
  const MetaCloseButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).metaClose,
    iconSize: MetaTokens.closeIcon,
    color: AppColors.text,
    onPressed: () => Navigator.of(context).maybePop(),
    icon: const Icon(Icons.close_rounded),
  );
}

/// Ana alan başlığı + ikaz şeridi + kapat.
class MetaPageHeader extends StatelessWidget {
  const MetaPageHeader({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const MetaCloseButton(),
          const SizedBox(width: AppSizes.gap),
          Icon(icon, color: AppColors.yellow, size: MetaTokens.pageTitle),
          const SizedBox(width: AppSizes.gap),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: displayStyle(MetaTokens.pageTitle),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSizes.gapTiny),
      const HazardStripe(),
    ],
  );
}

/// Bildirim iznini oturumda bir kez ister (ilk iş bitince ya da ilk çarkta).
bool _notificationAsked = false;
void requestNotificationPermissionOnce(WidgetRef ref) {
  if (_notificationAsked) return;
  _notificationAsked = true;
  ref.read(notificationServiceProvider).requestPermission();
}

/// Telefon için yoğun gövde yazısı (v1.1 Bölüm 14.5): meta sayfalarında 13 pt.
Widget metaDense(Widget child) => DefaultTextStyle.merge(
  style: const TextStyle(fontSize: MetaTokens.bodyText),
  child: child,
);
