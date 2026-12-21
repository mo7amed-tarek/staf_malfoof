import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/arabic_date_helper.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج من حسابك؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.black,
              minimumSize: const Size(110, 44),
            ),
            child: const Text('خروج'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final profile = authState.profile;
    if (profile == null) return const SizedBox.shrink();

    final shift = profile.shift;

    return RefreshIndicator(
      color: AppColors.orange,
      backgroundColor: AppColors.white,
      onRefresh: () =>
          ref.read(authControllerProvider.notifier).refreshProfile(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          // Dark Identity Header Card
          Container(
            decoration: const BoxDecoration(
              color: AppColors.black,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
                child: Column(
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.orange.withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        profile.initials,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      profile.fullName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.blackSecondary,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.blackBorder),
                      ),
                      child: Text(
                        profile.jobTitle,
                        style: const TextStyle(
                          color: AppColors.orange,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        profile.email,
                        style: const TextStyle(
                          color: Color(0xFFB4B4BC),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _ProfileDetailRow(
                        icon: Icons.work_history_outlined,
                        label: 'الشيفت المسجل',
                        value: shift?.name ?? 'غير محدد',
                      ),
                      const Divider(indent: 52),
                      _ProfileDetailRow(
                        icon: Icons.schedule_rounded,
                        label: 'مواعيد العمل',
                        value: shift != null ? shift.timeRange : '—',
                        isLtr: shift != null,
                      ),
                      const Divider(indent: 52),
                      _ProfileDetailRow(
                        icon: Icons.phone_outlined,
                        label: 'رقم الموبايل',
                        value: profile.phone.trim().isNotEmpty
                            ? profile.phone.trim()
                            : 'غير مسجل',
                        isLtr: profile.phone.trim().isNotEmpty,
                      ),
                      const Divider(indent: 52),
                      const _ProfileDetailRow(
                        icon: Icons.calendar_month_outlined,
                        label: 'رصيد الإجازات الشهري',
                        value: '4 أيام — من يوم 26 ← 25',
                      ),
                      if (profile.salary > 0) ...[
                        const Divider(indent: 52),
                        _ProfileDetailRow(
                          icon: Icons.account_balance_wallet_outlined,
                          label: 'الراتب الأساسي',
                          value: ArabicDateHelper.formatCurrency(profile.salary),
                          valueHighlight: true,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.orangeSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.orangeBorder),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.orangeDarkInk,
                        size: 20,
                      ),
                      SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'تعديل بيانات الحساب أو الشيفت أو تبديل الإجازات يتم من خلال الإدارة فقط.',
                          style: TextStyle(
                            color: AppColors.orangeDarkInk,
                            fontSize: 12.5,
                            height: 1.45,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: authState.isSubmitting
                      ? null
                      : () => _confirmLogout(context, ref),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.black,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(double.infinity, 54),
                  ),
                  icon: authState.isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.3,
                            color: AppColors.white,
                          ),
                        )
                      : const Icon(Icons.logout_rounded, size: 20),
                  label: const Text('تسجيل الخروج'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLtr = false,
    this.valueHighlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isLtr;
  final bool valueHighlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 19,
              color: valueHighlight ? AppColors.orange : AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Directionality(
                  textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: valueHighlight
                          ? AppColors.orangeDarkInk
                          : AppColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
