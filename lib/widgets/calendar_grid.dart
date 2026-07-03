import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/hijri_constants.dart';
import '../view_models/islamic_calendar_view_model.dart';


/// Calendar grid displaying days of the month
class CalendarGrid extends StatelessWidget {
  final List<CalendarDay> days;
  final bool showArabic;
  final Function(CalendarDay) onDayTap;

  const CalendarGrid({
    super.key,
    required this.days,
    required this.showArabic,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Weekday Headers
          _buildWeekdayHeaders(context),
          const SizedBox(height: 8),
          // Calendar Days Grid
          _buildDaysGrid(context),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeaders(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final weekdays = showArabic
        ? HijriConstants.weekdayNamesAr
        : HijriConstants.weekdayNamesShortEn;

    return Row(
      children: weekdays.map((day) {
        final isFriday = day == (showArabic ? 'الجمعة' : 'Fri');
        return Expanded(
          child: Center(
            child: Text(
              day,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isFriday
                    ? const Color(0xFFD4760A)
                    : cs.onSurfaceVariant,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDaysGrid(BuildContext context) {
    final rows = <Widget>[];
    final List<CalendarDay> rowDays = [];

    for (final day in days) {
      rowDays.add(day);
      if (rowDays.length == 7) {
        rows.add(_buildWeekRow(context, rowDays));
        rowDays.clear();
      }
    }

    // Add remaining days
    if (rowDays.isNotEmpty) {
      while (rowDays.length < 7) {
        rowDays.add(CalendarDay.empty());
      }
      rows.add(_buildWeekRow(context, rowDays));
    }

    return Column(
      children: rows,
    );
  }

  Widget _buildWeekRow(BuildContext context, List<CalendarDay> rowDays) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: rowDays.map((day) => _buildDayCell(context, day)).toList(),
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, CalendarDay day) {
    if (day.isEmpty) {
      return const Expanded(child: SizedBox(height: 48));
    }

    final cs = Theme.of(context).colorScheme;
    final hasEvent = day.event != null;
    final dayNum = showArabic
        ? HijriConstants.toArabicNumeral(day.day)
        : day.day.toString();

    return Expanded(
      child: GestureDetector(
        onTap: () => onDayTap(day),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            // Today's highlight
            color: day.isToday
                ? cs.primary
                : day.isSelected
                    ? cs.primaryContainer
                    : hasEvent
                        ? day.event!.color.withValues(alpha: 0.1)
                        : Colors.transparent,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            // Friday border
            border: day.isFriday && !day.isToday
                ? Border.all(
                    color: const Color(0xFFD4760A).withValues(alpha: 0.3),
                    width: 1,
                  )
                : null,
            // Selected border
            boxShadow: day.isToday
                ? [
                    BoxShadow(
                      color: cs.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Day number
              Text(
                dayNum,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight:
                      day.isToday ? FontWeight.w700 : FontWeight.w500,
                  color: day.isToday
                      ? Colors.white
                      : day.isSelected
                          ? cs.primary
                          : day.isFriday
                              ? const Color(0xFFD4760A)
                              : cs.onSurface,
                ),
              ),

              // Event indicator
              if (hasEvent) ...[
                const SizedBox(height: 2),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: day.event!.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
