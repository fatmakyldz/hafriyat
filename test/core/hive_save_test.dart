// Ajan 1 — Hive kaydı: yaz/oku, bozuk ve eski kayıt null.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hafriyat_patronu/core/core.dart';
import 'package:hafriyat_patronu/core/save/hive_save_repository.dart';
import 'package:hive_ce/hive_ce.dart';

import 'helpers.dart';

void main() {
  late Directory dir;
  late HiveSaveRepository repo;
  late Box<String> box;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hafriyat_hive');
    Hive.init(dir.path);
    box = await HiveSaveRepository.openBox();
    repo = HiveSaveRepository.forBox(box);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('kaydet → yükle aynı durum', () async {
    final s = freshState(loadBalance());
    await repo.save(s.copyWith(company: s.company.copyWith(cash: 777)));
    final back = await repo.load();
    expect(back!.company.cash, 777);
    expect(back.toJson(), isNot(isEmpty));
    expect(back.vehicles.length, s.vehicles.length);
  });

  test('kayıt yoksa null; clear sonrası null', () async {
    expect(await repo.load(), isNull);
    await repo.save(freshState(loadBalance()));
    await repo.clear();
    expect(await repo.load(), isNull);
  });

  test('bozuk kayıt null döner, çökmez', () async {
    await box.put(HiveSaveRepository.stateKey, '{bozuk json');
    expect(await repo.load(), isNull);
    await box.put(HiveSaveRepository.stateKey, '{"schemaVersion": 1}');
    expect(await repo.load(), isNull);
  });

  test('farklı schemaVersion null', () async {
    final json = freshState(loadBalance()).toJson()
      ..['schemaVersion'] = GameState.currentSchemaVersion + 1;
    await box.put(HiveSaveRepository.stateKey, jsonEncodeForTest(json));
    expect(await repo.load(), isNull);
  });
}

String jsonEncodeForTest(Object o) => const JsonEncoder().convert(o);
