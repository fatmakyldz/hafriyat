import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/site/dig/combo.dart';
import 'package:hafriyat_patronu/site/dig/tap_dig.dart';

const _rules = ComboRules(
  max: 5,
  tapsPerStep: 3,
  window: Duration(milliseconds: 500),
  decay: Duration(seconds: 2),
);

Duration _ms(int ms) => Duration(milliseconds: ms);

/// [count] dokunuşu [gapMs] aralıkla [start]'tan itibaren yapar; son zamanı döndürür.
int _taps(RhythmCombo c, int count, {int start = 0, int gapMs = 300}) {
  var t = start;
  for (var i = 0; i < count; i++) {
    c.onTap(_ms(t));
    t += gapMs;
  }
  return t - gapMs;
}

class _FakeActions implements GameActions {
  final combos = <int>[];
  final recorded = <int>[];

  @override
  double tapDig(String jobId, int combo) {
    combos.add(combo);
    return combo.toDouble();
  }

  @override
  void recordCombo(int combo) => recorded.add(combo);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _job = Job(
  id: 'job_1',
  tier: 1,
  regionId: 'kartal',
  volumeM3: 500,
  contractPrice: 200000,
  durationSec: 90,
  vehicleIds: [],
);

void main() {
  test('ilk dokunuş x1, ritimli her tapsPerStep dokunuşta bir artar', () {
    final c = RhythmCombo(_rules);
    expect(c.onTap(_ms(0)), 1);
    expect(c.onTap(_ms(300)), 1);
    expect(c.onTap(_ms(600)), 2); // 3. ritimli dokunuş
    expect(c.onTap(_ms(900)), 2);
    expect(c.onTap(_ms(1200)), 2);
    expect(c.onTap(_ms(1500)), 3);
  });

  test('comboMax\'ı geçmez', () {
    final c = RhythmCombo(_rules);
    final last = _taps(c, 50);
    expect(c.current(_ms(last)), 5);
    expect(c.stepProgress(_ms(last)), 1);
  });

  test('pencere kaçarsa çarpan korunur, ritim sayacı baştan', () {
    final c = RhythmCombo(_rules);
    var t = _taps(c, 3); // x2
    expect(c.current(_ms(t)), 2);
    t += 1000; // pencereden uzun, sönmeden kısa
    expect(c.onTap(_ms(t)), 2);
    expect(c.onTap(_ms(t + 300)), 2);
    expect(c.onTap(_ms(t + 600)), 3);
  });

  test('decay boyunca dokunulmazsa x1\'e söner', () {
    final c = RhythmCombo(_rules);
    final t = _taps(c, 6); // x3
    expect(c.current(_ms(t)), 3);
    expect(c.current(_ms(t + 1999)), 3);
    expect(c.current(_ms(t + 2001)), 1);
    expect(c.stepProgress(_ms(t + 2001)), 0);
    expect(c.decayLeft(_ms(t + 1000)), closeTo(0.5, 1e-9));
    expect(c.onTap(_ms(t + 2500)), 1);
  });

  test('reset her şeyi sıfırlar', () {
    final c = RhythmCombo(_rules);
    final t = _taps(c, 6);
    c.reset();
    expect(c.current(_ms(t)), 1);
    expect(c.lastTapAt, isNull);
  });

  test('balance.json değerleriyle x1 → comboMax', () {
    final b = BalanceConfig.fromJsonString(
      File(BalanceConfig.assetPath).readAsStringSync(),
    );
    final rules = ComboRules.fromBalance(b);
    final c = RhythmCombo(rules);
    final gap = rules.window.inMilliseconds ~/ 2;
    final last = _taps(c, rules.tapsPerStep * rules.max, gapMs: gap);
    expect(c.current(_ms(last)), rules.max);
    expect(rules.decay, greaterThan(rules.window));
  });

  test(
    'TapDigger çarpanı tapDig\'e verir, yalnızca seviye atlayınca recordCombo',
    () {
      var now = Duration.zero;
      final digger = TapDigger(combo: RhythmCombo(_rules), now: () => now);
      final actions = _FakeActions();
      for (var i = 0; i < 7; i++) {
        digger.tap(actions, _job);
        now += _ms(300);
      }
      expect(actions.combos, [1, 1, 2, 2, 2, 3, 3]);
      expect(actions.recorded, [2, 3]);
    },
  );

  test('aktif olmayan işte kazmaz, kombo ilerlemez', () {
    final digger = TapDigger(
      combo: RhythmCombo(_rules),
      now: () => Duration.zero,
    );
    final actions = _FakeActions();
    expect(digger.tap(actions, _job.copyWith(status: JobStatus.finished)), 0);
    expect(actions.combos, isEmpty);
  });
}
