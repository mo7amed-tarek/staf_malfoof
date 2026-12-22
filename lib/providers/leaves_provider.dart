import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/arabic_date_helper.dart';
import '../core/utils/cycle_helper.dart';
import '../core/utils/error_helper.dart';
import '../models/blocked_leave_day_model.dart';
import '../models/leave_request_model.dart';
import '../models/profile_model.dart';
import '../repositories/leaves_repository.dart';
import 'auth_provider.dart';

final leavesRepositoryProvider = Provider<LeavesRepository>((ref) {
  return LeavesRepository(ref.watch(supabaseClientProvider));
});

class LeavesState {
  const LeavesState({
    required this.cycleKey,
    this.leaves = const [],
    this.blockedDays = const [],
    this.colleagues = const {},
    this.draftAddedDates = const {},
    this.draftRemovedDates = const {},
    this.isEditing = false,
    this.isLoading = true,
    this.isRefreshing = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.hasLoadedOnce = false,
  });

  final String cycleKey;
  final List<LeaveRequestModel> leaves;
  final List<BlockedLeaveDayModel> blockedDays;
  final Map<String, ColleagueSummary> colleagues;

  /// Local ISO date strings (`YYYY-MM-DD`) newly chosen by the employee but NOT sent yet.
  final Set<String> draftAddedDates;

  /// Local ISO date strings (`YYYY-MM-DD`) of saved leaves marked for removal on submit.
  final Set<String> draftRemovedDates;

  /// Explicit edit mode toggled via the "تعديل الأيام" button (or tapping a day).
  final bool isEditing;

  final bool isLoading;
  final bool isRefreshing;
  final bool isSubmitting;
  final String? errorMessage;
  final bool hasLoadedOnce;

  bool get hasPendingChanges =>
      draftAddedDates.isNotEmpty || draftRemovedDates.isNotEmpty;

  int get pendingAddedCount => draftAddedDates.length;
  int get pendingRemovedCount => draftRemovedDates.length;

  /// Returns all saved leaves from Supabase for a specific day (`YYYY-MM-DD`).
  List<LeaveRequestModel> leavesForDay(DateTime date) {
    final iso = CycleHelper.toIsoDate(date);
    return leaves.where((l) => l.isoDate == iso).toList();
  }

  /// Returns the matching blocked day entry for [date], if any.
  /// Prefers an entry with a non-empty reason when multiple rows exist.
  BlockedLeaveDayModel? blockedDayFor(DateTime date) {
    final iso = CycleHelper.toIsoDate(date);
    BlockedLeaveDayModel? fallback;
    for (final blocked in blockedDays) {
      if (blocked.isoDate != iso) continue;
      if (blocked.hasReason) return blocked;
      fallback ??= blocked;
    }
    return fallback;
  }

  bool isDayBlocked(DateTime date) => blockedDayFor(date) != null;

  /// Returns current user's SAVED leaves sorted chronologically.
  List<LeaveRequestModel> myLeaves(String userId) {
    final mine = leaves.where((l) => l.employeeId == userId).toList();
    mine.sort((a, b) => a.leaveDate.compareTo(b.leaveDate));
    return mine;
  }

  /// Returns saved ISO dates for the user in this cycle.
  Set<String> mySavedDateIsos(String userId) {
    return myLeaves(userId).map((l) => l.isoDate).toSet();
  }

  /// Returns effective selected ISO dates (saved - removed + added), sorted.
  List<DateTime> effectiveSelectedDates(String userId) {
    final effective = <String>{
      ...mySavedDateIsos(userId),
      ...draftAddedDates,
    }..removeAll(draftRemovedDates);

    final list = effective.map(CycleHelper.parseIsoDate).toList();
    list.sort((a, b) => a.compareTo(b));
    return list;
  }

  /// Returns how many effective days are selected (saved - removed + added).
  int effectiveSelectedCount(String userId) {
    final effective = <String>{
      ...mySavedDateIsos(userId),
      ...draftAddedDates,
    }..removeAll(draftRemovedDates);
    return effective.length;
  }

  /// Counts cycle days that are unavailable:
  /// blocked days + full Thu/Fri (`1/1`) + full regular days (`2/2` or shift max).
  int fullDaysCount(List<DateTime> cycleDays, int shiftMaxPerDay) {
    final counts = <String, int>{};
    for (final leave in leaves) {
      counts[leave.isoDate] = (counts[leave.isoDate] ?? 0) + 1;
    }

    final blockedIsos = blockedDays.map((b) => b.isoDate).toSet();
    var total = 0;

    for (final date in cycleDays) {
      final iso = CycleHelper.toIsoDate(date);
      final maxForDay = CycleHelper.maxLeavesForDate(date, shiftMaxPerDay);
      final dayCount = counts[iso] ?? 0;

      if (blockedIsos.contains(iso) || dayCount >= maxForDay) {
        total += 1;
      }
    }
    return total;
  }

