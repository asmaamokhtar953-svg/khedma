
import 'package:flutter_bloc/flutter_bloc.dart';

import 'filters_state.dart';

class FiltersCubit extends Cubit<FiltersState> {
  FiltersCubit() : super(const FiltersState());

  void updateArea(String? area) {
    emit(state.copyWith(
      selectedArea: area,
      clearArea: area == null,
    ));
  }

  void updatePriceRange(double min, double max) {
    emit(state.copyWith(
      minPrice: min,
      maxPrice: max,
    ));
  }

  void updateRating(double rating) {
    emit(state.copyWith(minRating: rating));
  }

  void reset() {
    emit(const FiltersState());
  }
}
