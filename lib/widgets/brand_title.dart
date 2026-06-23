import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


/// Reusable Brand Title widget displaying "Raham TV" in clean deep green
class BrandTitle extends StatelessWidget {
  final double fontSize;
  final FontWeight fontWeight;
  final double letterSpacing;
  final TextAlign textAlign;

  const BrandTitle({
    super.key,
    this.fontSize = 20,
    this.fontWeight = FontWeight.w700,
    this.letterSpacing = 0.5,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Text(
      'Raham TV',
      textAlign: textAlign,
      style: GoogleFonts.montserrat(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: cs.primary,
        letterSpacing: letterSpacing,
      ),
    );
  }
}
