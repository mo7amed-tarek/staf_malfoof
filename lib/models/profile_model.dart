import '../core/utils/arabic_date_helper.dart';
import 'shift_model.dart';

class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.jobTitle,
    required this.role,
    required this.shiftId,
    required this.salary,
    required this.isActive,
    this.createdAt,
    this.shift,
  });

  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String jobTitle;
  final String role;
  final String? shiftId;
  final double salary;
  final bool isActive;
  final DateTime? createdAt;
  final ShiftModel? shift;

  bool get isAdmin => role == 'admin';
  bool get isEmployee => role == 'employee';
  String get firstName => ArabicDateHelper.firstName(fullName);
  String get initials => ArabicDateHelper.initials(fullName);

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final shiftRaw = json['shifts'];
    ShiftModel? parsedShift;
    if (shiftRaw is Map<String, dynamic>) {
      parsedShift = ShiftModel.fromJson(shiftRaw);
    }

    return ProfileModel(
      id: json['id'] as String,
      email: (json['email'] as String?) ?? '',
      fullName: (json['full_name'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      jobTitle: (json['job_title'] as String?) ?? 'موظف',
      role: (json['role'] as String?) ?? 'employee',
      shiftId: json['shift_id'] as String?,
      salary: _toDouble(json['salary']),
      isActive: (json['is_active'] as bool?) ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      shift: parsedShift,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}

class ColleagueSummary {
  const ColleagueSummary({
    required this.id,
    required this.fullName,
    this.jobTitle = '',
  });

  final String id;
  final String fullName;
  final String jobTitle;

  String get firstName => ArabicDateHelper.firstName(fullName);

  factory ColleagueSummary.fromJson(Map<String, dynamic> json) {
    return ColleagueSummary(
      id: json['id'] as String,
      fullName: (json['full_name'] as String?) ?? 'زميل',
      jobTitle: (json['job_title'] as String?) ?? '',
    );
  }
}
