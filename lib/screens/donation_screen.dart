import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/mock_data.dart';
import '../theme/app_tokens.dart';
import '../view_models/donation_view_model.dart';
import '../widgets/brand_title.dart';
import '../widgets/glass_card.dart';
import '../widgets/premium_button.dart';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final campaign = MockData.activeCampaign;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const BrandTitle(),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth > AppTokens.largeScreenBreakpoint;

          final content = SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).padding.bottom + 90),
            child: Consumer<DonationViewModel>(
              builder: (context, donationVm, child) {
                return Column(
                  children: [
                    Text(
                      'Join us in supporting spiritual growth and providing authentic knowledge to seekers worldwide.',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),

                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            MockData.missionHeading,
                            style: GoogleFonts.montserrat(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: cs.primary,
                              letterSpacing: -0.02,
                            ),
                          ),
                          const SizedBox(height: AppTokens.space12),
                          Text(
                            MockData.missionDescription,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              height: 1.6,
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ),
                          const SizedBox(height: AppTokens.space16),
                          Container(
                            decoration: BoxDecoration(
                              border: Border(
                                left: BorderSide(
                                  color: const Color(0xFFFED65B),
                                  width: 4,
                                ),
                              ),
                            ),
                            padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
                            child: Text(
                              MockData.missionCredit,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                fontStyle: FontStyle.italic,
                                color: cs.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.space24),

                    GlassCard(
                      hasAccentGlow: true,
                      padding: EdgeInsets.zero,
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              campaign.imageUrl.startsWith('assets/')
                                  ? Image.asset(
                                      campaign.imageUrl,
                                      height: isLargeScreen ? 250 : 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: campaign.imageUrl,
                                      height: isLargeScreen ? 250 : 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(
                                        height: isLargeScreen ? 250 : 180,
                                        color: cs.primaryContainer.withValues(alpha: 0.3),
                                      ),
                                      errorWidget: (context, url, error) => Container(
                                        height: isLargeScreen ? 250 : 180,
                                        color: cs.primaryContainer.withValues(alpha: 0.3),
                                        child: const Icon(Icons.image_not_supported_outlined),
                                      ),
                                    ),
                              Container(
                                height: isLargeScreen ? 250 : 180,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.75),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: cs.secondary,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Active Campaign',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSecondary,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                left: 12,
                                right: 12,
                                child: Text(
                                  campaign.title,
                                  style: GoogleFonts.montserrat(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.02,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),

                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '\$${campaign.raisedAmount.toStringAsFixed(0)} raised of \$${campaign.goalAmount.toStringAsFixed(0)}',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context).textTheme.bodyLarge?.color,
                                      ),
                                    ),
                                    Text(
                                      '${(donationVm.animationProgress * 100).toStringAsFixed(0)}%',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: cs.secondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppTokens.space8),
                                _AnimatedProgressBar(
                                  value: donationVm.animationProgress,
                                  height: 10,
                                ),
                                const SizedBox(height: AppTokens.space16),
                                Row(
                                  children: [
                                    Icon(Icons.group_outlined,
                                        color: Theme.of(context).textTheme.bodySmall?.color, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${campaign.donorCount} generous supporters have joined',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Theme.of(context).textTheme.bodySmall?.color,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppTokens.space20),
                                PremiumButton(
                                  label: 'Donate Now',
                                  onPressed: () async {
                                    final url = Uri.parse('https://www.raham.tv/donation?amount=15');
                                    if (await canLaunchUrl(url)) {
                                      await launchUrl(url, mode: LaunchMode.inAppWebView);
                                    }
                                  },
                                  backgroundColor: cs.secondary,
                                  foregroundColor: cs.onSecondary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                  ],
                );
              },
            ),
          );

          if (isLargeScreen) {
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
    );
  }
}

class _AnimatedProgressBar extends StatelessWidget {
  final double value;
  final double height;

  const _AnimatedProgressBar({required this.value, required this.height});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value),
        duration: const Duration(milliseconds: 1200),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Container(
            height: height,
            width: double.infinity,
            color: isDark ? const Color(0xFF2A3631) : const Color(0xFFE0E5E2),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: cs.secondary,
                  borderRadius: BorderRadius.circular(height / 2),
                  boxShadow: [
                    BoxShadow(
                      color: cs.secondary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
