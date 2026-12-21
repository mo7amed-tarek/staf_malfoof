import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/advance_request_model.dart';

class AdvanceStatusBadge extends StatelessWidget {
  const AdvanceStatusBadge({
    super.key,
    required this.status,
  });

  final AdvanceStatus status;

  @override
  Widget build(BuildContext context) {
    final ({Color bg, Color border, Color text, IconData icon}) style =
        switch (status) {
      AdvanceStatus.pending => (
          bg: AppColors.orangeSoft,
          border: AppColors.orangeBorder,
          text: AppColors.orangeDarkInk,
          icon: Icons.hourglass_top_rounded,
        ),
      AdvanceStatus.approved => (
          bg: AppColors.black,
          border: AppColors.black,
          text: AppColors.white,
          icon: Icons.check_circle_rounded,
        ),
      AdvanceStatus.rejected => (
          bg: AppColors.redSoft,
          border: AppColors.redBorder,
          text: AppColors.redText,
          icon: Icons.cancel_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 14, color: style.text),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: style.text,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
