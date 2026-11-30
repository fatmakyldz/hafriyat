// Ajan 0 — dondurulmuş sözleşme.
import 'enums.dart';

/// Filodaki tek bir araç. [rented] true ise kiralıktır: satın alma bedeli yok,
/// çalıştığı her saniye `rentPerSec` gideri yazılır.
class Vehicle {
  const Vehicle({
    required this.id,
    required this.type,
    this.level = 1,
    this.rented = false,
    this.staffId,
    this.jobId,
    this.leaseRemaining = 0,
  });

  final String id;
  final VehicleType type;

  /// 1..upgrades.maxLevel
  final int level;
  final bool rented;

  /// Başındaki şoför/operatör. null ise araç çalışmaz.
  final String? staffId;

  /// Atandığı iş. null ise boşta.
  final String? jobId;

  /// Leasing'den kalan borç (₺). Hakedişlerden otomatik kesilir. Faiz yok.
  final int leaseRemaining;

  bool get isIdle => jobId == null;
  bool get hasCrew => staffId != null;

  Vehicle copyWith({
    int? level,
    bool? rented,
    String? Function()? staffId,
    String? Function()? jobId,
    int? leaseRemaining,
  }) => Vehicle(
    id: id,
    type: type,
    level: level ?? this.level,
    rented: rented ?? this.rented,
    staffId: staffId != null ? staffId() : this.staffId,
    jobId: jobId != null ? jobId() : this.jobId,
    leaseRemaining: leaseRemaining ?? this.leaseRemaining,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'level': level,
    'rented': rented,
    'staffId': staffId,
    'jobId': jobId,
    'leaseRemaining': leaseRemaining,
  };

  factory Vehicle.fromJson(Map<String, dynamic> j) => Vehicle(
    id: j['id'] as String,
    type: VehicleType.values.byName(j['type'] as String),
    level: j['level'] as int,
    rented: j['rented'] as bool,
    staffId: j['staffId'] as String?,
    jobId: j['jobId'] as String?,
    leaseRemaining: j['leaseRemaining'] as int,
  );
}
