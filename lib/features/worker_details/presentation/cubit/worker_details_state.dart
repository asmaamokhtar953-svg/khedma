import 'package:khedma/core/models/worker_model.dart';

sealed class WorkerDetailsState {
  const WorkerDetailsState();
}

class WorkerDetailsLoading extends WorkerDetailsState {
  const WorkerDetailsLoading();
}

class WorkerDetailsLoaded extends WorkerDetailsState {
  final WorkerModel worker;
  const WorkerDetailsLoaded(this.worker);
}

/// API returned 404 / null / empty body.
class WorkerDetailsEmpty extends WorkerDetailsState {
  const WorkerDetailsEmpty();
}

class WorkerDetailsError extends WorkerDetailsState {
  final String message;
  const WorkerDetailsError(this.message);
}