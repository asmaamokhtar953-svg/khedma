
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/theme/app_colors.dart';
import '../cubit/filters_cubit.dart';
import '../cubit/filters_state.dart';

class FiltersBottomSheet extends StatelessWidget {
  final FiltersCubit cubit;
  final List<String> areas;
  final ValueChanged<FiltersState> onApply;

  const FiltersBottomSheet({
    super.key,
    required this.cubit,
    required this.areas,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: BlocBuilder<FiltersCubit, FiltersState>(
        builder: (context, state) {
          return Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            decoration: const BoxDecoration(
              color: AppColors.backgroundColor,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filters',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: cubit.reset,
                          child: const Text(
                            'Reset',
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    const Text(
                      'Location',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      value: state.selectedArea,
                      isExpanded: true,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.textSecondary,
                        ),
                        hintText: 'Choose location',
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.border,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.border,
                          ),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('All areas'),
                        ),
                        ...areas.map(
                              (area) => DropdownMenuItem<String>(
                            value: area,
                            child: Text(area),
                          ),
                        ),
                      ],
                      onChanged: cubit.updateArea,
                    ),

                    const SizedBox(height: 30),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Price range',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Per visit',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: _PriceBox(
                            label: 'Minimum',
                            value: state.minPrice.round(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _PriceBox(
                            label: 'Maximum',
                            value: state.maxPrice.round(),
                          ),
                        ),
                      ],
                    ),

                    RangeSlider(
                      values: RangeValues(
                        state.minPrice.clamp(0.0, 5000.0).toDouble(),
                        state.maxPrice.clamp(0.0, 5000.0).toDouble(),
                      ),
                      min: 0,
                      max: 5000,
                      divisions: 100,
                      activeColor: AppColors.primaryColor,
                      inactiveColor: AppColors.border,
                      onChanged: (range) {
                        cubit.updatePriceRange(
                          range.start,
                          range.end,
                        );
                      },
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'Rating',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 14),

                    Row(
                      children: [
                        _RatingOption(
                          label: '☆ All',
                          selected: state.minRating == 0,
                          onTap: () => cubit.updateRating(0),
                        ),
                        const SizedBox(width: 8),
                        _RatingOption(
                          label: '☆ 4.0+',
                          selected: state.minRating == 4,
                          onTap: () => cubit.updateRating(4),
                        ),
                        const SizedBox(width: 8),
                        _RatingOption(
                          label: '☆ 4.5+',
                          selected: state.minRating == 4.5,
                          onTap: () => cubit.updateRating(4.5),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          onApply(state);
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.search),
                        label: const Text(
                          'Apply filters',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  final String label;
  final int value;

  const _PriceBox({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'EGP $value',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RatingOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 13),
          backgroundColor: selected
              ? AppColors.primaryLight
              : AppColors.white,
          foregroundColor: selected
              ? AppColors.primaryColor
              : AppColors.textSecondary,
          side: BorderSide(
            color: selected
                ? AppColors.primaryColor
                : AppColors.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }
}
