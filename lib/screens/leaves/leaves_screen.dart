import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/cycle_helper.dart';
import '../../models/leave_request_model.dart';
import '../../providers/app_settings_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/leaves_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/loading_skeleton.dart';
import 'widgets/cycle_quota_card.dart';
import 'widgets/leave_day_cell.dart';
import 'widgets/leaves_action_bar.dart';
import 'widgets/leaves_header.dart';
import 'widgets/leaves_legend.dart';
import 'widgets/my_leaves_list.dart';

class LeavesScreen extends ConsumerWidget {
  const LeavesScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج من حسابك الآن؟'),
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

  Future<bool> _confirmDiscardBeforeCycleChange(
    BuildContext context,
    LeavesState state,
  ) async {
    if (!state.hasPendingChanges) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تغييرات غير مرسلة'),
        content: const Text(
          'لديك أيام إجازة لم تضغط على «إرسال الإجازات» لحفظها بعد. هل تريد تجاهلها والانتقال لدورة أخرى؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('البقاء لإرسالها'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.redSolid,
              minimumSize: const Size(120, 44),
            ),
            child: const Text('تجاهل والانتقال'),
          ),
        ],
      ),
    );
    return discard == true;
  }

  Future<void> _handleChangeCycle(
    BuildContext context,
    WidgetRef ref,
    LeavesState state,
    int delta,
  ) async {
    final ok = await _confirmDiscardBeforeCycleChange(context, state);
    if (!ok) return;
    await ref.read(leavesControllerProvider.notifier).changeCycle(delta);
  }

  Future<void> _handleGoToCurrentCycle(
    BuildContext context,
    WidgetRef ref,
    LeavesState state,
  ) async {
    final ok = await _confirmDiscardBeforeCycleChange(context, state);
    if (!ok) return;
    await ref.read(leavesControllerProvider.notifier).goToCurrentCycle();
  }

  void _handleDayTap({
    required BuildContext context,
    required WidgetRef ref,
    required DateTime date,
    required LeaveDayStatus status,
    required int bookedCount,
    required int maxPerDay,
    required bool isLeavesOpen,
    required String closedMessage,
  }) {
    if (!isLeavesOpen) {
      AppToast.show(
        context,
        closedMessage,
        type: AppToastType.error,
      );
      return;
    }

    if (status == LeaveDayStatus.blocked) {
      final blocked = ref.read(leavesControllerProvider).blockedDayFor(date);
      AppToast.show(
        context,
        blocked?.displayMessage ?? 'هذا اليوم غير متاح للإجازات (مغلق من الإدارة)',
        type: AppToastType.error,
      );
      return;
    }

    if (status == LeaveDayStatus.fullLocked) {
      final msg = CycleHelper.isThuOrFri(date)
          ? 'اليوم مكتمل ($bookedCount/$maxPerDay): أيام الخميس والجمعة متاح موظف واحد فقط من كل شيفت.'
          : 'اليوم مكتمل ($bookedCount/$maxPerDay): تم حجزه من موظفَين آخرَين.';
      AppToast.show(
        context,
        msg,
        type: AppToastType.warning,
      );
      return;
    }

    final result =
        ref.read(leavesControllerProvider.notifier).toggleDayInDraft(date);
    if (!result.success && result.message.isNotEmpty) {
      AppToast.show(
        context,
        result.message,
        type: AppToastType.warning,
      );
    }
  }

  Future<void> _handleSubmit(BuildContext context, WidgetRef ref) async {
    final result =
        await ref.read(leavesControllerProvider.notifier).submitDraftChanges();
    if (!context.mounted) return;
    AppToast.show(
      context,
      result.message,
      type: result.success ? AppToastType.success : AppToastType.error,
      duration: const Duration(seconds: 4),
    );
  }

  void _handleDiscard(BuildContext context, WidgetRef ref) {
    ref.read(leavesControllerProvider.notifier).discardDraft();
    AppToast.show(
      context,
      'تم التراجع عن التعديلات غير المرسلة.',
      type: AppToastType.info,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final profile = authState.profile;
    if (profile == null || profile.shift == null) {
      return const SizedBox.shrink();
    }

    final leavesState = ref.watch(leavesControllerProvider);
    final settings = ref.watch(appSettingsProvider);
    final leavesWindow = settings.leavesWindow;
    final shift = profile.shift!;
    final shiftMaxPerDay = shift.maxLeavesPerDay;
    final currentCycleKey = CycleHelper.getDefaultBookingCycleKey();
    final isCurrentCycle = leavesState.cycleKey == currentCycleKey;
    final cycleDays = CycleHelper.getCycleDays(leavesState.cycleKey);
    final mySavedLeaves = leavesState.myLeaves(profile.id);
    final fullDaysCount = leavesState.fullDaysCount(cycleDays, shiftMaxPerDay);
    final today = DateTime.now();

    // Build effective 4 quota slot items (saved non-removed + draft added, sorted)
    final quotaSlots = <QuotaSlotItem>[];
    for (final leave in mySavedLeaves) {
      if (!leavesState.draftRemovedDates.contains(leave.isoDate)) {
        quotaSlots.add(QuotaSlotItem(date: leave.leaveDate, isDraft: false));
      }
    }
    for (final iso in leavesState.draftAddedDates) {
      quotaSlots.add(
        QuotaSlotItem(date: CycleHelper.parseIsoDate(iso), isDraft: true),
      );
    }
    quotaSlots.sort((a, b) => a.date.compareTo(b.date));
    final hasThuOrFri = mySavedLeaves.any((l) => CycleHelper.isThuOrFri(l.leaveDate));

    return Column(
      children: [
        LeavesHeader(
          profile: profile,
          cycleKey: leavesState.cycleKey,
          isCurrentCycle: isCurrentCycle,
          isBusy: leavesState.isSubmitting,
          onPrevCycle: () =>
              _handleChangeCycle(context, ref, leavesState, -1),
          onNextCycle: () =>
              _handleChangeCycle(context, ref, leavesState, 1),
          onGoToCurrentCycle: () =>
              _handleGoToCurrentCycle(context, ref, leavesState),
          onLogout: () => _confirmLogout(context, ref),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.orange,
            backgroundColor: AppColors.white,
            onRefresh: () =>
                ref.read(leavesControllerProvider.notifier).refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                if (leavesState.isLoading)
                  const LeavesGridSkeleton()
                else ...[
                  if (leavesState.errorMessage != null) ...[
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
                              leavesState.errorMessage!,
                              style: const TextStyle(
                                color: AppColors.redText,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => ref
                                .read(leavesControllerProvider.notifier)
                                .refresh(),
                            child: const Text(
                              'تحديث',
                              style: TextStyle(color: AppColors.redText),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (leavesState.isEditing ||
                      leavesState.hasPendingChanges) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.black,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.orange, width: 1.4),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.edit_calendar_rounded,
                            color: AppColors.orange,
                            size: 20,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              leavesState.hasPendingChanges
                                  ? 'أنت الآن في وضع التعديل — اضغط «إرسال الإجازات» بالأسفل لتأكيد وحفظ اختياراتك.'
                                  : 'وضع التعديل مفعّل — اضغط على أي يوم للإضافة أو الإلغاء ثم اضغط إرسال.',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  CycleQuotaCard(
                    cycleKey: leavesState.cycleKey,
                    shiftName: shift.name,
                    maxPerDay: shiftMaxPerDay,
                    slots: quotaSlots,
                    fullDaysCount: fullDaysCount,
                    hasPendingChanges: leavesState.hasPendingChanges,
                    hasThuOrFri: hasThuOrFri,
                  ),
                  if (!leavesWindow.open) ...[
                    const SizedBox(height: 12),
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
                              leavesWindow.message,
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
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'أيام الدورة الكاملة',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${cycleDays.length} يوم',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LeavesLegend(
                    maxPerDay: shiftMaxPerDay,
                    showDraftItem: leavesState.draftAddedDates.isNotEmpty ||
                        leavesState.isEditing,
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: cycleDays.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final date = cycleDays[index];
                      final iso = CycleHelper.toIsoDate(date);
                      final isThuFri = CycleHelper.isThuOrFri(date);
                      final maxForDay = CycleHelper.maxLeavesForDate(
                        date,
                        shiftMaxPerDay,
                      );
                      final blockedDay = leavesState.blockedDayFor(date);
                      final dayLeaves = leavesState.leavesForDay(date);
                      LeaveRequestModel? myLeave;
                      for (final l in dayLeaves) {
                        if (l.employeeId == profile.id) {
                          myLeave = l;
                          break;
                        }
                      }

                      final otherLeaves = dayLeaves
                          .where((l) => l.employeeId != profile.id)
                          .toList();

                      final isDraftAdded =
                          leavesState.draftAddedDates.contains(iso);
                      final isDraftRemoved =
                          leavesState.draftRemovedDates.contains(iso);

                      final LeaveDayStatus status;
                      String? colleagueName;

                      if (blockedDay != null) {
                        status = LeaveDayStatus.blocked;
                      } else if (myLeave != null && isDraftRemoved) {
                        status = LeaveDayStatus.draftRemoved;
                      } else if (myLeave != null) {
                        status = LeaveDayStatus.mine;
                      } else if (isDraftAdded) {
                        status = LeaveDayStatus.draftAdded;
                      } else if (dayLeaves.length >= maxForDay) {
                        status = LeaveDayStatus.fullLocked;
                      } else if (otherLeaves.isNotEmpty) {
                        status = LeaveDayStatus.partial;
                        colleagueName =
                            leavesState.firstNameForLeave(otherLeaves.first);
                      } else {
                        status = LeaveDayStatus.available;
                      }

                      final isDisabled = status == LeaveDayStatus.blocked ||
                          status == LeaveDayStatus.fullLocked;

                      return LeaveDayCell(
                        date: date,
                        status: status,
                        bookedCount: dayLeaves.length,
                        maxPerDay: maxForDay,
                        isToday: CycleHelper.isSameDay(date, today),
                        isThuFri: isThuFri,
                        isSubmitting: leavesState.isSubmitting,
                        colleagueName: colleagueName,
                        blockedReason: blockedDay?.reason,
                        onTap: isDisabled
                            ? null
                            : () => _handleDayTap(
                                  context: context,
                                  ref: ref,
                                  date: date,
                                  status: status,
                                  bookedCount: dayLeaves.length,
                                  maxPerDay: maxForDay,
                                  isLeavesOpen: leavesWindow.open,
                                  closedMessage: leavesWindow.message,
                                ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  // Admin-only swap policy note (no swap button in employee app)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.swap_horiz_rounded,
                          color: AppColors.orange,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            AppConstants.swapNote,
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 12.5,
                              height: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  MyLeavesList(
                    mySavedLeaves: mySavedLeaves,
                    draftAddedDates: leavesState.draftAddedDates,
                    draftRemovedDates: leavesState.draftRemovedDates,
                    isEditing: leavesState.isEditing,
                    isSubmitting: leavesState.isSubmitting,
                    onStartEditing: () => ref
                        .read(leavesControllerProvider.notifier)
                        .startEditing(),
                    onToggleDate: (date) {
                      final res = ref
                          .read(leavesControllerProvider.notifier)
                          .toggleDayInDraft(date);
                      if (!res.success && res.message.isNotEmpty) {
                        AppToast.show(
                          context,
                          res.message,
                          type: AppToastType.warning,
                        );
                      }
                    },
                    onRestoreRemoved: (iso) {
                      final res = ref
                          .read(leavesControllerProvider.notifier)
                          .toggleDayInDraft(CycleHelper.parseIsoDate(iso));
                      if (!res.success && res.message.isNotEmpty) {
                        AppToast.show(
                          context,
                          res.message,
                          type: AppToastType.warning,
                        );
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        if (!leavesState.isLoading)
          LeavesActionBar(
            hasSavedLeaves: mySavedLeaves.isNotEmpty,
            savedCount: mySavedLeaves.length,
            effectiveCount: quotaSlots.length,
            addedCount: leavesState.pendingAddedCount,
            removedCount: leavesState.pendingRemovedCount,
            isEditing: leavesState.isEditing,
            isSubmitting: leavesState.isSubmitting,
            onEdit: () =>
                ref.read(leavesControllerProvider.notifier).startEditing(),
            onSubmit: () => _handleSubmit(context, ref),
            onDiscard: () => _handleDiscard(context, ref),
          ),
      ],
    );
  }
}
