// Ajan 2 — ihale modülünün arka plan işleyicisi: ihale duyurusu / süresi dolanın kapanması,
// işverenlerden doğrudan teklifler (tender_flow.dart) ve İhale Uzmanı otomatik teklifi. Sekme açık olmasa da çalışır: sağlayıcı canlı tutulur (keepAlive),
// İhaleler sekmesi ilk açılışta start() çağırır. Durum tick başına ref.read ile okunur.
import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/core.dart';
import 'logic/auto_bid.dart';
import 'logic/negotiation.dart';
import 'logic/tender_board.dart';
import 'logic/tender_flow.dart';

final tenderRuntimeProvider = Provider<TenderRuntime>((ref) {
  ref.keepAlive();
  final runtime = TenderRuntime(ref);
  ref.onDispose(runtime.dispose);
  return runtime;
}, isAutoDispose: false);

/// İhale Uzmanının son otomatik teklif sonucu (İhaleler sekmesinde gösterilir).
final autoBidLastProvider =
    NotifierProvider<AutoBidLastNotifier, AutoBidOutcome?>(
      AutoBidLastNotifier.new,
    );

class AutoBidLastNotifier extends Notifier<AutoBidOutcome?> {
  @override
  AutoBidOutcome? build() => null;

  void set(AutoBidOutcome outcome) => state = outcome;
}

/// Son duyurulan ihale ya da gelen teklif (İhaleler sekmesi kısa bildirim gösterir).
final tenderNoticeProvider = NotifierProvider<TenderNoticeNotifier, Tender?>(
  TenderNoticeNotifier.new,
);

class TenderNoticeNotifier extends Notifier<Tender?> {
  @override
  Tender? build() => null;

  void set(Tender tender) => state = tender;
}

class TenderRuntime {
  TenderRuntime(this._ref);

  final Ref _ref;
  final _random = Random();
  Timer? _timer;
  int? _nextAutoBidMs;
  bool _disposed = false;

  /// Oyuncunun açık eksiltmesindeki ihale (eksiltme ekranı yazar). Doluyken otomatik
  /// teklif bekler ve bu ihalenin süresi dolsa da panodan düşmez.
  String? auctionOpenId;

  late final TenderBoardGenerator generator = TenderBoardGenerator(
    _ref.read(balanceProvider),
    random: _random,
    rankOf: (s) => _ref.read(economyProvider).playerRank(s),
    city: _ref.read(cityProvider),
    economy: _ref.read(economyProvider),
  );

  late final TenderFlow flow = TenderFlow(
    generator,
    clientNames: _ref.read(clientNamesProvider),
  );

  late final Negotiation negotiation = Negotiation(
    _ref.read(balanceProvider),
    random: _random,
  );

  late final AutoBidder _bidder = AutoBidder(
    balance: _ref.read(balanceProvider),
    economy: _ref.read(economyProvider),
    random: _random,
  );

  AutoBidder get bidder => _bidder;

  bool get running => _timer != null;

  void start() {
    if (_timer != null || _disposed) return;
    final sec = _ref.read(balanceProvider).tender.d('runtimeTickSec');
    _timer = Timer.periodic(
      Duration(milliseconds: (sec * Duration.millisecondsPerSecond).round()),
      (_) => tick(),
    );
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
  }

  void tick() {
    if (_disposed) return;
    final now = _ref.read(clockProvider).nowMs();
    _stepFlow(now);
    _autoBid(now);
  }

  void _stepFlow(int now) {
    final actions = _ref.read(gameActionsProvider);
    final state = _ref.read(gameStateProvider);
    final step = flow.step(state, now, actions.newId, keepId: auctionOpenId);
    for (final c in step.newClients) {
      actions.addClient(c);
    }
    final board = step.board;
    if (board != null) actions.setTenderBoard(board);
    for (final s in step.surveysUsed) {
      actions.markSurveyOfferUsed(s.districtId, s.neighborhood);
    }
    if (step.announced.isNotEmpty) {
      _ref.read(tenderNoticeProvider.notifier).set(step.announced.last);
    }
  }

  void _autoBid(int now) {
    final state = _ref.read(gameStateProvider);
    final level = state.manager(ManagerType.tenderExpert).level;
    if (!state.autoBidEnabled || level <= 0) {
      _nextAutoBidMs = null;
      return;
    }
    final intervalMs =
        (_bidder.intervalSec(level) * Duration.millisecondsPerSecond).round();
    final due = _nextAutoBidMs;
    if (due == null) {
      _nextAutoBidMs = now + intervalMs;
      return;
    }
    // Oyuncu eksiltmedeyken uzman bekler.
    if (now < due || auctionOpenId != null) return;
    _nextAutoBidMs = now + intervalMs;

    final tender = _bidder.pick(state, state.autoBidMinMargin);
    if (tender == null) return;
    final outcome = _bidder.simulate(
      tender: tender,
      state: state,
      level: level,
      minMargin: state.autoBidMinMargin,
    );
    final actions = _ref.read(gameActionsProvider);
    if (outcome.won && actions.startJob(tender, outcome.price!) != null) {
      _ref.read(feedbackProvider).tenderWon();
      _ref.read(autoBidLastProvider.notifier).set(outcome);
    } else {
      actions.recordTenderLost(tender.id);
      _ref
          .read(autoBidLastProvider.notifier)
          .set(
            AutoBidOutcome(
              tender: outcome.tender,
              won: false,
              cost: outcome.cost,
              price: outcome.price,
              margin: outcome.margin,
            ),
          );
    }
  }
}
