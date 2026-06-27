import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:grocery_app/core/auth/auth_session.dart';
import '../models/user_model.dart';
import '../repository/auth_repository.dart';
import 'auth_state.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  late final SharedPreferences _prefs;

  AuthNotifier(this._repository) : super(const AuthState()) {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    
    // Check for existing token and user
    final token = _prefs.getString('access_token');
    final userJson = _prefs.getString('user_data');
    
    // Check or generate device ID
    String? device = _prefs.getString('device_id');
    if (device == null) {
      // Generate unique 6 digit number
      final random = Random();
      device = (random.nextInt(900000) + 100000).toString();
      await _prefs.setString('device_id', device);
    }

    if (token != null && userJson != null) {
      try {
        final userMap = json.decode(userJson) as Map<String, dynamic>;
        final user = UserModel.fromJson(userMap);
        
        // Cache token in memory for Dio client
        await AuthSession.saveToken(token);

        state = AuthState(
          token: token,
          user: user,
          device: device,
          isInitialized: true,
        );
      } catch (e) {
        // Corrupt local storage data, clear it
        await _prefs.remove('access_token');
        await _prefs.remove('user_data');
        await AuthSession.clear();
        state = AuthState(device: device, isInitialized: true);
      }
    } else {
      state = AuthState(device: device, isInitialized: true);
    }
  }

  Future<void> runDiagnostics(String phone, String device) async {
    debugPrint('--- STARTING NETWORK DIAGNOSTICS ---');
    try {
      final result = await InternetAddress.lookup('relaxplzz.in');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        debugPrint('DNS Lookup: Success! IP = ${result[0].address}');
      } else {
        debugPrint('DNS Lookup: Failed! Empty result');
      }
    } catch (e) {
      debugPrint('DNS Lookup: Failed! Error = $e');
    }

    try {
      debugPrint('Attempting raw TCP connection to relaxplzz.in:443...');
      final socket = await Socket.connect('relaxplzz.in', 443, timeout: const Duration(seconds: 5));
      debugPrint('TCP Connection: Success!');
      await socket.close();
    } catch (e) {
      debugPrint('TCP Connection: Failed! Error = $e');
    }

    try {
      debugPrint('Attempting Secure Socket connection to relaxplzz.in:443...');
      final secureSocket = await SecureSocket.connect('relaxplzz.in', 443, timeout: const Duration(seconds: 5));
      debugPrint('Secure Socket Connection: Success! Negotiated protocol: ${secureSocket.selectedProtocol}');
      await secureSocket.close();
    } catch (e) {
      debugPrint('Secure Socket Connection: Failed! Error = $e');
    }

    try {
      debugPrint('Attempting raw HttpClient GET to https://relaxplzz.in/tmm/api/main/category...');
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 5);
      final request = await client.getUrl(Uri.parse('https://relaxplzz.in/tmm/api/main/category'));
      final response = await request.close();
      debugPrint('HttpClient GET Status: ${response.statusCode}');
      client.close();
    } catch (e) {
      debugPrint('HttpClient GET: Failed! Error = $e');
    }

    try {
      debugPrint('Attempting raw HttpClient POST to https://relaxplzz.in/tmm/api/auth/login...');
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 5);
      final request = await client.postUrl(Uri.parse('https://relaxplzz.in/tmm/api/auth/login'));
      request.headers.set('Accept', 'application/json');
      request.headers.set('Content-Type', 'application/json');
      request.write(json.encode({
        'phone': phone,
        'device': device,
        'type': 'login',
      }));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      debugPrint('HttpClient POST Status: ${response.statusCode}');
      debugPrint('HttpClient POST Response: $body');
      client.close();
    } catch (e) {
      debugPrint('HttpClient POST: Failed! Error = $e');
    }
    debugPrint('--- END OF NETWORK DIAGNOSTICS ---');
  }

  Future<bool> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final device = state.device ?? '529764';
    await runDiagnostics(phone, device);
    try {
      final response = await _repository.sendOtp(
        phone: phone,
        device: device,
        type: 'login',
      );

      if (response.statusCode == 200) {
        state = state.copyWith(
          isLoading: false,
          phone: phone,
          isOtpSent: true,
        );
        return true;
      } else {
        final errorMsg = response.data['message'] ?? 'Failed to send OTP';
        state = state.copyWith(isLoading: false, errorMessage: errorMsg);
        return false;
      }
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['message'] ?? e.message ?? 'Network error occurred';
      state = state.copyWith(isLoading: false, errorMessage: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> verifyOtp(String otp) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final phone = state.phone;
      final device = state.device;
      
      if (phone == null || device == null) {
        state = state.copyWith(isLoading: false, errorMessage: 'Session missing. Please request OTP again.');
        return false;
      }

      final response = await _repository.verifyOtp(
        otp: otp,
        phone: phone,
        device: device,
      );

      if (response.statusCode == 200 && response.data != null) {
        final responseData = response.data as Map<String, dynamic>;
        final token = responseData['access_token'] as String;
        final userMap = responseData['user'] as Map<String, dynamic>;
        final user = UserModel.fromJson(userMap);

        // Persist locally
        await _prefs.setString('access_token', token);
        await _prefs.setString('user_data', json.encode(userMap));
        
        // Cache token in memory for Dio client
        await AuthSession.saveToken(token);

        state = state.copyWith(
          isLoading: false,
          token: token,
          user: user,
        );
        return true;
      } else {
        final errorMsg = response.data?['message'] ?? 'Failed to verify OTP';
        state = state.copyWith(isLoading: false, errorMessage: errorMsg);
        return false;
      }
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['message'] ?? e.message ?? 'Invalid OTP or verification error';
      state = state.copyWith(isLoading: false, errorMessage: errorMsg);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _prefs.remove('access_token');
    await _prefs.remove('user_data');
    await AuthSession.clear();
    // We keep the device ID for tracking consistency
    state = AuthState(device: state.device, isInitialized: true);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
  
  void resetOtpSent() {
    state = state.copyWith(isOtpSent: false, errorMessage: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
