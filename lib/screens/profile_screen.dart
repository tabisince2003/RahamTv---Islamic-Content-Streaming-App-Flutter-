import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_service.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/favorites_view_model.dart';
import '../widgets/brand_title.dart';
import '../widgets/glass_card.dart';
import '../widgets/premium_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authViewModel = context.read<AuthViewModel>();
    if (authViewModel.isLoggedIn && authViewModel.currentUser != null) {
      final favoritesViewModel = context.read<FavoritesViewModel>();
      favoritesViewModel.loadFavorites(authViewModel.currentUser!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.of(context).padding.top;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Column(
        children: [
          // ── Fixed glass header (covers status bar + top area) ──
          ClipRRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top,
                  bottom: 12,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF111A16).withValues(alpha: 0.92)
                      : Colors.white.withValues(alpha: 0.95),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: BrandTitle(),
                ),
              ),
            ),
          ),

          const SizedBox(height: 6),

          // ─── Body ───
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final content = SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 90),
                  child: Column(
                    children: [
                      const SizedBox(height: AppTokens.space12),
                      const _ProfileAvatarSection(),
                      const SizedBox(height: AppTokens.space24),
                      const _StatsRow(),
                      const SizedBox(height: AppTokens.space24),
                      const _MyContentSection(),
                      const SizedBox(height: AppTokens.space16),
                      const _SettingsSection(),
                      const SizedBox(height: AppTokens.space16),
                      const _SupportCard(),
                    ],
                  ),
                );

                if (constraints.maxWidth > AppTokens.maxContentWidth) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppTokens.maxContentWidth),
                      child: content,
                    ),
                  );
                }

                return content;
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatarSection extends StatelessWidget {
  const _ProfileAvatarSection();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authViewModel = context.watch<AuthViewModel>();
    final isLoggedIn = authViewModel.isLoggedIn;
    final user = authViewModel.currentUser;

    if (!isLoggedIn) {
      return Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: cs.outline.withValues(alpha: 0.3), width: 3),
            ),
            child: CircleAvatar(
              backgroundColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
              child: Icon(Icons.person_outline, size: 40, color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Text(
            'Guest User',
            style: GoogleFonts.montserrat(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
              letterSpacing: -0.02,
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => context.push('/auth'),
              icon: const Icon(Icons.login, size: 18),
              label: Text(
                'Sign In / Register',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      );
    }

    final initial = user?.name.isNotEmpty == true
        ? user!.name[0].toUpperCase()
        : 'U';

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: cs.secondary, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: user?.photoUrl != null
                  ? CircleAvatar(
                      backgroundColor: cs.primary,
                      backgroundImage: NetworkImage(user!.photoUrl!),
                    )
                  : CircleAvatar(
                      backgroundColor: cs.primary,
                      child: Text(
                        initial,
                        style: GoogleFonts.montserrat(
                          fontSize: 38,
                          fontWeight: FontWeight.w700,
                          color: cs.onPrimary,
                        ),
                      ),
                    ),
            ),
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: cs.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: cs.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.check, color: cs.onPrimary, size: 16),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          'Assalamu Alaikum,',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          user?.name ?? 'User',
          style: GoogleFonts.montserrat(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: cs.primary,
            letterSpacing: -0.02,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          user?.email ?? '',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authViewModel = context.watch<AuthViewModel>();
    final favoritesViewModel = context.watch<FavoritesViewModel>();
    final user = authViewModel.currentUser;

    final videosWatched = user?.videosWatched ?? 0;
    final playlistsSaved = favoritesViewModel.playlistFavorites.length +
        favoritesViewModel.videoFavorites.length;
    final daysOfDikr = user?.daysOfDikr ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space24),
      child: Row(
        children: [
          _StatItem(
            icon: Icons.play_circle_fill,
            value: '$videosWatched',
            label: 'VIDEOS\nWATCHED',
            iconColor: cs.primary,
          ),
          const SizedBox(width: AppTokens.space12),
          _StatItem(
            icon: Icons.bookmark,
            value: '$playlistsSaved',
            label: 'ITEMS\nSAVED',
            iconColor: cs.secondary,
          ),
          const SizedBox(width: AppTokens.space12),
          _StatItem(
            icon: Icons.auto_awesome,
            value: '$daysOfDikr',
            label: 'DAYS OF\nDIKR',
            iconColor: AppColors.gold,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(height: AppTokens.space8),
            Text(
              value,
              style: GoogleFonts.montserrat(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodySmall?.color,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyContentSection extends StatelessWidget {
  const _MyContentSection();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authViewModel = context.watch<AuthViewModel>();
    final isLoggedIn = authViewModel.isLoggedIn;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
      child: GlassCard(
        padding: const EdgeInsets.all(AppTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.library_books_outlined, color: cs.primary, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'My Content',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).textTheme.titleMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
            _ContentTile(
              icon: Icons.favorite,
              iconColor: cs.error,
              title: 'Saved Favorites',
              onTap: () {
                if (isLoggedIn) {
                  context.push('/favorites');
                } else {
                  context.push('/auth');
                }
              },
            ),
            _ContentTile(
              icon: Icons.history,
              iconColor: cs.primary,
              title: 'History',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _ContentTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback? onTap;

  const _ContentTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ),
            Icon(Icons.chevron_right,
                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.4), size: 20),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final themeService = context.watch<ThemeService>();
    final authViewModel = context.watch<AuthViewModel>();
    final isDark = themeService.isDark;
    final isLoggedIn = authViewModel.isLoggedIn;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
      child: GlassCard(
        padding: const EdgeInsets.all(AppTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.settings_outlined, color: cs.onSecondaryContainer, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Settings',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).textTheme.titleMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
            if (isLoggedIn) ...[
              _SettingsTile(
                icon: Icons.person_outline,
                title: 'Account Details',
                onTap: () => _showAccountDetails(context, authViewModel),
              ),
              _SettingsTile(
                icon: Icons.logout,
                title: 'Sign Out',
                iconColor: cs.error,
                onTap: () async {
                  await authViewModel.signOut();
                },
              ),
            ],
            _SettingsTile(
              icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              title: 'Theme Settings',
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFFFFB74D).withValues(alpha: 0.15)
                      : cs.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isDark ? 'Dark' : 'Light',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFFFFB74D) : cs.primary,
                  ),
                ),
              ),
              onTap: () => themeService.toggleTheme(),
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountDetails(BuildContext context, AuthViewModel authViewModel) {
    final user = authViewModel.currentUser;
    if (user == null) return;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C28) : AppColors.lightBgElevated,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          border: Border.all(
            color: isDark ? AppColors.glassBorder : AppColors.lightGlassBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 32,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: DraggableScrollableSheet(
              initialChildSize: 0.5,
              minChildSize: 0.3,
              maxChildSize: 0.8,
              expand: false,
              builder: (context, scrollController) => SingleChildScrollView(
                controller: scrollController,
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.textMuted : AppColors.lightTextMuted,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTokens.space24),
                      Text(
                        'Account Details',
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.02,
                        ),
                      ),
                      const SizedBox(height: AppTokens.space24),
                      _buildDetailTile(context, 'Name', user.name, Icons.person_outline),
                      _buildDetailTile(context, 'Email', user.email, Icons.email_outlined),
                      _buildDetailTile(
                        context,
                        'Member Since',
                        '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
                        Icons.calendar_today,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailTile(BuildContext context, String label, String value, IconData icon) {
    final muted = Theme.of(context).textTheme.bodySmall?.color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: muted),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? Theme.of(context).textTheme.bodySmall?.color, size: 20),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: iconColor ?? Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: AppTokens.space8),
            ],
            Icon(Icons.chevron_right,
                color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.4), size: 20),
          ],
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final txt = isDark ? Colors.white : AppColors.lightTextPrimary;
    final txtMuted = isDark ? Colors.white.withValues(alpha: 0.8) : AppColors.lightTextSecondary;
    final txtDim = isDark ? Colors.white.withValues(alpha: 0.9) : AppColors.lightTextSecondary;
    final border = isDark ? Colors.white.withValues(alpha: 0.3) : AppColors.lightBorderStrong;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
      child: GlassCard(
        hasAccentGlow: true,
        padding: EdgeInsets.zero,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.card_giftcard_rounded,
                      color: AppColors.secondary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: Text(
                      'Support Raham TV',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: txt,
                        letterSpacing: -0.02,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
              Text(
                'Your support helps us continue providing high-quality Islamic content to millions around the world.',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: txtMuted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              PremiumButton(
                label: 'General Donation',
                icon: Icons.favorite,
                onPressed: () => context.go('/donation'),
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.primary,
              ),
              const SizedBox(height: AppTokens.space12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse('https://www.raham.tv/');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                  icon: Icon(Icons.language, color: txtDim, size: 18),
                  label: Text(
                    'Visit website',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: txtDim,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: border),
                    foregroundColor: txtDim,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/contact_us'),
                  icon: Icon(Icons.mail_outline_rounded, color: txtDim, size: 18),
                  label: Text(
                    'Contact Us',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: txtDim,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: border),
                    foregroundColor: txtDim,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