  /// Resolves colleague's first name for a leave record.
  String firstNameForLeave(LeaveRequestModel leave) {
    final colleague = colleagues[leave.employeeId];
    if (colleague != null) return colleague.firstName;
    if (leave.employeeName != null && leave.employeeName!.trim().isNotEmpty) {
      return leave.employeeName!.trim().split(RegExp(r'\s+')).first;
    }
    return 'زميل';
  }

  LeavesState copyWith({
    String? cycleKey,
    List<LeaveRequestModel>? leaves,
    List<BlockedLeaveDayModel>? blockedDays,
    Map<String, ColleagueSummary>? colleagues,
    Set<String>? draftAddedDates,
    Set<String>? draftRemovedDates,
    bool? isEditing,
    bool? isLoading,
    bool? isRefreshing,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    bool? hasLoadedOnce,
  }) {
    return LeavesState(
      cycleKey: cycleKey ?? this.cycleKey,
      leaves: leaves ?? this.leaves,
      blockedDays: blockedDays ?? this.blockedDays,
      colleagues: colleagues ?? this.colleagues,
      draftAddedDates: draftAddedDates ?? this.draftAddedDates,
      draftRemovedDates: draftRemovedDates ?? this.draftRemovedDates,
      isEditing: isEditing ?? this.isEditing,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      hasLoadedOnce: hasLoadedOnce ?? this.hasLoadedOnce,
    );
  }
}

