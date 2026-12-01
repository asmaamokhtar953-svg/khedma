
import 'package:equatable/equatable.dart';

class FiltersState extends Equatable {
  final String? selectedArea;
  final double minPrice;
  final double maxPrice;
  final double minRating;

  const FiltersState({
    this.selectedArea,
    this.minPrice = 100,
    this.maxPrice = 500,
    this.minRating = 0,
  });

  FiltersState copyWith({
    String? selectedArea,
    bool clearArea = false,
    double? minPrice,
    double? maxPrice,
    double? minRating,
  }) {
    return FiltersState(
      selectedArea: clearArea ? null : selectedArea ?? this.selectedArea,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
    );
  }

  @override
  List<Object?> get props => [
    selectedArea,
    minPrice,
    maxPrice,
    minRating,
  ];
}
