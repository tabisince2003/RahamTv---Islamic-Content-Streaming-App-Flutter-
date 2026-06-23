import 'package:flutter/material.dart';

/// Represents an important Islamic event/holiday
class IslamicEvent {
  final String title;
  final String titleAr;
  final String description;
  final int hijriMonth;
  final int hijriDay;
  final Color color;
  final IconData icon;
  final bool isHoliday;
  final bool isSpecial;

  const IslamicEvent({
    required this.title,
    required this.titleAr,
    required this.description,
    required this.hijriMonth,
    required this.hijriDay,
    this.color = const Color(0xFFFED65B),
    this.icon = Icons.star,
    this.isHoliday = false,
    this.isSpecial = false,
  });

  /// Check if this event matches a given Hijri date
  bool matchesDate(int year, int month, int day) {
    return month == hijriMonth && day == hijriDay;
  }
}

/// Predefined list of major Islamic events
class IslamicEvents {
  IslamicEvents._();

  static final List<IslamicEvent> events = [
    // Islamic New Year
    const IslamicEvent(
      title: 'Islamic New Year',
      titleAr: 'رأس السنة الهجرية',
      description: 'Beginning of the Hijri calendar year',
      hijriMonth: 1,
      hijriDay: 1,
      color: Color(0xFF0C3D30),
      icon: Icons.celebration_outlined,
      isHoliday: true,
    ),
    // Day of Ashura
    const IslamicEvent(
      title: 'Day of Ashura',
      titleAr: 'يوم عاشوراء',
      description: 'Day of fasting recommended by the Prophet (PBUH)',
      hijriMonth: 1,
      hijriDay: 10,
      color: Color(0xFF6B9C89),
      icon: Icons.water_drop_outlined,
      isSpecial: true,
    ),
    // Mawlid al-Nabi
    const IslamicEvent(
      title: 'Mawlid al-Nabi',
      titleAr: 'المولد النبوي',
      description: 'Birthday of Prophet Muhammad (PBUH)',
      hijriMonth: 3,
      hijriDay: 12,
      color: Color(0xFFFED65B),
      icon: Icons.star_outlined,
      isHoliday: true,
      isSpecial: true,
    ),
    // Isra and Mi\'raj
    const IslamicEvent(
      title: "Isra and Mi'raj",
      titleAr: 'الإسراء والمعراج',
      description: 'Night Journey and Ascension of Prophet Muhammad (PBUH)',
      hijriMonth: 7,
      hijriDay: 27,
      color: Color(0xFF4A90D9),
      icon: Icons.nightlight_outlined,
      isSpecial: true,
    ),
    // Start of Ramadan
    const IslamicEvent(
      title: 'Start of Ramadan',
      titleAr: 'بداية رمضان',
      description: 'Beginning of the blessed month of fasting',
      hijriMonth: 9,
      hijriDay: 1,
      color: Color(0xFF0C3D30),
      icon: Icons.nights_stay_outlined,
      isHoliday: true,
      isSpecial: true,
    ),
    // Laylat al-Qadr
    const IslamicEvent(
      title: 'Laylat al-Qadr',
      titleAr: 'ليلة القدر',
      description: 'The Night of Power - better than a thousand months',
      hijriMonth: 9,
      hijriDay: 27,
      color: Color(0xFF9C27B0),
      icon: Icons.auto_awesome,
      isHoliday: true,
      isSpecial: true,
    ),
    // Eid al-Fitr
    const IslamicEvent(
      title: 'Eid al-Fitr',
      titleAr: 'عيد الفطر',
      description: 'Festival of Breaking the Fast',
      hijriMonth: 10,
      hijriDay: 1,
      color: Color(0xFFFED65B),
      icon: Icons.celebration_outlined,
      isHoliday: true,
      isSpecial: true,
    ),
    // Day of Arafah
    const IslamicEvent(
      title: 'Day of Arafah',
      titleAr: 'يوم عرفة',
      description: 'Best day of the year - day of Hajj',
      hijriMonth: 12,
      hijriDay: 9,
      color: Color(0xFF6B9C89),
      icon: Icons.landscape_outlined,
      isSpecial: true,
    ),
    // Eid al-Adha
    const IslamicEvent(
      title: 'Eid al-Adha',
      titleAr: 'عيد الأضحى',
      description: 'Festival of Sacrifice',
      hijriMonth: 12,
      hijriDay: 10,
      color: Color(0xFFFED65B),
      icon: Icons.celebration_outlined,
      isHoliday: true,
      isSpecial: true,
    ),
  ];

  /// Get event for a specific Hijri date
  static IslamicEvent? getEventForDate(int month, int day) {
    try {
      return events.firstWhere((e) => e.matchesDate(0, month, day));
    } catch (_) {
      return null;
    }
  }

  /// Get all events for a Hijri month
  static List<IslamicEvent> getEventsForMonth(int month) {
    return events.where((e) => e.hijriMonth == month).toList();
  }

  /// Get next upcoming event from a given Hijri date
  static IslamicEvent? getNextEvent(int currentMonth, int currentDay) {
    for (final event in events) {
      if (event.hijriMonth > currentMonth ||
          (event.hijriMonth == currentMonth && event.hijriDay > currentDay)) {
        return event;
      }
    }
    // Wrap to next year
    return events.first;
  }
}
