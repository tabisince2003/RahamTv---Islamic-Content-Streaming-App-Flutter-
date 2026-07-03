import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_top_bar.dart';
import 'glass_card.dart';

class FeaturedProgramCard extends StatelessWidget {
  final ProgramItem program;
  final VoidCallback? onTap;

  const FeaturedProgramCard({
    super.key,
    required this.program,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        child: SizedBox(
          height: 240,
          child: Stack(
            children: [
              if (program.thumbnailUrl.startsWith('assets/'))
                Image.asset(
                  program.thumbnailUrl,
                  fit: BoxFit.cover,
                  height: 240,
                  width: double.infinity,
                )
              else
                CachedNetworkImage(
                  imageUrl: program.thumbnailUrl,
                  fit: BoxFit.cover,
                  height: 240,
                  width: double.infinity,
                  placeholder: (context, url) => Container(
                    color: AppColors.surfaceContainer,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: AppColors.surfaceContainer,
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
                      Colors.black.withValues(alpha: 0.75),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space20),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const EyebrowLabel(
                        label: 'Featured Series',
                        backgroundColor: AppColors.secondary,
                        textColor: AppColors.onSecondary,
                      ),
                      const SizedBox(height: AppTokens.space10),
                      Text(
                        program.title,
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Row(
                        children: [
                          const Icon(Icons.schedule_outlined,
                              color: Colors.white70, size: 16),
                          const SizedBox(width: AppTokens.space6),
                          Text(
                            program.schedule,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.white70,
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
      ),
    );
  }
}

class ProgramCard extends StatelessWidget {
  final ProgramItem program;
  final VoidCallback? onTap;

  const ProgramCard({
    super.key,
    required this.program,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (program.thumbnailUrl.startsWith('assets/'))
              Image.asset(
                program.thumbnailUrl,
                fit: BoxFit.cover,
                height: 160,
                width: double.infinity,
              )
            else
              CachedNetworkImage(
                imageUrl: program.thumbnailUrl,
                fit: BoxFit.cover,
                height: 160,
                width: double.infinity,
                placeholder: (context, url) => Container(
                  color: AppColors.surfaceContainer,
                  height: 160,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.surfaceContainer,
                  height: 160,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.space14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program.title,
                    style: GoogleFonts.montserrat(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onBackground,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppTokens.space6),
                  Text(
                    program.description,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppTokens.space12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onTap,
                      style: OutlinedButton.styleFrom(
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        side: const BorderSide(color: AppColors.primary),
                      ),
                      child: Text(
                        'Watch Now',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
