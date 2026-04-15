import 'package:equatable/equatable.dart';
import '../../../core/network/api_error.dart';
import '../models/auth_request_models.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final AuthTokens tokens;

  const AuthSuccess(this.tokens);

  @override
  List<Object?> get props => [tokens];
}

class AuthFailure extends AuthState {
  final ApiError error;

  const AuthFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class AuthUnauthenticated extends AuthState {}
