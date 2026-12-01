// Ajan 5 — açılış ekranı → kabuk. MaterialApp'in home'u budur. Giriş noktası sabit.
// Kabul: açılıştan ilk eksiltmeye 2 dokunuş — "Başla" (1) + İhaleler sekmesinde
// baştan seçili ihalede "Teklif ver" (2, Ajan 2). Arada ekran/diyalog yok.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';
import '../shell/app_shell.dart';

/// Kabuk MaterialApp'in kök Navigator'ında yaşar: tam ekran sayfalar (eksiltme,
/// hakediş) `Navigator.of(context).push` ile, diyaloglar varsayılan ayarla açılır.
class AppEntry extends ConsumerStatefulWidget {
  const AppEntry({super.key});

  @override
  ConsumerState<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends ConsumerState<AppEntry> {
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
    return UiScale(
      child: Scaffold(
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
      ),
    );
  }
}
