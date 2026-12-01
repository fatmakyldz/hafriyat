import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/engine/default_economy.dart';
import 'package:hafriyat_patronu/core/engine/new_game.dart';
import 'package:hafriyat_patronu/l10n/app_localizations_tr.dart';
import 'package:hafriyat_patronu/site/site_address.dart';

final _city = CityConfig({
  'districts': [
    {
      'id': 'kadikoy',
      'name': 'Kadıköy',
      'side': 'anadolu',
      'priceMult': 1.2,
      'soil': {'soft': 0.3, 'clay': 0.5, 'rock': 0.2},
      'dumpKm': 20,
      'narrowStreets': true,
      'neighborhoods': ['Caddebostan'],
    },
  ],
});

Job _job({String? hood, bool invited = false, String? clientId}) => Job(
  id: 'job_1',
  tier: 1,
  regionId: 'kadikoy',
  volumeM3: 100,
  contractPrice: 1000,
  durationSec: 60,
  vehicleIds: const [],
  neighborhood: hood,
  invited: invited,
  clientId: clientId,
);

void main() {
  final l = AppLocalizationsTr();

  test('adres: mahalle · ilçe; mahalle yoksa yalnızca ilçe', () {
    expect(
      siteAddress(l, _city, _job(hood: 'Caddebostan')),
      'Caddebostan Mah. · Kadıköy',
    );
    expect(siteAddress(l, _city, _job()), 'Kadıköy');
  });

  test('işveren adı yalnızca doğrudan işte ve işveren kayıtlıysa', () {
    final balance = BalanceConfig.fromJsonString(
      File(BalanceConfig.assetPath).readAsStringSync(),
    );
    final state = newGameState(balance, DefaultEconomy(balance), 0).copyWith(
      clients: const [
        Client(
          id: 'cl_1',
          nameIndex: 1,
          type: ClientType.contractor,
          districtId: 'kadikoy',
        ),
      ],
    );
    const names = <ClientName>[
      (name: 'Mavi Çatı Yapı', type: ClientType.contractor),
      (name: 'Kırlangıç İnşaat', type: ClientType.contractor),
    ];
    expect(
      siteClientName(state, names, _job(invited: true, clientId: 'cl_1')),
      'Kırlangıç İnşaat',
    );
    expect(siteClientName(state, names, _job(clientId: 'cl_1')), isNull);
    expect(
      siteClientName(state, names, _job(invited: true, clientId: 'yok')),
      isNull,
    );
  });
}
