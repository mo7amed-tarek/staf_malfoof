import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_date_helper.dart';
import '../../../core/utils/cycle_helper.dart';
import '../../../models/leave_request_model.dart';

class MyLeavesList extends StatelessWidget {
  const MyLeavesList({
    super.key,
    required this.mySavedLeaves,
    required this.draftAddedDates,
    required this.draftRemovedDates,
    required this.isEditing,
    required this.isSubmitting,
    required this.onStartEditing,
    required this.onToggleDate,
    required this.onRestoreRemoved,
  });

  final List<LeaveRequestModel> mySavedLeaves;
  final Set<String> draftAddedDates;
  final Set<String> draftRemovedDates;
  final bool isEditing;
  final bool isSubmitting;
  final VoidCallback onStartEditing;
  final ValueChanged<DateTime> onToggleDate;
  final ValueChanged<String> onRestoreRemoved;

  @override
  Widget build(BuildContext context) {
    // Build unified sorted display entries
    final entries = <_LeaveSummaryEntry>[];
    for (final saved in mySavedLeaves) {
      entries.add(
        _LeaveSummaryEntry(
          date: saved.leaveDate,
          iso: saved.isoDate,
          kind: draftRemovedDates.contains(saved.isoDate)
              ? _EntryKind.removed
              : _EntryKind.saved,
          updatedByAdmin: saved.updatedAt != null,
        ),
      );
    }
    for (final iso in draftAddedDates) {
      entries.add(
        _LeaveSummaryEntry(
          date: CycleHelper.parseIsoDate(iso),
          iso: iso,
          kind: _EntryKind.added,
          updatedByAdmin: false,
        ),
      );
    }
    entries.sort((a, b) => a.date.compareTo(b.date));

    final hasPending =
        draftAddedDates.isNotEmpty || draftRemovedDates.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.event_available_rounded,
                color: AppColors.orange,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ملخص أيامك في هذه الدورة',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (mySavedLeaves.isNotEmpty && !isEditing && !hasPending)
                SizedBox(
                  height: 32,
                  child: OutlinedButton.icon(
                    onPressed: isSubmitting ? null : onStartEditing,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.black,
                      side: const BorderSide(color: AppColors.black),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 32),
                    ),
                    icon: const Icon(Icons.edit_rounded, size: 14),
                    label: const Text(
                      'تعديل',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              else
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: hasPending
                        ? AppColors.orangeSoft
                        : AppColors.canvas,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: hasPending
                          ? AppColors.orangeBorder
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    hasPending
                        ? 'بانتظار الإرسال'
                        : '${mySavedLeaves.length} أيام',
                    style: TextStyle(
                      color: hasPending
                          ? AppColors.orangeDarkInk
                          : AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'لم تحدد أي يوم إجازة في هذه الدورة بعد.\nاختار الأيام المتاحة من التقويم ثم اضغط «إرسال الإجازات».',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            )
          else
            Column(
              children: List.generate(entries.length, (index) {
                final entry = entries[index];
                final style = switch (entry.kind) {
                  _EntryKind.saved => (
                      bg: AppColors.orangeLightBg,
                      border: AppColors.orangeBorder,
                      badgeBg: AppColors.orange,
                      subtitle: entry.updatedByAdmin
                          ? 'مُرسلة • تم تعديل اليوم من الأدمن'
                          : 'تم الإرسال ✓',
                      subtitleColor: AppColors.orangeDarkInk,
                      actionLabel: 'إلغاء',
                      isRestore: false,
                    ),
                  _EntryKind.added => (
                      bg: AppColors.canvas,
                      border: AppColors.black,
                      badgeBg: AppColors.black,
                      subtitle: 'جديد • لم يُرسل بعد',
                      subtitleColor: AppColors.textPrimary,
                      actionLabel: 'حذف',
                      isRestore: false,
                    ),
                  _EntryKind.removed => (
                      bg: AppColors.redSoft.withValues(alpha: 0.5),
                      border: AppColors.redBorder,
                      badgeBg: AppColors.redSolid,
                      subtitle: 'سيُحذف عند الضغط على حفظ وإرسال',
                      subtitleColor: AppColors.redText,
                      actionLabel: 'تراجع',
                      isRestore: true,
                    ),
                };

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == entries.length - 1 ? 0 : 8,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: style.bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: style.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: style.badgeBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${entry.date.day}',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ArabicDateHelper.formatWeekdayFullDate(
                                  entry.date,
                                ),
                                style: TextStyle(
                                  color: entry.kind == _EntryKind.removed
                                      ? AppColors.redText
                                      : AppColors.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  decoration: entry.kind == _EntryKind.removed
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              Text(
                                style.subtitle,
                                style: TextStyle(
                                  color: style.subtitleColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          height: 34,
                          child: OutlinedButton(
                            onPressed: isSubmitting
                                ? null
                                : () => style.isRestore
                                    ? onRestoreRemoved(entry.iso)
                                    : onToggleDate(entry.date),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.white,
                              foregroundColor: style.isRestore
                                  ? AppColors.black
                                  : AppColors.redText,
                              side: BorderSide(
                                color: style.isRestore
                                    ? AppColors.border
                                    : AppColors.redBorder,
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              minimumSize: const Size(0, 34),
                            ),
                            child: Text(
                              style.actionLabel,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

enum _EntryKind { saved, added, removed }

class _LeaveSummaryEntry {
  const _LeaveSummaryEntry({
    required this.date,
    required this.iso,
    required this.kind,
    required this.updatedByAdmin,
  });

  final DateTime date;
  final String iso;
  final _EntryKind kind;
  final bool updatedByAdmin;
}
