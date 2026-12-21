import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/error_helper.dart';
import '../models/profile_model.dart';

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Fetches the current user's profile joined with its `shifts` row.
  Future<ProfileModel> fetchMyProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select(
          'id, email, full_name, phone, job_title, role, shift_id, salary, is_active, created_at, '
          'shifts(id, name, code, start_time, end_time, max_leaves_per_day, sort_order, created_at)',
        )
        .eq('id', userId)
        .maybeSingle();

    if (data == null) {
      throw const AppException(
        'لم يتم العثور على ملف الموظف، تواصل مع الأدمن.',
      );
    }

    return ProfileModel.fromJson(data);
  }
}
