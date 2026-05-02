import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siagaid/features/earthquake/presentation/bloc/earthquake_list/earthquake_list_bloc.dart';
import 'package:siagaid/features/earthquake/presentation/pages/earthquake_detail_page.dart';
import 'package:siagaid/features/earthquake/presentation/widgets/earthquake_card.dart';
import 'package:siagaid/features/earthquake/presentation/widgets/filter_bottom_sheet.dart';
import 'package:siagaid/shared/theme/app_colors.dart';
import 'package:siagaid/shared/widgets/error_widget.dart' as custom;
import 'package:siagaid/shared/widgets/loading_indicator.dart';
import 'package:siagaid/shared/widgets/empty_state.dart';
import 'package:shimmer/shimmer.dart';

class EarthquakeListPage extends StatelessWidget {
  const EarthquakeListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.shield, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('SiagaID'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter',
            onPressed: () {
              FilterBottomSheet.show(
                context,
                onApply: (minMag, maxMag) {
                  // TODO: Apply filter through BLoC event
                },
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<EarthquakeListBloc, EarthquakeListState>(
        builder: (context, state) {
          if (state is EarthquakeListLoading) {
            return _buildShimmerLoading();
          } else if (state is EarthquakeListLoaded) {
            if (state.earthquakes.isEmpty) {
              return const EmptyStateWidget(
                title: 'Tidak ada data gempa',
                subtitle: 'Tarik ke bawah untuk memuat ulang',
                icon: Icons.waves_outlined,
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<EarthquakeListBloc>().add(
                      RefreshEarthquakesEvent(),
                    );
              },
              color: AppColors.primary,
              child: CustomScrollView(
                slivers: [
                  // Stats header
                  SliverToBoxAdapter(
                    child: _buildStatsHeader(context, state),
                  ),
                  // Earthquake list
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final earthquake = state.earthquakes[index];
                          return EarthquakeCard(
                            earthquake: earthquake,
                            onTap: () {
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
                          );
                        },
                        childCount: state.earthquakes.length,
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else if (state is EarthquakeListError) {
            return custom.ErrorWidget(
              message: state.message,
              onRetry: () {
                context
                    .read<EarthquakeListBloc>()
                    .add(LoadEarthquakesEvent());
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStatsHeader(BuildContext context, EarthquakeListLoaded state) {
    final earthquakes = state.earthquakes;
    final maxMag = earthquakes.isNotEmpty
        ? earthquakes
            .map((e) => e.magnitude)
            .reduce((a, b) => a > b ? a : b)
        : 0.0;
    final significantCount =
        earthquakes.where((e) => e.magnitude >= 5.0).length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Gempa Terkini',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatItem(
                value: '${earthquakes.length}',
                label: 'Total',
                icon: Icons.waves,
              ),
              const SizedBox(width: 20),
              _StatItem(
                value: maxMag.toStringAsFixed(1),
                label: 'Max SR',
                icon: Icons.show_chart,
              ),
              const SizedBox(width: 20),
              _StatItem(
                value: '$significantCount',
                label: 'Signifikan',
                icon: Icons.warning_amber,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          );
        },
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
