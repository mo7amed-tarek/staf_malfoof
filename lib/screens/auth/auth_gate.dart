import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/malfoof_logo.dart';
import '../main_shell.dart';
import 'admin_redirect_screen.dart';
import 'login_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return switch (authState.status) {
      AppAuthStatus.loading => const _SplashLoadingView(),
      AppAuthStatus.unauthenticated => LoginScreen(
          initialErrorMessage: authState.errorMessage,
        ),
      AppAuthStatus.inactive => LoginScreen(
          initialErrorMessage:
              authState.errorMessage ?? AppConstants.inactiveAccountMessage,
        ),
      AppAuthStatus.adminBlocked => const AdminRedirectScreen(),
      AppAuthStatus.missingShift => AdminRedirectScreen(
          isMissingShift: true,
          customMessage: authState.errorMessage,
        ),
      AppAuthStatus.error => _StartupErrorView(
          message: authState.errorMessage ?? 'تعذر تحميل بيانات الحساب.',
          onRetry: () =>
              ref.read(authControllerProvider.notifier).bootstrapSession(),
          onSignOut: () =>
              ref.read(authControllerProvider.notifier).signOut(),
        ),
      AppAuthStatus.authenticated => const MainShell(),
    };
  }
}

class _SplashLoadingView extends StatelessWidget {
  const _SplashLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.black,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MalfoofLogo(size: 76, borderRadius: 22),
            SizedBox(height: 18),
            Text(
              AppConstants.appName,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: 6),
            Text(
              AppConstants.appSubtitle,
              style: TextStyle(
                color: Color(0xFFB4B4BC),
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 28),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StartupErrorView extends StatelessWidget {
  const _StartupErrorView({
    required this.message,
    required this.onRetry,
    required this.onSignOut,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.redSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.redBorder),
                    ),
                    child: const Icon(
                      Icons.wifi_off_rounded,
                      color: AppColors.redText,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'تعذر الاتصال بالخادم',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    label: const Text('إعادة المحاولة'),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onSignOut,
                      child: const Text('العودة لتسجيل الدخول'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
