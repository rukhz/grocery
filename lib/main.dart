import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/otp_verification_screen.dart';
import 'features/home/presentation/screens/home_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: GroceryApp(),
    ),
  );
}

class GroceryApp extends ConsumerWidget {
  const GroceryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    // Show loading screen while verifying stored token/session
    if (!authState.isInitialized) {
      return MaterialApp(
        title: 'M-Mart',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              color: Colors.green,
            ),
          ),
        ),
      );
    }

    Widget homeWidget;
    if (authState.isAuthenticated) {
      homeWidget = const HomeScreen();
    } else if (authState.isOtpSent) {
      homeWidget = const OtpVerificationScreen();
    } else {
      homeWidget = const LoginScreen();
    }

    return MaterialApp(
      title: 'M-Mart Grocery App',
      theme: AppTheme.lightTheme,
      home: homeWidget,
      debugShowCheckedModeBanner: false,
    );
  }
}
