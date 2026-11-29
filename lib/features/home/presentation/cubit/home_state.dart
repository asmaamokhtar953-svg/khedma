import 'package:khedma/core/models/worker_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<WorkerModel> workers;

  HomeLoaded(this.workers);
}

class HomeError extends HomeState {
  final String message;

  HomeError(this.message);
}