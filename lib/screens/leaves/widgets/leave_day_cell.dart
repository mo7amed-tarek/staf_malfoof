import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_date_helper.dart';

enum LeaveDayStatus {
  available, // 0/2 or 0/1 (Thu/Fri)
  partial, // 1/2 (colleague booked, still open on regular days)
  mine, // current employee SAVED & SENT day (even if 2/2 or 1/1)
  draftAdded, // selected locally, NOT sent yet
  draftRemoved, // saved day marked for deletion on submit
  fullLocked, // 2/2 (or 1/1 on Thu/Fri) by other colleagues
  blocked, // closed by admin via public.blocked_leave_days
}

class LeaveDayCell extends StatelessWidget {
  const LeaveDayCell({
    super.key,
    required this.date,
    required this.status,
    required this.bookedCount,
    required this.maxPerDay,
    required this.isToday,
    required this.isThuFri,
    required this.isSubmitting,
    this.colleagueName,
    this.blockedReason,
    required this.onTap,
  });

  final DateTime date;
  final LeaveDayStatus status;
  final int bookedCount;
  final int maxPerDay;
  final bool isToday;
  final bool isThuFri;
  final bool isSubmitting;
  final String? colleagueName;
  final String? blockedReason;

  /// Null disables the cell completely (used for blocked & full-locked days).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = switch (status) {
      LeaveDayStatus.available => (
          bg: AppColors.white,
          border: isToday
              ? AppColors.black
              : isThuFri
                  ? AppColors.black.withValues(alpha: 0.28)
                  : AppColors.border,
          borderWidth: isToday ? 2.0 : (isThuFri ? 1.2 : 1.0),
          dayColor: AppColors.textPrimary,
          subColor: AppColors.textSecondary,
          badgeBg: isThuFri ? AppColors.black : AppColors.canvas,
          badgeText: isThuFri ? AppColors.white : AppColors.textSecondary,
        ),
      LeaveDayStatus.partial => (
          bg: AppColors.orangeLightBg,
          border: isToday ? AppColors.black : AppColors.orangeBorder,
          borderWidth: isToday ? 2.0 : 1.3,
          dayColor: AppColors.textPrimary,
          subColor: AppColors.orangeDarkInk,
          badgeBg: AppColors.orangeSoft,
          badgeText: AppColors.orangeDarkInk,
        ),
      LeaveDayStatus.mine => (
          bg: AppColors.orange,
          border: isToday ? AppColors.black : AppColors.orangePressed,
          borderWidth: isToday ? 2.2 : 1.2,
          dayColor: AppColors.white,
          subColor: AppColors.white,
          badgeBg: AppColors.white.withValues(alpha: 0.22),
          badgeText: AppColors.white,
        ),
      LeaveDayStatus.draftAdded => (
          bg: AppColors.black,
          border: AppColors.orange,
          borderWidth: 2.2,
          dayColor: AppColors.white,
          subColor: const Color(0xFFE4E4E7),
          badgeBg: AppColors.orange,
          badgeText: AppColors.white,
        ),
      LeaveDayStatus.draftRemoved => (
          bg: AppColors.redSoft.withValues(alpha: 0.55),
          border: AppColors.redBorder,
          borderWidth: 1.6,
          dayColor: AppColors.redText,
          subColor: AppColors.redText,
          badgeBg: AppColors.white,
          badgeText: AppColors.redText,
        ),
      LeaveDayStatus.fullLocked || LeaveDayStatus.blocked => (
          bg: AppColors.redSoft,
          border: isToday ? AppColors.black : AppColors.redBorder,
          borderWidth: isToday ? 2.0 : 1.2,
          dayColor: AppColors.redText,
          subColor: AppColors.redText,
          badgeBg: AppColors.redBorder.withValues(alpha: 0.28),
          badgeText: AppColors.redText,
        ),
    };

    final displayCount = switch (status) {
      LeaveDayStatus.draftAdded => bookedCount + 1,
      LeaveDayStatus.draftRemoved => (bookedCount - 1).clamp(0, maxPerDay),
      _ => bookedCount,
    };

    final effectiveOnTap = (isSubmitting ||
            status == LeaveDayStatus.blocked ||
            status == LeaveDayStatus.fullLocked)
        ? null
        : onTap;

    return Material(
      color: style.bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: effectiveOnTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: style.border,
              width: style.borderWidth,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      ArabicDateHelper.weekdayShort(date.weekday),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: status == LeaveDayStatus.available && isThuFri
                            ? AppColors.black
                            : style.subColor,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  _buildTopBadge(
                    displayCount: displayCount,
                    badgeBg: style.badgeBg,
                    badgeText: style.badgeText,
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: style.dayColor,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      height: 1.05,
                      decoration: status == LeaveDayStatus.draftRemoved
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: AppColors.redSolid,
                      decorationThickness: 2.2,
                    ),
                  ),
                  Text(
                    ArabicDateHelper.monthName(date.month),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: style.subColor,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
              _buildBottomStatus(style.subColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBadge({
    required int displayCount,
    required Color badgeBg,
    required Color badgeText,
  }) {
    if (status == LeaveDayStatus.blocked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.block_rounded, size: 9, color: badgeText),
            const SizedBox(width: 2),
            Text(
              'مغلق',
              style: TextStyle(
                color: badgeText,
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$displayCount/$maxPerDay',
        style: TextStyle(
          color: badgeText,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildBottomStatus(Color textColor) {
    switch (status) {
      case LeaveDayStatus.available:
        return Text(
          isToday ? 'اليوم' : 'متاح',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isToday ? AppColors.black : AppColors.textMuted,
            fontSize: 10,
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
          ),
        );
      case LeaveDayStatus.partial:
        return Text(
          colleagueName ?? 'زميل',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        );
      case LeaveDayStatus.mine:
        return const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'إجازتك',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 2),
            Icon(Icons.check_rounded, color: AppColors.white, size: 12),
          ],
        );
      case LeaveDayStatus.draftAdded:
        return const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.circle, color: AppColors.orange, size: 6),
            SizedBox(width: 3),
            Flexible(
              child: Text(
                'لم يُرسل',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.orange,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      case LeaveDayStatus.draftRemoved:
        return const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'سيُحذف',
              style: TextStyle(
                color: AppColors.redText,
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 2),
            Icon(Icons.undo_rounded, color: AppColors.redText, size: 11),
          ],
        );
      case LeaveDayStatus.fullLocked:
        return const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'مكتمل',
              style: TextStyle(
                color: AppColors.redText,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 2),
            Icon(Icons.lock_rounded, color: AppColors.redText, size: 11),
          ],
        );
      case LeaveDayStatus.blocked:
        final reasonText = blockedReason?.trim() ?? '';
        return Text(
          reasonText.isNotEmpty ? reasonText : 'مغلق',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.redText,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
          ),
        );
    }
  }
}
