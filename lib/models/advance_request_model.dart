enum AdvanceStatus {
  pending,
  approved,
  rejected;

  static AdvanceStatus fromString(String value) {
    switch (value) {
      case 'approved':
        return AdvanceStatus.approved;
      case 'rejected':
        return AdvanceStatus.rejected;
      case 'pending':
      default:
        return AdvanceStatus.pending;
    }
  }

  String get dbValue => name;

  String get label {
    switch (this) {
      case AdvanceStatus.pending:
        return 'قيد الانتظار';
      case AdvanceStatus.approved:
        return 'تمت الموافقة';
      case AdvanceStatus.rejected:
        return 'مرفوضة';
    }
  }
}

class AdvanceRequestModel {
  const AdvanceRequestModel({
    required this.id,
    required this.employeeId,
    required this.shiftId,
    required this.amount,
    required this.reason,
    required this.status,
    required this.adminNote,
    this.reviewedBy,
    this.reviewedAt,
    required this.createdAt,
  });

  final String id;
  final String employeeId;
  final String shiftId;
  final double amount;
  final String reason;
  final AdvanceStatus status;
  final String adminNote;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime createdAt;

  bool get hasAdminNote => adminNote.trim().isNotEmpty;

  factory AdvanceRequestModel.fromJson(Map<String, dynamic> json) {
    return AdvanceRequestModel(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      shiftId: json['shift_id'] as String,
      amount: _toDouble(json['amount']),
      reason: (json['reason'] as String?) ?? '',
      status: AdvanceStatus.fromString((json['status'] as String?) ?? 'pending'),
      adminNote: (json['admin_note'] as String?) ?? '',
      reviewedBy: json['reviewed_by'] as String?,
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.tryParse(json['reviewed_at'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}
