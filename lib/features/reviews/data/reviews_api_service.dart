import 'package:khedma/core/network/api_client.dart';

class ReviewsApiService {
  Future<Map<String, dynamic>> getWorkerReviews(
    String workerId,
  ) async {
    final response = await ApiClient.dio.get(
      '/workers/$workerId',
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<void> updateWorkerReviews({
    required String workerId,
    required List<Map<String, dynamic>> reviews,
    required double rating,
  }) async {
    await ApiClient.dio.patch(
      '/workers/$workerId',
      data: {
        'reviews': reviews,
        'rating': rating,
      },
    );
  }
}