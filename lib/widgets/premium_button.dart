import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class PremiumButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isOutline;
  final bool isFullWidth;
  final double? height;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const PremiumButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isOutline = false,
    this.isFullWidth = true,
    this.height,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = widget.backgroundColor ?? (isDark ? cs.secondary : cs.primary);
    final fg = widget.foregroundColor ?? (isDark ? const Color(0xFF2D2400) : cs.onPrimary);
    final borderSide = widget.isOutline ? BorderSide(color: cs.primary, width: 1.5) : BorderSide.none;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: SizedBox(
            width: widget.isFullWidth ? double.infinity : null,
            height: widget.height ?? 50,
            child: ElevatedButton(
              onPressed: widget.onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.isOutline ? Colors.transparent : bg,
                foregroundColor: widget.isOutline ? cs.primary : fg,
                elevation: 0,
                shadowColor: widget.isOutline ? Colors.transparent : AppColors.accentGlow,
                shape: RoundedRectangleBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                  side: borderSide,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              onLongPress: () {},
              child: widget.icon != null
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(widget.icon, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          widget.label,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            letterSpacing: -0.01,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      widget.label,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        letterSpacing: -0.01,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
