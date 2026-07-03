import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../theme/app_tokens.dart';
import '../widgets/glass_card.dart';


const double _largeScreenBreakpoint = 600.0;
const double _maxContentWidth = 900.0;

/// Screen listing special collections/categories and recently featured content
class ImportantVideosScreen extends StatelessWidget {
  const ImportantVideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = MockData.importantVideoCategories;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth > _largeScreenBreakpoint;

          final content = CustomScrollView(
            slivers: [
              // 1. Hero banner image with overlay title
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: const Color(0xFF1A1A1A),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: 'https://picsum.photos/seed/spiritual/800/400',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(color: const Color(0xFF1A1A1A)),
                        errorWidget: (context, url, error) => Container(color: const Color(0xFF1A1A1A)),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              const Color(0xFF1A1A1A).withValues(alpha: 0.95),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 50,
                        left: 56,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Access our curated library of wazaif, workshop',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Spiritual Library',
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.w700,
                                fontSize: 24,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Bento-style Grid of Categories
              SliverPadding(
                padding: EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space16, AppTokens.space16, MediaQuery.of(context).padding.bottom + 90),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      'Explore Collections',
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: AppTokens.space12),

                    // Manual Bento-style layout using rows and columns for robust structure
                    _buildBentoGrid(context, categories, isLargeScreen),
                    
                    SizedBox(height: AppTokens.space24),

                    // 3. Recently Featured title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recently Featured',
                          style: GoogleFonts.montserrat(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFE8A020),
                        ),
                      ],
                    ),
                    SizedBox(height: AppTokens.space12),

                    // 4. Recently Featured Horizontal List
                    SizedBox(
                      height: 190,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: MockData.recommendedVideos.length,
                        itemBuilder: (context, index) {
                          final video = MockData.recommendedVideos[index];
                          return _FeaturedVideoCard(key: ValueKey(video.youtubeVideoId), video: video);
                        },
                      ),
                    ),
                    SizedBox(height: AppTokens.space24),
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
            SizedBox(width: AppTokens.space10),
            Expanded(child: _buildBentoItem(context, items[1])),
          ],
        ),
        SizedBox(height: AppTokens.space10),

        // Row 2
        Row(
          children: [
            Expanded(child: _buildBentoItem(context, items[2])), // Tazkiya Workshop
            SizedBox(width: AppTokens.space10),
            Expanded(child: _buildBentoItem(context, items[3])),
          ],
        ),
        SizedBox(height: AppTokens.space10),

        // Row 3
        Row(
          children: [
            Expanded(child: _buildBentoItem(context, items[4])),
            SizedBox(width: AppTokens.space10),
            Expanded(child: _buildBentoItem(context, items[5])),
          ],
        ),
        SizedBox(height: AppTokens.space10),

        // Row 4
        Row(
          children: [
            Expanded(child: _buildBentoItem(context, items[6])),
            SizedBox(width: AppTokens.space10),
            Expanded(child: _buildBentoItem(context, items[7])),
          ],
        ),
        SizedBox(height: AppTokens.space10),

        // Row 5 - Spans Full
        _buildFullWidthBentoItem(context, items[8]),
      ],
    );
  }

  Widget _buildBentoItem(BuildContext context, VideoCategory item) {
    final isHighlighted = item.highlighted;

    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFE8A020) : const Color(0xFF2A2A2A),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: InkWell(
        onTap: () {
          if (item.title == 'Wazaif') {
            context.push('/wazaif');
          } else if (item.playlistId != null) {
            context.push('/playlist/${item.playlistId}');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Opening Collection: ${item.title}')),
            );
          }
        },
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isHighlighted 
                      ? Colors.white.withValues(alpha: 0.2)
                      : const Color(0xFF3A3A3A),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  color: isHighlighted ? Colors.white : const Color(0xFFE8A020),
                  size: 20,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: isHighlighted ? Colors.white.withValues(alpha: 0.8) : const Color(0xFF9E9E9E),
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
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: Border.all(
          color: const Color(0xFF3A3A3A),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          if (item.playlistId != null) {
            context.push('/playlist/${item.playlistId}');
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Opening Collection: ${item.title}')),
            );
          }
        },
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFF3A3A3A),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  color: const Color(0xFFE8A020),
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
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'A dedicated historical and cultural directory detailing stories of great saints and prophets.',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFF9E9E9E),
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
                      color: const Color(0xFFE8A020),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Icon(Icons.arrow_forward_ios_outlined, size: 14, color: Color(0xFFE8A020)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal video card item with Duration badge and play hover effect
class _FeaturedVideoCard extends StatelessWidget {
  final VideoItem video;

  const _FeaturedVideoCard({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: AppTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            padding: EdgeInsets.zero,
            borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
            child: InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Playing: ${video.title}')),
                );
              },
              borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
                    child: CachedNetworkImage(
                      imageUrl: video.thumbnailUrl,
                      height: 110,
                      width: 140,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 110,
                        color: const Color(0xFF2A2A2A),
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 110,
                        color: const Color(0xFF2A2A2A),
                        child: const Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
                  ),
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
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: const BorderRadius.all(Radius.circular(4)),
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
          const SizedBox(height: AppTokens.space6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
            child: Text(
              video.title,
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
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
