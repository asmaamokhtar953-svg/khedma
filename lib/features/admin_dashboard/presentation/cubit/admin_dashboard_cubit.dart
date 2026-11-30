
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/network/worker_api_service.dart';
import 'admin_dashboard_state.dart';

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  final WorkerApiService workerApiService;

  AdminDashboardCubit({required this.workerApiService})
      : super(const AdminDashboardState());

  Future<void> loadWorkers() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final workers = await workerApiService.getWorkers();

      emit(state.copyWith(
        isLoading: false,
        workers: workers,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load workers: $e',
      ));
    }
  }

  Future<bool> updateRequestStatus(
    WorkerModel worker,
    WorkerStatus newStatus,
  ) async {
    emit(state.copyWith(
      isUpdating: true,
      clearError: true,
    ));

    try {
      final updatedData = worker.toJson()
        ..['status'] = newStatus.name;

      await workerApiService.updateWorker(worker.id, updatedData);

      final updatedWorkers = state.workers.map((w) {
        if (w.id == worker.id) {
          return WorkerModel.fromJson(updatedData);
        }
        return w;
      }).toList();

      emit(state.copyWith(
        isUpdating: false,
        workers: updatedWorkers,
      ));

      return true;
    } catch (e) {
      emit(state.copyWith(
        isUpdating: false,
        errorMessage: 'Failed to update request: $e',
      ));

      return false;
    }
  }
}
