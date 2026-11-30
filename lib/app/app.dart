// Ajan 0 — MaterialApp: tema, yerelleştirme, dil seçimi.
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
      home: const AppEntry(),
    );
  }
}
