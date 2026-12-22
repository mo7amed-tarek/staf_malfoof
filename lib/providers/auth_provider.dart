import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/error_helper.dart';
import '../models/profile_model.dart';
import '../repositories/auth_repository.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

enum AppAuthStatus {
  loading,
  unauthenticated,
  inactive,
  adminBlocked,
  missingShift,
  authenticated,
  error,
}

class AppAuthState {
  const AppAuthState({
    required this.status,
    this.profile,
    this.errorMessage,
    this.isSubmitting = false,
  });

  final AppAuthStatus status;
  final ProfileModel? profile;
  final String? errorMessage;
  final bool isSubmitting;

  const AppAuthState.loading() : this(status: AppAuthStatus.loading);

  const AppAuthState.unauthenticated({String? errorMessage})
      : this(status: AppAuthStatus.unauthenticated, errorMessage: errorMessage);

  AppAuthState copyWith({
    AppAuthStatus? status,
    ProfileModel? profile,
    String? errorMessage,
    bool? isSubmitting,
    bool clearError = false,
    bool clearProfile = false,
  }) {
    return AppAuthState(
      status: status ?? this.status,
      profile: clearProfile ? null : (profile ?? this.profile),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class AuthController extends Notifier<AppAuthState> {
  StreamSubscription<AuthState>? _authSub;
  RealtimeChannel? _profileChannel;
  bool _manualSignInInProgress = false;

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AppAuthState build() {
    _authSub?.cancel();
    _authSub = _repo.onAuthStateChange.listen(_handleAuthEvent);

    ref.onDispose(() {
      _authSub?.cancel();
      _authSub = null;
      _detachProfileRealtime();
    });

    Future.microtask(bootstrapSession);
    return const AppAuthState.loading();
  }

  void _handleAuthEvent(AuthState authState) {
    final event = authState.event;
    if (_manualSignInInProgress) return;

    if (event == AuthChangeEvent.signedOut) {
      if (state.status != AppAuthStatus.inactive &&
          state.status != AppAuthStatus.unauthenticated) {
        state = const AppAuthState.unauthenticated();
      }
    } else if (event == AuthChangeEvent.signedIn &&
        authState.session != null) {
      _loadProfileForUser(authState.session!.user.id);
    }
  }

  /// Checks the existing persisted Supabase session on app startup.
  Future<void> bootstrapSession() async {
    state = const AppAuthState.loading();
    final session = _repo.currentSession;
    if (session == null) {
      state = const AppAuthState.unauthenticated();
      return;
    }
    await _loadProfileForUser(session.user.id);
  }

  void _attachProfileRealtime(String userId) {
    _detachProfileRealtime();
    final client = ref.read(supabaseClientProvider);
    final channel = client.channel('public:profiles:id=$userId');
    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'profiles',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: userId,
          ),
          callback: (payload) async {
            if (payload.eventType == PostgresChangeEvent.delete) {
              _detachProfileRealtime();
              await _safeSignOut();
              state = const AppAuthState.unauthenticated(
                errorMessage: 'تم حذف حسابك من قبل الإدارة.',
              );
              return;
            }
            final record = payload.newRecord;
            if (record.isNotEmpty && record['is_active'] == false) {
              _detachProfileRealtime();
              await _safeSignOut();
              state = const AppAuthState(
                status: AppAuthStatus.inactive,
                errorMessage: AppConstants.inactiveAccountMessage,
              );
            }
          },
        )
        .subscribe();
    _profileChannel = channel;
  }

  void _detachProfileRealtime() {
    final channel = _profileChannel;
    if (channel != null) {
      ref.read(supabaseClientProvider).removeChannel(channel);
      _profileChannel = null;
    }
  }

  Future<void> _loadProfileForUser(String userId) async {
    try {
      final profile = await _repo.fetchMyProfile(userId);

      if (profile == null) {
        _detachProfileRealtime();
        await _safeSignOut();
        state = const AppAuthState.unauthenticated(
          errorMessage: 'تم حذف حسابك أو لم يعد متاحاً، تواصل مع الإدارة.',
        );
        return;
      }

      if (!profile.isActive) {
        _detachProfileRealtime();
        await _safeSignOut();
        state = const AppAuthState(
          status: AppAuthStatus.inactive,
          errorMessage: AppConstants.inactiveAccountMessage,
        );
        return;
      }

      if (profile.isAdmin) {
        state = AppAuthState(
          status: AppAuthStatus.adminBlocked,
          profile: profile,
        );
        return;
      }

      if (profile.shiftId == null || profile.shift == null) {
        state = AppAuthState(
          status: AppAuthStatus.missingShift,
          profile: profile,
          errorMessage:
              'حسابك غير مرتبط بشيفت حالياً، تواصل مع الأدمن لتحديد الشيفت.',
        );
        return;
      }

      _attachProfileRealtime(userId);
      state = AppAuthState(
        status: AppAuthStatus.authenticated,
        profile: profile,
      );
    } catch (e) {
      final message = ErrorHelper.toArabicMessage(e);
      state = AppAuthState(
        status: AppAuthStatus.error,
        errorMessage: message,
      );
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (state.isSubmitting) return null;

    _manualSignInInProgress = true;
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final response = await _repo.signIn(email: email, password: password);
      final user = response.user;
      if (user == null) {
        const message = 'بيانات الدخول غير صحيحة، حاول مرة أخرى.';
        state = AppAuthState.unauthenticated(errorMessage: message);
        return message;
      }

      final profile = await _repo.fetchMyProfile(user.id);

      if (profile == null) {
        await _safeSignOut();
        const message = 'تم حذف حسابك أو لم يعد متاحاً، تواصل مع الإدارة.';
        state = const AppAuthState.unauthenticated(errorMessage: message);
        return message;
      }

      if (!profile.isActive) {
        await _safeSignOut();
        state = const AppAuthState(
          status: AppAuthStatus.inactive,
          errorMessage: AppConstants.inactiveAccountMessage,
        );
        return AppConstants.inactiveAccountMessage;
      }

      if (profile.isAdmin) {
        state = AppAuthState(
          status: AppAuthStatus.adminBlocked,
          profile: profile,
        );
        return null;
      }

      if (profile.shiftId == null || profile.shift == null) {
        state = AppAuthState(
          status: AppAuthStatus.missingShift,
          profile: profile,
          errorMessage:
              'حسابك غير مرتبط بشيفت حالياً، تواصل مع الأدمن لتحديد الشيفت.',
        );
        return null;
      }

      _attachProfileRealtime(user.id);
      state = AppAuthState(
        status: AppAuthStatus.authenticated,
        profile: profile,
      );
      return null;
    } catch (e) {
      final message = ErrorHelper.toArabicMessage(e);
      await _safeSignOut();
      state = AppAuthState.unauthenticated(errorMessage: message);
      return message;
    } finally {
      _manualSignInInProgress = false;
    }
  }

  Future<void> refreshProfile() async {
    final user = _repo.currentUser;
    if (user == null) return;
    await _loadProfileForUser(user.id);
  }

  Future<void> signOut() async {
    state = state.copyWith(isSubmitting: true);
    await _safeSignOut();
    state = const AppAuthState.unauthenticated();
  }

  Future<void> _safeSignOut() async {
    try {
      await _repo.signOut();
    } catch (_) {
      // Ignore sign-out errors during cleanup.
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AppAuthState>(
  AuthController.new,
);
