// Ajan 4 — Günün adaylarını üreten ortak yardımcı. Filo ve İş Gücü sekmesi
// çağırır; hangisi önce açılırsa adaylar o an üretilir (kabuk noktası da yanar).
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../logic/candidates.dart';

final _random = Random();
bool _scheduled = false;

/// Bugünün adayları yoksa çizimden sonra üretip yazar (çizim sırasında durum
/// değiştirilmez). Aynı karede birden çok çağrı tek üretime iner.
void ensureTodayCandidates(WidgetRef ref) {
  int today() => localDayIndex(ref.read(clockProvider).nowMs());
  if (_scheduled || !needsCandidates(ref.read(gameStateProvider), today())) {
    return;
  }
  _scheduled = true;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _scheduled = false;
    if (!ref.context.mounted) return;
    final day = today();
    if (!needsCandidates(ref.read(gameStateProvider), day)) return;
    final actions = ref.read(gameActionsProvider);
    actions.setCandidates(
      generateCandidatesFromBalance(
        ref.read(balanceProvider),
        random: _random,
        newId: actions.newId,
      ),
      day,
    );
  });
}
