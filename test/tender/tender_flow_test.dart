// Ajan 2 — ihale akışı (duyuru aralığı, maxOpen, süre dolunca kapanma) ve doğrudan teklifler.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/tender_board.dart';
import 'package:hafriyat_patronu/tender/logic/tender_flow.dart';

import 'fakes.dart';

void main() {
  final balance = loadBalance();
  final city = loadCity();
  final names = loadClientNames();
  final arrival = balance.tender.sub('arrival');
  final offers = balance.offers;
  const sec = 1000;

  TenderFlow flowOf(int seed) => TenderFlow(
    TenderBoardGenerator(balance, random: Random(seed), city: city),
    clientNames: names,
  );

  /// Akışı [from]'dan [to]'ya saniye saniye oynatır; panoyu ve işverenleri günceller.
  ({GameState state, List<Tender> announced}) run(
    TenderFlow flow,
    GameState state,
    int from,
    int to, {
    String? keepId,
    IdCounter? ids,
  }) {
    ids ??= IdCounter();
    final announced = <Tender>[];
    for (var now = from; now <= to; now += sec) {
      final step = flow.step(state, now, ids.call, keepId: keepId);
      if (step.newClients.isNotEmpty) {
        state = state.copyWith(clients: [...state.clients, ...step.newClients]);
      }
      if (step.board != null) state = state.copyWith(tenderBoard: step.board);
      announced.addAll(step.announced);
    }
    return (state: state, announced: announced);
  }

  group('ihale duyurusu', () {
    test('ilk adımda pano boş kalır, ilk duyuru firstDelaySec sonra', () {
      final flow = flowOf(1);
      final s0 = stateWith(regions: ['kadikoy']);
      final step = flow.step(s0, 0, IdCounter().call);
      expect(step.board, isNull);
      expect(flow.nextTenderAtMs, (arrival.d('firstDelaySec') * sec).round());
    });

    test('duyurular intervalSecMin..Max aralığıyla gelir', () {
      final flow = flowOf(2);
      final r = run(flow, stateWith(regions: ['kadikoy']), 0, 3600 * sec);
      final tenders = [
        for (final t in r.announced)
          if (!t.invited) t,
      ];
      expect(tenders.length, greaterThan(3));
      for (var i = 1; i < tenders.length; i++) {
        final gap = tenders[i].announcedAtMs - tenders[i - 1].announcedAtMs;
        expect(
          gap,
          greaterThanOrEqualTo(arrival.d('intervalSecMin') * sec - sec),
        );
      }
      // Seyrek: bir saatte en fazla 3600 / intervalSecMin + 1 duyuru.
      expect(
        tenders.length,
        lessThanOrEqualTo(3600 / arrival.d('intervalSecMin') + 1),
      );
    });

    test(
      'şirket seviyesi arttıkça aralık × intervalLevelFactor^(seviye−1)',
      () {
        final flow = flowOf(3);
        final f = arrival.d('intervalLevelFactor');
        expect(flow.levelFactor(1), 1);
        expect(flow.levelFactor(4), closeTo(pow(f, 3), 1e-9));
        for (var i = 0; i < 100; i++) {
          final ms = flow.tenderIntervalMs(4);
          expect(
            ms,
            inInclusiveRange(
              (arrival.d('intervalSecMin') * pow(f, 3) * sec).floor(),
              (arrival.d('intervalSecMax') * pow(f, 3) * sec).ceil(),
            ),
          );
        }
      },
    );

    test(
      'aynı anda en fazla maxOpen ihale; her birinin son teklif zamanı var',
      () {
        final flow = flowOf(4);
        var state = stateWith(regions: ['kadikoy', 'kartal']);
        final ids = IdCounter();
        // Süreler hiç dolmasın diye her adımda son zamanı ileri it.
        for (var now = 0; now <= 4 * 3600 * sec; now += 10 * sec) {
          final step = flow.step(state, now, ids.call);
          var board = step.board ?? state.tenderBoard;
          board = [
            for (final t in board) t.copyWith(deadlineAtMs: now + 3600 * sec),
          ];
          state = state.copyWith(
            tenderBoard: board,
            clients: [...state.clients, ...step.newClients],
          );
          expect(
            board.where((t) => !t.invited).length,
            lessThanOrEqualTo(arrival.i('maxOpen')),
          );
          expect(
            board.where((t) => t.invited).length,
            lessThanOrEqualTo(offers.i('maxOpen')),
          );
        }
        expect(
          state.tenderBoard.where((t) => !t.invited).length,
          arrival.i('maxOpen'),
        );
      },
    );

    test('yalnızca seçili ilçelerde; ilçe yoksa hiç duyuru yok', () {
      final r = run(
        flowOf(5),
        stateWith(regions: ['besiktas', 'uskudar']),
        0,
        3600 * sec,
      );
      expect(r.announced, isNotEmpty);
      for (final t in r.announced) {
        expect(['besiktas', 'uskudar'], contains(t.regionId));
      }
      final none = run(flowOf(5), stateWith(regions: const []), 0, 3600 * sec);
      expect(none.announced, isEmpty);
      expect(none.state.tenderBoard, isEmpty);
    });
  });

  group('süre dolunca kapanma', () {
    Tender tender(String id, int deadline, {bool invited = false}) => Tender(
      id: id,
      tier: 1,
      regionId: 'kadikoy',
      volumeM3: 500,
      durationSec: 90,
      estimatedValue: 100000,
      minHaul: 1,
      minDig: 1,
      invited: invited,
      invitedPrice: invited ? 90000 : null,
      deadlineAtMs: deadline,
    );

    test('süresi dolan ihale ve teklif sessizce düşer (kayıp sayılmaz)', () {
      final flow = flowOf(6)
        ..nextTenderAtMs = 1 << 40
        ..nextOfferAtMs = 1 << 40;
      final state = stateWith(
        regions: ['kadikoy'],
        board: [
          tender('a', 5 * sec),
          tender('b', 50 * sec),
          tender('c', 5 * sec, invited: true),
        ],
      );
      expect(flow.step(state, 4 * sec, IdCounter().call).board, isNull);
      final step = flow.step(state, 5 * sec, IdCounter().call);
      expect(step.board!.map((t) => t.id), ['b']);
      expect(step.announced, isEmpty);
      expect(state.company.stats.tendersLost, 0);
    });

    test('eksiltmesi açık ihale süresi dolsa da kapanmaz', () {
      final flow = flowOf(7)
        ..nextTenderAtMs = 1 << 40
        ..nextOfferAtMs = 1 << 40;
      final state = stateWith(
        regions: ['kadikoy'],
        board: [tender('a', 5 * sec), tender('b', 5 * sec)],
      );
      final step = flow.step(state, 9 * sec, IdCounter().call, keepId: 'a');
      expect(step.board!.map((t) => t.id), ['a']);
    });

    test('süresiz (eski kayıt) karta son zaman verilir', () {
      final flow = flowOf(8)
        ..nextTenderAtMs = 1 << 40
        ..nextOfferAtMs = 1 << 40;
      final state = stateWith(regions: ['kadikoy'], board: [tender('a', 0)]);
      final step = flow.step(state, 10 * sec, IdCounter().call);
      final d = step.board!.single.deadlineAtMs;
      expect(
        d,
        inInclusiveRange(
          10 * sec + (arrival.d('deadlineSecMin') * sec).round(),
          10 * sec + (arrival.d('deadlineSecMax') * sec).round(),
        ),
      );
      expect(
        TenderFlow.remainingSec(step.board!.single, 10 * sec),
        (d - 10 * sec) / sec,
      );
    });

    test('duyurulan ihale deadlineSecMin..Max sonra kapanır', () {
      final flow = flowOf(9);
      final r = run(flow, stateWith(regions: ['kadikoy']), 0, 30 * sec);
      final t = r.announced.firstWhere((x) => !x.invited);
      final life = t.deadlineAtMs - t.announcedAtMs;
      expect(
        life,
        inInclusiveRange(
          (arrival.d('deadlineSecMin') * sec).round(),
          (arrival.d('deadlineSecMax') * sec).round(),
        ),
      );
      final after = flow.step(r.state, t.deadlineAtMs, IdCounter().call);
      expect(
        (after.board ?? r.state.tenderBoard).map((x) => x.id),
        isNot(contains(t.id)),
      );
    });
  });

  group('doğrudan teklifler', () {
    test(
      'yeni işveren kaydedilir; teklif davetli, bedel ve geçerlilik doğru',
      () {
        final flow = flowOf(10);
        final r = run(flow, stateWith(regions: ['kadikoy']), 0, 200 * sec);
        final offer = r.announced.firstWhere((t) => t.invited);
        final client = r.state.clientById(offer.clientId!)!;
        expect(client.loyalty, 0);
        expect(client.districtId, 'kadikoy');
        expect(client.type, names[client.nameIndex].type);
        expect(
          client.patience,
          inInclusiveRange(offers.d('patienceMin'), offers.d('patienceMax')),
        );
        expect(offer.regionId, 'kadikoy');
        expect(
          offer.deadlineAtMs - offer.announcedAtMs,
          (offers.d('validSec') * sec).round(),
        );
        final ratio = offer.invitedPrice! / offer.estimatedValue;
        expect(
          ratio,
          inInclusiveRange(
            offers.d('priceMultMin') - 1e-3,
            offers.d('priceMultMax') + 1e-3,
          ),
        );
      },
    );

    test('teklifler offers.intervalSec aralığıyla ve en fazla maxOpen', () {
      final flow = flowOf(11);
      final r = run(flow, stateWith(regions: ['kadikoy']), 0, 3600 * sec);
      final list = [
        for (final t in r.announced)
          if (t.invited) t,
      ];
      expect(list.length, greaterThan(5));
      for (var i = 1; i < list.length; i++) {
        expect(
          list[i].announcedAtMs - list[i - 1].announcedAtMs,
          greaterThanOrEqualTo(offers.d('intervalSecMin') * sec - sec),
        );
      }
    });

    test('müdavim payı: loyalOfferShare kadar teklif müdavimden gelir', () {
      const loyal = Client(
        id: 'c1',
        nameIndex: 0,
        type: ClientType.contractor,
        districtId: 'kadikoy',
        loyalty: 3,
        patience: 0.5,
      );
      final state = stateWith(regions: ['kadikoy'], clients: [loyal]);
      final flow = flowOf(12);
      var fromLoyal = 0;
      const n = 2000;
      for (var i = 0; i < n; i++) {
        final o = flow.makeOffer(state, 0, IdCounter().call)!;
        if (o.tender.clientId == 'c1') {
          fromLoyal++;
          expect(o.newClient, isNull);
        } else {
          expect(o.newClient, isNotNull);
          expect(o.newClient!.nameIndex, isNot(0), reason: 'kayıtlı ad tekrar');
        }
      }
      expect(fromLoyal / n, closeTo(offers.d('loyalOfferShare'), 0.05));
    });

    test('müdavimin teklifi loyaltyPriceBonusPerJob kadar pahalı', () {
      final g = TenderBoardGenerator(balance, random: Random(13), city: city);
      final s = stateWith(regions: ['kadikoy']);
      final place = g.placeById(s.company, 'kadikoy')!;
      final tier = balance.tier(1);
      final a = g.generate(
        s,
        'a',
        tier: tier,
        place: place,
        invited: true,
        offerPriceMult: 0.9,
      )!;
      final b = TenderBoardGenerator(balance, random: Random(13), city: city)
          .generate(
            s,
            'b',
            tier: tier,
            place: place,
            invited: true,
            offerPriceMult: 0.9,
            loyalty: 3,
          )!;
      expect(b.estimatedValue, a.estimatedValue);
      expect(
        b.invitedPrice,
        (a.estimatedValue * 0.9 * (1 + 3 * offers.d('loyaltyPriceBonusPerJob')))
            .round(),
      );
    });

    test('müdavim yoksa ya da başka ilçedeyse yeni işveren gelir', () {
      const elsewhere = Client(
        id: 'c1',
        nameIndex: 0,
        type: ClientType.individual,
        districtId: 'sile',
        loyalty: 5,
      );
      final state = stateWith(regions: ['kadikoy'], clients: [elsewhere]);
      final flow = flowOf(14);
      expect(flow.loyalCandidates(state), isEmpty);
      for (var i = 0; i < 50; i++) {
        final o = flow.makeOffer(state, 0, IdCounter().call)!;
        expect(o.newClient, isNotNull);
        expect(o.tender.regionId, 'kadikoy');
      }
    });

    test('teklif filonun karşılayabildiği kademeden gelir', () {
      final state = stateWith(
        level: 4,
        regions: ['kadikoy'],
        vehicles: const [
          Vehicle(id: 'v1', type: VehicleType.truck, staffId: 's1'),
          Vehicle(id: 'v2', type: VehicleType.excavator20, staffId: 's2'),
        ],
      );
      final flow = flowOf(15);
      for (var i = 0; i < 100; i++) {
        final o = flow.makeOffer(state, 0, IdCounter().call)!;
        expect(flow.generator.fleetCanMeet(state, o.tender), isTrue);
      }
    });
  });
}
