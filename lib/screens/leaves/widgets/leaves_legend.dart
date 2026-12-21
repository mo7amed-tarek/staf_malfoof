import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class LeavesLegend extends StatelessWidget {
  const LeavesLegend({
    super.key,
    required this.maxPerDay,
    this.showDraftItem = false,
  });

  final int maxPerDay;
  final bool showDraftItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.start,
          children: [
            const _LegendItem(
              bg: AppColors.white,
              border: AppColors.border,
              label: 'متاح',
            ),
            _LegendItem(
              bg: AppColors.orangeLightBg,
              border: AppColors.orangeBorder,
              label: '1/$maxPerDay متبقي مكان',
            ),
            const _LegendItem(
              bg: AppColors.orange,
              border: AppColors.orange,
              label: 'إجازتك (مُرسلة)',
            ),
            if (showDraftItem)
              const _LegendItem(
                bg: AppColors.black,
                border: AppColors.orange,
                label: 'مختار (لم يُرسل)',
              ),
            const _LegendItem(
              bg: AppColors.redSoft,
              border: AppColors.redBorder,
              label: 'مكتمل / مغلق',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.black,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: AppColors.orange,
              ),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'الخميس والجمعة: موظف واحد فقط من كل شيفت (1/1)',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.bg,
    required this.border,
    required this.label,
  });

  final Color bg;
  final Color border;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: border, width: 1.5),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
