import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/core/network/worker_api_service.dart';
import 'package:khedma/features/home/presentation/cubit/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  final WorkerApiService workerApiService = WorkerApiService();

  List<WorkerModel> allWorkers = [];

  String? selectedCategory;

  Future<void> getWorkers() async {
    emit(HomeLoading());

    try {
      final workers = await workerApiService.getWorkers();

      allWorkers = workers
          .where((worker) => worker.status == WorkerStatus.approved)
          .toList();

      selectedCategory = null;

      emit(HomeLoaded(List.from(allWorkers)));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }

  void filterByCategory(String category) {
    if (selectedCategory == category) {
      selectedCategory = null;

      emit(HomeLoaded(List.from(allWorkers)));
      return;
    }

    selectedCategory = category;

    final filteredWorkers = allWorkers.where((worker) {
      final profession = worker.profession.trim().toLowerCase();
      final selected = category.trim().toLowerCase();

      return profession == selected ||
          (profession == 'plumb' && selected == 'plumber');
    }).toList();

    emit(HomeLoaded(filteredWorkers));
  }
}