// Ajan 0 — açılış: yön kilidi, denge, kayıt, ProviderScope.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../core/save/hive_save_repository.dart';
import 'app.dart';
import 'overrides.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final balance = await BalanceConfig.load();
  final city = await CityConfig.load();
  final cityMap = await CityMap.load();
  final clientNames = await ClientNames.load();
  final repository = await HiveSaveRepository.open();
  final saved = await repository.load();

  runApp(
    ProviderScope(
      overrides: appOverrides(
        balance: balance,
        saveRepository: repository,
        savedState: saved,
        city: city,
        cityMap: cityMap,
        clientNames: clientNames,
      ),
      child: const HafriyatApp(),
    ),
  );
}
