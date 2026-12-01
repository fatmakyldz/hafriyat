// Ajan 5 — firma kimliği gösterimi (Bölüm 14.2). Diğer modüller kutlamalarında kullanabilir.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/contracts/providers.dart';
import '../../core/models/models.dart';
import '../../l10n/app_localizations.dart';
import 'theme.dart';
import 'tokens.dart';

/// Hazır logo sayısı (`assets/sprites/logo_0..N-1.png`, tool/art/make_logos.py).
const companyLogoCount = 18; // num-ok

String companyLogoAsset(int logoId) =>
    'assets/sprites/logo_${logoId.clamp(0, companyLogoCount - 1)}.png';

Color companyLogoColor(int colorIndex) =>
    AppColors.logoPalette[colorIndex.clamp(
      0,
      AppColors.logoPalette.length - 1,
    )];

/// Görünen firma adı: oyuncu yazmadıysa ARB'deki varsayılan ad.
String companyDisplayName(AppLocalizations l, CompanyIdentity identity) {
  final name = identity.name?.trim();
  return name == null || name.isEmpty ? l.corePlayerCompany : name;
}

/// Renkli zemin üstünde firma amblemi (yuvarlak köşeli kare).
class CompanyLogo extends StatelessWidget {
  const CompanyLogo({
    super.key,
    required this.logoId,
    required this.colorIndex,
    required this.size,
  });

  CompanyLogo.of(CompanyIdentity identity, {super.key, required this.size})
    : logoId = identity.logoId,
      colorIndex = identity.colorIndex;

  final int logoId;
  final int colorIndex;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * AppSizes.logoInsetFraction),
    decoration: BoxDecoration(
      color: companyLogoColor(colorIndex),
      borderRadius: BorderRadius.circular(size * AppSizes.logoRadiusFraction),
    ),
    child: Image.asset(
      companyLogoAsset(logoId),
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}

/// Oyuncunun logosu + adı (güncel durumdan). Kutlama ekranları için hazır parça.
class PlayerCompanyBadge extends ConsumerWidget {
  const PlayerCompanyBadge({
    super.key,
    this.logoSize = AppSizes.logoCard,
    this.textSize = AppSizes.titleText,
    this.color = AppColors.text,
  });

  final double logoSize;
  final double textSize;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final identity = ref.watch(gameStateProvider.select((s) => s.identity));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CompanyLogo.of(identity, size: logoSize),
        const SizedBox(width: AppSizes.gap),
        Flexible(
          child: Text(
            companyDisplayName(l, identity),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: displayStyle(textSize, color: color),
          ),
        ),
      ],
    );
  }
}
