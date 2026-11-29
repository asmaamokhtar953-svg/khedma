import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/network/worker_api_service.dart';
import 'package:khedma/features/favorites/presentation/widgets/favorite_button.dart'; // Faris's widget
import 'package:khedma/features/worker_details/presentation/cubit/worker_details_cubit.dart';
import 'package:khedma/features/worker_details/presentation/cubit/worker_details_state.dart';

/// Open from Home or Search with:
///   Navigator.push(context, MaterialPageRoute(
///     builder: (_) => WorkerDetailsScreen(workerId: worker.id)));
/// Only the ID is passed; data is always fetched fresh from the API.
/// NOTE: FavoritesCubit must be provided ABOVE this route (e.g. in app.dart, around MaterialApp).
class WorkerDetailsScreen extends StatelessWidget {
  final String workerId;
  const WorkerDetailsScreen({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // WorkerApiService has no dependencies (uses ApiClient.dio internally).
      create: (_) => WorkerDetailsCubit(WorkerApiService())..load(workerId),
      child: _WorkerDetailsView(workerId: workerId),
    );
  }
}

class _WorkerDetailsView extends StatelessWidget {
  final String workerId;
  const _WorkerDetailsView({required this.workerId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkerDetailsCubit, WorkerDetailsState>(
      builder: (context, state) {
        final loaded = state is WorkerDetailsLoaded ? state.worker : null;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Professional profile'),
            centerTitle: false,
            actions: [if (loaded != null) FavoriteButton(worker: loaded)],
          ),
          body: switch (state) {
            WorkerDetailsLoading() =>
              const Center(child: CircularProgressIndicator()),
            WorkerDetailsEmpty() => _Message(
                icon: Icons.person_off_outlined,
                text: 'This worker is no longer available.',
              ),
            WorkerDetailsError(:final message) => _Message(
                icon: Icons.error_outline,
                text: message,
                onRetry: () => context.read<WorkerDetailsCubit>().load(workerId),
              ),
            WorkerDetailsLoaded(:final worker) => RefreshIndicator(
                onRefresh: () => context.read<WorkerDetailsCubit>().load(workerId),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    WorkerHeaderCard(worker: worker),
                    const SizedBox(height: 16),
                    ReviewsSection(
                      workerId: worker.id,
                      averageRating: worker.rating,
                      totalReviews: worker.reviews.length,
                      // Omar Nouh: pass your reviews widget via `content:`
                    ),
                  ],
                ),
              ),
          },
          bottomNavigationBar: loaded == null
              ? null
              : ContactBar(workerName: loaded.name, phone: loaded.phone),
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onRetry;
  const _Message({required this.icon, required this.text, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 48),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ]),
      ),
    );
  }
}

// ---------------- Widgets (kept in this file on purpose) ----------------

class WorkerHeaderCard extends StatelessWidget {
  final WorkerModel worker;
  const WorkerHeaderCard({super.key, required this.worker});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final available = worker.isAvailable;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: worker.avatar.isEmpty
                    ? Container(
                        width: 72,
                        height: 72,
                        color: theme.colorScheme.primary.withValues(alpha: .1),
                        child: Icon(Icons.person,
                            color: theme.colorScheme.primary),
                      )
                    : Image.network(
                  worker.avatar,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 72,
                    height: 72,
                    color: theme.colorScheme.primary.withValues(alpha: .1),
                    child: Icon(Icons.person, color: theme.colorScheme.primary),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(worker.name,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(worker.profession,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: theme.colorScheme.primary)),
                    if (worker.specialty.trim().isNotEmpty)
                      Text(worker.specialty,
                          style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 14),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(worker.area,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall),
                      ),
                    ]),
                  ],
                ),
              ),
              _AvailabilityChip(available: available),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat(
                  value: worker.reviews.isEmpty
                      ? 'No ratings'
                      : '${worker.rating.toStringAsFixed(1)} / 5',
                  label: '${worker.reviews.length} reviews'),
              _Stat(
                  value: '${worker.experience} years',
                  label: 'Experience'),
              _Stat(value: 'EGP ${worker.price}', label: 'Starting from'),
            ],
          ),
          if (worker.bio.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('About',
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(worker.bio, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(children: [
        Text(value,
            style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.bodySmall),
      ]),
    );
  }
}

class _AvailabilityChip extends StatelessWidget {
  final bool available;
  const _AvailabilityChip({required this.available});

  @override
  Widget build(BuildContext context) {
    final color = available ? Colors.green : Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(available ? 'Available' : 'Unavailable',
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class ContactBar extends StatelessWidget {
  final String workerName;
  final String phone;
  const ContactBar({super.key, required this.workerName, required this.phone});

  Future<void> _run(BuildContext context, Future<bool> Function(String) action,
      String errorMsg) async {
    final ok = await action(phone);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(errorMsg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstName = workerName.split(' ').first;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.call_outlined, size: 18),
                label: Text('Call $firstName'),
                onPressed: () => _run(context, ContactLauncher.call,
                    'Could not open the phone dialer.'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                label: const Text('WhatsApp'),
                onPressed: () => _run(
                    context,
                    ContactLauncher.whatsApp,
                    'Could not open WhatsApp. Please make sure it is installed.'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ContactLauncher {
  /// Converts Egyptian numbers (010..., +2010..., 2010...) to digits with country code.
  static String _normalize(String raw) {
    var d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('00')) d = d.substring(2);
    if (d.startsWith('0')) d = '20${d.substring(1)}';
    return d;
  }

  /// Returns false if the dialer could not be opened.
  static Future<bool> call(String phone) async {
    if (phone.trim().isEmpty) return false;
    final uri = Uri(scheme: 'tel', path: '+${_normalize(phone)}');
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }

  /// Returns false if WhatsApp (or a browser fallback) could not be opened.
  static Future<bool> whatsApp(String phone) async {
    if (phone.trim().isEmpty) return false;
    final uri = Uri.parse('https://wa.me/${_normalize(phone)}');
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

/// Dedicated slot for Omar Nouh's Reviews feature.
///
/// Worker Details only provides the placement and the worker data
/// (id, average rating, total count). Omar replaces [content] with his
/// reviews list + Add Review button. No reviews logic lives here.
class ReviewsSection extends StatelessWidget {
  final String workerId;
  final double averageRating;
  final int totalReviews;

  /// Omar plugs his widget in here, e.g.
  /// content: WorkerReviewsList(workerId: workerId)
  final Widget? content;

  const ReviewsSection({
    super.key,
    required this.workerId,
    required this.averageRating,
    required this.totalReviews,
    this.content,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reviews ($totalReviews)',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          content ??
              Text(
                totalReviews == 0
                    ? 'No reviews yet.'
                    : 'Reviews will appear here.',
                style: theme.textTheme.bodySmall,
              ),
        ],
      ),
    );
  }
}