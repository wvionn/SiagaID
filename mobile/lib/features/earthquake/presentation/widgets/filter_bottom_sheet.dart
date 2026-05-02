import 'package:flutter/material.dart';
import 'package:siagaid/shared/theme/app_colors.dart';

class FilterBottomSheet extends StatefulWidget {
  final double? initialMinMagnitude;
  final double? initialMaxMagnitude;
  final Function(double? minMagnitude, double? maxMagnitude) onApply;

  const FilterBottomSheet({
    super.key,
    this.initialMinMagnitude,
    this.initialMaxMagnitude,
    required this.onApply,
  });

  static Future<void> show(
    BuildContext context, {
    double? initialMinMagnitude,
    double? initialMaxMagnitude,
    required Function(double? minMagnitude, double? maxMagnitude) onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FilterBottomSheet(
        initialMinMagnitude: initialMinMagnitude,
        initialMaxMagnitude: initialMaxMagnitude,
        onApply: onApply,
      ),
    );
  }

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late RangeValues _magnitudeRange;
  int _selectedChip = -1;

  final List<Map<String, dynamic>> _presets = [
    {'label': 'Semua', 'min': 0.0, 'max': 10.0},
    {'label': 'Ringan (<3)', 'min': 0.0, 'max': 3.0},
    {'label': 'Sedang (3-5)', 'min': 3.0, 'max': 5.0},
    {'label': 'Kuat (5-7)', 'min': 5.0, 'max': 7.0},
    {'label': 'Dahsyat (>7)', 'min': 7.0, 'max': 10.0},
  ];

  @override
  void initState() {
    super.initState();
    _magnitudeRange = RangeValues(
      widget.initialMinMagnitude ?? 0.0,
      widget.initialMaxMagnitude ?? 10.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            'Filter Gempa',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),

          // Magnitude presets
          Text(
            'Kategori Magnitudo',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(_presets.length, (index) {
              final preset = _presets[index];
              final isSelected = _selectedChip == index;
              return ChoiceChip(
                label: Text(preset['label']),
                selected: isSelected,
                selectedColor: AppColors.primary.withOpacity(0.15),
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                onSelected: (selected) {
                  setState(() {
                    _selectedChip = selected ? index : -1;
                    if (selected) {
                      _magnitudeRange = RangeValues(
                        preset['min'] as double,
                        preset['max'] as double,
                      );
                    }
                  });
                },
              );
            }),
          ),
          const SizedBox(height: 24),

          // Range slider
          Text(
            'Rentang Magnitudo',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'M ${_magnitudeRange.start.toStringAsFixed(1)}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.getMagnitudeColor(_magnitudeRange.start),
                    ),
              ),
              Text(
                'M ${_magnitudeRange.end.toStringAsFixed(1)}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.getMagnitudeColor(_magnitudeRange.end),
                    ),
              ),
            ],
          ),
          RangeSlider(
            values: _magnitudeRange,
            min: 0.0,
            max: 10.0,
            divisions: 100,
            activeColor: AppColors.primary,
            inactiveColor: AppColors.primary.withOpacity(0.15),
            labels: RangeLabels(
              _magnitudeRange.start.toStringAsFixed(1),
              _magnitudeRange.end.toStringAsFixed(1),
            ),
            onChanged: (values) {
              setState(() {
                _magnitudeRange = values;
                _selectedChip = -1;
              });
            },
          ),
          const SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _magnitudeRange = const RangeValues(0.0, 10.0);
                      _selectedChip = 0;
                    });
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    final minMag = _magnitudeRange.start > 0 ? _magnitudeRange.start : null;
                    final maxMag = _magnitudeRange.end < 10 ? _magnitudeRange.end : null;
                    widget.onApply(minMag, maxMag);
                    Navigator.pop(context);
                  },
                  child: const Text('Terapkan Filter'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
