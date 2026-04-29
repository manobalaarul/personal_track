import '../repositories/auth_repository.dart';

class VerifyOtpUsecase {
  final AuthRepository repo;

  VerifyOtpUsecase(this.repo);

  Future<Map<String, dynamic>> call(String phone, String otp) {
    return repo.verifyOtp(phone, otp);
  }
}
