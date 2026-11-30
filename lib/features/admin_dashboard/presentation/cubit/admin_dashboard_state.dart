import 'package:equatable/equatable.dart';
import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/models/worker_model.dart';

class AdminDashboardState extends Equatable {
  final bool isLoading;
  final bool isUpdating;
  final String? errorMessage;
  final List<WorkerModel> workers;

  const AdminDashboardState({
    this.isLoading = false,
    this.isUpdating = false,
    this.errorMessage,
    this.workers = const [],
  });

  int get totalWorkers => workers.length;
  int get approvedWorkers =>
      workers.where((w) => w.status == WorkerStatus.approved).length;
  int get pendingWorkers =>
      workers.where((w) => w.status == WorkerStatus.pending).length;

  List<WorkerModel> get pendingRequests =>
      workers.where((w) => w.status == WorkerStatus.pending).toList();
  List<WorkerModel> get approvedRequests =>
      workers.where((w) => w.status == WorkerStatus.approved).toList();
  List<WorkerModel> get rejectedRequests =>
      workers.where((w) => w.status == WorkerStatus.rejected).toList();

  AdminDashboardState copyWith({
    bool? isLoading,
    bool? isUpdating,
    String? errorMessage,
    List<WorkerModel>? workers,
    bool clearError = false,
  }) {
    return AdminDashboardState(
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      workers: workers ?? this.workers,
    );
  }

  @override
  List<Object?> get props => [isLoading, isUpdating, errorMessage, workers];
}