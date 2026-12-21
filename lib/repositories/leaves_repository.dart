import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/cycle_helper.dart';
import '../models/blocked_leave_day_model.dart';
import '../models/leave_request_model.dart';
import '../models/profile_model.dart';

class LeavesRepository {
  LeavesRepository(this._client);

  final SupabaseClient _client;

  /// Fetches colleagues in the same shift (enforced by RLS `profiles_select`).
  Future<Map<String, ColleagueSummary>> fetchShiftColleagues(
    String shiftId,
  ) async {
    final rows = await _client
        .from('profiles')
        .select('id, full_name, job_title')
        .eq('shift_id', shiftId);

    final map = <String, ColleagueSummary>{};
    for (final row in rows) {
      final colleague = ColleagueSummary.fromJson(row);
      map[colleague.id] = colleague;
    }
    return map;
  }

  /// Fetches all leave requests for the user's shift within a cycle (`YYYY-MM`).
  Future<List<LeaveRequestModel>> fetchShiftLeavesForCycle({
    required String shiftId,
    required String cycleKey,
    Map<String, ColleagueSummary>? colleagues,
  }) async {
    final rows = await _client
        .from('leave_requests')
        .select(
          'id, employee_id, shift_id, leave_date, cycle_key, created_by, created_at, updated_at',
        )
        .eq('shift_id', shiftId)
        .eq('cycle_key', cycleKey)
        .order('leave_date', ascending: true);

    return rows.map((row) {
      final empId = row['employee_id'] as String;
      return LeaveRequestModel.fromJson(
        row,
        employeeName: colleagues?[empId]?.fullName,
      );
    }).toList();
  }

  /// Fetches admin-blocked leave days matching the user's shift or global (`shift_id IS NULL`).
  Future<List<BlockedLeaveDayModel>> fetchBlockedDays(String shiftId) async {
    final rows = await _client
        .from('blocked_leave_days')
        .select('id, leave_date, shift_id, reason, created_by, created_at')
        .or('shift_id.is.null,shift_id.eq.$shiftId')
        .order('leave_date', ascending: true);

    return rows.map(BlockedLeaveDayModel.fromJson).toList();
  }

  /// Inserts a new leave request for the current employee.
  /// Postgres triggers validate blocked days, Thu/Fri 1/1, normal 2/2, & max 4 per cycle.
  Future<LeaveRequestModel> bookLeave({
    required String employeeId,
    required String shiftId,
    required DateTime leaveDate,
  }) async {
    final isoDate = CycleHelper.toIsoDate(leaveDate);
    final cycleKey = CycleHelper.getCycleKeyForDate(leaveDate);

    final inserted = await _client
        .from('leave_requests')
        .insert({
          'employee_id': employeeId,
          'shift_id': shiftId,
          'leave_date': isoDate,
          'cycle_key': cycleKey,
          'created_by': employeeId,
        })
        .select(
          'id, employee_id, shift_id, leave_date, cycle_key, created_by, created_at, updated_at',
        )
        .single();

    return LeaveRequestModel.fromJson(inserted);
  }

  /// Deletes the current employee's own leave request by its ID.
  Future<void> cancelLeave({
    required String leaveId,
    required String employeeId,
  }) async {
    await _client
        .from('leave_requests')
        .delete()
        .eq('id', leaveId)
        .eq('employee_id', employeeId);
  }

  /// Subscribes to realtime changes on `public.leave_requests` filtered by `shift_id`.
  RealtimeChannel subscribeToShiftLeaves({
    required String shiftId,
    required void Function() onChanged,
  }) {
    final channel = _client.channel('shift_leaves_$shiftId');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'leave_requests',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'shift_id',
            value: shiftId,
          ),
          callback: (_) => onChanged(),
        )
        .subscribe();
    return channel;
  }

  /// Subscribes to realtime changes on `public.blocked_leave_days`
  /// (unfiltered so both global `shift_id IS NULL` and shift-specific updates arrive live).
  RealtimeChannel subscribeToBlockedDays({
    required String shiftId,
    required void Function() onChanged,
  }) {
    final channel = _client.channel('blocked_leave_days_$shiftId');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'blocked_leave_days',
          callback: (_) => onChanged(),
        )
        .subscribe();
    return channel;
  }

  Future<void> unsubscribeChannel(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
