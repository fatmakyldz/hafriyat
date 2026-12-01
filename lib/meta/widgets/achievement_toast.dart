// Ajan 6 — "Başarım açıldı" küçük bildirimi (kabuk üstü katman, dokunuşu engellemez).
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../logic/achievements.dart';
import '../meta_tokens.dart';
import 'achievement_texts.dart';

/// Gösterilmeyi bekleyen açılmış başarım kimlikleri (sırayla).
class AchievementToastQueue extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void push(String id) => state = [...state, id];

  void pop() {
    if (state.isNotEmpty) state = state.sublist(1);
  }
}

final achievementToastProvider =
    NotifierProvider<AchievementToastQueue, List<String>>(
      AchievementToastQueue.new,
    );

class AchievementToastOverlay extends ConsumerStatefulWidget {
  const AchievementToastOverlay({super.key});

  @override
  ConsumerState<AchievementToastOverlay> createState() =>
      _AchievementToastOverlayState();
}

class _AchievementToastOverlayState
    extends ConsumerState<AchievementToastOverlay> {
  String? _shownId;
  bool _visible = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start(String id) {
    _shownId = id;
    _visible = true;
    _timer?.cancel();
    _timer = Timer(MetaTokens.toastVisible, () {
      if (!mounted) return;
      setState(() => _visible = false);
      _timer = Timer(MetaTokens.toastFade, () {
        if (!mounted) return;
        _shownId = null;
        ref.read(achievementToastProvider.notifier).pop();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final queue = ref.watch(achievementToastProvider);
    if (queue.isNotEmpty && _shownId == null) _start(queue.first);
    final id = _shownId;
    if (id == null) return const SizedBox.shrink();
    final def = achievementDefs(ref.watch(balanceProvider))
        .where((d) => d.id == id)
        .firstOrNull;
    if (def == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);

    return Positioned(
      top: MetaTokens.toastTop,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: MetaTokens.toastFade,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: MetaTokens.toastMaxWidth,
              ),
              child: Material(
                color: AppColors.card,
                elevation: MetaTokens.toastElevation,
                borderRadius: BorderRadius.circular(MetaTokens.toastRadius),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MetaTokens.toastPaddingH,
                    vertical: MetaTokens.toastPaddingV,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.yellow,
                        size: MetaTokens.toastIcon,
                      ),
                      const SizedBox(width: AppSizes.gap),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.metaAchievementUnlocked,
                              style: const TextStyle(
                                color: AppColors.steel,
                                fontSize: MetaTokens.smallText,
                              ),
                            ),
                            Text(
                              achievementTitle(context, def),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: displayStyle(MetaTokens.bodyText),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSizes.gap),
                      MoneyText(
                        def.reward,
                        size: MetaTokens.bodyText,
                        color: AppColors.profit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
