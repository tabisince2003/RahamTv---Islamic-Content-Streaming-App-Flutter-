import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool hasAccentGlow;
  final bool hasShine;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.height,
    this.width,
    this.borderRadius,
    this.onTap,
    this.hasAccentGlow = false,
    this.hasShine = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.glassBg : AppColors.lightGlassBg;
    final border = isDark ? AppColors.glassBorder : AppColors.lightGlassBorder;
    final radius = borderRadius ?? const BorderRadius.all(Radius.circular(16));

    Widget card = Container(
      height: height,
      width: width,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.10 : 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      foregroundDecoration: hasAccentGlow
          ? BoxDecoration(
              borderRadius: radius,
              gradient: RadialGradient(
                center: const Alignment(0, -0.5),
                radius: 0.8,
                colors: [
                  AppColors.accentGlow,
                  Colors.transparent,
                ],
              ),
            )
          : null,
      child: child,
    );

    if (hasShine && onTap != null) {
      return _ShineCard(
        child: _TapHandler(
          onTap: onTap,
          borderRadius: radius,
          child: card,
        ),
      );
    }

    if (onTap != null) {
      return _TapHandler(
        onTap: onTap,
        borderRadius: radius,
        child: card,
      );
    }

    return card;
  }
}

class _TapHandler extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const _TapHandler({
    required this.child,
    this.onTap,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: child,
      ),
    );
  }
}

class _ShineCard extends StatefulWidget {
  final Widget child;
  const _ShineCard({required this.child});

  @override
  State<_ShineCard> createState() => _ShineCardState();
}

class _ShineCardState extends State<_ShineCard> {
  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
