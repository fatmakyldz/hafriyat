// Ajan 2 — ihale akışı ve doğrudan işler (Bölüm 15.3–15.4). Saf Dart; zaman dışarıdan
// verilir (epoch ms). İhaleler seyrek duyurulur, son teklif zamanı dolunca sessizce kapanır;
// pano boş kalabilir. İşverenler ayrıca ihalesiz teklif getirir.
import 'dart:math';

import '../../core/core.dart';
import 'tender_board.dart';

/// Bir akış adımının sonucu.
class FlowStep {
  const FlowStep({
    this.board,
    this.newClients = const [],
    this.announced = const [],
    this.surveysUsed = const [],
  });

  /// Yeni pano; değişiklik yoksa null.
  final List<Tender>? board;

  /// Panoya girmeden önce kaydedilecek yeni işverenler (gameActions.addClient).
  final List<Client> newClients;

  /// Bu adımda duyurulan ihaleler ve gelen teklifler (bildirim için).
  final List<Tender> announced;

  /// Teklifi üretilen keşifler (gameActions.markSurveyOfferUsed).
  final List<Survey> surveysUsed;

  bool get changed => board != null;
}

class TenderFlow {
  TenderFlow(this.generator, {this.clientNames = const []});

  final TenderBoardGenerator generator;
  final List<ClientName> clientNames;

  /// Sıradaki ihale duyurusu ve sıradaki teklif anı (bellekte; açılışta yeniden kurulur).
  int? nextTenderAtMs;
  int? nextOfferAtMs;

  BalanceConfig get _b => generator.balance;
  BalanceSection get _arrival => _b.tender.sub('arrival');
  BalanceSection get _offers => _b.offers;
  BalanceSection get _survey => _b.root.sub('survey');
  Random get _rnd => generator.random;

  static const _msPerSec = Duration.millisecondsPerSecond;

  double _uniform(double lo, double hi) => lo + (hi - lo) * _rnd.nextDouble();

  int get maxOpenTenders => _arrival.i('maxOpen');
  int get maxOpenOffers => _offers.i('maxOpen');

  /// Şirket seviyesine göre duyuru aralığı çarpanı: intervalLevelFactor^(seviye−1).
  double levelFactor(int level) =>
      pow(_arrival.d('intervalLevelFactor'), max(level, 1) - 1).toDouble();

  /// İki ihale duyurusu arası (ms).
  int tenderIntervalMs(int level) =>
      (_uniform(_arrival.d('intervalSecMin'), _arrival.d('intervalSecMax')) *
              levelFactor(level) *
              _msPerSec)
          .round();

  /// İki doğrudan teklif arası (ms).
  int offerIntervalMs() =>
      (_uniform(_offers.d('intervalSecMin'), _offers.d('intervalSecMax')) *
              _msPerSec)
          .round();

  int tenderDeadlineMs(int nowMs) =>
      nowMs +
      (_uniform(_arrival.d('deadlineSecMin'), _arrival.d('deadlineSecMax')) *
              _msPerSec)
          .round();

  int offerDeadlineMs(int nowMs) =>
      nowMs + (_offers.d('validSec') * _msPerSec).round();

  /// İhalenin / teklifin kalan süresi (sn). Süresizse null.
  static double? remainingSec(Tender t, int nowMs) {
    if (t.deadlineAtMs <= 0) return null;
    final left = t.deadlineAtMs - nowMs;
    return (left < 0 ? 0 : left) / _msPerSec;
  }

  /// Süresi dolmuş mu. [keepId] (açık eksiltme) hiç kapanmaz.
  static bool expired(Tender t, int nowMs, {String? keepId}) =>
      t.id != keepId && t.deadlineAtMs > 0 && nowMs >= t.deadlineAtMs;

