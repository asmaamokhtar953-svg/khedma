
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/network/worker_api_service.dart';

import 'package:khedma/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:khedma/features/auth/presentation/cubit/auth_state.dart';

import 'package:khedma/features/favorites/presentation/widgets/favorite_button.dart';

import 'package:khedma/features/reviews/presentation/widgets/reviews_section.dart';

import 'package:khedma/features/worker_details/presentation/cubit/worker_details_cubit.dart';
import 'package:khedma/features/worker_details/presentation/cubit/worker_details_state.dart';

class WorkerDetailsScreen extends StatelessWidget {
  final String workerId;

  const WorkerDetailsScreen({
    super.key,
    required this.workerId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WorkerDetailsCubit(WorkerApiService())..load(workerId),
      child: _WorkerDetailsView(workerId: workerId),
    );
  }
}

class _WorkerDetailsView extends StatelessWidget {
  final String workerId;

  const _WorkerDetailsView({
    required this.workerId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkerDetailsCubit, WorkerDetailsState>(
      builder: (context, state) {
        final loaded =
            state is WorkerDetailsLoaded ? state.worker : null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Professional profile'),
            centerTitle: false,
            actions: [
              if (loaded != null)
                FavoriteButton(worker: loaded),
            ],
          ),
          body: switch (state) {
            WorkerDetailsLoading() =>
              const Center(
                child: CircularProgressIndicator(),
              ),

            WorkerDetailsEmpty() =>
              const _Message(
                icon: Icons.person_off_outlined,
                text: 'This worker is no longer available.',
              ),

            WorkerDetailsError(:final message) =>
              _Message(
                icon: Icons.error_outline,
                text: message,
                onRetry: () {
                  context
                      .read<WorkerDetailsCubit>()
                      .load(workerId);
                },
              ),

            WorkerDetailsLoaded(:final worker) =>
              _buildLoadedContent(context, worker),
          },
          bottomNavigationBar: loaded == null
              ? null
              : ContactBar(
                  workerName: loaded.name,
                  phone: loaded.phone,
                ),
        );
      },
    );
  }

  Widget _buildLoadedContent(
    BuildContext context,
    WorkerModel worker,
  ) {
    return RefreshIndicator(
      onRefresh: () {
        return context
            .read<WorkerDetailsCubit>()
            .load(workerId);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WorkerHeaderCard(worker: worker),

          const SizedBox(height: 16),

          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              final isAuthenticated =
                  authState is AuthAuthenticated;

              return ReviewsSection(
                workerId: worker.id,
                customerId: isAuthenticated
                    ? authState.user.id
                    : null,
                customerName: isAuthenticated
                    ? authState.user.name
                    : null,
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------- Message ----------------

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  const _Message({
    required this.icon,
    required this.text,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------- Worker Header ----------------

class WorkerHeaderCard extends StatelessWidget {
  final WorkerModel worker;

  const WorkerHeaderCard({
    super.key,
    required this.worker,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
                        color: theme.colorScheme.primary
                            .withOpacity(0.1),
                        child: Icon(
                          Icons.person,
                          color: theme.colorScheme.primary,
                        ),
                      )
                    : Image.network(
                        worker.avatar,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (
                          context,
                          error,
                          stackTrace,
                        ) {
                          return Container(
                            width: 72,
                            height: 72,
                            color: theme.colorScheme.primary
                                .withOpacity(0.1),
                            child: Icon(
                              Icons.person,
                              color: theme.colorScheme.primary,
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      worker.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      worker.profession,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),

                    if (worker.specialty.trim().isNotEmpty)
                      Text(
                        worker.specialty,
                        style: theme.textTheme.bodySmall,
                      ),

                    const SizedBox(height: 4),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                        ),

                        const SizedBox(width: 2),

                        Expanded(
                          child: Text(
                            worker.area,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              _Stat(
                value: worker.reviews.isEmpty
                    ? 'No ratings'
                    : '${worker.rating.toStringAsFixed(1)} / 5',
                label: '${worker.reviews.length} reviews',
              ),

              _Stat(
                value: '${worker.experience} years',
                label: 'Experience',
              ),

              _Stat(
                value: 'EGP ${worker.price}',
                label: 'Starting from',
              ),
            ],
          ),

          if (worker.bio.trim().isNotEmpty) ...[
            const SizedBox(height: 16),

            Text(
              'About',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              worker.bio,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------- Stat ----------------

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            label,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// ---------------- Contact Bar ----------------

class ContactBar extends StatelessWidget {
  final String workerName;
  final String phone;

  const ContactBar({
    super.key,
    required this.workerName,
    required this.phone,
  });

  Future<void> _run(
    BuildContext context,
    Future<bool> Function(String) action,
    String errorMsg,
  ) async {
    final ok = await action(phone);

    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(errorMsg),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstName = workerName.trim().isEmpty
        ? 'worker'
        : workerName.trim().split(' ').first;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(
                  Icons.call_outlined,
                  size: 18,
                ),
                label: Text('Call $firstName'),
                onPressed: () {
                  _run(
                    context,
                    ContactLauncher.call,
                    'Could not open the phone dialer.',
                  );
                },
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: FilledButton.tonalIcon(
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  size: 18,
                ),
                label: const Text('WhatsApp'),
                onPressed: () {
                  _run(
                    context,
                    ContactLauncher.whatsApp,
                    'Could not open WhatsApp. Please make sure it is installed.',
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Contact Launcher ----------------

class ContactLauncher {
  static String _normalize(String raw) {
    var digits = raw.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (digits.startsWith('00')) {
      digits = digits.substring(2);
    }

    if (digits.startsWith('0')) {
      digits = '20${digits.substring(1)}';
    }

    return digits;
  }

  static Future<bool> call(String phone) async {
    if (phone.trim().isEmpty) {
      return false;
    }

    final normalizedPhone = _normalize(phone);

    if (normalizedPhone.isEmpty) {
      return false;
    }

    final uri = Uri(
      scheme: 'tel',
      path: '+$normalizedPhone',
    );

    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> whatsApp(String phone) async {
    if (phone.trim().isEmpty) {
      return false;
    }

    final normalizedPhone = _normalize(phone);

    if (normalizedPhone.isEmpty) {
      return false;
    }

    final uri = Uri.parse(
      'https://wa.me/$normalizedPhone',
    );

    try {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
