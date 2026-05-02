import 'package:equatable/equatable.dart';

class Earthquake extends Equatable {
  final String id;
  final double magnitude;
  final double latitude;
  final double longitude;
  final double depth;
  final String location;
  final DateTime timestamp;

  const Earthquake({
    required this.id,
    required this.magnitude,
    required this.latitude,
    required this.longitude,
    required this.depth,
    required this.location,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
    id,
    magnitude,
    latitude,
    longitude,
    depth,
    location,
    timestamp,
  ];

  // Helper method to get magnitude color
  String get magnitudeColor {
    if (magnitude < 3.0) return 'green';
    if (magnitude < 5.0) return 'yellow';
    if (magnitude < 7.0) return 'orange';
    return 'red';
  }

  // Helper method to get magnitude severity
  String get magnitudeSeverity {
    if (magnitude < 3.0) return 'Ringan';
    if (magnitude < 5.0) return 'Sedang';
    if (magnitude < 7.0) return 'Kuat';
    return 'Sangat Kuat';
  }
}
