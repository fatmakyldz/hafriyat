// Ajan 2 — ihale panosunun yenilenmesi. Saf Dart; zaman dışarıdan verilir (epoch ms).
// Tender modeli dondurulmuş olduğundan ihalenin panoya geliş anı burada, bellekte tutulur
// (yeniden açılışta panodaki ihaleler o andan itibaren yeniden sayılır).
import '../../core/core.dart';
import 'tender_board.dart';

class BoardRefresher {
  BoardRefresher(this.generator);

  final TenderBoardGenerator generator;
  final Map<String, int> _seenAtMs = {};

  int get refreshMs =>
      (generator.balance.tender.d('boardRefreshSec') *
              Duration.millisecondsPerSecond)
          .round();

  /// İhalenin panoda kalan süresi (sn). Davetli iş ve henüz görülmemiş ihale için null.
  double? remainingSec(Tender t, int nowMs) {
    final seen = _seenAtMs[t.id];
    if (t.invited || seen == null) return null;
    final left = refreshMs - (nowMs - seen);
    return (left < 0 ? 0 : left) / Duration.millisecondsPerSecond;
  }

  /// Panoyu [nowMs] anına göre denetler. Süresi dolan normal ihaleler yenisiyle değişir;
  /// davetli iş süresizdir, "akış durmaz" kuralı [TenderBoardGenerator.fill] ile korunur.
  /// [keepId] (oyuncunun eksiltmesi açık olan ihale) hiç değişmez.
  /// Dönüş: yeni pano ya da değişiklik yoksa null.
  List<Tender>? check(
    GameState state,
    int nowMs,
    String Function(String prefix) newId, {
    String? keepId,
  }) {
    final board = state.tenderBoard;
    final ids = {for (final t in board) t.id};
    _seenAtMs.removeWhere((id, _) => !ids.contains(id));
    for (final t in board) {
      _seenAtMs.putIfAbsent(t.id, () => nowMs);
    }
    final expired = {
      for (final t in board)
        if (!t.invited &&
            t.id != keepId &&
            nowMs - _seenAtMs[t.id]! >= refreshMs)
          t.id,
    };
    if (expired.isEmpty) return null;
    final kept = [
      for (final t in board)
        if (!expired.contains(t.id)) t,
    ];
    final next = generator.fill(state.copyWith(tenderBoard: kept), newId);
    for (final t in next) {
      _seenAtMs.putIfAbsent(t.id, () => nowMs);
    }
    return next;
  }
}
