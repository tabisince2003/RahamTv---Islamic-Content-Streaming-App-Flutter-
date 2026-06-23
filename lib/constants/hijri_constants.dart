/// Hijri calendar constants and Arabic names
class HijriConstants {
  HijriConstants._();

  /// Arabic month names
  static const List<String> monthNamesAr = [
    '', // placeholder for index 0
    'مُحَرَّم',
    'صَفَر',
    'رَبِيع الأَوَّل',
    'رَبِيع الثَّانِي',
    'جُمَادَى الأُولَى',
    'جُمَادَى الآخِرَة',
    'رَجَب',
    'شَعْبَان',
    'رَمَضَان',
    'شَوَّال',
    'ذُو القَعْدَة',
    'ذُو الحِجَّة',
  ];

  /// English month names
  static const List<String> monthNamesEn = [
    '', // placeholder for index 0
    'Muharram',
    'Safar',
    "Rabi' al-Awwal",
    "Rabi' al-Thani",
    'Jumada al-Awwal',
    'Jumada al-Thani',
    'Rajab',
    "Sha'ban",
    'Ramadan',
    'Shawwal',
    "Dhu al-Qa'dah",
    'Dhu al-Hijjah',
  ];

  /// Short English month names
  static const List<String> monthNamesShortEn = [
    '', // placeholder for index 0
    'Muh',
    'Saf',
    'Rb1',
    'Rb2',
    'Jm1',
    'Jm2',
    'Raj',
    'Sha',
    'Ram',
    'Shw',
    'Qad',
    'Hij',
  ];

  /// Arabic weekday names (Saturday = first)
  static const List<String> weekdayNamesAr = [
    'السبت',
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
  ];

  /// English weekday names (Saturday = first)
  static const List<String> weekdayNamesEn = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
  ];

  /// Short English weekday names
  static const List<String> weekdayNamesShortEn = [
    'Sat',
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
  ];

  /// Arabic numeral equivalents
  static const List<String> arabicNumerals = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  /// Convert integer to Arabic numeral string
  static String toArabicNumeral(int number) {
    return number.toString().split('').map((digit) {
      final d = int.tryParse(digit) ?? 0;
      return arabicNumerals[d];
    }).join();
  }

  /// Get month name in the given locale
  static String getMonthName(int month, {bool arabic = true}) {
    if (arabic) {
      return monthNamesAr[month];
    }
    return monthNamesEn[month];
  }

  /// Get weekday name in the given locale
  static String getWeekdayName(int weekday, {bool arabic = true}) {
    if (arabic) {
      return weekdayNamesAr[weekday];
    }
    return weekdayNamesEn[weekday];
  }
}