  /// Akışı [nowMs] anına göre bir adım ilerletir:
  /// 1. süresiz (eski kayıt) kartlara son zaman verir, süresi dolanları sessizce kapatır;
  /// 2. zamanı geldiyse seçili ilçelerde yeni ihale duyurur (en fazla maxOpen);
  /// 3. zamanı geldiyse işverenden doğrudan teklif getirir (en fazla offers.maxOpen);
  /// 4. biten keşiflerin primli teklifini üretir (maxOpen'a bakmaz).
  FlowStep step(
    GameState state,
    int nowMs,
    String Function(String prefix) newId, {
    String? keepId,
  }) {
    var changed = false;
    final board = <Tender>[];
    for (final t in state.tenderBoard) {
      if (expired(t, nowMs, keepId: keepId)) {
        changed = true;
        continue;
      }
      if (t.deadlineAtMs <= 0 && t.id != keepId) {
        board.add(
          t.copyWith(
            deadlineAtMs: t.invited
                ? offerDeadlineMs(nowMs)
                : tenderDeadlineMs(nowMs),
          ),
        );
        changed = true;
        continue;
      }
      board.add(t);
    }

    final announced = <Tender>[];
    final newClients = <Client>[];
    final level = state.company.level;

    // İhale duyurusu.
    final tenderDue = nextTenderAtMs;
    if (tenderDue == null) {
      final hasTender = board.any((t) => !t.invited);
      nextTenderAtMs = hasTender
          ? nowMs + tenderIntervalMs(level)
          : nowMs + (_arrival.d('firstDelaySec') * _msPerSec).round();
    } else if (nowMs >= tenderDue) {
      nextTenderAtMs = nowMs + tenderIntervalMs(level);
      if (board.where((t) => !t.invited).length < maxOpenTenders) {
        final t = generator.generate(
          state,
          newId('tender'),
          nowMs: nowMs,
          deadlineAtMs: tenderDeadlineMs(nowMs),
        );
        if (t != null) {
          board.add(t);
          announced.add(t);
          changed = true;
        }
      }
    }

    // Doğrudan teklif.
    final offerDue = nextOfferAtMs;
    if (offerDue == null) {
      nextOfferAtMs = nowMs + (_offers.d('firstDelaySec') * _msPerSec).round();
    } else if (nowMs >= offerDue) {
      nextOfferAtMs = nowMs + offerIntervalMs();
      if (board.where((t) => t.invited).length < maxOpenOffers) {
        final offer = makeOffer(
          state.copyWith(tenderBoard: board),
          nowMs,
          newId,
        );
        if (offer != null) {
          if (offer.newClient case final c?) newClients.add(c);
          board.add(offer.tender);
          announced.add(offer.tender);
          changed = true;
        }
      }
    }

    // Keşif teklifleri: ayrıcalıklı, maxOpen sınırını aşabilir.
    final surveysUsed = <Survey>[];
    for (final survey in dueSurveys(state)) {
      surveysUsed.add(survey);
      final offer = makeSurveyOffer(
        state.copyWith(
          tenderBoard: board,
          clients: [...state.clients, ...newClients],
        ),
        survey,
        nowMs,
        newId,
      );
      if (offer == null) continue;
      if (offer.newClient case final c?) newClients.add(c);
      board.add(offer.tender);
      announced.add(offer.tender);
      changed = true;
    }

    return FlowStep(
      board: changed ? board : null,
      newClients: newClients,
      announced: announced,
      surveysUsed: surveysUsed,
    );
  }

  // ── Keşif teklifi (Bölüm 17) ──────────────────────────────────

  /// Keşif tekliflerinin id öneki; kart "Keşiften" rozetini buna bakarak gösterir.
  static const surveyIdPrefix = 'survey';

  static bool fromSurvey(Tender t) => t.id.startsWith('${surveyIdPrefix}_');

  /// Teklif zamanı gelmiş keşifler: bitmiş, teklifi üretilmemiş ve bitişinden
  /// offerDelaySec geçmiş (playTimeSec ölçeği).
  List<Survey> dueSurveys(GameState state) {
    final delay = _survey.d('offerDelaySec');
    return [
      for (final s in state.surveys)
        if (s.done && !s.offerUsed && state.playTimeSec >= s.doneAtSec + delay)
          s,
    ];
  }

  int surveyOfferDeadlineMs(int nowMs) =>
      nowMs + (_survey.d('offerValidSec') * _msPerSec).round();

  /// Keşfin ilçesi: seçili ilçelerden ya da (ilçe dışı keşif) şehir verisinden.
  TenderPlace? surveyPlace(GameState state, String districtId) {
    final open = generator.placeById(state.company, districtId);
    if (open != null) return open;
    final d = generator.city?.byId(districtId);
    return d == null ? null : TenderPlace.district(d);
  }

