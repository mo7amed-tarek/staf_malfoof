import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic_date_helper.dart';
import '../../../models/advance_request_model.dart';
import '../../../widgets/status_badge.dart';

class AdvanceRequestTile extends StatelessWidget {
  const AdvanceRequestTile({
    super.key,
    required this.request,
  });

  final AdvanceRequestModel request;

  @override
  Widget build(BuildContext context) {
    final borderColor = switch (request.status) {
      AdvanceStatus.pending => AppColors.orangeBorder,
      AdvanceStatus.approved => AppColors.border,
      AdvanceStatus.rejected => AppColors.redBorder,
    };

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ArabicDateHelper.formatCurrency(request.amount),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              AdvanceStatusBadge(status: request.status),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 5),
              Text(
                ArabicDateHelper.formatDateTime(request.createdAt),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          if (request.reason.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                request.reason.trim(),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          if (request.hasAdminNote) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: request.status == AdvanceStatus.rejected
                    ? AppColors.redSoft
                    : AppColors.orangeSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: request.status == AdvanceStatus.rejected
                      ? AppColors.redBorder
                      : AppColors.orangeBorder,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.forum_outlined,
                    size: 16,
                    color: request.status == AdvanceStatus.rejected
                        ? AppColors.redText
                        : AppColors.orangeDarkInk,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontFamily:
                              Theme.of(context).textTheme.bodyMedium?.fontFamily,
                          fontSize: 12.5,
                          height: 1.45,
                          color: request.status == AdvanceStatus.rejected
                              ? AppColors.redText
                              : AppColors.orangeDarkInk,
                        ),
                        children: [
                          const TextSpan(
                            text: 'رد الأدمن: ',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(
                            text: request.adminNote.trim(),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
