import 'package:bizos/features/business/data/models/business_model.dart';
import 'package:equatable/equatable.dart';

abstract class WholeBusinessAnalyticsEvent extends Equatable {
  const WholeBusinessAnalyticsEvent();

  @override
  List<Object?> get props => [];
}

class LoadWholeBusinessAnalyticsEvent extends WholeBusinessAnalyticsEvent {
  final List<BusinessModel> businesses;
  final DateTime? startDate;
  final DateTime? endDate;

  const LoadWholeBusinessAnalyticsEvent({
    required this.businesses,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [businesses, startDate, endDate];
}
