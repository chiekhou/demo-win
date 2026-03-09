import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../../establishment/data/models/establishment_model.dart';
import '../../../establishment/data/repositories/establishment_repository.dart';

// ==================== EVENTS ====================

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeLoadData extends HomeEvent {}

class HomeRefresh extends HomeEvent {}

class HomeLoadFeatured extends HomeEvent {}

class HomeLoadNearby extends HomeEvent {
  final double latitude;
  final double longitude;

  const HomeLoadNearby({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

// ==================== STATES ====================

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<Category> categories;
  final List<Establishment> featured;
  final List<Establishment> nearby;
  final bool isLoadingNearby;

  const HomeLoaded({
    required this.categories,
    required this.featured,
    this.nearby = const [],
    this.isLoadingNearby = false,
  });

  HomeLoaded copyWith({
    List<Category>? categories,
    List<Establishment>? featured,
    List<Establishment>? nearby,
    bool? isLoadingNearby,
  }) {
    return HomeLoaded(
      categories: categories ?? this.categories,
      featured: featured ?? this.featured,
      nearby: nearby ?? this.nearby,
      isLoadingNearby: isLoadingNearby ?? this.isLoadingNearby,
    );
  }

  @override
  List<Object?> get props => [categories, featured, nearby, isLoadingNearby];
}

class HomeError extends HomeState {
  final String message;

  const HomeError({required this.message});

  @override
  List<Object?> get props => [message];
}

// ==================== BLOC ====================

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final CategoryRepository _categoryRepository = CategoryRepository();
  final EstablishmentRepository _establishmentRepository = EstablishmentRepository();

  HomeBloc() : super(HomeInitial()) {
    on<HomeLoadData>(_onLoadData);
    on<HomeRefresh>(_onRefresh);
    on<HomeLoadNearby>(_onLoadNearby);
  }

  Future<void> _onLoadData(
    HomeLoadData event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());
    try {
      // Load categories and featured in parallel
      final results = await Future.wait([
        _categoryRepository.getAll(),
        _establishmentRepository.getFeatured(limit: 10),
      ]);

      final categories = results[0] as List<Category>;
      final featured = results[1] as List<Establishment>;

      emit(HomeLoaded(
        categories: categories,
        featured: featured,
      ));
    } catch (e) {
      emit(HomeError(message: e.toString()));
    }
  }

  Future<void> _onRefresh(
    HomeRefresh event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final results = await Future.wait([
        _categoryRepository.getAll(),
        _establishmentRepository.getFeatured(limit: 10),
      ]);

      final categories = results[0] as List<Category>;
      final featured = results[1] as List<Establishment>;

      final currentState = state;
      if (currentState is HomeLoaded) {
        emit(currentState.copyWith(
          categories: categories,
          featured: featured,
        ));
      } else {
        emit(HomeLoaded(
          categories: categories,
          featured: featured,
        ));
      }
    } catch (e) {
      // Keep current state on refresh error
      if (state is! HomeLoaded) {
        emit(HomeError(message: e.toString()));
      }
    }
  }

  Future<void> _onLoadNearby(
    HomeLoadNearby event,
    Emitter<HomeState> emit,
  ) async {
    final currentState = state;
    if (currentState is HomeLoaded) {
      emit(currentState.copyWith(isLoadingNearby: true));
      
      try {
        final nearby = await _establishmentRepository.getNearby(
          latitude: event.latitude,
          longitude: event.longitude,
          radius: 10,
          limit: 10,
        );

        emit(currentState.copyWith(
          nearby: nearby,
          isLoadingNearby: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(isLoadingNearby: false));
      }
    }
  }
}
