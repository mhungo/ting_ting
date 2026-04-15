import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_error.dart';
import '../repositories/auth_repository.dart';
import '../models/auth_request_models.dart';
import 'auth_event.dart';
import 'auth_state.dart';

export 'auth_event.dart';
export 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(AuthInitial()) {
    on<AuthStatusChecked>(_onStatusChecked);
    on<AuthEmailLoginRequested>(_onEmailLogin);
    on<AuthEmailRegisterRequested>(_onEmailRegister);
    on<AuthLogoutRequested>(_onLogout);
  }

  Future<void> _onStatusChecked(AuthStatusChecked event, Emitter<AuthState> emit) async {
    try {
      final tokens = await _authRepository.checkAuthStatus();
      if (tokens != null) {
        emit(AuthSuccess(tokens));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onEmailLogin(AuthEmailLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final request = EmailLoginRequest(
        email: event.email,
        password: event.password,
      );
      final tokens = await _authRepository.emailLogin(request);
      emit(AuthSuccess(tokens));
    } catch (e) {
      if (e is ApiError) {
        emit(AuthFailure(e));
      } else {
        emit(AuthFailure(ApiError(code: 'UNKNOWN_ERROR', message: e.toString())));
      }
    }
  }

  Future<void> _onEmailRegister(AuthEmailRegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final request = EmailRegisterRequest(
        email: event.email,
        password: event.password,
        name: event.name,
        username: event.username,
      );
      final tokens = await _authRepository.emailRegister(request);
      emit(AuthSuccess(tokens));
    } catch (e) {
      if (e is ApiError) {
        emit(AuthFailure(e));
      } else {
        emit(AuthFailure(ApiError(code: 'UNKNOWN_ERROR', message: e.toString())));
      }
    }
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _authRepository.logout();
    emit(AuthUnauthenticated());
  }
}
