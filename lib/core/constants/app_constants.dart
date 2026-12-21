class AppConstants {
  const AppConstants._();

  static const String appName = 'ملفوف';
  static const String appSubtitle = 'بوابة موظفي ملفوف';
  static const int maxLeavesPerCycle = 4;
  static const int defaultMaxLeavesPerDay = 2;
  static const int cycleStartDay = 26;
  static const int cycleEndDay = 25;

  static const List<int> quickAdvanceAmounts = [500, 1000, 1500, 2000];

  static const String swapNote =
      'لو محتاج تبدّل يوم مع زميلك، تواصل مع الأدمن — التبديل يتم من لوحة التحكم فقط.';
  static const String inactiveAccountMessage =
      'حسابك موقوف، تواصل مع الأدمن';
}
