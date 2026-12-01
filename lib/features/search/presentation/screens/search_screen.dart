
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/theme/app_colors.dart';

import 'package:khedma/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:khedma/features/favorites/presentation/cubit/favorites_state.dart';

import 'package:khedma/features/filters/presentation/cubit/filters_cubit.dart';
import 'package:khedma/features/filters/presentation/cubit/filters_state.dart';
import 'package:khedma/features/filters/presentation/screens/filters_bottom_sheet.dart';

import 'package:khedma/features/search/presentation/cubit/search_cubit.dart';
import 'package:khedma/features/search/presentation/cubit/search_state.dart';

import 'package:khedma/features/worker_details/presentation/screens/worker_details_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => SearchCubit()..loadWorkers(),
        ),
        BlocProvider(
          create: (_) => FiltersCubit(),
        ),
      ],
      child: const _SearchView(),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;

  FiltersState? _appliedFilters;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(
      const Duration(milliseconds: 350),
          () {
        if (!mounted) return;

        context.read<SearchCubit>().search(value);
      },
    );
  }

  void _openFilters() {
    final searchState = context.read<SearchCubit>().state;

    final areas = searchState.allWorkers
        .map((worker) => worker.area.trim())
        .where((area) => area.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    final filtersCubit = context.read<FiltersCubit>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return FiltersBottomSheet(
          cubit: filtersCubit,
          areas: areas,
          onApply: (filters) {
            setState(() {
              _appliedFilters = filters;
            });
          },
        );
      },
    );
  }

  List<WorkerModel> _filterWorkers(List<WorkerModel> workers) {
    final filters = _appliedFilters;

    return workers.where((worker) {
      if (filters == null) {
        return true;
      }

      // Area filter.
      if (filters.selectedArea != null &&
          worker.area.toLowerCase().trim() !=
              filters.selectedArea!.toLowerCase().trim()) {
        return false;
      }

      // Price range filter.
      if (worker.price < filters.minPrice ||
          worker.price > filters.maxPrice) {
        return false;
      }

      // Minimum rating filter.
      if (worker.rating < filters.minRating) {
        return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Expanded(
                    child: _SearchField(
                      controller: _searchController,
                      onChanged: _onQueryChanged,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      tooltip: 'Filters',
                      onPressed: _openFilters,
                      icon: const Icon(
                        Icons.tune,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildResultsSliver(context),
        ],
      ),
    );
  }

  Widget _buildResultsSliver(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, state) {
        switch (state.status) {
          case SearchStatus.initial:
          case SearchStatus.loading:
            return const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(),
              ),
            );

          case SearchStatus.error:
            return SliverFillRemaining(
              hasScrollBody: false,
              child: _ErrorView(
                message: state.errorMessage ?? 'Something went wrong.',
                onRetry: () {
                  context.read<SearchCubit>().loadWorkers();
                },
              ),
            );

          case SearchStatus.empty:
            return const SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyResults(),
            );

          case SearchStatus.loaded:
            final filteredWorkers = _filterWorkers(state.results);

            if (filteredWorkers.isEmpty) {
              return const SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyResults(),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _WorkerCard(
                        worker: filteredWorkers[index],
                      ),
                    );
                  },
                  childCount: filteredWorkers.length,
                ),
              ),
            );
        }
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchField({
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search by name, profession, specialty, or location',
            prefixIcon: const Icon(
              Icons.search,
              color: AppColors.textSecondary,
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
              icon: const Icon(
                Icons.close,
                size: 18,
                color: AppColors.textSecondary,
              ),
              onPressed: () {
                controller.clear();
                onChanged('');
              },
            ),
          ),
        );
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Unable to load workers',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 160,
              child: ElevatedButton(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'No workers match your search or filters',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkerCard extends StatelessWidget {
  final WorkerModel worker;

  const _WorkerCard({
    required this.worker,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkerDetailsScreen(
              workerId: worker.id,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F173A64),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _WorkerPortrait(
                  imageUrl: worker.avatar,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        worker.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${worker.profession} · ${worker.area}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            size: 12,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${worker.rating.toStringAsFixed(1)} (${worker.reviews.length} reviews)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _FavoriteButton(worker: worker),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'From EGP ${worker.price}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  final WorkerModel worker;

  const _FavoriteButton({
    required this.worker,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        final isFavorite = state.favorites.any(
              (item) => item.id == worker.id,
        );

        return IconButton(
          tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
          onPressed: !state.isLoaded ||
              state.isLoading ||
              state.requiresLogin
              ? null
              : () {
            context.read<FavoritesCubit>().toggleFavorite(worker);
          },
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            size: 19,
            color: isFavorite
                ? AppColors.error
                : AppColors.textSecondary,
          ),
        );
      },
    );
  }
}

class _WorkerPortrait extends StatelessWidget {
  final String imageUrl;

  const _WorkerPortrait({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _placeholder();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        imageUrl,
        width: 58,
        height: 58,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _placeholder();
        },
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(
        Icons.person,
        color: AppColors.primaryColor,
      ),
    );
  }
}
