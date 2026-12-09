import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pantry/blocs/search_event.dart';
import 'package:pantry/blocs/search_state.dart';
import 'package:pantry/core/debounce.dart';
import 'package:pantry/data/api_failure.dart';
import 'package:pantry/data/product_repository.dart';

EventTransformer<E> debounceRestartable<E>(Duration duration) {
  return (events, mapper) =>
      restartable<E>().call(debounced(events, duration), mapper);
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._repository) : super(const SearchEmpty()) {
    on<SearchTermsChanged>(
      _onTermsChanged,
      transformer: debounceRestartable(const Duration(milliseconds: 300)),
    );
    on<SearchPageRequested>(_onPageRequested, transformer: restartable());
  }

  final ProductRepository _repository;

  CancelToken? _inFlight;

  String _terms = '';

  static final _barcodePattern = RegExp(r'^\d+$');

  Future<void> _onTermsChanged(
    SearchTermsChanged event,
    Emitter<SearchState> emit,
  ) {
    _terms = event.terms.trim();
    return _search(_terms, 1, emit);
  }

  Future<void> _onPageRequested(
    SearchPageRequested event,
    Emitter<SearchState> emit,
  ) {
    return _search(_terms, event.page, emit);
  }

  Future<void> _search(
    String terms,
    int page,
    Emitter<SearchState> emit,
  ) async {
    _inFlight?.cancel('nouvelle recherche');
    _inFlight = null;
    if (terms.isEmpty) {
      emit(const SearchEmpty());
      return;
    }

    final cancelToken = CancelToken();
    _inFlight = cancelToken;

    emit(const SearchLoading());

    try {
      final state = _barcodePattern.hasMatch(terms)
          ? await _byBarcode(terms, cancelToken)
          : await _byTerms(terms, page, cancelToken);
      emit(state);
    } on ApiFailure catch (failure) {
      emit(SearchError(failure: failure));
    } on DioException catch (error) {
      if (!CancelToken.isCancel(error)) {
        rethrow;
      }
    }
  }

  Future<SearchState> _byBarcode(String barcode, CancelToken token) async {
    final product = await _repository.fetchByBarcode(
      barcode,
      cancelToken: token,
    );
    if (product == null) {
      return SearchEmpty(terms: barcode);
    }
    return SearchData(
      page: ProductPage(products: [product], count: 1, page: 1, pageSize: 1),
    );
  }

  Future<SearchState> _byTerms(
    String terms,
    int page,
    CancelToken token,
  ) async {
    final results = await _repository.search(
      terms,
      page: page,
      cancelToken: token,
    );
    if (results.products.isEmpty) {
      return SearchEmpty(terms: terms);
    }
    return SearchData(page: results);
  }

  @override
  Future<void> close() {
    _inFlight?.cancel('écran quitté');
    return super.close();
  }
}
