import 'package:flutter_test/flutter_test.dart';
import 'package:malfoofstaf/core/utils/arabic_date_helper.dart';
import 'package:malfoofstaf/core/utils/cycle_helper.dart';
import 'package:malfoofstaf/core/utils/error_helper.dart';
import 'package:malfoofstaf/models/advance_request_model.dart';
import 'package:malfoofstaf/models/blocked_leave_day_model.dart';
import 'package:malfoofstaf/models/leave_request_model.dart';
import 'package:malfoofstaf/models/profile_model.dart';
import 'package:malfoofstaf/providers/leaves_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('CycleHelper', () {
    test('computes cycle_key correctly before and on/after day 26', () {
      expect(CycleHelper.getCycleKeyForDate(DateTime(2026, 11, 25)), '2026-11');
      expect(CycleHelper.getCycleKeyForDate(DateTime(2026, 11, 26)), '2026-12');
      expect(CycleHelper.getCycleKeyForDate(DateTime(2026, 12, 1)), '2026-12');
      expect(CycleHelper.getCycleKeyForDate(DateTime(2026, 12, 25)), '2026-12');
      expect(CycleHelper.getCycleKeyForDate(DateTime(2026, 12, 26)), '2027-01');
      expect(CycleHelper.getCycleKeyForDate(DateTime(2027, 1, 10)), '2027-01');
    });

    test('returns all days from 26th of previous month to 25th of cycle month',
        () {
      final days = CycleHelper.getCycleDays('2026-12');
      // Nov has 30 days: 26,27,28,29,30 (5 days) + Dec 1..25 (25 days) = 30 days
      expect(days.length, 30);
      expect(days.first, DateTime(2026, 11, 26));
      expect(days.last, DateTime(2026, 12, 25));
    });

    test('handles year rollover cleanly for January cycle', () {
      final days = CycleHelper.getCycleDays('2027-01');
      // Dec has 31 days: 26..31 (6 days) + Jan 1..25 (25 days) = 31 days
      expect(days.length, 31);
      expect(days.first, DateTime(2026, 12, 26));
      expect(days.last, DateTime(2027, 1, 25));
      expect(
        CycleHelper.formatCycleRange('2027-01'),
        '26 ديسمبر 2026 ← 25 يناير 2027',
      );
    });

    test('shifts cycle keys forward and backward across year boundary', () {
      expect(CycleHelper.shiftCycleKey('2026-12', 1), '2027-01');
      expect(CycleHelper.shiftCycleKey('2027-01', -1), '2026-12');
    });

    test('formats and parses ISO dates accurately', () {
      final dt = DateTime(2026, 11, 5);
      expect(CycleHelper.toIsoDate(dt), '2026-11-05');
      expect(CycleHelper.parseIsoDate('2026-11-05'), dt);
    });

    test('caps Thursday and Friday at 1 leave per shift', () {
      final thursday = DateTime(2026, 12, 17); // Thursday
      final friday = DateTime(2026, 12, 18); // Friday
      final saturday = DateTime(2026, 12, 19); // Saturday

      expect(CycleHelper.isThuOrFri(thursday), isTrue);
      expect(CycleHelper.isThuOrFri(friday), isTrue);
      expect(CycleHelper.isThuOrFri(saturday), isFalse);
      expect(CycleHelper.maxLeavesForDate(thursday, 2), 1);
      expect(CycleHelper.maxLeavesForDate(friday, 2), 1);
      expect(CycleHelper.maxLeavesForDate(saturday, 2), 2);
    });
  });

  group('ArabicDateHelper', () {
    test('formats currency and initials in Arabic', () {
      expect(ArabicDateHelper.formatCurrency(1500), '1,500 ج.م');
      expect(ArabicDateHelper.formatCurrency(500.5), '500.5 ج.م');
      expect(ArabicDateHelper.firstName('أحمد محمد علي'), 'أحمد');
      expect(ArabicDateHelper.initials('أحمد محمد علي'), 'أم');
    });

    test('formats Arabic dates without locale initialization', () {
      final date = DateTime(2026, 11, 28); // Saturday
      expect(ArabicDateHelper.formatDayMonth(date), '28 نوفمبر');
      expect(ArabicDateHelper.formatFullDate(date), '28 نوفمبر 2026');
    });
  });

  group('ErrorHelper', () {
    test('preserves Arabic Postgres trigger messages verbatim', () {
      const err = PostgrestException(
        message: 'اليوم مكتمل (3/2): لا يمكن تسجيل أكثر من موظفَين في نفس الشيفت',
      );
      expect(
        ErrorHelper.toArabicMessage(err),
        'اليوم مكتمل (3/2): لا يمكن تسجيل أكثر من موظفَين في نفس الشيفت',
      );
    });

    test('translates invalid login credentials to Arabic', () {
      const err = AuthException('Invalid login credentials');
      expect(
        ErrorHelper.toArabicMessage(err),
        contains('بيانات الدخول غير صحيحة'),
      );
    });
  });

  group('Models', () {
    test('parses ProfileModel with nested shift', () {
      final model = ProfileModel.fromJson({
        'id': 'u1',
        'email': 'emp@malfoof.com',
        'full_name': 'أحمد علي',
        'phone': '01000000000',
        'job_title': 'كاشير',
        'role': 'employee',
        'shift_id': 's1',
        'salary': '6500',
        'is_active': true,
        'shifts': {
          'id': 's1',
          'name': 'شيفت صباحي',
          'code': 'AM',
          'start_time': '09:00',
          'end_time': '17:00',
          'max_leaves_per_day': 2,
          'sort_order': 1,
        },
      });
      expect(model.isEmployee, isTrue);
      expect(model.salary, 6500);
      expect(model.shift?.fullLabel, 'شيفت صباحي (09:00 - 17:00)');
    });

    test('parses AdvanceRequestModel statuses correctly', () {
      final req = AdvanceRequestModel.fromJson({
        'id': 'a1',
        'employee_id': 'u1',
        'shift_id': 's1',
        'amount': 1500,
        'reason': 'ظروف طارئة',
        'status': 'rejected',
        'admin_note': 'غير متاح حالياً',
        'created_at': '2026-12-20T10:00:00Z',
      });
      expect(req.status, AdvanceStatus.rejected);
      expect(req.status.label, 'مرفوضة');
      expect(req.hasAdminNote, isTrue);
    });
  });

  group('LeavesState draft calculations', () {
    test('computes effective selected dates with add and remove', () {
      final state = LeavesState(
        cycleKey: '2026-12',
        leaves: [
          LeaveRequestModel(
            id: 'l1',
            employeeId: 'u1',
            shiftId: 's1',
            leaveDate: DateTime(2026, 11, 28),
            cycleKey: '2026-12',
            createdBy: 'u1',
          ),
          LeaveRequestModel(
            id: 'l2',
            employeeId: 'u1',
            shiftId: 's1',
            leaveDate: DateTime(2026, 12, 2),
            cycleKey: '2026-12',
            createdBy: 'u1',
          ),
        ],
        draftRemovedDates: const {'2026-11-28'},
        draftAddedDates: const {'2026-12-10', '2026-12-15'},
      );

      expect(state.hasPendingChanges, isTrue);
      expect(state.pendingAddedCount, 2);
      expect(state.pendingRemovedCount, 1);
      expect(state.effectiveSelectedCount('u1'), 3);
      expect(
        state.effectiveSelectedDates('u1'),
        [
          DateTime(2026, 12, 2),
          DateTime(2026, 12, 10),
          DateTime(2026, 12, 15),
        ],
      );
    });

    test('counts full Thu/Fri (1/1), regular (2/2), and blocked days without double counting', () {
      final cycleDays = CycleHelper.getCycleDays('2026-12');
      final thursday = DateTime(2026, 12, 17); // 1/1 -> full
      final saturday = DateTime(2026, 12, 19); // 2/2 -> full
      final sunday = DateTime(2026, 12, 20); // 1/2 -> NOT full
      final blockedDate = DateTime(2026, 12, 21); // blocked -> full

      final state = LeavesState(
        cycleKey: '2026-12',
        leaves: [
          LeaveRequestModel(
            id: 'l1',
            employeeId: 'u2',
            shiftId: 's1',
            leaveDate: thursday,
            cycleKey: '2026-12',
            createdBy: 'u2',
          ),
          LeaveRequestModel(
            id: 'l2',
            employeeId: 'u2',
            shiftId: 's1',
            leaveDate: saturday,
            cycleKey: '2026-12',
            createdBy: 'u2',
          ),
          LeaveRequestModel(
            id: 'l3',
            employeeId: 'u3',
            shiftId: 's1',
            leaveDate: saturday,
            cycleKey: '2026-12',
            createdBy: 'u3',
          ),
          LeaveRequestModel(
            id: 'l4',
            employeeId: 'u2',
            shiftId: 's1',
            leaveDate: sunday,
            cycleKey: '2026-12',
            createdBy: 'u2',
          ),
        ],
        blockedDays: [
          BlockedLeaveDayModel(
            id: 'b1',
            leaveDate: blockedDate,
            shiftId: null,
            reason: 'جرد سنوي',
          ),
          // Also block the already-full Thursday to ensure no double counting
          BlockedLeaveDayModel(
            id: 'b2',
            leaveDate: thursday,
            shiftId: 's1',
            reason: '',
          ),
        ],
      );

      expect(state.fullDaysCount(cycleDays, 2), 3); // Thu + Sat + Blocked Mon
      expect(
        state.blockedDayFor(blockedDate)?.displayMessage,
        'هذا اليوم غير متاح للإجازات (مغلق من الإدارة): جرد سنوي',
      );
      expect(
        state.blockedDayFor(thursday)?.displayMessage,
        'هذا اليوم غير متاح للإجازات (مغلق من الإدارة)',
      );
    });
  });
}
