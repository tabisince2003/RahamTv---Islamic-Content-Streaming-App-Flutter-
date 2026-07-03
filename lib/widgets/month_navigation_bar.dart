import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

/// Month navigation bar with previous/next buttons
class MonthNavigationBar extends StatelessWidget {
  final String monthName;
  final int year;
  final bool showArabic;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onTodayPressed;

  static const List<String> _arabicNumerals = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  const MonthNavigationBar({
    super.key,
    required this.monthName,
    required this.year,
    required this.showArabic,
    required this.onPrevious,
    required this.onNext,
    required this.onTodayPressed,
  });

  @override
  Widget build(BuildContext context) {
    final yearDisplay = showArabic
        ? '${year.toString().replaceAllMapped(RegExp(r'\d'), (match) {
            return _arabicNumerals[int.parse(match.group(0)!)];
          })} هـ'
        : '$year AH';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Month Button
          _NavButton(
            icon: Icons.chevron_right,
            onTap: onPrevious,
          ),

          // Month and Year
          Expanded(
            child: Column(
              children: [
                Text(
                  monthName,
                  style: GoogleFonts.amiri(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onBackground,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                Text(
                  yearDisplay,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Next Month Button
          _NavButton(
            icon: Icons.chevron_left,
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Icon(
          icon,
          color: AppColors.primary,
          size: 24,
        ),
      ),
    );
  }
}
