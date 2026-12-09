import 'package:flutter_bloc/flutter_bloc.dart';

class FavoritesCubit extends Cubit<Set<String>> {
  FavoritesCubit() : super(const {});

  void toggle(String barcode) {
    if (state.contains(barcode)) {
      emit({...state}..remove(barcode));
    } else {
      emit({...state, barcode});
    }
  }
}
