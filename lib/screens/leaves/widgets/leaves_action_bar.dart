import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class LeavesActionBar extends StatelessWidget {
  const LeavesActionBar({
    super.key,
    required this.hasSavedLeaves,
    required this.savedCount,
    required this.effectiveCount,
    required this.addedCount,
    required this.removedCount,
    required this.isEditing,
    required this.isSubmitting,
    required this.onEdit,
    required this.onSubmit,
    required this.onDiscard,
  });

  final bool hasSavedLeaves;
  final int savedCount;
  final int effectiveCount;
  final int addedCount;
  final int removedCount;
  final bool isEditing;
  final bool isSubmitting;
  final VoidCallback onEdit;
  final VoidCallback onSubmit;
  final VoidCallback onDiscard;

  bool get hasPendingChanges => addedCount > 0 || removedCount > 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    // Case 1: Saved leaves exist and user is NOT editing & has no pending changes
    if (hasSavedLeaves && !isEditing && !hasPendingChanges) {
      return Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.orangeSoft,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.orangeBorder),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: AppColors.orange,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'تم إرسال $savedCount من 4 أيام',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'لو اتلغبطت تقدر تعدل أيامك',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: isSubmitting ? null : onEdit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.black,
              foregroundColor: AppColors.white,
              minimumSize: const Size(0, 46),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            icon: const Icon(Icons.edit_calendar_rounded, size: 18),
            label: const Text('تعديل الأيام'),
          ),
        ],
      );
    }

    // Case 2: Pending unsent changes (new days picked and/or saved days removed)
    if (hasPendingChanges) {
      final summaryParts = <String>[];
      if (addedCount > 0) summaryParts.add('+$addedCount جديدة');
      if (removedCount > 0) summaryParts.add('-$removedCount ملغاة');
      final summaryText = summaryParts.join(' • ');

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.pending_actions_rounded,
                size: 16,
                color: AppColors.orangeDarkInk,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'تعديلات غير مرسلة ($summaryText) • الإجمالي: $effectiveCount/4',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.orangeDarkInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: isSubmitting ? null : onSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    disabledBackgroundColor:
                        AppColors.orange.withValues(alpha: 0.6),
                    foregroundColor: AppColors.white,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.3,
                            color: AppColors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 18),
                  label: Text(
                    isSubmitting
                        ? 'جاري الإرسال...'
                        : hasSavedLeaves
                            ? 'حفظ وإرسال التعديل'
                            : 'إرسال الإجازات',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: isSubmitting ? null : onDiscard,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text('تراجع'),
              ),
            ],
          ),
        ],
      );
    }

    // Case 3: Edit mode active with no changes yet, OR no saved leaves yet
    if (isEditing) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'اضغط على أي يوم للإضافة أو الإزالة ثم اضغط إرسال',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  icon: const Icon(Icons.send_rounded, size: 16),
                  label: const Text('إرسال الإجازات'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: isSubmitting ? null : onDiscard,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: const Text('إلغاء'),
              ),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        const Expanded(
          child: Text(
            'اختر أيام إجازتك (حتى 4 أيام) ثم اضغط إرسال الإجازات',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton.icon(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          icon: const Icon(Icons.send_rounded, size: 16),
          label: const Text('إرسال الإجازات'),
        ),
      ],
    );
  }
}
