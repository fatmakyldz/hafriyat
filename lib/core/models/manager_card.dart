// Ajan 0 — dondurulmuş sözleşme.
import 'enums.dart';

/// Yönetici kartı. level 0 = sahip değil, 1..managers.maxLevel = sahip.
class ManagerCard {
  const ManagerCard({required this.type, this.level = 0});

  final ManagerType type;
  final int level;

  bool get owned => level > 0;

  ManagerCard copyWith({int? level}) =>
      ManagerCard(type: type, level: level ?? this.level);

  Map<String, dynamic> toJson() => {'type': type.name, 'level': level};

  factory ManagerCard.fromJson(Map<String, dynamic> j) => ManagerCard(
    type: ManagerType.values.byName(j['type'] as String),
    level: j['level'] as int,
  );
}
