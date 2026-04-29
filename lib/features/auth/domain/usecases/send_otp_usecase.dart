import '../repositories/auth_repository.dart';

class SendOtpUsecase {
  final AuthRepository repo;

  SendOtpUsecase(this.repo);

  Future<bool> call(
    String phone,
  ) {
    return repo.sendOtp(phone);
  }
}