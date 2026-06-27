import '../models/user_model.dart';

class AuthState {
  final bool isLoading;
  final String? errorMessage;
  final String? phone;
  final String? device;
  final String? token;
  final UserModel? user;
  final bool isOtpSent;
  final bool isInitialized;

  const AuthState({
    this.isLoading = false,
    this.errorMessage,
    this.phone,
    this.device,
    this.token,
    this.user,
    this.isOtpSent = false,
    this.isInitialized = false,
  });

  bool get isAuthenticated => token != null && user != null;

  AuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? phone,
    String? device,
    String? token,
    UserModel? user,
    bool? isOtpSent,
    bool? isInitialized,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage, // We want to allow passing null to clear error
      phone: phone ?? this.phone,
      device: device ?? this.device,
      token: token ?? this.token,
      user: user ?? this.user,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}
