import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';
import 'package:siagaid/features/evacuation/domain/entities/evacuation_point.dart';
import 'package:siagaid/features/map/presentation/widgets/earthquake_marker.dart';
import 'package:siagaid/features/map/presentation/widgets/user_location_marker.dart';
import 'package:siagaid/features/evacuation/presentation/widgets/evacuation_marker.dart';

class OsmMapWidget extends StatelessWidget {
  final LatLng center;
  final double zoom;
  final LatLng? userLocation;
  final List<Earthquake> earthquakes;
  final List<EvacuationPoint> evacuationPoints;
  final MapController? mapController;
  final Function(Earthquake)? onEarthquakeTap;

  const OsmMapWidget({
    super.key,
    required this.center,
    this.zoom = 5.0,
    this.userLocation,
    this.earthquakes = const [],
    this.evacuationPoints = const [],
    this.mapController,
    this.onEarthquakeTap,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        minZoom: 3,
        maxZoom: 18,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.siagaid.app',
        ),
        MarkerLayer(
          markers: [
            // User location
            if (userLocation != null)
              Marker(
                point: userLocation!,
                width: 40,
                height: 40,
                child: const UserLocationMarkerWidget(),
              ),
            // Earthquake markers
            ...earthquakes.map(
              (eq) => Marker(
                point: LatLng(eq.latitude, eq.longitude),
                width: 60,
                height: 60,
                child: EarthquakeMarkerWidget(
                  earthquake: eq,
                  onTap: onEarthquakeTap != null ? () => onEarthquakeTap!(eq) : null,
                ),
              ),
            ),
            // Evacuation point markers
            ...evacuationPoints.map(
              (point) => Marker(
                point: LatLng(point.latitude, point.longitude),
                width: 100,
                height: 50,
                child: EvacuationMarkerWidget(point: point),
              ),
            ),
          ],
        ),
        // Attribution
        const RichAttributionWidget(
          attributions: [TextSourceAttribution('© OpenStreetMap contributors')],
        ),
      ],
    );
  }
}
