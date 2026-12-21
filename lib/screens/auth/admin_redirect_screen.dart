import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/malfoof_logo.dart';

class AdminRedirectScreen extends ConsumerWidget {
  const AdminRedirectScreen({
    super.key,
    this.isMissingShift = false,
    this.customMessage,
  });

  final bool isMissingShift;
  final String? customMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final profile = authState.profile;

    final title = isMissingShift
        ? 'الحساب غير مرتبط بشيفت'
        : 'هذا التطبيق مخصص للموظفين';
    final description = customMessage ??
        'تم تسجيل الدخول بحساب الأدمن (${profile?.email ?? ''}).\nلوحة تحكم الأدمن مخصصة للويب لإدارة الموظفين والإجازات وطلبات السلف.';

    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const MalfoofLogo(size: 58, borderRadius: 16),
                    const SizedBox(height: 18),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.orangeSoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.orangeBorder),
                      ),
                      child: Icon(
                        isMissingShift
                            ? Icons.schedule_rounded
                            : Icons.admin_panel_settings_rounded,
                        color: AppColors.orangeDarkInk,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.6,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: authState.isSubmitting
                          ? null
                          : () => ref
                              .read(authControllerProvider.notifier)
                              .signOut(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.black,
                        foregroundColor: AppColors.white,
                      ),
                      icon: authState.isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : const Icon(Icons.logout_rounded, size: 20),
                      label: const Text('تسجيل الخروج'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
