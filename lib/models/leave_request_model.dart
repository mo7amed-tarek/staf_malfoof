import '../core/utils/cycle_helper.dart';

class LeaveRequestModel {
  const LeaveRequestModel({
    required this.id,
    required this.employeeId,
    required this.shiftId,
    required this.leaveDate,
    required this.cycleKey,
    required this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.employeeName,
  });

  final String id;
  final String employeeId;
  final String shiftId;
  final DateTime leaveDate;
  final String cycleKey;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? employeeName;

  String get isoDate => CycleHelper.toIsoDate(leaveDate);

  factory LeaveRequestModel.fromJson(
    Map<String, dynamic> json, {
    String? employeeName,
  }) {
    final profileRaw = json['profiles'];
    String? resolvedName = employeeName;
    if (resolvedName == null && profileRaw is Map<String, dynamic>) {
      resolvedName = profileRaw['full_name'] as String?;
    }

    return LeaveRequestModel(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      shiftId: json['shift_id'] as String,
      leaveDate: CycleHelper.parseIsoDate(json['leave_date'].toString()),
      cycleKey: (json['cycle_key'] as String?) ?? '',
      createdBy: (json['created_by'] as String?) ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      employeeName: resolvedName,
    );
  }
}
