import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BrandTitle extends StatelessWidget {
  final double fontSize;
  final FontWeight fontWeight;
  final double tvFontSize;
  final bool showGlow;

  const BrandTitle({
    super.key,
    this.fontSize = 22,
    this.fontWeight = FontWeight.w900,
    this.tvFontSize = 8,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            boxShadow: showGlow
                ? [
                    BoxShadow(
                      color: cs.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Image.asset(
            'assets/drawable/icone.png',
            width: 36,
            height: 36,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.mosque_rounded,
              color: cs.primary,
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 30,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Text(
                'RAHAM',
                style: GoogleFonts.montserrat(
                  fontSize: fontSize,
                  fontWeight: fontWeight,
                  color: cs.primary,
                  letterSpacing: 0.5,
                ),
              ),
              Positioned(
                right: 0,
                top: -5,
                child: Text(
                  'TV',
                  style: GoogleFonts.montserrat(
                    fontSize: tvFontSize,
                    fontWeight: fontWeight,
                    color: cs.primary.withValues(alpha: 0.7),
                    height: 1.0,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
