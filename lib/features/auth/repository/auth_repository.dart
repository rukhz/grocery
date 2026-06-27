import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grocery_app/core/network/api_endpoints.dart';
import 'package:grocery_app/core/network/dio_client.dart';

class AuthRepository {
  final Dio _dio = DioClient.instance;

  Future<Response> sendOtp({
    required String phone,
    required String device,
    required String type,
  }) async {
    return await _dio.post(
      ApiEndpoints.login,
      data: {
        'phone': phone,
        'device': device,
        'type': type,
      },
    );
  }

  Future<Response> verifyOtp({
    required String otp,
    required String phone,
    required String device,
  }) async {
    return await _dio.post(
      ApiEndpoints.verifyLoginOtp,
      data: {
        'otp': otp,
        'phone': phone,
        'device': device,
      },
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});
