// Ajan 3 — Muhasebeci sahipken hakediş ekranı açılmaz (motor otomatik tahsil eder):
// Şantiyeler sekmesinde küçük "hakediş kasaya girdi" bildirimi. Dokununca ya da
// sekme görünürken kısa süre sonra kapanır.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/kit/kit.dart';
import '../site_address.dart';
import '../site_providers.dart';
import '../site_tokens.dart';

/// Önceki → sonraki durumda hakediş ekranı görmeden paid olan (inşaat dışı) işler.
/// Yalnızca Muhasebeci sahipken; hakediş ekranı açılmış işler ([shown]) hariç.
List<Job> autoPaidJobs(GameState? prev, GameState next, Set<String> shown) {
  if (prev == null || !next.manager(ManagerType.accountant).owned) {
    return const [];
  }
  return [
    for (final j in next.jobs)
      if (j.status == JobStatus.paid &&
          j.constructionId == null &&
          !shown.contains(j.id) &&
          (prev.jobById(j.id)?.status ?? JobStatus.paid) != JobStatus.paid)
        j,
  ];
}

class AutoPaidBanner extends ConsumerStatefulWidget {
  const AutoPaidBanner({super.key});

  @override
  ConsumerState<AutoPaidBanner> createState() => _AutoPaidBannerState();
}

class _AutoPaidBannerState extends ConsumerState<AutoPaidBanner> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _dismiss() {
    _timer?.cancel();
    _timer = null;
    ref.read(autoPaidNoticesProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(autoPaidNoticesProvider);
    final visible =
        jobs.isNotEmpty &&
        TickerMode.valuesOf(context).enabled &&
        ref.watch(currentTabProvider) == ShellTab.sites;
    if (!visible) {
      _timer?.cancel();
      _timer = null;
      return const SizedBox.shrink();
    }
    _timer ??= Timer(SiteUiTokens.noticeVisible, () {
      if (mounted) _dismiss();
    });
    final l = AppLocalizations.of(context);
    final body = jobs.length == 1
        ? l.siteAutoPaidBody(
            '${l.jobTierName(jobs.first.tier)} · '
            '${siteAddress(l, ref.watch(cityProvider), jobs.first)}',
          )
        : l.siteAutoPaidCount(jobs.length);
    return Container(
      constraints: const BoxConstraints(maxWidth: SiteUiTokens.noticeMaxWidth),
      padding: const EdgeInsets.only(bottom: AppSizes.gap),
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          side: const BorderSide(color: AppColors.profit),
        ),
        child: InkWell(
          onTap: _dismiss,
          borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.gap),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.savings_rounded,
                  color: AppColors.profit,
                  size: SiteUiTokens.noticeIconSize,
                ),
                const SizedBox(width: AppSizes.gap),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.siteAutoPaidTitle,
                        style: displayStyle(
                          SiteUiTokens.noticeTitleSize,
                          color: AppColors.profit,
                        ),
                      ),
                      Text(
                        body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: SiteUiTokens.noticeBodySize,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSizes.gap),
                const Icon(
                  Icons.close_rounded,
                  color: AppColors.steel,
                  size: SiteUiTokens.noticeIconSize,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
