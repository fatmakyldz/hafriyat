// Ajan 3 — şantiye modülünün oturumluk (kaydedilmeyen) arayüz durumu.
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
