import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:khedma/core/models/review_model.dart';
import 'package:khedma/core/models/worker_model.dart';
import 'package:khedma/features/reviews/data/reviews_api_service.dart';

import 'reviews_state.dart';

class ReviewsCubit extends Cubit<ReviewsState> {
  final ReviewsApiService _reviewsApiService;

  ReviewsCubit({ReviewsApiService? reviewsApiService})
    : _reviewsApiService = reviewsApiService ?? ReviewsApiService(),
      super(const ReviewsInitial());

  Future<void> loadReviews(String workerId) async {
    emit(const ReviewsLoading());

    try {
      final data = await _reviewsApiService.getWorkerReviews(workerId);

      final worker = WorkerModel.fromJson(data);

      final reviews = _convertReviews(worker.reviews, worker.id);

      final averageRating = _calculateAverage(reviews);

      emit(ReviewsLoaded(reviews: reviews, averageRating: averageRating));
    } catch (e) {
      emit(ReviewsError('Failed to load reviews: $e'));
    }
  }

  Future<void> addReview({
    required String workerId,
    required String customerId,
    required String customerName,
    required double rating,
    required String comment,
  }) async {
    final previousState = state;

    try {
      final data = await _reviewsApiService.getWorkerReviews(workerId);

      final worker = WorkerModel.fromJson(data);

      final updatedReviews = List<Map<String, dynamic>>.from(worker.reviews);

      updatedReviews.add({
        'customerId': customerId,
        'customerName': customerName,
        'rating': rating,
        'comment': comment,
        'date': DateTime.now().toIso8601String(),
      });

      final total = updatedReviews.fold<double>(
        0,
        (sum, review) => sum + (review['rating'] as num).toDouble(),
      );

      final averageRating = double.parse(
        (total / updatedReviews.length).toStringAsFixed(1),
      );

      await _reviewsApiService.updateWorkerReviews(
        workerId: workerId,
        reviews: updatedReviews,
        rating: averageRating,
      );

      final reviews = _convertReviews(updatedReviews, workerId);

      emit(ReviewsLoaded(reviews: reviews, averageRating: averageRating));
    } catch (e) {
      if (previousState is ReviewsLoaded) {
        emit(
          ReviewsLoadedWithError(
            reviews: previousState.reviews,
            averageRating: previousState.averageRating,
            message: 'Failed to add review: $e',
          ),
        );
      } else if (previousState is ReviewsLoadedWithError) {
        emit(
          ReviewsLoadedWithError(
            reviews: previousState.reviews,
            averageRating: previousState.averageRating,
            message: 'Failed to add review: $e',
          ),
        );
      } else {
        emit(ReviewsError('Failed to add review: $e'));
      }
    }
  }

  List<ReviewModel> _convertReviews(
    List<Map<String, dynamic>> data,
    String workerId,
  ) {
    return data.asMap().entries.map((entry) {
      final review = entry.value;

      return ReviewModel(
        id: review['id']?.toString() ?? entry.key.toString(),
        workerId: workerId,
        customerId: review['customerId']?.toString() ?? '',
        customerName: review['customerName']?.toString() ?? '',
        rating: (review['rating'] as num?)?.toDouble() ?? 0,
        comment: review['comment']?.toString() ?? '',
        date:
            DateTime.tryParse(review['date']?.toString() ?? '') ??
            DateTime(2000),
      );
    }).toList();
  }

  double _calculateAverage(List<ReviewModel> reviews) {
    if (reviews.isEmpty) return 0;

    final total = reviews.fold<double>(0, (sum, review) => sum + review.rating);

    return total / reviews.length;
  }
}
