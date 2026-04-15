import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_error.dart';
import '../repositories/dashboard_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository repository;

  DashboardBloc({required this.repository}) : super(DashboardInitial()) {
    on<LoadDashboardData>(_onLoadDashboardData);
    on<SubmitCheckin>(_onSubmitCheckin);
  }

  Future<void> _onLoadDashboardData(
    LoadDashboardData event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    try {
      final data = await repository.getDashboardData();
      emit(DashboardLoaded(data));
    } catch (e) {
      if (e is ApiError) {
        emit(DashboardError(e));
      } else {
        emit(DashboardError(ApiError(code: 'UNKNOWN_ERROR', message: e.toString())));
      }
    }
  }

  Future<void> _onSubmitCheckin(
    SubmitCheckin event,
    Emitter<DashboardState> emit,
  ) async {
    final currentState = state;
    if (currentState is DashboardLoaded) {
      final currentData = currentState.dashboardData;
      emit(DashboardLoading());
      try {
        await repository.submitCheckin(
          locationName: 'Dashboard chính', 
          note: 'Check-in bằng thủ công'
        );
        // After successful checkin, reload the data to get updated streak & time
        final newData = await repository.getDashboardData();
        emit(DashboardCheckinSuccess(newData, 'Check-in thành công!'));
        emit(DashboardLoaded(newData));
      } catch (e) {
        final apiError = e is ApiError 
            ? e 
            : ApiError(code: 'UNKNOWN_ERROR', message: e.toString());
            
        emit(DashboardError(apiError));
        // Re-emit loaded so UI doesn't get stuck on error screen if there was data previously
        emit(DashboardLoaded(currentData));
      }
    } else {
      emit(DashboardError(ApiError(code: 'INVALID_STATE', message: 'Không thể check-in lúc này.')));
    }
  }
}
