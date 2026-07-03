import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/mock_data.dart';
import '../models/models.dart';
import '../services/youtube_api_service.dart';
import '../theme/app_tokens.dart';
import '../widgets/brand_title.dart';
import '../widgets/glass_card.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/section_header.dart';
import 'live_player_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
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

          // ── Scrollable body ──
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final content = RefreshIndicator(
                    onRefresh: () async {},
                child: ListView(
                  padding: EdgeInsets.only(
                    top: 16,
                    bottom: MediaQuery.of(context).padding.bottom + 90,
                  ),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _FeaturedSeriesCard(),
                        ),
                        const SizedBox(height: AppTokens.space16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _SupportMissionCard(
                            onDonatePressed: () => context.go('/donation'),
                          ),
                        ),
                        const SizedBox(height: AppTokens.space16),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: _AboutChannelCard(),
                        ),
                        const SizedBox(height: AppTokens.space24),
                        const SectionHeader(title: 'Explore Features'),
                        const SizedBox(height: AppTokens.space12),
                        const _CircularCategoriesRow(),
                        const SizedBox(height: AppTokens.space32),
                        SectionHeader(
                          title: 'Full Programs',
                          trailing: TextButton(
                            onPressed: () => context.go('/programs'),
                            child: Text(
                              'See All',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTokens.space12),
                        const _HorizontalProgramsRow(),
                        const SizedBox(height: AppTokens.space32),
                        SectionHeader(
                          title: 'Playlists',
                          trailing: TextButton(
                            onPressed: () => context.go('/programs'),
                            child: Text(
                              'See All',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTokens.space12),
                        const _HorizontalPlaylistsRow(),
                        const SizedBox(height: AppTokens.space32),
                        const SectionHeader(title: 'Status Videos'),
                        const SizedBox(height: AppTokens.space12),
                        const _HorizontalStatusVideosRow(),
                        const SizedBox(height: AppTokens.space16),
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

class _FeaturedSeriesCard extends StatefulWidget {
  @override
  State<_FeaturedSeriesCard> createState() => _FeaturedSeriesCardState();
}

class _FeaturedSeriesCardState extends State<_FeaturedSeriesCard> {
  VideoItem? _liveStream;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLiveStream();
  }

  Future<void> _checkLiveStream() async {
    try {
      final live = await YouTubeApiService.fetchLiveStream();
      if (mounted) {
        setState(() {
          _liveStream = live;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const LoadingCard(height: 200);
    }

    if (_liveStream == null) {
      return const SizedBox.shrink();
    }

    final live = _liveStream!;

    return GlassCard(
      hasAccentGlow: true,
      padding: EdgeInsets.zero,
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      onTap: () {
        if (live.youtubeVideoId.isNotEmpty) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LivePlayerScreen(liveStream: live),
            ),
          );
        }
      },
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(20)),
            child: CachedNetworkImage(
              imageUrl: live.thumbnailUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                height: 200,
                color: cs.primaryContainer.withValues(alpha: 0.3),
              ),
              errorWidget: (context, url, error) => Container(
                height: 200,
                color: cs.primaryContainer.withValues(alpha: 0.3),
                child: Icon(Icons.live_tv, size: 64, color: cs.primary.withValues(alpha: 0.4)),
              ),
            ),
          ),
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  isDark ? const Color(0xFF0A0A0F).withValues(alpha: 0.9) : Colors.black.withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.85),
                      borderRadius: const BorderRadius.all(Radius.circular(20)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'LIVE',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.space10),
                  Text(
                    live.title,
                    style: GoogleFonts.montserrat(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.02,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppTokens.space6),
                  Text(
                    live.channelName,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportMissionCard extends StatelessWidget {
  final VoidCallback onDonatePressed;

  const _SupportMissionCard({required this.onDonatePressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final txt = isDark ? const Color(0xFFFFB74D) : cs.primary;
    final txtMuted = isDark ? const Color(0xFFFFB74D).withValues(alpha: 0.8) : cs.primary.withValues(alpha: 0.7);

    return GlassCard(
      padding: const EdgeInsets.all(AppTokens.space24),
      hasAccentGlow: true,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: cs.secondary.withValues(alpha: isDark ? 0.15 : 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.volunteer_activism_rounded,
              color: cs.secondary,
              size: 28,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Text(
            'Support Our Mission',
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: txt,
              letterSpacing: -0.02,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            'Help us bring high-quality Islamic education to millions worldwide.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: txtMuted,
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppTokens.space20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: onDonatePressed,
              icon: const Icon(Icons.favorite_outline, size: 18),
              label: Text(
                'General Donation',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  letterSpacing: -0.01,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: cs.secondary,
                foregroundColor: cs.onSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutChannelCard extends StatelessWidget {
  const _AboutChannelCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GlassCard(
      padding: const EdgeInsets.all(AppTokens.space20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.all(Radius.circular(14)),
            ),
            child: Icon(
              Icons.info_outline_rounded,
              color: cs.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: AppTokens.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About Raham TV',
                  style: GoogleFonts.montserrat(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Founded in 2004, our mission is to provide a digital sanctuary for modern, tech-savvy audiences seeking high-quality Islamic content.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    height: 1.6,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularCategoriesRow extends StatelessWidget {
  const _CircularCategoriesRow();

  static const _categories = [
    _CategoryData(title: 'Jummah Khutbah', icon: Icons.menu_book_outlined, route: '/programs'),
    _CategoryData(title: 'Tafseer Muneeri', icon: Icons.auto_awesome_outlined, route: '/important_videos'),
    _CategoryData(title: 'Daily Dua', icon: Icons.mosque_outlined, route: '/important_videos'),
    _CategoryData(title: 'Kids Corner', icon: Icons.face_outlined, route: '/status_videos'),
    _CategoryData(title: 'Islamic Calendar', icon: Icons.calendar_month_outlined, route: '/islamic_calendar'),
    _CategoryData(title: 'Qibla Compass', icon: Icons.explore_outlined, route: '/qibla_compass'),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          return Padding(
            key: ValueKey(cat.title),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: InkWell(
              onTap: () => context.push(cat.route),
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              child: SizedBox(
                width: 80,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: cs.primary.withValues(alpha: 0.15),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: cs.primary.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        cat.icon,
                        color: cs.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cat.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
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

class _CategoryData {
  final String title;
  final IconData icon;
  final String route;

  const _CategoryData({required this.title, required this.icon, required this.route});
}

class _HorizontalProgramsRow extends StatelessWidget {
  const _HorizontalProgramsRow();

  static const _mockPrograms = [
    _ProgramData(
      title: 'Understanding the Seerah: Part 1',
      subtitle: '45 mins - Islamic History',
      imageUrl: 'https://images.unsplash.com/photo-1518005020951-eccb494ad742?auto=format&fit=crop&q=80&w=400',
    ),
    _ProgramData(
      title: 'Recitation of Surah Yaseen',
      subtitle: '30 mins - Quranic Virtues',
      imageUrl: 'https://images.unsplash.com/photo-1584281729155-b1a9cb3e058d?auto=format&fit=crop&q=80&w=400',
    ),
    _ProgramData(
      title: 'Path to Inner Peace',
      subtitle: '20 mins - Spiritual Growth',
      imageUrl: 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&fit=crop&q=80&w=400',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: _mockPrograms.length,
        itemBuilder: (context, index) {
          final prog = _mockPrograms[index];
          return Container(
            key: ValueKey(prog.title),
            width: 230,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            child: InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Starting: ${prog.title}'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard(
                    padding: EdgeInsets.zero,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.all(Radius.circular(16)),
                          child: CachedNetworkImage(
                            imageUrl: prog.imageUrl,
                            height: 130,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              height: 130,
                              color: cs.primaryContainer.withValues(alpha: 0.3),
                            ),
                            errorWidget: (context, url, error) => Container(
                              height: 130,
                              color: cs.primaryContainer.withValues(alpha: 0.3),
                              child: Icon(Icons.play_circle_fill, size: 40, color: cs.primary),
                            ),
                          ),
                        ),
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.4),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.space10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prog.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.montserrat(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.schedule_outlined, size: 12,
                                color: Theme.of(context).textTheme.bodySmall?.color),
                            const SizedBox(width: 4),
                            Text(
                              prog.subtitle,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProgramData {
  final String title;
  final String subtitle;
  final String imageUrl;

  const _ProgramData({required this.title, required this.subtitle, required this.imageUrl});
}

class _HorizontalPlaylistsRow extends StatelessWidget {
  const _HorizontalPlaylistsRow();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final playlists = MockData.playlists;

    return SizedBox(
      height: 190,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: playlists.length,
        itemBuilder: (context, index) {
          final playlist = playlists[index];
          return Container(
            key: ValueKey(playlist.id),
            width: 180,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            child: InkWell(
              onTap: () => context.push('/playlist/${playlist.id}'),
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard(
                    padding: EdgeInsets.zero,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.all(Radius.circular(16)),
                          child: CachedNetworkImage(
                            imageUrl: playlist.thumbnailUrl,
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              height: 120,
                              color: cs.primaryContainer.withValues(alpha: 0.3),
                            ),
                            errorWidget: (context, url, error) => Container(
                              height: 120,
                              color: cs.primaryContainer.withValues(alpha: 0.3),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          width: 50,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.6),
                                ],
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.playlist_play_rounded, color: Colors.white, size: 20),
                                const SizedBox(height: 4),
                                Text(
                                  playlist.videoCount,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.space10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      playlist.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HorizontalStatusVideosRow extends StatelessWidget {
  const _HorizontalStatusVideosRow();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final statusVideos = MockData.statusVideos;

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: statusVideos.length,
        itemBuilder: (context, index) {
          final video = statusVideos[index];
          return Container(
            key: ValueKey(video.title),
            width: 115,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            child: GlassCard(
              padding: EdgeInsets.zero,
              borderRadius: const BorderRadius.all(Radius.circular(14)),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Playing: ${video.title}'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                    child: Image.asset(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      cacheWidth: 115,
                      cacheHeight: 200,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: cs.primaryContainer.withValues(alpha: 0.3),
                        child: Icon(Icons.video_collection_outlined, color: cs.primary),
                      ),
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
                    bottom: 8,
                    left: 6,
                    right: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${video.views} views',
                          style: GoogleFonts.inter(
                            fontSize: 8,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
