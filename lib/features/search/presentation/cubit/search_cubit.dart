import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:khedma/core/network/worker_api_service.dart';

import 'search_state.dart';

import 'package:khedma/core/enums/worker_status.dart';

class SearchCubit extends Cubit<SearchState> {
  final WorkerApiService _workerApiService;

  SearchCubit({WorkerApiService? workerApiService})
    : _workerApiService = workerApiService ?? WorkerApiService(),
      super(const SearchState());

  Future<void> loadWorkers() async {
    emit(state.copyWith(status: SearchStatus.loading, clearErrorMessage: true));
    try {
      final workers = await _workerApiService.getWorkers();
      final approvedWorkers = workers
          .where((worker) => worker.status == WorkerStatus.approved)
          .toList();

      emit(state.copyWith(allWorkers: approvedWorkers));
      _applyQuery();
    } on DioException catch (error, stackTrace) {
      developer.log(
        'Worker request failed (${error.type}).',
        name: 'SearchCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: SearchStatus.error,
          errorMessage: _dioErrorMessage(error),
        ),
      );
    } on FormatException catch (error, stackTrace) {
      developer.log(
        'Worker response could not be parsed.',
        name: 'SearchCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: SearchStatus.error,
          errorMessage:
              'Worker data could not be read. Please try again later.',
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Unexpected error while loading workers.',
        name: 'SearchCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: SearchStatus.error,
          errorMessage:
              'Something went wrong while loading workers. Please try again.',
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

  String _dioErrorMessage(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        'Unable to connect. Check your internet connection and try again.',
      DioExceptionType.badResponse =>
        'The server could not load workers. Please try again later.',
      _ => 'Something went wrong while loading workers. Please try again.',
    };
  }

  void _applyQuery() {
    final query = state.query.trim().toLowerCase();
    final results = state.allWorkers.where((worker) {
      return query.isEmpty ||
          worker.name.toLowerCase().contains(query) ||
          worker.profession.toLowerCase().contains(query) ||
          worker.specialty.toLowerCase().contains(query) ||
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
