
import 'package:equatable/equatable.dart';
import 'package:khedma/core/models/review_model.dart';

abstract class ReviewsState extends Equatable {
  const ReviewsState();

  @override
  List<Object?> get props => [];
}

class ReviewsInitial extends ReviewsState {
  const ReviewsInitial();
}

class ReviewsLoading extends ReviewsState {
  const ReviewsLoading();
}

class ReviewsLoaded extends ReviewsState {
  final List<ReviewModel> reviews;
  final double averageRating;

  const ReviewsLoaded({
    required this.reviews,
    required this.averageRating,
  });

  @override
  List<Object?> get props => [reviews, averageRating];
}

class ReviewsLoadedWithError extends ReviewsState {
  final List<ReviewModel> reviews;
  final double averageRating;
  final String message;

  const ReviewsLoadedWithError({
    required this.reviews,
    required this.averageRating,
    required this.message,
  });

  @override
  List<Object?> get props => [reviews, averageRating, message];
}

class ReviewsError extends ReviewsState {
  final String message;

  const ReviewsError(this.message);

  @override
  List<Object?> get props => [message];
}

class ReviewSubmitting extends ReviewsState {
  const ReviewSubmitting();
}
