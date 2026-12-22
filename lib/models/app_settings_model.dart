class AppSettingsModel {
  const AppSettingsModel({
    required this.id,
    required this.leavesEnabled,
    this.leavesOpensAt,
    this.leavesClosesAt,
    required this.leavesClosedMessage,
    required this.advancesEnabled,
    this.advancesOpensAt,
    this.advancesClosesAt,
    required this.advancesClosedMessage,
    required this.maxAdvanceAmount,
  });

  final int id;
  final bool leavesEnabled;
  final DateTime? leavesOpensAt;
  final DateTime? leavesClosesAt;
  final String leavesClosedMessage;
  final bool advancesEnabled;
  final DateTime? advancesOpensAt;
  final DateTime? advancesClosesAt;
  final String advancesClosedMessage;
  final double maxAdvanceAmount;

  factory AppSettingsModel.defaults() {
    return const AppSettingsModel(
      id: 1,
      leavesEnabled: true,
      leavesClosedMessage: '',
      advancesEnabled: true,
      advancesClosedMessage: '',
      maxAdvanceAmount: 0,
    );
  }

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) {
    return AppSettingsModel(
      id: (json['id'] as num?)?.toInt() ?? 1,
      leavesEnabled: json['leaves_enabled'] as bool? ?? true,
      leavesOpensAt: _parseDate(json['leaves_opens_at']),
      leavesClosesAt: _parseDate(json['leaves_closes_at']),
      leavesClosedMessage: (json['leaves_closed_message'] as String?) ?? '',
      advancesEnabled: json['advances_enabled'] as bool? ?? true,
      advancesOpensAt: _parseDate(json['advances_opens_at']),
      advancesClosesAt: _parseDate(json['advances_closes_at']),
      advancesClosedMessage:
          (json['advances_closed_message'] as String?) ?? '',
      maxAdvanceAmount: (json['max_advance_amount'] as num?)?.toDouble() ?? 0,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  ({bool open, String message}) get leavesWindow => evaluateWindow(
        enabled: leavesEnabled,
        opensAt: leavesOpensAt,
        closesAt: leavesClosesAt,
        closedMessage: leavesClosedMessage,
        defaultClosed: 'حجز الإجازات مغلق حالياً',
        defaultNotOpened: 'لم يبدأ موعد حجز الإجازات بعد',
        defaultEnded: 'انتهى موعد حجز الإجازات',
      );

  ({bool open, String message}) get advancesWindow => evaluateWindow(
        enabled: advancesEnabled,
        opensAt: advancesOpensAt,
        closesAt: advancesClosesAt,
        closedMessage: advancesClosedMessage,
        defaultClosed: 'طلبات السلف مغلقة حالياً',
        defaultNotOpened: 'لم يبدأ موعد طلبات السلف بعد',
        defaultEnded: 'انتهى موعد طلبات السلف',
      );
}

({bool open, String message}) evaluateWindow({
  required bool enabled,
  DateTime? opensAt,
  DateTime? closesAt,
  required String closedMessage,
  required String defaultClosed,
  required String defaultNotOpened,
  required String defaultEnded,
}) {
  if (!enabled) {
    return (
      open: false,
      message: closedMessage.isNotEmpty ? closedMessage : defaultClosed,
    );
  }
  final now = DateTime.now().toUtc();
  if (opensAt != null && now.isBefore(opensAt.toUtc())) {
    return (
      open: false,
      message: closedMessage.isNotEmpty ? closedMessage : defaultNotOpened,
    );
  }
  if (closesAt != null && now.isAfter(closesAt.toUtc())) {
    return (
      open: false,
      message: closedMessage.isNotEmpty ? closedMessage : defaultEnded,
    );
  }
  return (open: true, message: '');
}
