import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/islamic_event.dart';

/// Top section card showing today's Hijri date prominently
class HijriDateCard extends StatelessWidget {
  final String dateArabic;
  final String dateEnglish;
  final String weekdayName;
  final IslamicEvent? nextEvent;
  final VoidCallback? onToggleLocale;
  final bool showArabic;

  const HijriDateCard({
    super.key,
    required this.dateArabic,
    required this.dateEnglish,
    required this.weekdayName,
    this.nextEvent,
    this.onToggleLocale,
    this.showArabic = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0C3D30),
            Color(0xFF145A44),
            Color(0xFF1A7A5A),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0C3D30).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top row with locale toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Islamic pattern decoration
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: Color(0xFFFED65B),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      showArabic ? 'التقويم الهجري' : 'Hijri Calendar',
                      style: GoogleFonts.inter(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Locale toggle button
              InkWell(
                onTap: onToggleLocale,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    showArabic ? 'EN' : 'عربي',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Crescent Moon Icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(
                color: const Color(0xFFFED65B).withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.nightlight_round,
              color: Color(0xFFFED65B),
              size: 32,
            ),
          ),

          const SizedBox(height: 16),

          // Weekday Name
          Text(
            weekdayName,
            style: GoogleFonts.inter(
              color: const Color(0xFFFED65B),
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: 8),

          // Main Date Display (Arabic)
          Text(
            dateArabic,
            style: GoogleFonts.amiri(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 4),

          // English Date
          Text(
            dateEnglish,
            style: GoogleFonts.inter(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),

          const SizedBox(height: 16),

          // Next Event Preview
          if (nextEvent != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: nextEvent!.color.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    nextEvent!.icon,
                    color: nextEvent!.color,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      showArabic ? nextEvent!.titleAr : nextEvent!.title,
                      style: GoogleFonts.inter(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
