import 'package:equatable/equatable.dart';

import 'package:khedma/core/models/worker_model.dart';

enum SearchStatus { initial, loading, loaded, empty, error }

class SearchState extends Equatable {
  final SearchStatus status;

  /// كل العمال اللي جايين من الـ API (قبل أي فلترة/بحث) — بنحتفظ بيهم
  /// عشان نفلتر محليًا من غير ما نعمل Request جديد كل مرة.
  final List<WorkerModel> allWorkers;

  /// النتائج بعد تطبيق نص البحث + الفلاتر.
  final List<WorkerModel> results;

  final String query;
  final String? errorMessage;

  const SearchState({
    this.status = SearchStatus.initial,
    this.allWorkers = const [],
    this.results = const [],
    this.query = '',
    this.errorMessage,
  });

  SearchState copyWith({
    SearchStatus? status,
    List<WorkerModel>? allWorkers,
    List<WorkerModel>? results,
    String? query,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return SearchState(
      status: status ?? this.status,
      allWorkers: allWorkers ?? this.allWorkers,
      results: results ?? this.results,
      query: query ?? this.query,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, allWorkers, results, query, errorMessage];
}
