import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

enum AppToastType { success, error, info, warning }

class AppToast {
  const AppToast._();

  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger.hideCurrentSnackBar();

    final ({Color bg, IconData icon, Color iconColor}) style = switch (type) {
      AppToastType.success => (
          bg: AppColors.black,
          icon: Icons.check_circle_rounded,
          iconColor: AppColors.orange,
        ),
      AppToastType.error => (
          bg: AppColors.redText,
          icon: Icons.error_outline_rounded,
          iconColor: AppColors.white,
        ),
      AppToastType.warning => (
          bg: AppColors.blackSecondary,
          icon: Icons.lock_rounded,
          iconColor: AppColors.redBorder,
        ),
      AppToastType.info => (
          bg: AppColors.black,
          icon: Icons.info_outline_rounded,
          iconColor: AppColors.orange,
        ),
    };

    messenger.showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: style.bg,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        content: Row(
          children: [
            Icon(style.icon, color: style.iconColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
