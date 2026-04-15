import 'package:equatable/equatable.dart';
import '../../../core/network/api_error.dart';
import '../models/dashboard_response.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardResponse dashboardData;

  const DashboardLoaded(this.dashboardData);

  @override
  List<Object?> get props => [dashboardData];
}

class DashboardCheckinSuccess extends DashboardState {
  final DashboardResponse dashboardData;
  final String message;

  const DashboardCheckinSuccess(this.dashboardData, this.message);

  @override
  List<Object?> get props => [dashboardData, message];
}

class DashboardError extends DashboardState {
  final ApiError error;

  const DashboardError(this.error);

  @override
  List<Object?> get props => [error];
}
