// Ajan 5 — açılış ekranı → kabuk. MaterialApp'in home'u budur. Giriş noktası sabit.
// Kabul: açılıştan ilk eksiltmeye 2 dokunuş — "Başla" (1) + İhaleler sekmesinde
// baştan seçili ihalede "Teklif ver" (2, Ajan 2). Arada ekran/diyalog yok.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';
import '../shell/app_shell.dart';

class AppEntry extends StatelessWidget {
  const AppEntry({super.key});

  @override
  Widget build(BuildContext context) => Localizations.override(
    // Geçici: lib/app'teki MaterialApp material_ui'nin Malzeme yerelleştirmesini
    // vermiyor (docs/requests/ajan5.md). Türkçe'de diyalog vb. çökmesin diye
    // kabuk ve üstüne açılan tam ekran sayfalar bu iç Navigator'da yaşar.
    context: context,
    delegates: GlobalMaterialLocalizations.delegates,
    child: Navigator(
      onGenerateInitialRoutes: (_, _) => [
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => const _EntryRoot()),
      ],
    ),
  );
}

class _EntryRoot extends ConsumerStatefulWidget {
  const _EntryRoot();

  @override
  ConsumerState<_EntryRoot> createState() => _EntryRootState();
}

class _EntryRootState extends ConsumerState<_EntryRoot> {
  bool _started = false;

  void _start() {
    // Kabuk her zaman İhaleler sekmesinde açılır.
    ref.read(currentTabProvider.notifier).go(ShellTab.tenders);
    setState(() => _started = true);
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppDurations.entryFade,
    child: _started
        ? const AppShell(key: ValueKey(true))
        : _Splash(key: const ValueKey(false), onStart: _start),
  );
}

class _Splash extends StatelessWidget {
  const _Splash({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.asphalt,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.gapXLarge),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.construction_rounded,
                      size: AppSizes.entryIcon,
                      color: AppColors.yellow,
                    ),
                    const SizedBox(height: AppSizes.gap),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l.coreAppTitle,
                        maxLines: 1,
                        style: displayStyle(AppSizes.entryTitle),
                      ),
                    ),
                    const SizedBox(height: AppSizes.gapMedium),
                    const SizedBox(
                      width: AppSizes.entryStripeWidth,
                      child: HazardStripe(height: AppSizes.entryStripeHeight),
                    ),
                    const SizedBox(height: AppSizes.gapLarge),
                    Text(
                      l.uiEntryTagline,
                      style: bodyStyle(
                        AppSizes.entryTagline,
                        color: AppColors.steel,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.gapXLarge),
              // Ana eylem sağ altta, sağ başparmağın altında.
              Align(
                alignment: Alignment.bottomRight,
                child: SizedBox(
                  width: AppSizes.entryButtonWidth,
                  child: PrimaryButton(
                    label: l.uiStart,
                    icon: Icons.play_arrow_rounded,
                    large: true,
                    expand: true,
                    feedback: true,
                    onPressed: onStart,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
