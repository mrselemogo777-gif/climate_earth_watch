import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/models/district.dart';
import '../../../../core/models/district_boundary.dart';
import '../../data/map_repository.dart';

abstract class MapEvent extends Equatable {
  const MapEvent();
  @override
  List<Object?> get props => [];
}

class LoadMap extends MapEvent {}

class ChangeDekad extends MapEvent {
  final DateTime newDate;
  const ChangeDekad(this.newDate);
  @override
  List<Object?> get props => [newDate];
}

abstract class MapState extends Equatable {
  const MapState();
  @override
  List<Object?> get props => [];
}

class MapInitial extends MapState {}
class MapLoading extends MapState {}

class MapLoaded extends MapState {
  final List<DistrictBoundary> boundaries;
  final Map<String, District> predictions;
  final DateTimeRange availableRange;
  final DateTime selectedDate;
  final bool isRefreshing;
  final int version;

  const MapLoaded({
    required this.boundaries,
    required this.predictions,
    required this.availableRange,
    required this.selectedDate,
    this.isRefreshing = false,
    this.version = 0,
  });

  MapLoaded copyWith({
    Map<String, District>? predictions,
    DateTime? selectedDate,
    bool? isRefreshing,
    int? version,
  }) => MapLoaded(
        boundaries: boundaries,
        predictions: predictions ?? this.predictions,
        availableRange: availableRange,
        selectedDate: selectedDate ?? this.selectedDate,
        isRefreshing: isRefreshing ?? this.isRefreshing,
        version: version ?? this.version,
      );

  @override
  List<Object?> get props => [boundaries, predictions, availableRange, selectedDate, isRefreshing, version];
}

class MapError extends MapState {
  final String message;
  const MapError(this.message);
  @override
  List<Object?> get props => [message];
}

class MapBloc extends Bloc<MapEvent, MapState> {
  final MapRepository repository;
  MapBloc({required this.repository}) : super(MapInitial()) {
    on<LoadMap>(_onLoadMap);
    on<ChangeDekad>(_onChangeDekad);
  }

  Future<void> _onLoadMap(LoadMap event, Emitter<MapState> emit) async {
    emit(MapLoading());
    try {
      final boundaries = await repository.loadBoundaries();
      final range = await repository.getAvailableRange();
      final predictions = await repository.loadPredictions(
        dekadDate: _fmt(range.end),
      );
      emit(MapLoaded(
        boundaries: boundaries,
        predictions: _keyByDistrict(predictions),
        availableRange: range,
        selectedDate: range.end,
        version: 1,
      ));
    } catch (e) {
      emit(MapError(e.toString()));
    }
  }

  Future<void> _onChangeDekad(ChangeDekad event, Emitter<MapState> emit) async {
    final current = state;
    if (current is! MapLoaded) return;

    emit(current.copyWith(selectedDate: event.newDate, isRefreshing: true));

    try {
      final predictions = await repository.loadPredictions(
        dekadDate: _fmt(event.newDate),
      );
      emit(current.copyWith(
        predictions: _keyByDistrict(predictions),
        selectedDate: event.newDate,
        isRefreshing: false,
        version: current.version + 1,
      ));
    } catch (e) {
      emit(current.copyWith(isRefreshing: false));
    }
  }

  Map<String, District> _keyByDistrict(List<District> list) {
    final map = <String, District>{};
    for (final d in list) {
      map[d.id.toUpperCase().replaceAll('_', ' ')] = d;
    }
    return map;
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
