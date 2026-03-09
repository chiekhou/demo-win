import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../establishment/data/models/establishment_model.dart';
import '../../../establishment/data/repositories/establishment_repository.dart';

// ==================== EVENTS ====================

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchQuery extends SearchEvent {
  final String query;
  final String? categoryId;
  final String? wilayaId;
  final String? priceRange;
  final double? minRating;
  final bool? isVerified;
  final String? sortBy;
  final String? sortOrder;
  final int page;

  const SearchQuery({
    required this.query,
    this.categoryId,
    this.wilayaId,
    this.priceRange,
    this.minRating,
    this.isVerified,
    this.sortBy,
    this.sortOrder,
    this.page = 1,
  });

  @override
  List<Object?> get props => [
        query,
        categoryId,
        wilayaId,
        priceRange,
        minRating,
        isVerified,
        sortBy,
        sortOrder,
        page,
      ];
}

class SearchLoadMore extends SearchEvent {}

class SearchClear extends SearchEvent {}

class SearchUpdateFilters extends SearchEvent {
  final String? categoryId;
  final String? wilayaId;
  final String? priceRange;
  final double? minRating;
  final bool? isVerified;
  final String? sortBy;
  final String? sortOrder;

  const SearchUpdateFilters({
    this.categoryId,
    this.wilayaId,
    this.priceRange,
    this.minRating,
    this.isVerified,
    this.sortBy,
    this.sortOrder,
  });

  @override
  List<Object?> get props => [
        categoryId,
        wilayaId,
        priceRange,
        minRating,
        isVerified,
        sortBy,
        sortOrder,
      ];
}

// ==================== STATES ====================

abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  final String query;
  final List<Establishment> results;
  final bool hasMore;
  final int currentPage;
  final bool isLoadingMore;
  final SearchFilters filters;

  const SearchLoaded({
    required this.query,
    required this.results,
    this.hasMore = false,
    this.currentPage = 1,
    this.isLoadingMore = false,
    this.filters = const SearchFilters(),
  });

  SearchLoaded copyWith({
    String? query,
    List<Establishment>? results,
    bool? hasMore,
    int? currentPage,
    bool? isLoadingMore,
    SearchFilters? filters,
  }) {
    return SearchLoaded(
      query: query ?? this.query,
      results: results ?? this.results,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      filters: filters ?? this.filters,
    );
  }

  @override
  List<Object?> get props => [
        query,
        results,
        hasMore,
        currentPage,
        isLoadingMore,
        filters,
      ];
}

class SearchError extends SearchState {
  final String message;

  const SearchError({required this.message});

  @override
  List<Object?> get props => [message];
}

class SearchFilters extends Equatable {
  final String? categoryId;
  final String? wilayaId;
  final String? priceRange;
  final double? minRating;
  final bool? isVerified;
  final String? sortBy;
  final String? sortOrder;

  const SearchFilters({
    this.categoryId,
    this.wilayaId,
    this.priceRange,
    this.minRating,
    this.isVerified,
    this.sortBy,
    this.sortOrder,
  });

  SearchFilters copyWith({
    String? categoryId,
    String? wilayaId,
    String? priceRange,
    double? minRating,
    bool? isVerified,
    String? sortBy,
    String? sortOrder,
  }) {
    return SearchFilters(
      categoryId: categoryId ?? this.categoryId,
      wilayaId: wilayaId ?? this.wilayaId,
      priceRange: priceRange ?? this.priceRange,
      minRating: minRating ?? this.minRating,
      isVerified: isVerified ?? this.isVerified,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [
        categoryId,
        wilayaId,
        priceRange,
        minRating,
        isVerified,
        sortBy,
        sortOrder,
      ];
}

// ==================== BLOC ====================

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final EstablishmentRepository _repository = EstablishmentRepository();

  SearchBloc() : super(SearchInitial()) {
    on<SearchQuery>(_onSearch);
    on<SearchLoadMore>(_onLoadMore);
    on<SearchClear>(_onClear);
    on<SearchUpdateFilters>(_onUpdateFilters);
  }

  Future<void> _onSearch(
    SearchQuery event,
    Emitter<SearchState> emit,
  ) async {
    if (event.page == 1) {
      emit(SearchLoading());
    }

    try {
      final response = await _repository.search(
        query: event.query,
        categoryId: event.categoryId,
        wilayaId: event.wilayaId,
        priceRange: event.priceRange,
        minRating: event.minRating,
        isVerified: event.isVerified,
        sortBy: event.sortBy,
        sortOrder: event.sortOrder,
        page: event.page,
      );

      emit(SearchLoaded(
        query: event.query,
        results: response.items,
        hasMore: response.hasMore,
        currentPage: event.page,
        filters: SearchFilters(
          categoryId: event.categoryId,
          wilayaId: event.wilayaId,
          priceRange: event.priceRange,
          minRating: event.minRating,
          isVerified: event.isVerified,
          sortBy: event.sortBy,
          sortOrder: event.sortOrder,
        ),
      ));
    } catch (e) {
      emit(SearchError(message: e.toString()));
    }
  }

  Future<void> _onLoadMore(
    SearchLoadMore event,
    Emitter<SearchState> emit,
  ) async {
    final currentState = state;
    if (currentState is SearchLoaded && currentState.hasMore) {
      emit(currentState.copyWith(isLoadingMore: true));

      try {
        final response = await _repository.search(
          query: currentState.query,
          categoryId: currentState.filters.categoryId,
          wilayaId: currentState.filters.wilayaId,
          priceRange: currentState.filters.priceRange,
          minRating: currentState.filters.minRating,
          isVerified: currentState.filters.isVerified,
          sortBy: currentState.filters.sortBy,
          sortOrder: currentState.filters.sortOrder,
          page: currentState.currentPage + 1,
        );

        emit(currentState.copyWith(
          results: [...currentState.results, ...response.items],
          hasMore: response.hasMore,
          currentPage: currentState.currentPage + 1,
          isLoadingMore: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  void _onClear(
    SearchClear event,
    Emitter<SearchState> emit,
  ) {
    emit(SearchInitial());
  }

  void _onUpdateFilters(
    SearchUpdateFilters event,
    Emitter<SearchState> emit,
  ) {
    final currentState = state;
    if (currentState is SearchLoaded) {
      // Re-search with new filters
      add(SearchQuery(
        query: currentState.query,
        categoryId: event.categoryId,
        wilayaId: event.wilayaId,
        priceRange: event.priceRange,
        minRating: event.minRating,
        isVerified: event.isVerified,
        sortBy: event.sortBy,
        sortOrder: event.sortOrder,
      ));
    }
  }
}
