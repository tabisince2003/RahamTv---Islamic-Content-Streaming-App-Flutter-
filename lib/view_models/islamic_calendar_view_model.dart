import 'package:flutter/material.dart';
import 'package:flutter_hijri_rrule/flutter_hijri_rrule.dart';
import '../models/islamic_event.dart';
import '../constants/hijri_constants.dart';

/// ViewModel for Islamic Calendar screen
class IslamicCalendarViewModel extends ChangeNotifier {
  // Current Hijri date (today)
  late HijriDate _todayHijri;

  // Currently displayed month/year
  late int _currentMonth;
  late int _currentYear;

  // Selected date
  HijriDate? _selectedDate;

  // Calendar data
  List<CalendarDay> _calendarDays = [];

  // Events for current month
  List<IslamicEvent> _monthEvents = [];

  // Is loading state
  bool _isLoading = false;

  // Show Arabic labels
  bool _showArabic = true;

  // Custom events added by user
  final List<IslamicEvent> _customEvents = [];

  // Getters
  HijriDate get todayHijri => _todayHijri;
  int get currentMonth => _currentMonth;
  int get currentYear => _currentYear;
  HijriDate? get selectedDate => _selectedDate;
  List<CalendarDay> get calendarDays => _calendarDays;
  List<IslamicEvent> get monthEvents => _monthEvents;
  bool get isLoading => _isLoading;
  bool get showArabic => _showArabic;

  /// Get current month name in Arabic
  String get currentMonthNameAr => HijriConstants.monthNamesAr[_currentMonth];

  /// Get current month name in English
  String get currentMonthNameEn => HijriConstants.monthNamesEn[_currentMonth];

  /// Get display month name based on locale setting
  String get currentMonthName =>
      _showArabic ? currentMonthNameAr : currentMonthNameEn;

  /// Get today's Hijri date formatted in Arabic
  String get todayFormattedAr {
    final day = HijriConstants.toArabicNumeral(_todayHijri.day);
    final month = HijriConstants.monthNamesAr[_todayHijri.month];
    final year = HijriConstants.toArabicNumeral(_todayHijri.year);
    return '$day $month $year';
  }

  /// Get today's Hijri date formatted in English
  String get todayFormattedEn {
    final month = HijriConstants.monthNamesEn[_todayHijri.month];
    return '${_todayHijri.day} $month ${_todayHijri.year} AH';
  }

  /// Get next Islamic event
  IslamicEvent? get nextEvent =>
      IslamicEvents.getNextEvent(_todayHijri.month, _todayHijri.day);

  /// Initialize the ViewModel
  IslamicCalendarViewModel() {
    _todayHijri = HijriDate.now();
    _currentMonth = _todayHijri.month;
    _currentYear = _todayHijri.year;
    _selectedDate = _todayHijri;
    _generateCalendar();
  }

  /// Convert Gregorian weekday (1=Monday..7=Sunday) to Hijri weekday index (0=Saturday..6=Friday)
  int _gregorianToHijriWeekday(int gregorianWeekday) {
    return (gregorianWeekday + 5) % 7;
  }

