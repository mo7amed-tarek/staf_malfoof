import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

class ErrorHelper {
  const ErrorHelper._();

  /// Translates Supabase / network errors into clear Arabic user-facing messages.
  /// Preserves Arabic Postgres trigger messages returned in `PostgrestException.message`.
  static String toArabicMessage(Object error) {
    if (error is AppException) {
      return error.message;
    }

    if (error is PostgrestException) {
      final msg = error.message.trim();

      // If the backend already returned an Arabic message (e.g. from triggers), display it as-is.
      if (_containsArabic(msg)) {
        return msg;
      }

      if (error.code == '23505') {
        return 'هذا اليوم محجوز بالفعل.';
      }
      if (error.code == '42501') {
        return 'ليس لديك صلاحية لتنفيذ هذه العملية.';
      }
      if (error.code == '23514') {
        return 'البيانات المدخلة لا تستوفي الشروط المطلوبة.';
      }
      if (error.code == '22P02') {
        return 'صيغة البيانات المدخلة غير صحيحة.';
      }
      if (msg.toLowerCase().contains('failed host lookup') ||
          msg.toLowerCase().contains('network')) {
        return 'لا يوجد اتصال بالإنترنت، تحقق من الشبكة وحاول مرة أخرى.';
      }
      return msg.isNotEmpty ? msg : 'حدث خطأ أثناء الاتصال بقاعدة البيانات.';
    }

    if (error is AuthException) {
      final lower = error.message.toLowerCase();
      if (lower.contains('invalid login credentials') ||
          lower.contains('invalid_credentials')) {
        return 'بيانات الدخول غير صحيحة، تأكد من البريد الإلكتروني وكلمة المرور.';
      }
      if (lower.contains('email not confirmed')) {
        return 'لم يتم تفعيل البريد الإلكتروني بعد، تواصل مع الأدمن.';
      }
      if (lower.contains('user banned') || lower.contains('user_banned')) {
        return 'حسابك موقوف، تواصل مع الأدمن.';
      }
      if (lower.contains('too many requests') ||
          lower.contains('rate limit')) {
        return 'محاولات كثيرة متتالية، انتظر قليلاً ثم حاول مرة أخرى.';
      }
      if (lower.contains('network') ||
          lower.contains('socket') ||
          lower.contains('failed host lookup')) {
        return 'لا يوجد اتصال بالإنترنت، تحقق من الشبكة وحاول مرة أخرى.';
      }
      if (_containsArabic(error.message)) {
        return error.message;
      }
      return 'تعذر تسجيل الدخول، حاول مرة أخرى.';
    }

    if (error is SocketException ||
        error is TimeoutException ||
        error.toString().toLowerCase().contains('socketexception') ||
        error.toString().toLowerCase().contains('failed host lookup') ||
        error.toString().toLowerCase().contains('clientexception')) {
      return 'لا يوجد اتصال بالإنترنت، تحقق من الشبكة وحاول مرة أخرى.';
    }

    final text = error.toString();
    if (_containsArabic(text)) {
      return text.replaceFirst('Exception: ', '').trim();
    }
    return 'حدث خطأ غير متوقع، حاول مرة أخرى.';
  }

  static bool _containsArabic(String value) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(value);
  }
}

class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}
