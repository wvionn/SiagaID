import 'package:siagaid/features/evacuation/domain/entities/evacuation_point.dart';
class EvacuationPointModel extends EvacuationPoint {
  const EvacuationPointModel({
    required super.id,
    required super.name,
    required super.address,
    required super.latitude,
    required super.longitude,
    required super.capacity,
    required super.facilityType,
    super.distanceMeters,
  });

  factory EvacuationPointModel.fromJson(Map<String, dynamic> json) {
    return EvacuationPointModel(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      capacity: json['capacity'] as int,
      facilityType: json['facility_type'] as String,
      distanceMeters: json['distance_meters'] != null
          ? (json['distance_meters'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'capacity': capacity,
        'facility_type': facilityType,
        'distance_meters': distanceMeters,
      };

  EvacuationPoint toEntity() {
    return EvacuationPoint(
      id: id,
      name: name,
      address: address,
      latitude: latitude,
      longitude: longitude,
      capacity: capacity,
      facilityType: facilityType,
      distanceMeters: distanceMeters,
    );
  }
}