  /// Keşif teklifi: o ilçe ve mahallede, keşifte ortaya çıkan zeminle; bedel
  /// tahmini bedel × priceMult × (1 + offerPriceBonus). İşveren o ilçenin boştaki
  /// bir müdavimi (loyalOfferShare olasılıkla) ya da yeni işveren.
  ({Tender tender, Client? newClient})? makeSurveyOffer(
    GameState state,
    Survey survey,
    int nowMs,
    String Function(String prefix) newId,
  ) {
    final place = surveyPlace(state, survey.districtId);
    if (place == null) return null;
    final soil = SoilType.values.asNameMap()[survey.soil];
    if (soil == null) return null;
    final busy = {
      for (final t in state.tenderBoard)
        if (t.clientId != null) t.clientId,
    };
    final loyal = [
      for (final c in state.clients)
        if (c.loyalty > 0 &&
            c.districtId == survey.districtId &&
            !busy.contains(c.id))
          c,
    ];
    Client? client;
    Client? created;
    if (loyal.isNotEmpty && _rnd.nextDouble() < _offers.d('loyalOfferShare')) {
      client = loyal[_rnd.nextInt(loyal.length)];
    } else {
      client = created = newClient(state, newId, districtId: survey.districtId);
    }
    if (client == null) return null;
    final feasible = generator.feasibleTiers(state);
    final tier = feasible.isEmpty
        ? generator.balance.tiers.first
        : generator.pickTier(feasible);
    final priceMult =
        _uniform(_offers.d('priceMultMin'), _offers.d('priceMultMax')) *
        (1 + _survey.d('offerPriceBonus'));
    final tender = generator.generate(
      state,
      newId(surveyIdPrefix),
      tier: tier,
      place: place,
      nowMs: nowMs,
      deadlineAtMs: surveyOfferDeadlineMs(nowMs),
      invited: true,
      offerPriceMult: priceMult,
      loyalty: client.loyalty,
      clientId: client.id,
      soil: soil,
      neighborhood: survey.neighborhood,
    );
    if (tender == null) return null;
    return (tender: tender, newClient: created);
  }

  /// Teklif getirebilecek müdavimler: seçili ilçelerde, müdavim (loyalty > 0) ve
  /// panoda açık teklifi olmayan işverenler.
  List<Client> loyalCandidates(GameState state) {
    final busy = {
      for (final t in state.tenderBoard)
        if (t.clientId != null) t.clientId,
    };
    final open = state.company.unlockedRegionIds.toSet();
    return [
      for (final c in state.clients)
        if (c.loyalty > 0 &&
            !busy.contains(c.id) &&
            open.contains(c.districtId) &&
            generator.placeById(state.company, c.districtId) != null)
          c,
    ];
  }

  /// Yeni işveren: clients.json'dan (kayıtlı olmayan adlar öncelikli), seçili bir
  /// ilçede ya da verilen [districtId]'de.
  Client? newClient(
    GameState state,
    String Function(String prefix) newId, {
    String? districtId,
  }) {
    if (clientNames.isEmpty) return null;
    final places = generator.places(state.company);
    if (districtId == null && places.isEmpty) return null;
    final used = {for (final c in state.clients) c.nameIndex};
    final free = [
      for (var i = 0; i < clientNames.length; i++)
        if (!used.contains(i)) i,
    ];
    final index = free.isNotEmpty
        ? free[_rnd.nextInt(free.length)]
        : _rnd.nextInt(clientNames.length);
    return Client(
      id: newId('client'),
      nameIndex: index,
      type: clientNames[index].type,
      districtId: districtId ?? places[_rnd.nextInt(places.length)].id,
      patience: _uniform(_offers.d('patienceMin'), _offers.d('patienceMax')),
    );
  }

  /// Doğrudan iş teklifi: loyalOfferShare olasılıkla müdavimden (fiyat bonusuyla),
  /// değilse yeni işverenden. Filonun karşılayabildiği kademelerden gelir.
  ({Tender tender, Client? newClient})? makeOffer(
    GameState state,
    int nowMs,
    String Function(String prefix) newId,
  ) {
    Client? client;
    Client? created;
    final loyal = loyalCandidates(state);
    if (loyal.isNotEmpty && _rnd.nextDouble() < _offers.d('loyalOfferShare')) {
      client = loyal[_rnd.nextInt(loyal.length)];
    } else {
      client = created = newClient(state, newId);
    }
    if (client == null) return null;
    final place = generator.placeById(state.company, client.districtId);
    if (place == null) return null;
    final feasible = generator.feasibleTiers(state);
    final tier = feasible.isEmpty
        ? generator.balance.tiers.first
        : generator.pickTier(feasible);
    final tender = generator.generate(
      state,
      newId('tender'),
      tier: tier,
      place: place,
      nowMs: nowMs,
      deadlineAtMs: offerDeadlineMs(nowMs),
      invited: true,
      loyalty: client.loyalty,
      clientId: client.id,
    );
    if (tender == null) return null;
    return (tender: tender, newClient: created);
  }
}
