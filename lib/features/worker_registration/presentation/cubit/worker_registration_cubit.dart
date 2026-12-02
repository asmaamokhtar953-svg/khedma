import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/features/worker_registration/presentation/cubit/worker_registration_state.dart';
import 'package:khedma/core/network/worker_api_service.dart';

class WorkerRegistrationCubit extends Cubit<WorkerRegistrationState> {
  WorkerRegistrationCubit() : super(WorkerRegistrationInitial());

  final WorkerApiService workerApiService = WorkerApiService();

  Future<void> registerWorker({
    required Map<String, dynamic> workerData,
  }) async {
    if (state is WorkerRegistrationLoading) return;

    try {
      emit(WorkerRegistrationLoading());

      final workers = await workerApiService.getWorkers();

      final userId = workerData['userId'].toString();

      final workerExists = workers.any((worker) => worker.userId == userId);

      if (workerExists) {
        emit(
          WorkerRegistrationError(
            'A worker profile already exists for this account.',
          ),
        );
        return;
      }

      await workerApiService.createWorker(workerData);

      emit(WorkerRegistrationSuccess());
    } catch (e) {
      emit(WorkerRegistrationError(e.toString()));
    }
  }
}
