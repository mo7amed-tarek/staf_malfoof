import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/cycle_helper.dart';
import '../../../models/profile_model.dart';

class LeavesHeader extends StatelessWidget {
  const LeavesHeader({
    super.key,
    required this.profile,
    required this.cycleKey,
    required this.isCurrentCycle,
    required this.isBusy,
    required this.onPrevCycle,
    required this.onNextCycle,
    required this.onGoToCurrentCycle,
    required this.onLogout,
  });

  final ProfileModel profile;
  final String cycleKey;
  final bool isCurrentCycle;
  final bool isBusy;
  final VoidCallback onPrevCycle;
  final VoidCallback onNextCycle;
  final VoidCallback onGoToCurrentCycle;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final shift = profile.shift;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      profile.initials,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أهلاً، ${profile.firstName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (shift != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.blackSecondary,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.blackBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  color: AppColors.orange,
                                  size: 13,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    shift.fullLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFFE4E4E7),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.blackSecondary,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: onLogout,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.blackBorder),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Cycle Switcher
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.blackSecondary,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.blackBorder),
                ),
                child: Row(
                  children: [
                    _CycleArrowButton(
                      icon: Icons.chevron_right_rounded,
                      tooltip: 'الدورة السابقة',
                      onTap: isBusy ? null : onPrevCycle,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'دورة ${CycleHelper.formatCycleTitle(cycleKey)}',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            CycleHelper.formatCycleRange(cycleKey),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFA1A1AA),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _CycleArrowButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: 'الدورة التالية',
                      onTap: isBusy ? null : onNextCycle,
                    ),
                  ],
                ),
              ),
              if (!isCurrentCycle) ...[
                const SizedBox(height: 10),
                Center(
                  child: InkWell(
                    onTap: isBusy ? null : onGoToCurrentCycle,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.orange.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.orange.withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.today_rounded,
                            color: AppColors.orange,
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'العودة لدورة الحجز القادمة',
                            style: TextStyle(
                              color: AppColors.orange,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CycleArrowButton extends StatelessWidget {
  const _CycleArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppColors.blackBorder),
            ),
            child: Icon(
              icon,
              color: onTap == null ? const Color(0xFF52525B) : AppColors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
