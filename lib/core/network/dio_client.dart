import 'package:dio/dio.dart';
import 'package:grocery_app/core/auth/auth_session.dart';
import 'package:grocery_app/core/network/api_constants.dart';

final class DioClient {
  DioClient._();

  static final Dio _dio =
      Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: const <String, String>{
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            validateStatus: (status) {
              return status != null && status < 500;
            },
          ),
        )
        ..interceptors.add(_AuthInterceptor())
        ..interceptors.add(
          LogInterceptor(
            request: true,
            requestHeader: true,
            requestBody: true,
            responseBody: true,
            responseHeader: false,
            error: true,
          ),
        );

  static Dio get instance {
    return _dio;
  }
}

final class _AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String? token = await AuthSession.getToken();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final int? statusCode = err.response?.statusCode;

    // Global 401 handling (VERY IMPORTANT)
    if (statusCode == 401) {
      await AuthSession.clear();
      // Do NOT navigate here (bad architecture)
      // Splash / Router will handle redirection
    }

    handler.next(err);
  }
}
