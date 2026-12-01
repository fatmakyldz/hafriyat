// Ajan 2 — şantiye kapasitesi artık economy.siteCapacity(state) (merkez ofis, Bölüm 16).
import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/l10n/app_localizations_tr.dart';
import 'package:hafriyat_patronu/tender/widgets/tender_format.dart';

import 'fakes.dart';

void main() {
  final balance = loadBalance();
  final l = AppLocalizationsTr();
  const tender = Tender(
    id: 't1',
    tier: 1,
    regionId: 'kartal',
    volumeM3: 500,
    durationSec: 90,
    estimatedValue: 1,
    minHaul: 1,
    minDig: 1,
  );

  test('kapasite (siteCapacity = 1) doluysa şantiye nedeni, değilse filo', () {
    final economy = FakeEconomy(balance, takeable: false);
    final empty = stateWith();
    expect(sitesFull(economy, empty), isFalse);
    expect(blockedReason(l, economy, tender, empty), l.tenderBlockedFleet);
    final busy = empty.copyWith(
      jobs: [
        const Job(
          id: 'j1',
          tier: 1,
          regionId: 'kartal',
          volumeM3: 500,
          contractPrice: 1,
          durationSec: 90,
          vehicleIds: [],
        ),
      ],
    );
    expect(sitesFull(economy, busy), isTrue);
    expect(blockedReason(l, economy, tender, busy), l.tenderBlockedSites);
    expect(blockedReason(l, FakeEconomy(balance), tender, busy), isNull);
  });

  test('firma sınıfı harfi: 1 → H … 8 → A', () {
    expect(
      [for (var lv = 1; lv <= 8; lv++) companyClassLetter(l, lv)].join(),
      'HGFEDCBA',
    );
  });
}
