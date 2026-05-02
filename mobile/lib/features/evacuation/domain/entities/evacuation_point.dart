import 'package:equatable/equatable.dart';

class EvacuationPoint extends Equatable {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final int capacity;
  final String facilityType;
  final double? distanceMeters;

  const EvacuationPoint({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.capacity,
    required this.facilityType,
    this.distanceMeters,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    address,
    latitude,
    longitude,
    capacity,
    facilityType,
    distanceMeters,
  ];

  // Helper method to get distance in kilometers
  String get distanceKm {
    if (distanceMeters == null) return '-';
    return '${(distanceMeters! / 1000).toStringAsFixed(2)} km';
  }

  // Helper method to get facility type icon
  String get facilityTypeIcon {
    switch (facilityType.toLowerCase()) {
      case 'open_field':
        return '🏞️';
      case 'building':
        return '🏢';
      case 'school':
        return '🏫';
      case 'hospital':
        return '🏥';
      case 'stadium':
        return '🏟️';
      default:
        return '📍';
    }
  }
}
