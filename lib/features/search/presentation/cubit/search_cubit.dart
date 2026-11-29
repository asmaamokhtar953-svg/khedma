import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/network/worker_api_service.dart';

import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final WorkerApiService _workerApiService;

  SearchCubit({WorkerApiService? workerApiService})
      : _workerApiService = workerApiService ?? WorkerApiService(),
        super(const SearchState());

  Future<void> loadWorkers() async {
    emit(state.copyWith(status: SearchStatus.loading, clearErrorMessage: true));
    try {
      final workers = await _workerApiService.getWorkers();
      emit(state.copyWith(allWorkers: workers));
      _applyQuery();
    } catch (_) {
      emit(
        state.copyWith(
          status: SearchStatus.error,
          errorMessage: 'Something went wrong while loading workers. Please try again.',
        ),
      );
    }
  }

  void search(String query) {
    emit(state.copyWith(query: query));
    if (_isWaitingForData) return;
    _applyQuery();
  }

  bool get _isWaitingForData =>
      state.status == SearchStatus.initial ||
      state.status == SearchStatus.loading ||
      state.status == SearchStatus.error;

  void _applyQuery() {
    final query = state.query.trim().toLowerCase();
    final results = state.allWorkers.where((worker) {
      return query.isEmpty ||
          worker.name.toLowerCase().contains(query) ||
          worker.profession.toLowerCase().contains(query) ||
          worker.area.toLowerCase().contains(query);
    }).toList();

    emit(
      state.copyWith(
        status: results.isEmpty ? SearchStatus.empty : SearchStatus.loaded,
        results: results,
      ),
    );
  }
}
