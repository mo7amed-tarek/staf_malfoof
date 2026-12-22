import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_date_helper.dart';
import '../../../core/utils/cycle_helper.dart';

class QuotaSlotItem {
  const QuotaSlotItem({
    required this.date,
    required this.isDraft,
  });

  final DateTime date;
  final bool isDraft;
}

class CycleQuotaCard extends StatelessWidget {
  const CycleQuotaCard({
    super.key,
    required this.cycleKey,
    required this.shiftName,
    required this.maxPerDay,
    required this.slots,
    required this.fullDaysCount,
    required this.hasPendingChanges,
    required this.hasThuOrFri,
  });

  final String cycleKey;
  final String shiftName;
  final int maxPerDay;
  final List<QuotaSlotItem> slots;
  final int fullDaysCount;
  final bool hasPendingChanges;
  final bool hasThuOrFri;

  @override
  Widget build(BuildContext context) {
    final used = slots.length;
    final remaining = (AppConstants.maxLeavesPerCycle - used)
        .clamp(0, AppConstants.maxLeavesPerCycle);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasPendingChanges ? AppColors.orange : AppColors.border,
          width: hasPendingChanges ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رصيد إجازاتك في دورة ${CycleHelper.formatCycleTitle(cycleKey)}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'اخترت $used من ${AppConstants.maxLeavesPerCycle} أيام',
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: hasPendingChanges
                      ? AppColors.black
                      : remaining == 0
                          ? AppColors.black
                          : AppColors.orangeSoft,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: hasPendingChanges
                        ? AppColors.orange
                        : remaining == 0
                            ? AppColors.black
                            : AppColors.orangeBorder,
                  ),
                ),
                child: Text(
                  hasPendingChanges
                      ? 'بانتظار الإرسال'
                      : remaining == 0
                          ? 'مكتمل الرصيد'
                          : 'متبقي $remaining',
                  style: TextStyle(
                    color: hasPendingChanges
                        ? AppColors.orange
                        : remaining == 0
                            ? AppColors.white
                            : AppColors.orangeDarkInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // 4 horizontal quota slots
          Row(
            children: List.generate(AppConstants.maxLeavesPerCycle, (index) {
              final hasSlot = index < slots.length;
              final item = hasSlot ? slots[index] : null;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: index == AppConstants.maxLeavesPerCycle - 1 ? 0 : 7,
                  ),
                  child: hasSlot
                      ? _FilledSlot(
                          day: item!.date.day.toString(),
                          month: ArabicDateHelper.monthName(item.date.month),
                          isDraft: item.isDraft,
                        )
                      : _EmptyDashedSlot(label: 'يوم ${index + 1}'),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.groups_2_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'الحد الأقصى في $shiftName: $maxPerDay/يوم (الخميس والجمعة: 1)',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.redSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.redBorder),
                ),
                child: Text(
                  'مكتمل: $fullDaysCount يوم',
                  style: const TextStyle(
                    color: AppColors.redText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                hasThuOrFri
                    ? Icons.event_busy_rounded
                    : Icons.event_available_rounded,
                size: 16,
                color: hasThuOrFri
                    ? AppColors.redText
                    : const Color(0xFF16A34A),
              ),
              const SizedBox(width: 6),
              Text(
                hasThuOrFri
                    ? 'الخميس/الجمعة: 1 فقط (استخدمته)'
                    : 'الخميس/الجمعة: 1 فقط (متاح)',
                style: TextStyle(
                  color: hasThuOrFri
                      ? AppColors.redText
                      : const Color(0xFF16A34A),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilledSlot extends StatelessWidget {
  const _FilledSlot({
    required this.day,
    required this.month,
    required this.isDraft,
  });

  final String day;
  final String month;
  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      decoration: BoxDecoration(
        color: isDraft ? AppColors.black : AppColors.orange,
        borderRadius: BorderRadius.circular(12),
        border: isDraft
            ? Border.all(color: AppColors.orange, width: 1.8)
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            month,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (isDraft)
            const Text(
              'غير مرسل',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.orange,
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyDashedSlot extends StatelessWidget {
  const _EmptyDashedSlot({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedBorderPainter(
        color: AppColors.border,
        radius: 12,
      ),
      child: Container(
        height: 58,
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
