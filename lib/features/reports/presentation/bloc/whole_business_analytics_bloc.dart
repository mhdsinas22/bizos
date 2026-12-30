import 'package:bizos/features/reports/domain/usecases/get_whole_business_analytics_usecase.dart';
import 'package:bizos/features/reports/presentation/bloc/whole_business_analytics_event.dart';
import 'package:bizos/features/reports/presentation/bloc/whole_business_analytics_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WholeBusinessAnalyticsBloc
    extends Bloc<WholeBusinessAnalyticsEvent, WholeBusinessAnalyticsState> {
  final GetWholeBusinessAnalyticsUseCase getWholeBusinessAnalyticsUseCase;

  WholeBusinessAnalyticsBloc({
    required this.getWholeBusinessAnalyticsUseCase,
  }) : super(const WholeBusinessAnalyticsInitial()) {
    on<LoadWholeBusinessAnalyticsEvent>(_onLoadAnalytics);
  }

  Future<void> _onLoadAnalytics(
    LoadWholeBusinessAnalyticsEvent event,
    Emitter<WholeBusinessAnalyticsState> emit,
  ) async {
    final prev = state is WholeBusinessAnalyticsLoaded
        ? (state as WholeBusinessAnalyticsLoaded).analytics
        : null;
    emit(WholeBusinessAnalyticsLoading(previousAnalytics: prev));

    try {
      final analytics = await getWholeBusinessAnalyticsUseCase(
        businesses: event.businesses,
        startDate: event.startDate,
        endDate: event.endDate,
      );
      emit(WholeBusinessAnalyticsLoaded(analytics));
    } catch (e) {
      emit(WholeBusinessAnalyticsError(e.toString()));
    }
  }
}
