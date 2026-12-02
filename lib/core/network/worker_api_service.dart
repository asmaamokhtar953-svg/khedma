import 'package:khedma/core/models/worker_model.dart';

import 'api_client.dart';

class WorkerApiService {
  Future<List<WorkerModel>> getWorkers() async {
    final response = await ApiClient.dio.get('/workers');
    final data = response.data;
    if (data is! List) {
      throw const FormatException(
        'Expected the workers response to be a list.',
      );
    }

    return data
        .map((worker) => WorkerModel.fromJson(_asJsonMap(worker)))
        .toList();
  }

  Future<WorkerModel> getWorkerById(String id) async {
    final response = await ApiClient.dio.get('/workers/$id');

    return WorkerModel.fromJson(_asJsonMap(response.data));
  }

  Future<WorkerModel> createWorker(Map<String, dynamic> workerData) async {
    final userId = workerData['userId']?.toString();

    if (userId == null || userId.isEmpty) {
      throw Exception('User ID is required.');
    }

    final workers = await getWorkers();

    final alreadyExists = workers.any((worker) => worker.userId == userId);

    if (alreadyExists) {
      throw Exception('A worker profile already exists for this account.');
    }

    final response = await ApiClient.dio.post('/workers', data: workerData);

    return WorkerModel.fromJson(_asJsonMap(response.data));
  }

  Future<WorkerModel> updateWorker(
    String id,
    Map<String, dynamic> workerData,
  ) async {
    final response = await ApiClient.dio.patch(
      '/workers/$id',
      data: workerData,
    );

    return WorkerModel.fromJson(_asJsonMap(response.data));
  }

  Future<void> deleteWorker(String id) async {
    await ApiClient.dio.delete('/workers/$id');
  }

  Map<String, dynamic> _asJsonMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const FormatException('Expected a worker response object.');
  }
}
