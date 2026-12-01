import 'package:equatable/equatable.dart';

class FiltersState extends Equatable {
  final String? selectedArea;

  final double minRating;

  const FiltersState({this.selectedArea, this.minRating = 0});

  FiltersState copyWith({
    String? selectedArea,
    bool clearArea = false,

    double? minRating,
  }) {
    return FiltersState(
      selectedArea: clearArea ? null : selectedArea ?? this.selectedArea,

      minRating: minRating ?? this.minRating,
    );
  }

  @override
  List<Object?> get props => [selectedArea, minRating];
}
