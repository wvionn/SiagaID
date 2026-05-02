import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';

class EarthquakeModel extends Earthquake {
  const EarthquakeModel({
    required super.id,
    required super.magnitude,
    required super.latitude,
    required super.longitude,
    required super.depth,
    required super.location,
    required super.timestamp,
  });

  factory EarthquakeModel.fromJson(Map<String, dynamic> json) {
    return EarthquakeModel(
      id: json['id'] as String,
      magnitude: (json['magnitude'] as num).toDouble(),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      depth: (json['depth'] as num).toDouble(),
      location: json['location'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'magnitude': magnitude,
        'latitude': latitude,
        'longitude': longitude,
        'depth': depth,
        'location': location,
        'timestamp': timestamp.toIso8601String(),
      };

  factory EarthquakeModel.fromEntity(Earthquake earthquake) {
    return EarthquakeModel(
      id: earthquake.id,
      magnitude: earthquake.magnitude,
      latitude: earthquake.latitude,
      longitude: earthquake.longitude,
      depth: earthquake.depth,
      location: earthquake.location,
      timestamp: earthquake.timestamp,
    );
  }

  Earthquake toEntity() {
    return Earthquake(
      id: id,
      magnitude: magnitude,
      latitude: latitude,
      longitude: longitude,
      depth: depth,
      location: location,
      timestamp: timestamp,
    );
  }
}
