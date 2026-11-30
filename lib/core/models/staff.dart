// Ajan 0 — dondurulmuş sözleşme.
import 'enums.dart';

/// Şoför ya da operatör. Yıldız (1..3) hızı ve maaşı belirler (balance.json → staff).
class Staff {
  const Staff({
    required this.id,
    required this.role,
    required this.stars,
    this.vehicleId,
  });

  final String id;
  final StaffRole role;
  final int stars;

  /// Başında durduğu araç. null ise boşta.
  final String? vehicleId;

  Staff copyWith({String? Function()? vehicleId}) => Staff(
    id: id,
    role: role,
    stars: stars,
    vehicleId: vehicleId != null ? vehicleId() : this.vehicleId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role.name,
    'stars': stars,
    'vehicleId': vehicleId,
  };

  factory Staff.fromJson(Map<String, dynamic> j) => Staff(
    id: j['id'] as String,
    role: StaffRole.values.byName(j['role'] as String),
    stars: j['stars'] as int,
    vehicleId: j['vehicleId'] as String?,
  );
}
