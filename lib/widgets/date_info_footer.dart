import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/islamic_event.dart';


/// Footer section showing info about the selected date
class DateInfoFooter extends StatelessWidget {
  final String hijriDateAr;
  final String hijriDateEn;
  final String gregorianDate;
  final IslamicEvent? event;
  final bool showArabic;

  const DateInfoFooter({
    super.key,
    required this.hijriDateAr,
    required this.hijriDateEn,
    required this.gregorianDate,
    this.event,
    this.showArabic = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: const BorderRadius.all(Radius.circular(2)),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                showArabic ? 'معلومات التاريخ' : 'Date Information',
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Hijri Date
          _InfoRow(
            icon: Icons.nightlight_round,
            label: showArabic ? 'التاريخ الهجري' : 'Hijri Date',
            value: showArabic ? hijriDateAr : hijriDateEn,
            valueFont: showArabic ? GoogleFonts.amiri : GoogleFonts.inter,
          ),

          const SizedBox(height: 12),

          // Gregorian Date
          _InfoRow(
            icon: Icons.calendar_today,
            label: showArabic ? 'التاريخ الميلادي' : 'Gregorian Date',
            value: gregorianDate,
            valueFont: GoogleFonts.inter,
          ),

          // Event Info
          if (event != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: event!.color.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                border: Border.all(
                  color: event!.color.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: event!.color.withValues(alpha: 0.2),
                      borderRadius: const BorderRadius.all(Radius.circular(8)),
                    ),
                    child: Icon(
                      event!.icon,
                      color: event!.color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          showArabic ? event!.titleAr : event!.title,
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          event!.description,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final TextStyle Function({double? fontSize, FontWeight? fontWeight, Color? color}) valueFont;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueFont,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: cs.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: valueFont(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
