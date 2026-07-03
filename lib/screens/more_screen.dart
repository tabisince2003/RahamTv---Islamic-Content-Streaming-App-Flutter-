import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../widgets/glass_card.dart';
import '../widgets/social_footer.dart';

const double _maxContentWidth = 900.0;

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final utilityItems = [
      _MoreUtility(
        title: 'Resources',
        subtitle: 'Dua lists & PDFs',
        icon: Icons.auto_stories_outlined,
        route: null,
      ),
      _MoreUtility(
        title: 'Islamic Calendar',
        subtitle: 'Hijri dates & events',
        icon: Icons.calendar_month_outlined,
        route: '/islamic_calendar',
      ),
      _MoreUtility(
        title: 'Ask Fatwa',
        subtitle: 'Consult our scholars',
        icon: Icons.question_answer_outlined,
        route: null,
      ),
      _MoreUtility(
        title: 'Settings',
        subtitle: 'Preferences & theme',
        icon: Icons.settings_outlined,
        route: null,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'More',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.onBackground,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount = 2;
          if (constraints.maxWidth > 900) {
            crossAxisCount = 4;
          } else if (constraints.maxWidth > 600) {
            crossAxisCount = 3;
          }

          final content = SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 90),
            child: Column(
              children: [
                SizedBox(height: AppTokens.space8),
                const _ProfileHeader(),
                SizedBox(height: AppTokens.space8),
                const _SectionLabel(title: 'Quick Access'),
                SizedBox(height: AppTokens.space12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: utilityItems.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.2,
                    ),
                    itemBuilder: (context, index) {
                      final item = utilityItems[index];
                      return _UtilityCard(item: item);
                    },
                  ),
                ),
                SizedBox(height: AppTokens.space8),
                const _SectionLabel(title: 'Connect With Us'),
                SizedBox(height: AppTokens.space8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppTokens.space16),
                  child: SocialFooter(),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );

          if (constraints.maxWidth > _maxContentWidth) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: content,
              ),
            );
          }

          return content;
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: const BorderRadius.all(Radius.circular(AppTokens.space20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.space20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryContainer.withValues(alpha: 0.3),
              Colors.transparent,
              AppColors.secondaryContainer.withValues(alpha: 0.15),
            ],
          ),
        ),
        padding: const EdgeInsets.all(AppTokens.space20),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.secondary, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Text(
                      'U',
                      style: GoogleFonts.montserrat(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppTokens.space16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'User Name',
                        style: GoogleFonts.montserrat(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onBackground,
                        ),
                      ),
                      SizedBox(height: AppTokens.space4),
                      Text(
                        'user@example.com',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: AppTokens.space8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space10, vertical: AppTokens.space4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: AppTokens.space6),
                            Text(
                              'Member',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  color: AppColors.primary,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Edit profile'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
            SizedBox(height: AppTokens.space20),
            // Stats Row
            Row(
              children: [
                const _StatItem(value: '24', label: 'Programs'),
                Container(width: 1, height: 32, color: AppColors.outlineVariant.withValues(alpha: 0.4)),
                const _StatItem(value: '156', label: 'Videos'),
                Container(width: 1, height: 32, color: AppColors.outlineVariant.withValues(alpha: 0.4)),
                const _StatItem(value: '12', label: 'Favorites'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.onBackground,
            ),
          ),
        ],
      ),
    );
  }
}

class _UtilityCard extends StatelessWidget {
  final _MoreUtility item;

  const _UtilityCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
      child: InkWell(
        onTap: () {
          if (item.route != null) {
            context.push(item.route!);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Opening: ${item.title}'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, color: AppColors.primary, size: 24),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onBackground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoreUtility {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? route;

  _MoreUtility({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.route,
  });
}
