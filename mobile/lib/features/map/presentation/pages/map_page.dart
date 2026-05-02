import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:siagaid/core/di/injection.dart';
import 'package:siagaid/features/earthquake/presentation/bloc/earthquake_list/earthquake_list_bloc.dart';
import 'package:siagaid/features/earthquake/presentation/pages/earthquake_detail_page.dart';
import 'package:siagaid/features/map/presentation/bloc/map_bloc.dart';
import 'package:siagaid/features/map/presentation/widgets/osm_map_widget.dart';
import 'package:siagaid/shared/theme/app_colors.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Gempa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              final mapState = context.read<MapBloc>().state;
              if (mapState.userLocation != null) {
                _mapController.move(mapState.userLocation!, 10.0);
              } else {
                context.read<MapBloc>().add(UpdateUserLocationEvent());
              }
            },
          ),
        ],
      ),
      body: BlocBuilder<MapBloc, MapState>(
        builder: (context, mapState) {
          // Get earthquakes from earthquake list bloc
          final earthquakeState = context.watch<EarthquakeListBloc>().state;
          final earthquakes = earthquakeState is EarthquakeListLoaded
              ? earthquakeState.earthquakes
              : [];

          return Stack(
            children: [
              OsmMapWidget(
                center: mapState.center,
                zoom: mapState.zoom,
                userLocation: mapState.userLocation,
                earthquakes: earthquakes.cast(),
                evacuationPoints: mapState.evacuationPoints,
                mapController: _mapController,
                onEarthquakeTap: (earthquake) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EarthquakeDetailPage(
                        earthquakeId: earthquake.id,
                        earthquake: earthquake,
                      ),
                    ),
                  );
                },
              ),

              // Legend
              Positioned(
                bottom: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color?.withOpacity(0.95) ??
                        Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Legenda',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                      ),
                      const SizedBox(height: 6),
                      _legendItem(AppColors.magnitudeLow, 'M < 3.0'),
                      _legendItem(AppColors.magnitudeMedium, 'M 3.0-5.0'),
                      _legendItem(AppColors.magnitudeHigh, 'M 5.0-7.0'),
                      _legendItem(AppColors.magnitudeCritical, 'M > 7.0'),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
