import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_tokens.dart';
import 'glass_card.dart';

class SocialFooter extends StatelessWidget {
  final VoidCallback? onFacebookPressed;
  final VoidCallback? onGmailPressed;
  final VoidCallback? onInstagramPressed;
  final VoidCallback? onTwitterPressed;
  final VoidCallback? onWhatsappPressed;

  const SocialFooter({
    super.key,
    this.onFacebookPressed,
    this.onGmailPressed,
    this.onInstagramPressed,
    this.onTwitterPressed,
    this.onWhatsappPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space24, horizontal: AppTokens.space16),
      child: Column(
        children: [
          Text(
            'Connect With Us',
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: theme.textTheme.titleMedium?.color,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Wrap(
            spacing: AppTokens.space12,
            runSpacing: AppTokens.space12,
            alignment: WrapAlignment.center,
            children: [
              _SocialIconButton(
                icon: Icons.facebook_outlined,
                label: 'Facebook',
                color: const Color(0xFF1877F2),
                onPressed: onFacebookPressed,
              ),
              _SocialIconButton(
                icon: Icons.mail_outline,
                label: 'Email',
                color: const Color(0xFFEA4335),
                onPressed: onGmailPressed,
              ),
              _SocialIconButton(
                icon: Icons.camera_alt_outlined,
                label: 'Instagram',
                color: const Color(0xFFE4405F),
                onPressed: onInstagramPressed,
              ),
              _SocialIconButton(
                icon: Icons.tag_outlined,
                label: 'Twitter/X',
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFF000000),
                onPressed: onTwitterPressed,
              ),
              _SocialIconButton(
                icon: Icons.chat_outlined,
                label: 'WhatsApp',
                color: const Color(0xFF25D366),
                onPressed: onWhatsappPressed,
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space20),
          Container(
            width: 40,
            height: 3,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusSm)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const _SocialIconButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: InkWell(
            onTap: onPressed ?? () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Opening $label...'),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            borderRadius: const BorderRadius.all(Radius.circular(24)),
            child: Center(
              child: Icon(icon, color: color, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}

class StatusVideoCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String viewCount;
  final VoidCallback? onTap;
  final VoidCallback? onSharePressed;

  const StatusVideoCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.viewCount,
    this.onTap,
    this.onSharePressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GlassCard(
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageUrl.startsWith('assets/'))
              Image.asset(imageUrl, fit: BoxFit.cover)
            else
              CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: cs.surfaceContainerHighest,
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                errorWidget: (context, url, error) => Container(
                  color: cs.surfaceContainerHighest,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.8),
                  ],
                ),
              ),
            ),
            Center(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: cs.onPrimary,
                  size: 28,
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.space10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppTokens.space2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$viewCount views',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: Colors.white70,
                          ),
                        ),
                        InkWell(
                          onTap: onSharePressed,
                          borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
                          child: const Padding(
                            padding: EdgeInsets.all(AppTokens.space4),
                            child: Icon(Icons.share_outlined, color: Colors.white70, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimatedProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color? backgroundColor;
  final Color? valueColor;
  final Duration duration;

  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.backgroundColor,
    this.valueColor,
    this.duration = const Duration(milliseconds: 1200),
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeInOutCubic,
      builder: (context, animatedValue, child) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: animatedValue,
            minHeight: height,
            backgroundColor: backgroundColor ?? cs.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              valueColor ?? cs.secondary,
            ),
          ),
        );
      },
    );
  }
}

class SpiritualVerseCard extends StatelessWidget {
  final String verse;
  final String attribution;
  final VoidCallback? onSharePressed;

  const SpiritualVerseCard({
    super.key,
    required this.verse,
    required this.attribution,
    this.onSharePressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return GlassCard(
      borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
      padding: const EdgeInsets.all(AppTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTokens.space6),
                decoration: BoxDecoration(
                  color: cs.secondary.withValues(alpha: 0.15),
                  borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusSm)),
                ),
                child: Icon(
                  Icons.auto_awesome_outlined,
                  color: cs.secondary,
                  size: AppTokens.iconSm,
                ),
              ),
              const SizedBox(width: AppTokens.space10),
              Text(
                'Spiritual Verse',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.secondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space20),
          Text(
            verse,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.italic,
              height: 1.6,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: AppTokens.space20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                attribution,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: theme.textTheme.bodySmall?.color,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: cs.secondary.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusSm)),
                ),
                child: IconButton(
                  icon: const Icon(Icons.share_outlined),
                  color: cs.secondary,
                  onPressed: onSharePressed,
                  constraints: const BoxConstraints(minWidth: AppTokens.space32, minHeight: AppTokens.space32),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DonationCtaCard extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback? onDonatePressed;

  const DonationCtaCard({
    super.key,
    required this.title,
    required this.description,
    this.onDonatePressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return GlassCard(
      borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
      padding: const EdgeInsets.all(AppTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppTokens.space10),
            decoration: BoxDecoration(
              color: cs.secondary.withValues(alpha: 0.15),
              borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
            ),
            child: Icon(
              Icons.favorite_outlined,
              color: cs.secondary,
              size: AppTokens.iconLg,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Text(
            title,
            style: GoogleFonts.montserrat(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: theme.textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            description,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: theme.textTheme.bodySmall?.color,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppTokens.space20),
          SizedBox(
            width: double.infinity,
            height: AppTokens.space48,
            child: ElevatedButton.icon(
              onPressed: onDonatePressed,
              icon: const Icon(Icons.favorite_outline, size: 18),
              label: Text(
                'Donate Now',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(AppTokens.radiusXl)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
