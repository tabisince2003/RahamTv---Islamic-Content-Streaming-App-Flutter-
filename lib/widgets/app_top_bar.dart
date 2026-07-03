import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_tokens.dart';

/// Material 3 top app bar with optional actions
class AppTopBar extends StatelessWidget {
  final String title;
  final bool showSearchIcon;
  final bool showMenuIcon;
  final VoidCallback? onSearchPressed;
  final VoidCallback? onMenuPressed;
  final List<Widget>? actions;

  const AppTopBar({
    super.key,
    required this.title,
    this.showSearchIcon = true,
    this.showMenuIcon = true,
    this.onSearchPressed,
    this.onMenuPressed,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppBar(
      title: Text(
        title,
        style: GoogleFonts.montserrat(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
      ),
      leading: showMenuIcon
          ? IconButton(
              icon: const Icon(Icons.menu_outlined),
              onPressed: onMenuPressed,
              color: cs.onSurface,
            )
          : null,
      actions: actions ??
          [
            if (showSearchIcon)
              IconButton(
                icon: const Icon(Icons.search_outlined),
                onPressed: onSearchPressed,
                color: cs.onSurface,
              ),
          ],
      backgroundColor: Colors.transparent,
      elevation: 0,
    );
  }
}

/// Section header with optional action
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onViewAllPressed;
  final bool showViewAll;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onViewAllPressed,
    this.showViewAll = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppTokens.space4),
                Text(
                  subtitle!,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
          if (showViewAll)
            TextButton(
              onPressed: onViewAllPressed,
              child: Text(
                'View All',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.secondary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Eyebrow label (category chip)
class EyebrowLabel extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  const EyebrowLabel({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space10, vertical: AppTokens.space4),
      decoration: BoxDecoration(
        color: backgroundColor ?? cs.secondaryContainer,
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusSm)),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor ?? cs.onSecondaryContainer,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
