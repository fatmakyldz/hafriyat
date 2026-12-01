// Ajan 2 — keşif teklifi (Bölüm 17). markSurveyOfferUsed (Ajan 1) burada sahtedir.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/tender/logic/tender_board.dart';
import 'package:hafriyat_patronu/tender/logic/tender_flow.dart';

import 'fakes.dart';

/// gameActions'ın keşifle ilgili kısmının sahtesi: durumu bellekte tutar.
class FakeSurveyActions {
  FakeSurveyActions(this.state);

  GameState state;
  final marked = <String>[];

  void markSurveyOfferUsed(String districtId, String neighborhood) {
    marked.add('$districtId/$neighborhood');
    state = state.copyWith(
      surveys: [
        for (final s in state.surveys)
          s.districtId == districtId && s.neighborhood == neighborhood
              ? s.copyWith(offerUsed: true)
              : s,
      ],
    );
  }
}

void main() {
  final balance = loadBalance();
  final city = loadCity();
  final names = loadClientNames();
  final survey = balance.root.sub('survey');
  final offers = balance.offers;
  const sec = 1000;
  final delay = survey.d('offerDelaySec');

  TenderFlow flowOf(int seed) => TenderFlow(
    TenderBoardGenerator(balance, random: Random(seed), city: city),
    clientNames: names,
  );

  const done = Survey(
    districtId: 'kartal',
    neighborhood: 'Cevizli',
    startedAtSec: 0,
    doneAtSec: 45,
    soil: 'rock',
  );

  /// Runtime döngüsünü taklit eder: playTimeSec saniyede bir artar, pano ve işverenler
  /// yazılır, kullanılan keşifler işaretlenir. Keşif tekliflerini döndürür.
  List<Tender> run(
    TenderFlow flow,
    FakeSurveyActions actions, {
    required double fromPlaySec,
    required int seconds,
  }) {
    final ids = IdCounter();
    final out = <Tender>[];
    for (var i = 0; i <= seconds; i++) {
      final now = i * sec;
      actions.state = actions.state.copyWith(playTimeSec: fromPlaySec + i);
      final step = flow.step(actions.state, now, ids.call);
      actions.state = actions.state.copyWith(
        clients: [...actions.state.clients, ...step.newClients],
        tenderBoard: step.board ?? actions.state.tenderBoard,
      );
      for (final s in step.surveysUsed) {
        actions.markSurveyOfferUsed(s.districtId, s.neighborhood);
      }
      out.addAll(step.announced.where(TenderFlow.fromSurvey));
    }
    return out;
  }

  GameState stateOf(List<Survey> surveys, {List<Tender> board = const []}) =>
      stateWith(regions: ['kartal'], board: board).copyWith(surveys: surveys);

  test('keşif bitince offerDelaySec sonra tek teklif; ilçe/mahalle/zemin aynı, '
      'primli, tekrar üretilmez', () {
    final flow = flowOf(1);
    final actions = FakeSurveyActions(stateOf([done]));
    final before = run(
      flow,
      actions,
      fromPlaySec: done.doneAtSec,
      seconds: delay.round() - 1,
    );
    expect(before, isEmpty);
    expect(actions.marked, isEmpty);

    final got = run(
      flow,
      actions,
      fromPlaySec: done.doneAtSec + delay,
      seconds: 120,
    );
    expect(got, hasLength(1));
    expect(actions.marked, ['kartal/Cevizli']);
    expect(actions.state.surveys.single.offerUsed, isTrue);

    final t = got.single;
    expect(t.invited, isTrue);
    expect(t.regionId, 'kartal');
    expect(t.neighborhood, 'Cevizli');
    expect(t.soil, SoilType.rock);
    expect(t.deadlineAtMs - t.announcedAtMs, (survey.d('offerValidSec') * sec));
    final client = actions.state.clientById(t.clientId!)!;
    expect(client.districtId, 'kartal');
    expect(client.loyalty, 0);
    final bonus = 1 + survey.d('offerPriceBonus');
    expect(
      t.invitedPrice! / t.estimatedValue,
      inInclusiveRange(
        offers.d('priceMultMin') * bonus - 1e-3,
        offers.d('priceMultMax') * bonus + 1e-3,
      ),
    );
  });

  test('süren ya da teklifi kullanılmış keşif teklif doğurmaz', () {
    final flow = flowOf(2);
    final actions = FakeSurveyActions(
      stateOf([
        const Survey(
          districtId: 'kartal',
          neighborhood: 'Soğanlık',
          startedAtSec: 0,
          doneAtSec: 45,
        ),
        done.copyWith(offerUsed: true),
      ]),
    );
    expect(run(flow, actions, fromPlaySec: 500, seconds: 30), isEmpty);
    expect(actions.marked, isEmpty);
  });

  test('offers.maxOpen doluyken de keşif teklifi gelir', () {
    final gen = TenderBoardGenerator(balance, random: Random(3), city: city);
    final s0 = stateOf(const []);
    final full = [
      for (var i = 0; i < offers.i('maxOpen'); i++)
        gen.generate(s0, 'o$i', invited: true, deadlineAtMs: 1 << 40)!,
    ];
    final flow = flowOf(3);
    final actions = FakeSurveyActions(stateOf([done], board: full));
    final got = run(flow, actions, fromPlaySec: 100, seconds: 0);
    expect(got, hasLength(1));
    expect(
      actions.state.tenderBoard.where((t) => t.invited).length,
      offers.i('maxOpen') + 1,
    );
  });

  test('ilçe dışı keşif de o ilçede teklif doğurur', () {
    final flow = flowOf(4);
    final outside = Survey(
      districtId: 'kadikoy',
      neighborhood: city.byId('kadikoy')!.neighborhoods.first,
      startedAtSec: 0,
      doneAtSec: 10,
      soil: 'soft',
    );
    final actions = FakeSurveyActions(stateOf([outside]));
    final got = run(flow, actions, fromPlaySec: 100, seconds: 0);
    expect(got.single.regionId, 'kadikoy');
    expect(got.single.neighborhood, outside.neighborhood);
    expect(got.single.soil, SoilType.soft);
  });

  test('müdavim varsa teklif o ilçenin müdaviminden de gelebilir', () {
    const loyal = Client(
      id: 'c1',
      nameIndex: 0,
      type: ClientType.contractor,
      districtId: 'kartal',
      loyalty: 2,
    );
    var fromLoyal = 0;
    for (var seed = 0; seed < 20; seed++) {
      final actions = FakeSurveyActions(
        stateOf([done]).copyWith(clients: [loyal]),
      );
      final got = run(flowOf(seed), actions, fromPlaySec: 100, seconds: 0);
      if (got.single.clientId == 'c1') fromLoyal++;
    }
    expect(fromLoyal, greaterThan(0));
    expect(fromLoyal, lessThan(20));
  });
}
