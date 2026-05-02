import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:siagaid/core/di/injection.dart';
import 'package:siagaid/features/evacuation/domain/entities/evacuation_point.dart';
import 'package:siagaid/features/evacuation/presentation/bloc/evacuation_bloc.dart';
import 'package:siagaid/features/evacuation/presentation/widgets/evacuation_list_item.dart';
import 'package:siagaid/features/evacuation/presentation/widgets/evacuation_marker.dart';
import 'package:siagaid/shared/theme/app_colors.dart';
import 'package:siagaid/shared/widgets/loading_indicator.dart';
import 'package:siagaid/shared/widgets/empty_state.dart';
import 'package:geolocator/geolocator.dart';

class EvacuationMapPage extends StatefulWidget {
  const EvacuationMapPage({super.key});

  @override
  State<EvacuationMapPage> createState() => _EvacuationMapPageState();
}

class _EvacuationMapPageState extends State<EvacuationMapPage> {
  final MapController _mapController = MapController();
  Position? _currentPosition;
  bool _showList = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() => _currentPosition = position);

      if (mounted) {
        context.read<EvacuationBloc>().add(FindNearestPointsEvent(
              latitude: position.latitude,
              longitude: position.longitude,
            ));
      }
    } catch (e) {
      debugPrint('Location error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Titik Evakuasi'),
        actions: [
          IconButton(
            icon: Icon(_showList ? Icons.map : Icons.list),
            onPressed: () => setState(() => _showList = !_showList),
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              if (_currentPosition != null) {
                _mapController.move(
                  LatLng(
                    _currentPosition!.latitude,
                    _currentPosition!.longitude,
                  ),
                  14,
                );
              }
              _getCurrentLocation();
            },
          ),
        ],
      ),
      body: BlocBuilder<EvacuationBloc, EvacuationState>(
        builder: (context, state) {
          if (state is EvacuationLoading) {
            return const LoadingIndicator();
          }

          if (state is EvacuationError) {
            return EmptyStateWidget(
              title: 'Gagal memuat titik evakuasi',
              subtitle: state.message,
              icon: Icons.error_outline,
              onAction: _getCurrentLocation,
              actionLabel: 'Coba Lagi',
            );
          }

          final points = state is EvacuationLoaded ? state.points : <EvacuationPoint>[];

          if (_showList) {
            return _buildListView(points);
          }
          return _buildMapView(points);
        },
      ),
    );
  }

  Widget _buildMapView(List<EvacuationPoint> points) {
    final center = _currentPosition != null
        ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
        : const LatLng(-2.5, 118.0);

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: _currentPosition != null ? 13.0 : 5.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.siagaid.app',
        ),
        MarkerLayer(
          markers: [
            // User location marker
            if (_currentPosition != null)
              Marker(
                point: LatLng(
                  _currentPosition!.latitude,
                  _currentPosition!.longitude,
                ),
                width: 30,
                height: 30,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.3),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.info, width: 2),
                  ),
                  child: const Icon(
                    Icons.my_location,
                    color: AppColors.info,
                    size: 16,
                  ),
                ),
              ),
            // Evacuation point markers
            ...points.map(
              (point) => Marker(
                point: LatLng(point.latitude, point.longitude),
                width: 100,
                height: 50,
                child: EvacuationMarkerWidget(point: point),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildListView(List<EvacuationPoint> points) {
    if (points.isEmpty) {
      return const EmptyStateWidget(
        title: 'Tidak ada titik evakuasi',
        subtitle: 'Tidak ditemukan titik evakuasi di sekitar Anda',
        icon: Icons.location_off,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: points.length,
      itemBuilder: (context, index) {
        return EvacuationListItem(
          point: points[index],
          onTap: () {
            setState(() => _showList = false);
            _mapController.move(
              LatLng(points[index].latitude, points[index].longitude),
              15,
            );
          },
        );
      },
    );
  }
}
