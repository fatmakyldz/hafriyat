// Ajan 0 — assets/config/clients.json okuyucusu (Aşama 6). Uydurma işveren adları.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/enums.dart';

typedef ClientName = ({String name, ClientType type});

abstract final class ClientNames {
  static const assetPath = 'assets/config/clients.json';

  static Future<List<ClientName>> load() async =>
      fromJsonString(await rootBundle.loadString(assetPath));

  static List<ClientName> fromJsonString(String source) => [
    for (final e in (jsonDecode(source) as Map)['names'] as List)
      (
        name: (e as Map)['name'] as String,
        type: ClientType.values.byName(e['type'] as String),
      ),
  ];
}
