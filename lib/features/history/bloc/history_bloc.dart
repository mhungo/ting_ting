import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_error.dart';
import '../repositories/history_repository.dart';
import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final HistoryRepository repository;

  HistoryBloc({required this.repository}) : super(HistoryInitial()) {
    on<LoadHistoryData>(_onLoadHistoryData);
  }

  Future<void> _onLoadHistoryData(
    LoadHistoryData event,
    Emitter<HistoryState> emit,
  ) async {
    emit(HistoryLoading());
    try {
      // Fetch both simultaneously
      final results = await Future.wait([
        repository.getMyHistory(),
        repository.getGuardianHistory(),
      ]);

      emit(HistoryLoaded(
        myHistory: results[0] as dynamic,
        guardianHistory: results[1] as dynamic,
      ));
    } catch (e) {
      if (e is ApiError) {
        emit(HistoryError(e));
      } else {
        emit(HistoryError(ApiError(
          code: 'UNKNOWN_ERROR',
          message: e.toString(),
        )));
      }
    }
  }
}
