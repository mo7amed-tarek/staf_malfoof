import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/advances_provider.dart';
import '../../providers/app_settings_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/loading_skeleton.dart';
import 'widgets/advance_form_card.dart';
import 'widgets/advance_request_tile.dart';

class AdvancesScreen extends ConsumerWidget {
  const AdvancesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(authControllerProvider).profile;
    final state = ref.watch(advancesControllerProvider);
    final settings = ref.watch(appSettingsProvider);
    final advancesWindow = settings.advancesWindow;

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.black,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'طلبات السلف',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile?.shift != null
                        ? 'أرسل طلب سلفة وتابع حالة المراجعة • ${profile!.shift!.name}'
                        : 'أرسل طلب سلفة وتابع حالة المراجعة',
                    style: const TextStyle(
                      color: Color(0xFFB4B4BC),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.orange,
            backgroundColor: AppColors.white,
            onRefresh: () => ref
                .read(advancesControllerProvider.notifier)
                .loadRequests(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                if (!advancesWindow.open) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF87171)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lock_clock_rounded,
                          color: Color(0xFF991B1B),
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            advancesWindow.message,
                            style: const TextStyle(
                              color: Color(0xFF991B1B),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                AdvanceFormCard(
                  isSubmitting: state.isSubmitting,
                  isAdvancesOpen: advancesWindow.open,
                  maxAdvanceAmount: settings.maxAdvanceAmount,
                  onSubmit: ({required amount, required reason}) async {
                    final result = await ref
                        .read(advancesControllerProvider.notifier)
                        .submitRequest(amount: amount, reason: reason);
                    if (!context.mounted) return result.success;
                    AppToast.show(
                      context,
                      result.message,
                      type: result.success
                          ? AppToastType.success
                          : AppToastType.error,
                    );
                    return result.success;
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'طلباتك السابقة',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (state.requests.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          '${state.requests.length} طلب',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (state.isLoading)
                  const Column(
                    children: [
                      SkeletonBox(height: 112, borderRadius: 16),
                      SizedBox(height: 10),
                      SkeletonBox(height: 112, borderRadius: 16),
                    ],
                  )
                else if (state.errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.redSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.redBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.redText,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: const TextStyle(
                              color: AppColors.redText,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => ref
                              .read(advancesControllerProvider.notifier)
                              .loadRequests(),
                          child: const Text(
                            'إعادة',
                            style: TextStyle(color: AppColors.redText),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (state.requests.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 28,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 38,
                          color: AppColors.textMuted,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'لا توجد طلبات سلف سابقة',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'أي طلب سلفة ترسله سيظهر هنا مع حالته ورد الأدمن.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: List.generate(state.requests.length, (index) {
                      final req = state.requests[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == state.requests.length - 1 ? 0 : 10,
                        ),
                        child: AdvanceRequestTile(request: req),
                      );
                    }),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
