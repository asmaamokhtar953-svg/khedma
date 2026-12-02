import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/network/worker_api_service.dart';

import 'worker_dashboard_state.dart';

class WorkerDashboardCubit extends Cubit<WorkerDashboardState> {
  WorkerDashboardCubit() : super(WorkerDashboardInitial());

  final WorkerApiService workerApiService = WorkerApiService();

  Timer? _refreshTimer;
  String? _workerId;

  bool _isFetching = false;
  bool _isUpdating = false;

  Future<void> getWorkerDataByUserId(String userId) async {
    try {
      emit(WorkerDashboardLoading());

      final workers = await workerApiService.getWorkers();

      final userWorkers = workers
          .where((worker) => worker.userId == userId)
          .toList();

      if (userWorkers.isEmpty) {
        emit(WorkerDashboardError('Worker profile not found.'));
        return;
      }

      final worker = userWorkers.firstWhere(
        (worker) => worker.status == WorkerStatus.approved,
        orElse: () => userWorkers.first,
      );

      await getWorkerData(worker.id);
    } catch (e) {
      emit(WorkerDashboardError(_friendlyError(e)));
    }
  }

  Future<void> getWorkerData(String id) async {
    _workerId = id;
    _refreshTimer?.cancel();

    await _fetchWorkerData(id, showLoading: true);

    _refreshTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _fetchWorkerData(id, showLoading: false);
    });
  }

  void retry() {
    final id = _workerId;

    if (id != null) {
      getWorkerData(id);
    }
  }

  Future<void> _fetchWorkerData(String id, {required bool showLoading}) async {
    if (_isFetching || _isUpdating) return;

    _isFetching = true;

    if (showLoading) {
      emit(WorkerDashboardLoading());
    }

    try {
      final worker = await workerApiService.getWorkerById(id);
      emit(WorkerDashboardSuccess(worker));
    } catch (e) {
      if (showLoading || state is! WorkerDashboardSuccess) {
        emit(WorkerDashboardError(_friendlyError(e)));
      }
    } finally {
      _isFetching = false;
    }
  }

  Future<bool> updateWorkerProfile(
    String id,
    Map<String, dynamic> changes,
  ) async {
    if (_isUpdating || _isFetching) return false;

    _isUpdating = true;

    try {
      final updatedWorker = await workerApiService.updateWorker(id, changes);

      emit(WorkerDashboardSuccess(updatedWorker));
      return true;
    } catch (_) {
      return false;
    } finally {
      _isUpdating = false;
    }
  }

  String _friendlyError(Object e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionError:
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'No internet connection. Please check your connection and try again.';
        default:
          break;
      }
    }

    return 'Something went wrong. Please try again.';
  }

  @override
  Future<void> close() {
    _refreshTimer?.cancel();
    return super.close();
  }
}
