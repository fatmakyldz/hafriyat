// Ajan 0 — MaterialApp: tema, yerelleştirme, dil seçimi.
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../ui/entry/app_entry.dart';
import '../ui/kit/kit.dart';

class HafriyatApp extends ConsumerWidget {
  const HafriyatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeCode = ref.watch(
      gameStateProvider.select((s) => s.settings.localeCode),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).coreAppTitle,
      theme: buildAppTheme(),
      locale: localeCode == null ? null : Locale(localeCode),
      supportedLocales: AppLocalizations.supportedLocales,
      // AppLocalizations'ın ürettiği liste eski flutter_localizations delegelerini verir;
      // material_ui bileşenleri (diyalog, tooltip…) kendi MaterialLocalizations tipini arar.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // Web önizleme: telefon dik tutulursa oyun yerine "yan çevir" uyarısı (iOS'ta yön kilitli).
      builder: (context, child) => kIsWeb ? _RotateGate(child: child!) : child!,
      home: const AppEntry(),
    );
  }
}

class _RotateGate extends StatelessWidget {
  const _RotateGate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width >= size.height) return child;
    return ColoredBox(
      color: AppColors.asphalt,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.screen_rotation_rounded,
              color: AppColors.yellow,
              size: AppSizes.minTouch * 2,
            ),
            const SizedBox(height: AppSizes.gapLarge),
            Text(
              AppLocalizations.of(context).coreRotateHint,
              textAlign: TextAlign.center,
              style: displayStyle(AppSizes.bodyText * 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
