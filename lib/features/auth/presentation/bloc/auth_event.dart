import 'package:equatable/equatable.dart';

sealed class AuthEvent
    extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class SendOtpPressed
    extends AuthEvent {
  final String phone;

  const SendOtpPressed(
    this.phone,
  );

  @override
  List<Object?> get props => [phone];
}

final class VerifyOtpPressed
    extends AuthEvent {
  final String phone;
  final String otp;

  const VerifyOtpPressed(
    this.phone,
    this.otp,
  );

  @override
  List<Object?> get props => [
        phone,
        otp,
      ];
}