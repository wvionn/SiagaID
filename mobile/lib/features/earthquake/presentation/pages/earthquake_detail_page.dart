import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:siagaid/core/di/injection.dart';
import 'package:siagaid/core/utils/date_formatter.dart';
import 'package:siagaid/features/earthquake/domain/entities/earthquake.dart';
import 'package:siagaid/features/earthquake/presentation/bloc/earthquake_detail/earthquake_detail_bloc.dart';
import 'package:siagaid/features/earthquake/presentation/widgets/magnitude_indicator.dart';
import 'package:siagaid/features/risk/presentation/widgets/risk_card.dart';
import 'package:siagaid/shared/theme/app_colors.dart';
import 'package:siagaid/shared/widgets/loading_indicator.dart';
import 'package:siagaid/shared/widgets/error_widget.dart' as custom;

class EarthquakeDetailPage extends StatelessWidget {
  final String earthquakeId;
  final Earthquake? earthquake;

  const EarthquakeDetailPage({
    super.key,
    required this.earthquakeId,
    this.earthquake,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EarthquakeDetailBloc>()
        ..add(LoadEarthquakeDetailEvent(earthquakeId)),
      child: Scaffold(
        body: BlocBuilder<EarthquakeDetailBloc, EarthquakeDetailState>(
          builder: (context, state) {
            if (state is EarthquakeDetailLoading) {
              return const LoadingIndicator();
            } else if (state is EarthquakeDetailLoaded) {
              return _DetailContent(
                earthquake: state.earthquake,
                riskAssessment: state.riskAssessment,
              );
            } else if (state is EarthquakeDetailError) {
              // If we have a pre-loaded earthquake, show it
              if (earthquake != null) {
                return _DetailContent(earthquake: earthquake!);
              }
              return custom.ErrorWidget(
                message: state.message,
                onRetry: () {
                  context
                      .read<EarthquakeDetailBloc>()
                      .add(LoadEarthquakeDetailEvent(earthquakeId));
                },
              );
            }
            // Show pre-loaded earthquake while loading
            if (earthquake != null) {
              return _DetailContent(earthquake: earthquake!);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  final Earthquake earthquake;
  final dynamic riskAssessment;

  const _DetailContent({
    required this.earthquake,
    this.riskAssessment,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // App Bar with Map
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Mini map
                FlutterMap(
                  options: MapOptions(
                    initialCenter:
                        LatLng(earthquake.latitude, earthquake.longitude),
                    initialZoom: 8.0,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.siagaid.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(
                              earthquake.latitude, earthquake.longitude),
                          width: 40,
                          height: 40,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.getMagnitudeColor(
                                      earthquake.magnitude)
                                  .withOpacity(0.3),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.getMagnitudeColor(
                                    earthquake.magnitude),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.location_on,
                              color: AppColors.getMagnitudeColor(
                                  earthquake.magnitude),
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // Gradient overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.5),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            title: Text(
              'M ${earthquake.magnitude.toStringAsFixed(1)} - ${earthquake.magnitudeSeverity}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
        ),

        // Content
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Magnitude header card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.getMagnitudeColor(earthquake.magnitude)
                            .withOpacity(0.08),
                        AppColors.getMagnitudeColor(earthquake.magnitude)
                            .withOpacity(0.03),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.getMagnitudeColor(earthquake.magnitude)
                          .withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      MagnitudeIndicator(
                        magnitude: earthquake.magnitude,
                        size: 72,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              earthquake.magnitudeSeverity,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.getMagnitudeColor(
                                        earthquake.magnitude),
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Magnitudo ${earthquake.magnitude.toStringAsFixed(1)} SR',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Info details
                _buildInfoSection(context),
                const SizedBox(height: 24),

                // Risk assessment
                if (riskAssessment != null) ...[
                  Text(
                    'Analisis Risiko AI',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  RiskCard(riskAssessment: riskAssessment),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informasi Detail',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        _InfoTile(
          icon: Icons.location_on_outlined,
          label: 'Lokasi',
          value: earthquake.location,
          color: AppColors.primary,
        ),
        const SizedBox(height: 12),
        _InfoTile(
          icon: Icons.access_time_outlined,
          label: 'Waktu',
          value: DateFormatter.formatFull(earthquake.timestamp),
          color: AppColors.info,
        ),
        const SizedBox(height: 12),
        _InfoTile(
          icon: Icons.arrow_downward_outlined,
          label: 'Kedalaman',
          value: '${earthquake.depth.toStringAsFixed(1)} km',
          color: AppColors.warning,
        ),
        const SizedBox(height: 12),
        _InfoTile(
          icon: Icons.my_location_outlined,
          label: 'Koordinat',
          value:
              '${earthquake.latitude.toStringAsFixed(4)}, ${earthquake.longitude.toStringAsFixed(4)}',
          color: AppColors.success,
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
