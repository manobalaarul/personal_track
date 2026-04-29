import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/injector.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/usecases/send_otp_usecase.dart';
import '../../domain/usecases/verify_otp_usecase.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SendOtpUsecase sendOtpUsecase;
  final VerifyOtpUsecase verifyOtpUsecase;

  AuthBloc(this.sendOtpUsecase, this.verifyOtpUsecase)
    : super(const AuthInitial()) {
    on<SendOtpPressed>(_sendOtp);
    on<VerifyOtpPressed>(_verifyOtp);
  }

  Future<void> _sendOtp(SendOtpPressed event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    try {
      final success = await sendOtpUsecase(event.phone);

      if (success) {
        emit(const AuthOtpSent());
      } else {
        emit(const AuthFailure("OTP send failed"));
      }
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _verifyOtp(
    VerifyOtpPressed event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final data = await verifyOtpUsecase(event.phone, event.otp);
      final accessToken = data['access_token']?.toString();
      final refreshToken = data['refresh_token']?.toString();

      if (accessToken == null || accessToken.isEmpty) {
        throw 'Missing access token';
      }
      if (refreshToken == null || refreshToken.isEmpty) {
        throw 'Missing refresh token';
      }

      await sl<SecureStorageService>().saveAccessToken(accessToken);

      await sl<SecureStorageService>().saveRefreshToken(refreshToken);

      emit(const AuthLoggedIn());
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }
}
