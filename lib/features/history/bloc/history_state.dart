import 'package:equatable/equatable.dart';
import '../../../../core/network/api_error.dart';
import '../models/history_models.dart';

abstract class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

class HistoryInitial extends HistoryState {}

class HistoryLoading extends HistoryState {}

class HistoryLoaded extends HistoryState {
  final GroupedHistoryResponse myHistory;
  final List<GuardianHistoryResponse> guardianHistory;

  const HistoryLoaded({
    required this.myHistory,
    required this.guardianHistory,
  });

  @override
  List<Object?> get props => [myHistory, guardianHistory];
}

class HistoryError extends HistoryState {
  final ApiError error;

  const HistoryError(this.error);

  @override
  List<Object?> get props => [error];
}