  /// Generate calendar days for the current month
  void _generateCalendar() {
    _isLoading = true;
    notifyListeners();

    _calendarDays = [];
    _monthEvents = IslamicEvents.getEventsForMonth(_currentMonth);
    _monthEvents.addAll(
      _customEvents.where((e) => e.hijriMonth == _currentMonth),
    );

    // Get days in current month
    final HijriDate firstOfMonth = HijriDate(_currentYear, _currentMonth, 1);
    final int daysInMonth = firstOfMonth.getDaysInMonth();

    // Get weekday of first day (0=Saturday, 6=Friday) using Gregorian date
    final gregorianFirst = firstOfMonth.toGregorian();
    final int firstWeekday = _gregorianToHijriWeekday(gregorianFirst.weekday);

    // Add empty cells for days before the 1st
    for (int i = 0; i < firstWeekday; i++) {
      _calendarDays.add(CalendarDay.empty());
    }

    // Add all days of the month
    for (int day = 1; day <= daysInMonth; day++) {
      final hijriDate = HijriDate(_currentYear, _currentMonth, day);
      final gregorianDate = hijriDate.toGregorian();
      final event = IslamicEvents.getEventForDate(_currentMonth, day);
      final isToday = _isSameDay(hijriDate, _todayHijri);
      // Friday = weekday index 6 in Hijri calendar (Saturday=0)
      final isFriday = _gregorianToHijriWeekday(gregorianDate.weekday) == 6;
      final isSelected = _selectedDate != null && _isSameDay(hijriDate, _selectedDate!);

      _calendarDays.add(CalendarDay(
        hijriDate: hijriDate,
        gregorianDate: gregorianDate,
        day: day,
        event: event,
        isToday: isToday,
        isFriday: isFriday,
        isSelected: isSelected,
      ));
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Check if two HijriDates are the same day
  bool _isSameDay(HijriDate a, HijriDate b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Navigate to previous month
  void previousMonth() {
    _currentMonth--;
    if (_currentMonth < 1) {
      _currentMonth = 12;
      _currentYear--;
    }
    _selectedDate = null;
    _generateCalendar();
  }

  /// Navigate to next month
  void nextMonth() {
    _currentMonth++;
    if (_currentMonth > 12) {
      _currentMonth = 1;
      _currentYear++;
    }
    _selectedDate = null;
    _generateCalendar();
  }

  /// Select a specific date
  void selectDate(HijriDate date) {
    _selectedDate = date;
    _generateCalendar();
  }

  /// Select today
  void selectToday() {
    _selectedDate = _todayHijri;
    _currentMonth = _todayHijri.month;
    _currentYear = _todayHijri.year;
    _generateCalendar();
  }

  /// Toggle Arabic/English labels
  void toggleLocale() {
    _showArabic = !_showArabic;
    notifyListeners();
  }

  /// Convert Hijri to Gregorian
  DateTime hijriToGregorian(int year, int month, int day) {
    final hijri = HijriDate(year, month, day);
    return hijri.toGregorian();
  }

  /// Convert Gregorian to Hijri
  HijriDate gregorianToHijri(DateTime date) {
    return HijriDate.fromGregorian(date);
  }

  /// Get selected date info
  String get selectedDateInfoAr {
    if (_selectedDate == null) return '';
    final day = HijriConstants.toArabicNumeral(_selectedDate!.day);
    final month = HijriConstants.monthNamesAr[_selectedDate!.month];
    final year = HijriConstants.toArabicNumeral(_selectedDate!.year);
    return '$day $month $year';
  }

  String get selectedDateInfoEn {
    if (_selectedDate == null) return '';
    final month = HijriConstants.monthNamesEn[_selectedDate!.month];
    return '${_selectedDate!.day} $month ${_selectedDate!.year} AH';
  }

  String get selectedGregorianInfo {
    if (_selectedDate == null) return '';
    final gregorian = _selectedDate!.toGregorian();
    final months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${gregorian.day} ${months[gregorian.month]} ${gregorian.year}';
  }

  /// Add a custom event
  void addCustomEvent(IslamicEvent event) {
    _customEvents.add(event);
    _generateCalendar();
  }

  /// Remove a custom event
  void removeCustomEvent(IslamicEvent event) {
    _customEvents.remove(event);
    _generateCalendar();
  }
}

/// Represents a day in the calendar grid
class CalendarDay {
  final HijriDate? hijriDate;
  final DateTime? gregorianDate;
  final int day;
  final IslamicEvent? event;
  final bool isToday;
  final bool isFriday;
  final bool isSelected;
  final bool isEmpty;

  const CalendarDay({
    this.hijriDate,
    this.gregorianDate,
    this.day = 0,
    this.event,
    this.isToday = false,
    this.isFriday = false,
    this.isSelected = false,
    this.isEmpty = false,
  });

  factory CalendarDay.empty() {
    return const CalendarDay(isEmpty: true);
  }
}
