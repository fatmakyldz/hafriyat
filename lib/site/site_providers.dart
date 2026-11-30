// Ajan 3 — şantiye modülünün oturumluk (kaydedilmeyen) arayüz durumu.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/core.dart';
import 'chance/chance_cards.dart';
import 'dig/combo.dart';
import 'dig/tap_dig.dart';

/// Hakediş ekranı kendiliğinden açılmış işler: her iş için bir kez açılır.
class ShownPayments extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// İlk kez işaretleniyorsa true.
  bool mark(String jobId) {
    if (state.contains(jobId)) return false;
    state = {...state, jobId};
    return true;
  }
}

final shownPaymentsProvider = NotifierProvider<ShownPayments, Set<String>>(
  ShownPayments.new,
);

/// Şantiyeler sekmesinde seçili iş (birden çok şantiye varken).
class SelectedSite extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String jobId) => state = jobId;
}

final selectedSiteProvider = NotifierProvider<SelectedSite, String?>(
  SelectedSite.new,
);

/// Dokun-kaz + kombo: sahne dokunuşu buradan geçer, sağ paneldeki kombo sayacı dinler.
final tapDiggerProvider = Provider<TapDigger>((ref) {
  final digger = TapDigger(
    combo: RhythmCombo(ComboRules.fromBalance(ref.watch(balanceProvider))),
  );
  ref.onDispose(digger.dispose);
  return digger;
});

/// Ekrandaki (henüz yanıtlanmamış) şans kartı.
class PendingChanceCard {
  const PendingChanceCard({required this.type, this.cash = 0});

  final ChanceCardType type;

  /// Hurda gibi önceden belirlenen nakit (gösterim ve ödeme aynı tutar).
  final int cash;
}

/// İş kimliği → açık şans kartı. Kart açılınca job.chanceCardShown kalıcı yazılır;
/// yanıtlanınca buradan düşer.
class PendingChanceCards extends Notifier<Map<String, PendingChanceCard>> {
  @override
  Map<String, PendingChanceCard> build() => const {};

  void open(String jobId, PendingChanceCard card) =>
      state = {...state, jobId: card};

  void close(String jobId) => state = {...state}..remove(jobId);
}

final pendingChanceCardsProvider =
    NotifierProvider<PendingChanceCards, Map<String, PendingChanceCard>>(
      PendingChanceCards.new,
    );

/// Muhasebecinin hakediş ekranı olmadan tahsil ettiği işler (bildirim için).
class AutoPaidNotices extends Notifier<List<Job>> {
  @override
  List<Job> build() => const [];

  void add(Iterable<Job> jobs) => state = [...state, ...jobs];

  void clear() => state = const [];
}

final autoPaidNoticesProvider = NotifierProvider<AutoPaidNotices, List<Job>>(
  AutoPaidNotices.new,
);
