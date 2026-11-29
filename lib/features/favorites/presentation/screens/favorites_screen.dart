import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/network/worker_api_service.dart';
import 'package:khedma/core/theme/app_colors.dart';
import 'package:khedma/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:khedma/features/auth/presentation/cubit/auth_state.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<WorkerModel>> _workersFuture;

  @override
  void initState() {
    super.initState();
    _loadWorkers();
  }

  void _loadWorkers() {
    _workersFuture = WorkerApiService().getWorkers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          if (authState is! AuthAuthenticated) {
            return const Center(child: Text('Sign in to view your favorites.'));
          }

          return FutureBuilder<List<WorkerModel>>(
            future: _workersFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Unable to load favorites. Please try again.'),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => setState(_loadWorkers),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              final favorites = authState.user.favorites.toSet();
              final workers = (snapshot.data ?? const <WorkerModel>[])
                  .where((worker) => favorites.contains(worker.id))
                  .toList();

              if (workers.isEmpty) {
                return const Center(
                  child: Text('You have no favorite workers yet.'),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: workers.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) =>
                    _FavoriteWorkerTile(worker: workers[index]),
              );
            },
          );
        },
      ),
    );
  }
}

class _FavoriteWorkerTile extends StatelessWidget {
  final WorkerModel worker;

  const _FavoriteWorkerTile({required this.worker});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: worker.avatar.isEmpty
                ? _portraitFallback()
                : Image.network(
                    worker.avatar,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _portraitFallback(),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  worker.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${worker.profession} · ${worker.area}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove from favorites',
            onPressed: () async {
              final removed = await context.read<AuthCubit>().toggleFavorite(
                worker.id,
              );
              if (!context.mounted || removed) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Could not update favorites. Please try again.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.favorite, color: AppColors.error),
          ),
        ],
      ),
    );
  }

  Widget _portraitFallback() {
    return Container(
      width: 56,
      height: 56,
      color: AppColors.primaryLight,
      child: const Icon(Icons.person, color: AppColors.primaryColor),
    );
  }
}
