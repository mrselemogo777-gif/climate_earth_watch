import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/models/prediction.dart';
import '../../data/analytics_repository.dart';

abstract class AnalyticsEvent extends Equatable {
  const AnalyticsEvent();
  @override
  List<Object?> get props => [];
}

class LoadPrediction extends AnalyticsEvent {
  final String districtId;
  final String districtName;
  const LoadPrediction(this.districtId, this.districtName);
  @override
  List<Object?> get props => [districtId, districtName];
}

abstract class AnalyticsState extends Equatable {
  const AnalyticsState();
  @override
  List<Object?> get props => [];
}

class AnalyticsInitial extends AnalyticsState {}
class AnalyticsLoading extends AnalyticsState {}

class AnalyticsLoaded extends AnalyticsState {
  final Prediction prediction;
  const AnalyticsLoaded(this.prediction);
  @override
  List<Object?> get props => [prediction];
}

class AnalyticsError extends AnalyticsState {
  final String message;
  const AnalyticsError(this.message);
  @override
  List<Object?> get props => [message];
}

class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  final AnalyticsRepository repository;
  AnalyticsBloc({required this.repository}) : super(AnalyticsInitial()) {
    on<LoadPrediction>((event, emit) async {
      emit(AnalyticsLoading());
      try {
        final pred = await repository.getPrediction(event.districtId, event.districtName);
        emit(AnalyticsLoaded(pred));
      } catch (e) {
        emit(AnalyticsError(e.toString()));
      }
    });
  }
}
