// Ajan 1 — Aşama 8 (Bölüm 17): hafriyat keşfi — bedel, sınırlar, süre dolunca zemin,
// teklif işaretleme, eski kayıt uyumu.
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/game_controller.dart';

import 'helpers.dart';

void main() {
  final b = loadBalance();
  final city = loadCity();
  final eco = DefaultEconomy(b, city: city);
  final cfg = b.survey;
  final cost = cfg.i('cost');
  final duration = cfg.d('durationSec');

  ({ProviderContainer c, GameController ctl}) boot(GameState initial) {
    final c = ProviderContainer(
      parent: makeContainer(
        balance: b,
        repo: InMemorySaveRepository(),
        initial: initial,
        city: city,
      ),
      overrides: [engineRandomProvider.overrideWithValue(math.Random(7))],
    );
    addTearDown(c.dispose);
    return (c: c, ctl: c.read(gameControllerProvider.notifier));
  }

  GameState withCash(int cash) {
    final s = freshState(b);
    return s.copyWith(
      company: s.company.copyWith(
        cash: cash,
        unlockedRegionIds: const ['kartal'],
      ),
    );
  }

  String hood(String id, [int i = 0]) => city.byId(id)!.neighborhoods[i];

  test('bedel: çalışılan ilçede cost, dışarıda cost × outsideMult', () {
    final s = withCash(0);
    expect(eco.surveyCost(s, 'kartal'), cost);
    expect(eco.surveyCost(s, 'kadikoy'), (cost * cfg.d('outsideMult')).round());
  });

  test('başlatma: kasa düşer, gider yazılır, süre playTimeSec ölçeğinde', () {
    final r = boot(withCash(cost * 10).copyWith(playTimeSec: 50));
    final before = r.c.read(gameStateProvider);
    expect(r.ctl.startSurvey('kartal', hood('kartal')), isTrue);
    final s = r.c.read(gameStateProvider);
    expect(s.company.cash, before.company.cash - cost);
    expect(s.ledger.last.expenses, cost);
    final v = s.surveys.single;
    expect(v.startedAtSec, 50);
    expect(v.doneAtSec, 50 + duration);
    expect(v.done, isFalse);
  });

  test('sınırlar: aynı mahalle, eşzamanlı sınır, bilinmeyen ilçe, kasa', () {
    final r = boot(withCash(cost * 100));
    final k = 'kartal';
    expect(r.ctl.startSurvey(k, hood(k)), isTrue);
    expect(r.ctl.startSurvey(k, hood(k)), isFalse, reason: 'süren keşif');
    expect(r.ctl.startSurvey('yok_ilce', 'X'), isFalse);
    final max = cfg.i('maxActive');
    for (var i = 1; i < max; i++) {
      expect(r.ctl.startSurvey(k, hood(k, i)), isTrue);
    }
    expect(r.ctl.startSurvey(k, hood(k, max)), isFalse, reason: 'maxActive');

    final poor = boot(withCash(cost - 1));
    expect(poor.ctl.startSurvey(k, hood(k)), isFalse);
    expect(poor.c.read(gameStateProvider).surveys, isEmpty);
  });

  test(
    'süre dolunca ilçe ağırlığıyla zemin yazılır; teklifsiz biten engeller',
    () {
      final r = boot(withCash(cost * 10));
      final k = 'kartal';
      r.ctl.startSurvey(k, hood(k));
      r.ctl.advance(duration - 1);
      expect(r.c.read(gameStateProvider).surveys.single.done, isFalse);
      r.ctl.advance(1);
      final v = r.c.read(gameStateProvider).surveys.single;
      expect(v.done, isTrue);
      final weights = city.byId(k)!.soilWeights;
      final soil = SoilType.values.byName(v.soil!);
      expect(weights[soil] ?? 0, greaterThan(0));
      expect(r.ctl.startSurvey(k, hood(k)), isFalse, reason: 'teklif bekliyor');
    },
  );

  test('işaretleme: offerUsed true olur, mahalle yeniden keşfedilebilir', () {
    final r = boot(withCash(cost * 10));
    final k = 'kartal';
    final n = hood(k);
    r.ctl.markSurveyOfferUsed(k, n); // kayıt yok: etkisiz
    r.ctl.startSurvey(k, n);
    r.ctl.markSurveyOfferUsed(k, n); // sürüyor: etkisiz
    expect(r.c.read(gameStateProvider).surveys.single.offerUsed, isFalse);
    r.ctl.advance(duration);
    r.ctl.markSurveyOfferUsed(k, n);
    expect(r.c.read(gameStateProvider).surveys.single.offerUsed, isTrue);
    expect(r.ctl.startSurvey(k, n), isTrue);
    final list = r.c.read(gameStateProvider).surveys;
    expect(list.length, 1, reason: 'mahallede en son keşif yeter');
    expect(list.single.done, isFalse);
  });

  test('eski kayıtlar birikmez: kullanılmışlardan son historyKeep tutulur', () {
    final keep = cfg.i('historyKeep');
    final hoods = city.byId('kartal')!.neighborhoods;
    final count = math.min(hoods.length, keep + 3);
    final r = boot(withCash(cost * 1000));
    for (var i = 0; i < count; i++) {
      expect(r.ctl.startSurvey('kartal', hoods[i]), isTrue);
      r.ctl.advance(duration);
      r.ctl.markSurveyOfferUsed('kartal', hoods[i]);
    }
    final list = r.c.read(gameStateProvider).surveys;
    expect(list.length, math.min(count, keep));
    expect(list.last.neighborhood, hoods[count - 1]);
  });

  test('eski kayıt: surveys alanı yoksa boş liste; tur atma sorunsuz', () {
    final json = withCash(cost).toJson()..remove('surveys');
    final s = GameState.fromJson(json);
    expect(s.surveys, isEmpty);
    final back = GameState.fromJson(s.toJson());
    expect(back.surveys, isEmpty);
    final r = boot(s);
    r.ctl.advance(1);
    expect(r.c.read(gameStateProvider).surveys, isEmpty);
  });
}
