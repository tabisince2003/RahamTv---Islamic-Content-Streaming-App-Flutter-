import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../theme/app_colors.dart';


const double _largeScreenBreakpoint = 600.0;
const double _maxContentWidth = 900.0;

/// Screen listing special collections/categories and recently featured content
class ImportantVideosScreen extends StatelessWidget {
  const ImportantVideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final categories = MockData.importantVideoCategories;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth > _largeScreenBreakpoint;

          final content = CustomScrollView(
            slivers: [
              // 1. Hero banner image with overlay title
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: cs.primary,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    'Spiritual Library',
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  centerTitle: false,
                  titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: 'https://picsum.photos/seed/library/800/400',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(color: cs.primary),
                        errorWidget: (context, url, error) => Container(color: cs.primary),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              cs.primary.withValues(alpha: 0.9),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 48,
                        left: 56,
                        right: 16,
                        child: Text(
                          'Access our curated library of wazaif, workshop resources, and Quranic virtues.',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.cream.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Bento-style Grid of Categories
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      'Explore Collections',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Manual Bento-style layout using rows and columns for robust structure
                    _buildBentoGrid(context, categories, isLargeScreen),
                    
                    const SizedBox(height: 28),

                    // 3. Recently Featured title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recently Featured',
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        Icon(
                          Icons.star_rounded,
                          color: cs.secondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 4. Recently Featured Horizontal List
                    SizedBox(
                      height: 190,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: MockData.recommendedVideos.length,
                        itemBuilder: (context, index) {
                          final video = MockData.recommendedVideos[index];
                          return _FeaturedVideoCard(video: video);
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                  ]),
                ),
              ),
            ],
          );

          if (isLargeScreen) {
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

  /// Builds bento structure layout
  Widget _buildBentoGrid(BuildContext context, List<VideoCategory> items, bool isTablet) {
    // Items map:
    // 0: Surah Benefit & Virtues
    // 1: Wazaif
    // 2: Tazkiya Workshop (Highlighted/Active)
    // 3: Asma-e-azam
    // 4: App Beete
    // 5: Shubay Azaala
    // 6: Haroof Tahaji
    // 7: Kitabul Sunnah
    // 8: Tareekh-ul-Oliyah (Full Spans)
    
    return Column(
      children: [
        // Row 1
        Row(
          children: [
            Expanded(child: _buildBentoItem(context, items[0])),
            const SizedBox(width: 10),
            Expanded(child: _buildBentoItem(context, items[1])),
          ],
        ),
        const SizedBox(height: 10),

        // Row 2
        Row(
          children: [
            Expanded(child: _buildBentoItem(context, items[2])), // Tazkiya Workshop
            const SizedBox(width: 10),
            Expanded(child: _buildBentoItem(context, items[3])),
          ],
        ),
        const SizedBox(height: 10),

        // Row 3
        Row(
          children: [
            Expanded(child: _buildBentoItem(context, items[4])),
            const SizedBox(width: 10),
            Expanded(child: _buildBentoItem(context, items[5])),
          ],
        ),
        const SizedBox(height: 10),

        // Row 4
        Row(
          children: [
            Expanded(child: _buildBentoItem(context, items[6])),
            const SizedBox(width: 10),
            Expanded(child: _buildBentoItem(context, items[7])),
          ],
        ),
        const SizedBox(height: 10),

        // Row 5 - Spans Full
        _buildFullWidthBentoItem(context, items[8]),
      ],
    );
  }

  Widget _buildBentoItem(BuildContext context, VideoCategory item) {
    final cs = Theme.of(context).colorScheme;
    final isHighlighted = item.highlighted;

    return Card(
      elevation: isHighlighted ? 6 : 2,
      color: isHighlighted ? cs.primaryContainer : cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isHighlighted ? AppColors.gold : cs.outlineVariant.withValues(alpha: 0.3),
          width: isHighlighted ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opening Collection: ${item.title}')),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 140,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icon with customized backgrounds
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isHighlighted 
                      ? AppColors.gold.withValues(alpha: 0.2)
                      : cs.secondary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  color: isHighlighted ? cs.secondaryContainer : cs.secondary,
                  size: 20,
                ),
              ),
              
              // Title and count
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isHighlighted ? Colors.white : cs.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                      color: isHighlighted ? AppColors.gold : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFullWidthBentoItem(BuildContext context, VideoCategory item) {
    final cs = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DashedBorderPainter(color: AppColors.secondaryFixedDim, strokeWidth: 1.5, gap: 4),
      child: Card(
        elevation: 0,
        color: AppColors.cream.withValues(alpha: 0.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Opening Collection: ${item.title}')),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.icon,
                    color: cs.secondaryContainer,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: GoogleFonts.montserrat(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'A dedicated historical and cultural directory detailing stories of great saints and prophets.',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 11,
fontWeight: FontWeight.bold,
                         color: cs.secondary,
                       ),
                    ),
                    const SizedBox(height: 4),
                    Icon(Icons.arrow_forward_ios_outlined, size: 14, color: cs.secondary),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter for drawing a dashed border
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.gap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(16),
    );

    final Path path = Path()..addRRect(rrect);
    final Path dashPath = Path();

    double distance = 0.0;
    for (final PathMetric measurePath in path.computeMetrics()) {
      while (distance < measurePath.length) {
        dashPath.addPath(
          measurePath.extractPath(distance, distance + gap),
          Offset.zero,
        );
        distance += gap * 2;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Horizontal video card item with Duration badge and play hover effect
class _FeaturedVideoCard extends StatelessWidget {
  final VideoItem video;

  const _FeaturedVideoCard({required this.video});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail Card
          Card(
            elevation: 2,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Playing: ${video.title}')),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: video.thumbnailUrl,
                      height: 110,
                      width: 140,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 110,
                        color: cs.surfaceContainer,
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 110,
                        color: cs.surfaceContainer,
                        child: const Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
                  ),
                  
                  // Hover/Press Overlay representation: play icon in center
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.25),
                      child: const Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                  ),

                  // Bottom duration badge
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        video.duration,
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          
          // Video Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              video.title,
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          )
        ],
      ),
    );
  }
}
