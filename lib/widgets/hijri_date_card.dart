import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/islamic_event.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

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
      padding: const EdgeInsets.all(AppTokens.space24),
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
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusXl)),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space12,
                  vertical: AppTokens.space6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusXl)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: AppColors.gold,
                      size: 14,
                    ),
                    const SizedBox(width: AppTokens.space4),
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
              InkWell(
                onTap: onToggleLocale,
                borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusXl)),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space12,
                    vertical: AppTokens.space6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusXl)),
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

          const SizedBox(height: AppTokens.space20),

          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.nightlight_round,
              color: AppColors.gold,
              size: 32,
            ),
          ),

          const SizedBox(height: AppTokens.space16),

          Text(
            weekdayName,
            style: GoogleFonts.inter(
              color: AppColors.gold,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.2,
            ),
          ),

          const SizedBox(height: AppTokens.space8),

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

          const SizedBox(height: AppTokens.space4),

          Text(
            dateEnglish,
            style: GoogleFonts.inter(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),

          const SizedBox(height: AppTokens.space16),

          if (nextEvent != null)
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space16,
                    vertical: AppTokens.space10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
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
                        size: AppTokens.iconSm,
                      ),
                      const SizedBox(width: AppTokens.space8),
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
              ),
            ),
        ],
      ),
    );
  }
}
