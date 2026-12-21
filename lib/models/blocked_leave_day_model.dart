import '../core/utils/cycle_helper.dart';

class BlockedLeaveDayModel {
  const BlockedLeaveDayModel({
    required this.id,
    required this.leaveDate,
    this.shiftId,
    this.reason = '',
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final DateTime leaveDate;

  /// Null means blocked for ALL shifts; non-null means blocked for this shift only.
  final String? shiftId;
  final String reason;
  final String? createdBy;
  final DateTime? createdAt;

  String get isoDate => CycleHelper.toIsoDate(leaveDate);
  bool get blocksAllShifts => shiftId == null;
  bool get hasReason => reason.trim().isNotEmpty;

  String get displayMessage => hasReason
      ? 'هذا اليوم غير متاح للإجازات (مغلق من الإدارة): ${reason.trim()}'
      : 'هذا اليوم غير متاح للإجازات (مغلق من الإدارة)';

  factory BlockedLeaveDayModel.fromJson(Map<String, dynamic> json) {
    return BlockedLeaveDayModel(
      id: json['id'] as String,
      leaveDate: CycleHelper.parseIsoDate(json['leave_date'].toString()),
      shiftId: json['shift_id'] as String?,
      reason: (json['reason'] as String?) ?? '',
      createdBy: json['created_by'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}