class LeavesActionResult {
  const LeavesActionResult({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

class LeavesController extends Notifier<LeavesState> {
  RealtimeChannel? _leavesChannel;
  RealtimeChannel? _blockedChannel;
  String? _subscribedShiftId;
  Timer? _realtimeDebounce;

  LeavesRepository get _repo => ref.read(leavesRepositoryProvider);

  @override
  LeavesState build() {
    final authIdentity = ref.watch(
      authControllerProvider.select(
        (s) => (s.status, s.profile?.id, s.profile?.shiftId),
      ),
    );
    final status = authIdentity.$1;
    final shiftId = authIdentity.$3;
    final initialCycle = CycleHelper.getDefaultBookingCycleKey();

    ref.onDispose(() {
      _realtimeDebounce?.cancel();
      _detachRealtime();
    });

    if (status == AppAuthStatus.authenticated && shiftId != null) {
      Future.microtask(() {
        _attachRealtime(shiftId);
        loadCycle(initialCycle);
      });
      return LeavesState(cycleKey: initialCycle, isLoading: true);
    }

    _detachRealtime();
    return LeavesState(cycleKey: initialCycle, isLoading: false);
  }

  ProfileModel? get _currentProfile => ref.read(authControllerProvider).profile;

  void _scheduleRealtimeRefresh() {
    if (state.isSubmitting) return;
    _realtimeDebounce?.cancel();
    _realtimeDebounce = Timer(const Duration(milliseconds: 250), () {
      if (state.isSubmitting) return;
      loadCycle(state.cycleKey, silent: true);
    });
  }

  void _attachRealtime(String shiftId) {
    if (_subscribedShiftId == shiftId &&
        _leavesChannel != null &&
        _blockedChannel != null) {
      return;
    }
    _detachRealtime();
    _subscribedShiftId = shiftId;
    try {
      _leavesChannel = _repo.subscribeToShiftLeaves(
        shiftId: shiftId,
        onChanged: _scheduleRealtimeRefresh,
      );
      _blockedChannel = _repo.subscribeToBlockedDays(
        shiftId: shiftId,
        onChanged: _scheduleRealtimeRefresh,
      );
    } catch (_) {
      // Realtime subscription is best-effort; manual refresh still works.
    }
  }

  void _detachRealtime() {
    final leavesCh = _leavesChannel;
    final blockedCh = _blockedChannel;
    _leavesChannel = null;
    _blockedChannel = null;
    _subscribedShiftId = null;
    if (leavesCh != null) {
      _repo.unsubscribeChannel(leavesCh);
    }
    if (blockedCh != null) {
      _repo.unsubscribeChannel(blockedCh);
    }
  }

  Future<void> loadCycle(
    String cycleKey, {
    bool silent = false,
    bool resetDraft = false,
  }) async {
    final profile = _currentProfile;
    final shiftId = profile?.shiftId;
    if (profile == null || shiftId == null) return;

    if (!silent) {
      state = state.copyWith(
        cycleKey: cycleKey,
        isLoading: !state.hasLoadedOnce || state.cycleKey != cycleKey,
        isRefreshing: state.hasLoadedOnce && state.cycleKey == cycleKey,
        draftAddedDates: resetDraft ? const {} : state.draftAddedDates,
        draftRemovedDates: resetDraft ? const {} : state.draftRemovedDates,
        isEditing: resetDraft ? false : state.isEditing,
        clearError: true,
      );
    }

    try {
      final colleaguesFuture = _repo.fetchShiftColleagues(shiftId);
      final blockedFuture = _repo.fetchBlockedDays(shiftId);
      final colleagues = await colleaguesFuture;
      final blockedDays = await blockedFuture;
      final leaves = await _repo.fetchShiftLeavesForCycle(
        shiftId: shiftId,
        cycleKey: cycleKey,
        colleagues: colleagues,
      );

      // Ignore stale responses if the user switched cycles while fetching.
      if (state.cycleKey != cycleKey) return;

      // Reconcile draft against refreshed server data (colleague bookings & admin blocks).
      final shiftMaxPerDay = profile.shift?.maxLeavesPerDay ??
          AppConstants.defaultMaxLeavesPerDay;
      final blockedIsos = blockedDays.map((b) => b.isoDate).toSet();
      final mySavedIsos = leaves
          .where((l) => l.employeeId == profile.id)
          .map((l) => l.isoDate)
          .toSet();

      final cleanedRemoved = resetDraft
          ? <String>{}
          : state.draftRemovedDates
              .where((iso) => mySavedIsos.contains(iso))
              .toSet();

      final cleanedAdded = <String>{};
      if (!resetDraft) {
        for (final iso in state.draftAddedDates) {
          if (mySavedIsos.contains(iso)) continue;
          if (blockedIsos.contains(iso)) continue;
          final date = CycleHelper.parseIsoDate(iso);
          final maxForDay =
              CycleHelper.maxLeavesForDate(date, shiftMaxPerDay);
          final dayCount = leaves.where((l) => l.isoDate == iso).length;
          if (dayCount < maxForDay) {
            cleanedAdded.add(iso);
          }
        }
      }

      state = state.copyWith(
        colleagues: colleagues,
        blockedDays: blockedDays,
        leaves: leaves,
        draftAddedDates: cleanedAdded,
        draftRemovedDates: cleanedRemoved,
        isLoading: false,
        isRefreshing: false,
        hasLoadedOnce: true,
        clearError: true,
      );
    } catch (e) {
      if (state.cycleKey != cycleKey) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: ErrorHelper.toArabicMessage(e),
      );
    }
  }

  Future<void> changeCycle(int deltaMonths) async {
    if (state.isSubmitting) return;
    final nextCycle = CycleHelper.shiftCycleKey(state.cycleKey, deltaMonths);
    await loadCycle(nextCycle, resetDraft: true);
  }

  Future<void> goToCurrentCycle() async {
    if (state.isSubmitting) return;
    final current = CycleHelper.getDefaultBookingCycleKey();
    if (state.cycleKey == current) return;
    await loadCycle(current, resetDraft: true);
  }

  Future<void> refresh() async {
    await loadCycle(state.cycleKey);
  }

  /// Explicitly enters edit mode (triggered by "تعديل الأيام").
  void startEditing() {
    if (state.isSubmitting) return;
    state = state.copyWith(isEditing: true);
  }

  /// Discards all unsent local draft changes and exits edit mode.
  void discardDraft() {
    if (state.isSubmitting) return;
    state = state.copyWith(
      draftAddedDates: const {},
      draftRemovedDates: const {},
      isEditing: false,
    );
  }

  /// Removes a newly drafted day before submitting.
  void removeDraftAddedDay(String isoDate) {
    if (state.isSubmitting) return;
    final nextAdded = Set<String>.from(state.draftAddedDates)..remove(isoDate);
    state = state.copyWith(draftAddedDates: nextAdded);
  }

  bool _hasEffectiveThuOrFri(String employeeId) {
    final hasSaved = state.myLeaves(employeeId).any(
          (l) =>
              !state.draftRemovedDates.contains(CycleHelper.toIsoDate(l.leaveDate)) &&
              CycleHelper.isThuOrFri(l.leaveDate),
        );
    if (hasSaved) return true;
    return state.draftAddedDates.any(
      (iso) => CycleHelper.isThuOrFri(CycleHelper.parseIsoDate(iso)),
    );
  }

  /// Toggles a day locally in the draft without sending to Supabase immediately.
  /// Returns an optional warning message if the toggle cannot be applied.
  LeavesActionResult toggleDayInDraft(DateTime date) {
    if (state.isSubmitting) {
      return const LeavesActionResult(
        success: false,
        message: 'جاري إرسال الإجازات الآن...',
      );
    }

    final profile = _currentProfile;
    final shift = profile?.shift;
    if (profile == null || shift == null) {
      return const LeavesActionResult(
        success: false,
        message: 'تعذر التحقق من بيانات الشيفت، أعد تسجيل الدخول.',
      );
    }

    final iso = CycleHelper.toIsoDate(date);
    final blockedDay = state.blockedDayFor(date);
    final maxPerDay = CycleHelper.maxLeavesForDate(date, shift.maxLeavesPerDay);
    final dayLeaves = state.leavesForDay(date);
    final isSavedMine = dayLeaves.any((l) => l.employeeId == profile.id);
    final isDraftAdded = state.draftAddedDates.contains(iso);
    final isDraftRemoved = state.draftRemovedDates.contains(iso);

    // 1. If day is saved mine & NOT marked removed → allow marking for removal.
    if (isSavedMine && !isDraftRemoved) {
      final nextRemoved = Set<String>.from(state.draftRemovedDates)..add(iso);
      state = state.copyWith(
        draftRemovedDates: nextRemoved,
        isEditing: true,
      );
      return const LeavesActionResult(success: true, message: '');
    }

    // 2. If day is saved mine & currently marked removed → restore only if not blocked.
    if (isSavedMine && isDraftRemoved) {
      if (blockedDay != null) {
        return LeavesActionResult(
          success: false,
          message: blockedDay.displayMessage,
        );
      }
      if (state.effectiveSelectedCount(profile.id) >=
          AppConstants.maxLeavesPerCycle) {
        return const LeavesActionResult(
          success: false,
          message:
              'لا يمكن اختيار أكثر من 4 أيام في الدورة الواحدة. ألغِ يوماً آخر أولاً.',
        );
      }
      if (CycleHelper.isThuOrFri(date) && _hasEffectiveThuOrFri(profile.id)) {
        return const LeavesActionResult(
          success: false,
          message: 'مسموح لكل موظف بيوم خميس أو جمعة واحد فقط في الشهر',
        );
      }
      final nextRemoved = Set<String>.from(state.draftRemovedDates)
        ..remove(iso);
      state = state.copyWith(
        draftRemovedDates: nextRemoved,
        isEditing: true,
      );
      return const LeavesActionResult(success: true, message: '');
    }

    // 3. If day is newly drafted → remove from draft.
    if (isDraftAdded) {
      final nextAdded = Set<String>.from(state.draftAddedDates)..remove(iso);
      state = state.copyWith(draftAddedDates: nextAdded);
      return const LeavesActionResult(success: true, message: '');
    }

    // 4. Reject admin-blocked days before adding to draft.
    if (blockedDay != null) {
      return LeavesActionResult(
        success: false,
        message: blockedDay.displayMessage,
      );
    }

    // 5. Enforce 1 Thursday or Friday per employee per cycle.
    if (CycleHelper.isThuOrFri(date) && _hasEffectiveThuOrFri(profile.id)) {
      return const LeavesActionResult(
        success: false,
        message: 'مسموح لكل موظف بيوم خميس أو جمعة واحد فقط في الشهر',
      );
    }

    // 5. Validate day capacity (1/1 on Thu/Fri, shiftMax on other days).
    if (dayLeaves.length >= maxPerDay) {
      if (CycleHelper.isThuOrFri(date)) {
        return const LeavesActionResult(
          success: false,
          message:
              'اليوم مكتمل (1/1): أيام الخميس والجمعة متاح موظف واحد فقط من كل شيفت.',
        );
      }
      return LeavesActionResult(
        success: false,
        message:
            'اليوم مكتمل (${dayLeaves.length}/$maxPerDay): تم حجزه من موظفَين آخرَين.',
      );
    }

    if (state.effectiveSelectedCount(profile.id) >=
        AppConstants.maxLeavesPerCycle) {
      return const LeavesActionResult(
        success: false,
        message:
            'وصلت للحد الأقصى (4 أيام) في هذه الدورة. اضغط على يوم محجوز لتغييره.',
      );
    }

    final nextAdded = Set<String>.from(state.draftAddedDates)..add(iso);
    state = state.copyWith(
      draftAddedDates: nextAdded,
      isEditing: true,
    );
    return const LeavesActionResult(success: true, message: '');
  }

  /// Submits all draft changes to Supabase:
  /// Runs DELETEs first (to free up monthly quota safely) then INSERTs.
  Future<LeavesActionResult> submitDraftChanges() async {
    if (state.isSubmitting) {
      return const LeavesActionResult(
        success: false,
        message: 'جاري إرسال الإجازات بالفعل...',
      );
    }

    final profile = _currentProfile;
    final shift = profile?.shift;
    if (profile == null || shift == null) {
      return const LeavesActionResult(
        success: false,
        message: 'تعذر التحقق من بيانات الشيفت، أعد تسجيل الدخول.',
      );
    }

    if (!state.hasPendingChanges) {
      return const LeavesActionResult(
        success: false,
        message: 'لا توجد تعديلات جديدة لإرسالها.',
      );
    }

    final toRemoveIsos = Set<String>.from(state.draftRemovedDates);
    final toAddIsos = state.draftAddedDates.toList()..sort();

    state = state.copyWith(isSubmitting: true, clearError: true);

    var removedCount = 0;
    var addedCount = 0;
    final failedMessages = <String>[];

    try {
      // Step 1: Delete removed saved leaves first so employee's 4-day quota is freed.
      for (final iso in toRemoveIsos) {
        LeaveRequestModel? existing;
        for (final leave in state.leaves) {
          if (leave.employeeId == profile.id && leave.isoDate == iso) {
            existing = leave;
            break;
          }
        }
        if (existing == null) continue;

        try {
          await _repo.cancelLeave(
            leaveId: existing.id,
            employeeId: profile.id,
          );
          removedCount += 1;
        } catch (e) {
          failedMessages.add(ErrorHelper.toArabicMessage(e));
        }
      }

      // Step 2: Insert newly selected draft days.
      for (final iso in toAddIsos) {
        final date = CycleHelper.parseIsoDate(iso);
        final blocked = state.blockedDayFor(date);
        if (blocked != null) {
          final dayLabel = ArabicDateHelper.formatDayMonth(date);
          failedMessages.add('$dayLabel: ${blocked.displayMessage}');
          continue;
        }
        try {
          await _repo.bookLeave(
            employeeId: profile.id,
            shiftId: shift.id,
            leaveDate: date,
          );
          addedCount += 1;
        } catch (e) {
          final dayLabel = ArabicDateHelper.formatDayMonth(date);
          var msg = ErrorHelper.toArabicMessage(e);
          if (msg.contains('مغلق من الإدارة')) {
            final localBlocked = state.blockedDayFor(date);
            if (localBlocked != null && localBlocked.hasReason) {
              msg = localBlocked.displayMessage;
            }
          }
          failedMessages.add('$dayLabel: $msg');
        }
      }

      // Refresh from Supabase to guarantee UI matches live DB truth.
      final resetAll = failedMessages.isEmpty;
      await loadCycle(
        state.cycleKey,
        silent: true,
        resetDraft: resetAll,
      );

      state = state.copyWith(
        isSubmitting: false,
        isEditing: !resetAll,
      );

      if (failedMessages.isNotEmpty) {
        final prefix = (addedCount > 0 || removedCount > 0)
            ? 'تم حفظ جزء من التعديلات، ولكن تعذر: '
            : 'تعذر إرسال الإجازات: ';
        return LeavesActionResult(
          success: false,
          message: '$prefix${failedMessages.first}',
        );
      }

      final successMessage = switch ((addedCount > 0, removedCount > 0)) {
        (true, true) => 'تم تعديل وإرسال إجازاتك بنجاح ✓',
        (true, false) =>
          addedCount == 1
              ? 'تم إرسال إجازتك بنجاح ✓'
              : 'تم إرسال $addedCount أيام إجازة بنجاح ✓',
        (false, true) =>
          removedCount == 1
              ? 'تم إلغاء يوم الإجازة بنجاح ✓'
              : 'تم إلغاء $removedCount أيام إجازة بنجاح ✓',
        (false, false) => 'تم حفظ إجازاتك بنجاح ✓',
      };

      return LeavesActionResult(success: true, message: successMessage);
    } catch (e) {
      await loadCycle(state.cycleKey, silent: true);
      state = state.copyWith(isSubmitting: false);
      return LeavesActionResult(
        success: false,
        message: ErrorHelper.toArabicMessage(e),
      );
    }
  }
}

final leavesControllerProvider =
    NotifierProvider<LeavesController, LeavesState>(LeavesController.new);
