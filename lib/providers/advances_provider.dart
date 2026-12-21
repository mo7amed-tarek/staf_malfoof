import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/error_helper.dart';
import '../models/advance_request_model.dart';
import '../repositories/advances_repository.dart';
import 'auth_provider.dart';

final advancesRepositoryProvider = Provider<AdvancesRepository>((ref) {
  return AdvancesRepository(ref.watch(supabaseClientProvider));
});

class AdvancesState {
  const AdvancesState({
    this.requests = const [],
    this.isLoading = true,
    this.isSubmitting = false,
    this.errorMessage,
    this.hasLoadedOnce = false,
  });

  final List<AdvanceRequestModel> requests;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final bool hasLoadedOnce;

  AdvancesState copyWith({
    List<AdvanceRequestModel>? requests,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    bool? hasLoadedOnce,
  }) {
    return AdvancesState(
      requests: requests ?? this.requests,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
    );
  }
}

class AdvancesActionResult {
  const AdvancesActionResult({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

class AdvancesController extends Notifier<AdvancesState> {
  AdvancesRepository get _repo => ref.read(advancesRepositoryProvider);

  @override
  AdvancesState build() {
    final authIdentity = ref.watch(
      authControllerProvider.select((s) => (s.status, s.profile?.id)),
    );
    if (authIdentity.$1 == AppAuthStatus.authenticated &&
        authIdentity.$2 != null) {
      Future.microtask(loadRequests);
      return const AdvancesState(isLoading: true);
    }
    return const AdvancesState(isLoading: false);
  }

  Future<void> loadRequests({bool silent = false}) async {
    final profile = ref.read(authControllerProvider).profile;
    if (profile == null) return;

    if (!silent) {
      state = state.copyWith(
        isLoading: !state.hasLoadedOnce,
        clearError: true,
      );
    }

    try {
      final list = await _repo.fetchMyAdvances(profile.id);
      state = state.copyWith(
        requests: list,
        isLoading: false,
        hasLoadedOnce: true,
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: ErrorHelper.toArabicMessage(e),
      );
    }
  }

  Future<AdvancesActionResult> submitRequest({
    required double amount,
    required String reason,
  }) async {
    if (state.isSubmitting) {
      return const AdvancesActionResult(
        success: false,
        message: 'جاري إرسال الطلب بالفعل...',
      );
    }

    final profile = ref.read(authControllerProvider).profile;
    final shiftId = profile?.shiftId;
    if (profile == null || shiftId == null) {
      return const AdvancesActionResult(
        success: false,
        message: 'تعذر التحقق من بيانات حسابك، أعد تسجيل الدخول.',
      );
    }

    state = state.copyWith(isSubmitting: true);

    try {
      final created = await _repo.submitAdvance(
        employeeId: profile.id,
        shiftId: shiftId,
        amount: amount,
        reason: reason,
      );

      state = state.copyWith(
        requests: [created, ...state.requests],
        isSubmitting: false,
        clearError: true,
      );

      return const AdvancesActionResult(
        success: true,
        message: 'تم إرسال طلب السلفة بنجاح وهو الآن قيد المراجعة.',
      );
    } catch (e) {
      final message = ErrorHelper.toArabicMessage(e);
      state = state.copyWith(isSubmitting: false);
      return AdvancesActionResult(success: false, message: message);
    }
  }
}

final advancesControllerProvider =
    NotifierProvider<AdvancesController, AdvancesState>(AdvancesController.new);
