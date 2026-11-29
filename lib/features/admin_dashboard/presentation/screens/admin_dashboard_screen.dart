
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/network/worker_api_service.dart';
import 'package:khedma/core/routes/app_routes.dart';
import 'package:khedma/core/theme/app_colors.dart';
import 'package:khedma/features/admin_dashboard/presentation/cubit/admin_dashboard_cubit.dart';
import 'package:khedma/features/admin_dashboard/presentation/cubit/admin_dashboard_state.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminDashboardCubit(
        workerApiService: WorkerApiService(),
      )..loadWorkers(),
      child: const _AdminDashboardView(),
    );
  }
}

class _AdminDashboardView extends StatefulWidget {
  const _AdminDashboardView();

  @override
  State<_AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<_AdminDashboardView> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
        builder: (context, state) {
          if (state.isLoading && state.workers.isEmpty) {
            return const Column(
              children: [
                _TopBlueHeader(
                  onRefresh: null,
                  onLogout: null,
                ),
                Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          }

          if (state.errorMessage != null && state.workers.isEmpty) {
            return Column(
              children: [
                _TopBlueHeader(
                  onRefresh: () =>
                      context.read<AdminDashboardCubit>().loadWorkers(),
                  onLogout: () => _logout(context),
                ),
                Expanded(
                  child: _ErrorView(
                    message: state.errorMessage!,
                    onRetry: () =>
                        context.read<AdminDashboardCubit>().loadWorkers(),
                  ),
                ),
              ],
            );
          }

          final List<WorkerModel> currentList;

          switch (_selectedTabIndex) {
            case 1:
              currentList = state.approvedRequests;
              break;
            case 2:
              currentList = state.rejectedRequests;
              break;
            case 0:
            default:
              currentList = state.pendingRequests;
              break;
          }

          return Stack(
            children: [
              RefreshIndicator(
                onRefresh: () =>
                    context.read<AdminDashboardCubit>().loadWorkers(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    _TopBlueHeader(
                      onRefresh: () =>
                          context.read<AdminDashboardCubit>().loadWorkers(),
                      onLogout: () => _logout(context),
                    ),
                    Transform.translate(
                      offset: const Offset(0, -18),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (state.errorMessage != null) ...[
                              _InlineErrorBanner(
                                message: state.errorMessage!,
                                onRetry: () => context
                                    .read<AdminDashboardCubit>()
                                    .loadWorkers(),
                              ),
                              const SizedBox(height: 12),
                            ],
                            _StatsRow(state: state),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Worker applications',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${state.pendingWorkers} pending',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _SegmentedTabs(
                              selectedIndex: _selectedTabIndex,
                              onChanged: (index) {
                                setState(() => _selectedTabIndex = index);
                              },
                            ),
                            const SizedBox(height: 14),
                            if (currentList.isEmpty)
                              const _EmptyApplicationsCard()
                            else
                              ...currentList.map(
                                (worker) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _WorkerApplicationCard(
                                    worker: worker,
                                    showActions: _selectedTabIndex == 0,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isUpdating)
                Container(
                  color: AppColors.black.withValues(alpha: 0.15),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _logout(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }
}

class _TopBlueHeader extends StatelessWidget {
  final VoidCallback? onRefresh;
  final VoidCallback? onLogout;

  const _TopBlueHeader({
    required this.onRefresh,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 10, 32),
          child: Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: AppColors.white,
                size: 22,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Admin dashboard',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onRefresh != null)
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: onRefresh,
                  icon: const Icon(Icons.refresh, color: AppColors.white),
                ),
              if (onLogout != null)
                IconButton(
                  tooltip: 'Logout',
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout, color: AppColors.white),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final AdminDashboardState state;

  const _StatsRow({required this.state});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatBox(
            icon: Icons.people_outline,
            count: state.totalWorkers,
            label: 'Workers',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            icon: Icons.check_circle_outline,
            count: state.approvedWorkers,
            label: 'Approved',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            icon: Icons.schedule,
            count: state.pendingWorkers,
            label: 'Pending',
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;

  const _StatBox({
    required this.icon,
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 18,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _SegmentedTabs({
    required this.selectedIndex,
    required this.onChanged,
  });

  static const _tabs = ['Pending', 'Approved', 'Rejected'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_tabs.length, (index) {
        final isSelected = selectedIndex == index;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < _tabs.length - 1 ? 8 : 0,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryColor
                      : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryColor
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  _tabs[index],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.white
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _WorkerApplicationCard extends StatelessWidget {
  final WorkerModel worker;
  final bool showActions;

  const _WorkerApplicationCard({
    required this.worker,
    required this.showActions,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (worker.experience > 0)
        '${worker.experience} years experience',
      if (worker.area.isNotEmpty) worker.area,
    ];

    final subtitleText = subtitleParts.isEmpty
        ? 'Details available'
        : subtitleParts.join(' • ');

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _showDetailsDialog(context, worker),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _SquareWorkerAvatar(avatar: worker.avatar),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        worker.name.isEmpty
                            ? 'Unnamed Worker'
                            : worker.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        worker.profession.isEmpty
                            ? worker.specialty
                            : worker.profession,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'View details',
                  onPressed: () => _showDetailsDialog(context, worker),
                  icon: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            if (showActions) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => _confirmStatus(
                        context,
                        worker,
                        WorkerStatus.approved,
                      ),
                      icon: const Icon(Icons.check, size: 17),
                      label: const Text(
                        'Approve',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.cardBackground,
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => _confirmStatus(
                        context,
                        worker,
                        WorkerStatus.rejected,
                      ),
                      icon: const Icon(Icons.close, size: 17),
                      label: const Text(
                        'Reject',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmStatus(
    BuildContext context,
    WorkerModel worker,
    WorkerStatus newStatus,
  ) async {
    final accepting = newStatus == WorkerStatus.approved;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          accepting ? 'Approve application?' : 'Reject application?',
        ),
        content: Text(
          'Are you sure you want to ${accepting ? 'approve' : 'reject'} ${worker.name}\'s application?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  accepting ? AppColors.primaryColor : AppColors.error,
              foregroundColor: AppColors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final cubit = context.read<AdminDashboardCubit>();

    await cubit.updateRequestStatus(worker, newStatus);

    if (!context.mounted) return;

    final errorMessage = cubit.state.errorMessage;
    final isSuccess = errorMessage == null;

    final message = isSuccess
        ? '${worker.name} has been ${accepting ? 'approved' : 'rejected'}.'
        : errorMessage;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isSuccess ? AppColors.success : AppColors.error,
        ),
      );
  }

  void _showDetailsDialog(BuildContext context, WorkerModel worker) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          worker.name.isEmpty ? 'Worker Details' : worker.name,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailRow(label: 'Profession', value: worker.profession),
              _DetailRow(label: 'Specialty', value: worker.specialty),
              _DetailRow(
                label: 'Experience',
                value: '${worker.experience} years',
              ),
              _DetailRow(label: 'Area', value: worker.area),
              _DetailRow(label: 'Phone', value: worker.phone),
              _DetailRow(label: 'Price', value: '${worker.price} EGP'),
              _DetailRow(label: 'Rating', value: '${worker.rating}'),
              _DetailRow(
                label: 'Availability',
                value: worker.isAvailable
                    ? 'Available'
                    : 'Not available',
              ),
              _DetailRow(
                label: 'Status',
                value: worker.status.name,
              ),
              if (worker.bio.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Bio',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(worker.bio),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SquareWorkerAvatar extends StatelessWidget {
  final String avatar;

  const _SquareWorkerAvatar({required this.avatar});

  Widget _buildFallback() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.person_outline,
        color: AppColors.primaryColor,
        size: 28,
      ),
    );
  }

  Widget _imageErrorBuilder(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    return _buildFallback();
  }

  @override
  Widget build(BuildContext context) {
    if (avatar.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          avatar,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: _imageErrorBuilder,
        ),
      );
    }

    if (avatar.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          avatar,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: _imageErrorBuilder,
        ),
      );
    }

    return _buildFallback();
  }
}

class _EmptyApplicationsCard extends StatelessWidget {
  const _EmptyApplicationsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 44,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 46,
            color: AppColors.hintText,
          ),
          SizedBox(height: 10),
          Text(
            'No requests found',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineErrorBanner({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.error.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        '$label: ${value.isEmpty ? 'Not provided' : value}',
        style: const TextStyle(color: AppColors.textPrimary),
      ),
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
            const Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
