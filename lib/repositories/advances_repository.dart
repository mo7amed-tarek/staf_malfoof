import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/advance_request_model.dart';

class AdvancesRepository {
  AdvancesRepository(this._client);

  final SupabaseClient _client;

  /// Fetches the current employee's advance requests ordered newest first.
  Future<List<AdvanceRequestModel>> fetchMyAdvances(String employeeId) async {
    final rows = await _client
        .from('advance_requests')
        .select(
          'id, employee_id, shift_id, amount, reason, status, admin_note, reviewed_by, reviewed_at, created_at',
        )
        .eq('employee_id', employeeId)
        .order('created_at', ascending: false);

    return rows.map(AdvanceRequestModel.fromJson).toList();
  }

  /// Creates a new advance request with mandatory `status = 'pending'`.
  Future<AdvanceRequestModel> submitAdvance({
    required String employeeId,
    required String shiftId,
    required double amount,
    required String reason,
  }) async {
    final inserted = await _client
        .from('advance_requests')
        .insert({
          'employee_id': employeeId,
          'shift_id': shiftId,
          'amount': amount,
          'reason': reason.trim(),
          'status': AdvanceStatus.pending.dbValue,
        })
        .select(
          'id, employee_id, shift_id, amount, reason, status, admin_note, reviewed_by, reviewed_at, created_at',
        )
        .single();

    return AdvanceRequestModel.fromJson(inserted);
  }
}
