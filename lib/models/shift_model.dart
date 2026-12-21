import '../core/constants/app_constants.dart';

class ShiftModel {
  const ShiftModel({
    required this.id,
    required this.name,
    required this.code,
    required this.startTime,
    required this.endTime,
    required this.maxLeavesPerDay,
    required this.sortOrder,
    this.createdAt,
  });

  final String id;
  final String name;
  final String code;
  final String startTime;
  final String endTime;
  final int maxLeavesPerDay;
  final int sortOrder;
  final DateTime? createdAt;

  String get timeRange => '$startTime - $endTime';
  String get fullLabel => '$name ($timeRange)';

  factory ShiftModel.fromJson(Map<String, dynamic> json) {
    return ShiftModel(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      code: (json['code'] as String?) ?? '',
      startTime: (json['start_time'] as String?) ?? '',
      endTime: (json['end_time'] as String?) ?? '',
      maxLeavesPerDay: (json['max_leaves_per_day'] as num?)?.toInt() ??
          AppConstants.defaultMaxLeavesPerDay,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}
