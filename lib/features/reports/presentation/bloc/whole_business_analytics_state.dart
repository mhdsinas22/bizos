import 'package:bizos/features/reports/domain/entities/whole_business_analytics_entity.dart';
import 'package:equatable/equatable.dart';

abstract class WholeBusinessAnalyticsState extends Equatable {
  const WholeBusinessAnalyticsState();

  @override
  List<Object?> get props => [];
}

class WholeBusinessAnalyticsInitial extends WholeBusinessAnalyticsState {
  const WholeBusinessAnalyticsInitial();
}

class WholeBusinessAnalyticsLoading extends WholeBusinessAnalyticsState {
  final WholeBusinessAnalyticsEntity? previousAnalytics;

  const WholeBusinessAnalyticsLoading({this.previousAnalytics});

  @override
  List<Object?> get props => [previousAnalytics];
}

class WholeBusinessAnalyticsLoaded extends WholeBusinessAnalyticsState {
  final WholeBusinessAnalyticsEntity analytics;

  const WholeBusinessAnalyticsLoaded(this.analytics);

  @override
  List<Object?> get props => [analytics];
}

class WholeBusinessAnalyticsError extends WholeBusinessAnalyticsState {
  final String message;

  const WholeBusinessAnalyticsError(this.message);

  @override
  List<Object?> get props => [message];
}
