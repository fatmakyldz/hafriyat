// Ajan 2 — mega ihale kilidi ve pano yenilenmesi.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/board_refresh.dart';
import 'package:hafriyat_patronu/tender/logic/tender_board.dart';

import 'fakes.dart';

void main() {
  final balance = loadBalance();
  final t = balance.tender;
  final megaTier = t.i('megaTier');
  final megaRank = t.i('megaUnlockRank');

  // Mega kademeyi karşılayabilen büyük, elemanlı filo.
  GameState bigFleet(GameState s) {
    final mega = balance.tier(megaTier);
    return s.copyWith(
      vehicles: [
        for (var i = 0; i < mega.minHaul; i++)
          Vehicle(id: 'h$i', type: VehicleType.truck, staffId: 'sh$i'),
        for (var i = 0; i < mega.minDig; i++)
          Vehicle(id: 'd$i', type: VehicleType.excavator20, staffId: 'sd$i'),
      ],
    );
  }

  group('mega ihale kilidi', () {
    final state = bigFleet(stateWith(level: 5));

    test('sıralamada üst sırada değilse mega gelmez', () {
      final gen = TenderBoardGenerator(
        balance,
        random: Random(1),
        rankOf: (_) => megaRank + 1,
      );
      expect(gen.megaUnlocked(state), isFalse);
      expect(gen.availableTiers(state).any((x) => gen.isMega(x.tier)), isFalse);
      expect(gen.feasibleTier(state).tier, lessThan(megaTier));
      for (var i = 0; i < 200; i++) {
        expect(gen.generate(state, 'x$i').tier, lessThan(megaTier));
      }
    });

    test('sıralama bilinmiyorsa mega kapalı', () {
      final gen = TenderBoardGenerator(balance, random: Random(1));
      expect(gen.megaUnlocked(state), isFalse);
    });

    test('ilk megaUnlockRank içindeyken mega panoya gelebilir', () {
      final gen = TenderBoardGenerator(
        balance,
        random: Random(2),
        rankOf: (_) => megaRank,
      );
      expect(gen.megaUnlocked(state), isTrue);
      expect(gen.feasibleTier(state).tier, megaTier);
      final tiers = {
        for (var i = 0; i < 300; i++) gen.generate(state, 'x$i').tier,
      };
      expect(tiers, contains(megaTier));
    });

    test('seviye yetmiyorsa üst sırada olsa da mega gelmez', () {
      final gen = TenderBoardGenerator(
        balance,
        random: Random(3),
        rankOf: (_) => 1,
      );
      final low = bigFleet(stateWith(level: 1));
      for (var i = 0; i < 100; i++) {
        expect(gen.generate(low, 'x$i').tier, lessThan(megaTier));
      }
    });
  });

  group('pano yenilenmesi', () {
    final refreshMs = (t.d('boardRefreshSec') * 1000).round();
    late TenderBoardGenerator gen;
    late BoardRefresher refresher;
    late IdCounter ids;
    late GameState state;

    setUp(() {
      gen = TenderBoardGenerator(balance, random: Random(4));
      refresher = BoardRefresher(gen);
      ids = IdCounter();
      final base = stateWith().copyWith(
        vehicles: const [
          Vehicle(id: 'v1', type: VehicleType.truck, staffId: 's1'),
          Vehicle(id: 'v2', type: VehicleType.excavator20, staffId: 's2'),
        ],
      );
      state = base.copyWith(tenderBoard: gen.fill(base, ids.call));
    });

    test('süre dolmadan pano değişmez', () {
      expect(refresher.check(state, 0, ids.call), isNull);
      expect(refresher.check(state, refreshMs - 1, ids.call), isNull);
      final first = state.tenderBoard.firstWhere((x) => !x.invited);
      expect(
        refresher.remainingSec(first, refreshMs ~/ 2),
        closeTo(refreshMs / 2000, 0.01),
      );
    });

    test('süresi dolan normal ihaleler yenilenir, davetli iş kalır', () {
      refresher.check(state, 0, ids.call);
      final next = refresher.check(state, refreshMs, ids.call)!;
      final oldNormals = {
        for (final x in state.tenderBoard)
          if (!x.invited) x.id,
      };
      final invited = state.tenderBoard.firstWhere((x) => x.invited);
      expect(next.where((x) => !x.invited), hasLength(t.i('boardSize')));
      expect(next.where((x) => x.invited), hasLength(t.i('invitedCount')));
      expect(next.where((x) => oldNormals.contains(x.id)), isEmpty);
      expect(next.any((x) => x.id == invited.id), isTrue);
      expect(refresher.remainingSec(invited, refreshMs), isNull);
      // Akış durmaz: filonun karşılayabildiği ihale panoda.
      final s2 = state.copyWith(tenderBoard: next);
      expect(
        next.where((x) => !x.invited).any((x) => gen.fleetCanMeet(s2, x)),
        isTrue,
      );
      // Yeni gelenlerin süresi baştan başlar.
      expect(refresher.check(s2, refreshMs + 1, ids.call), isNull);
    });

    test('eksiltmesi açık ihale yenilenmez', () {
      refresher.check(state, 0, ids.call);
      final open = state.tenderBoard.firstWhere((x) => !x.invited);
      final next = refresher.check(
        state,
        refreshMs * 2,
        ids.call,
        keepId: open.id,
      )!;
      expect(next.any((x) => x.id == open.id), isTrue);
      expect(next.where((x) => !x.invited), hasLength(t.i('boardSize')));
    });

    test('yalnızca süresi dolan değişir', () {
      refresher.check(state, 0, ids.call);
      // Bir ihale kazanıldı → panodan düştü, yenisi daha sonra geldi.
      final gone = state.tenderBoard.firstWhere((x) => !x.invited);
      final shorter = state.copyWith(
        tenderBoard: [
          for (final x in state.tenderBoard)
            if (x.id != gone.id) x,
        ],
      );
      final filled = shorter.copyWith(tenderBoard: gen.fill(shorter, ids.call));
      expect(refresher.check(filled, refreshMs ~/ 2, ids.call), isNull);
      final next = refresher.check(filled, refreshMs, ids.call)!;
      final fresh = filled.tenderBoard
          .where((x) => !x.invited && !shorter.tenderBoard.contains(x))
          .single;
      expect(next.any((x) => x.id == fresh.id), isTrue);
    });
  });
}
