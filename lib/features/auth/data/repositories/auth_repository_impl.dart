import '../../domain/repositories/auth_repository.dart';
import '../datasource/auth_remote_datasource.dart';

class AuthRepositoryImpl
    implements AuthRepository {
  final AuthRemoteDatasource remote;

  AuthRepositoryImpl(this.remote);

  @override
  Future<bool> sendOtp(
    String phone,
  ) {
    return remote.sendOtp(phone);
  }

  @override
  Future<Map<String, dynamic>> verifyOtp(
    String phone,
    String otp,
  ) {
    return remote.verifyOtp(
      phone,
      otp,
    );
  }
}
