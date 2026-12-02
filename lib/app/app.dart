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

  /// Web önizleme: tarayıcı dik ise oyun 90° döndürülüp yatay çizilir (uyarı yok);
  /// oyuncu telefonu yan çevirince normal yatay görünüme geçer.
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.width >= mq.size.height) {
      return RotatedViewScope(rotated: false, child: child);
    }
    return ColoredBox(
      color: AppColors.asphalt,
      child: RotatedBox(
        quarterTurns: 1,
        child: MediaQuery(
          data: mq.copyWith(
            size: mq.size.flipped,
            padding: EdgeInsets.zero,
            viewPadding: EdgeInsets.zero,
            viewInsets: EdgeInsets.zero,
          ),
          child: RotatedViewScope(rotated: true, child: child),
        ),
      ),
    );
  }
}
