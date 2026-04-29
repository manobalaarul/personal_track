import 'package:dio/dio.dart';

import '../../../../app/injector.dart';
import '../../../../core/api/api_client.dart';

class AuthRemoteDatasource {
  final Dio dio = sl<ApiClient>().dio;

  Future<bool> sendOtp(String phone) async {
    final response = await dio.post(
      '/auth/send_otp.php',
      data: {'phone': phone},
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw 'Invalid server response';
    }

    final success = body['success'] == true;
    if (!success) {
      throw body['message']?.toString() ?? 'OTP send failed';
    }

    return true;
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    final response = await dio.post(
      '/auth/verify_otp.php',
      data: {'phone': phone, 'otp': otp},
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw 'Invalid server response';
    }

    final success = body['success'] == true;
    if (!success) {
      throw body['message']?.toString() ?? 'OTP verification failed';
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw 'Invalid server response';
    }

    return data;
  }
}
