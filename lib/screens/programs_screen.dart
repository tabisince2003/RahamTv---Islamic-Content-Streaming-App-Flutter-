import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../theme/app_tokens.dart';
import '../services/youtube_api_service.dart';
import '../view_models/youtube_view_model.dart';
import '../widgets/brand_title.dart';
import '../widgets/glass_card.dart';

const double _largeScreenBreakpoint = 600.0;
const double _maxContentWidth = 900.0;

class ProgramsScreen extends StatefulWidget {
  const ProgramsScreen({super.key});

  @override
  State<ProgramsScreen> createState() => _ProgramsScreenState();
}

class _ProgramsScreenState extends State<ProgramsScreen> {
  List<VideoItem> _latestVideos = [];
  bool _isLoadingLatest = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<YouTubeViewModel>().fetchPlaylists();
      _fetchLatestVideos();
    });
  }

  Future<void> _fetchLatestVideos() async {
    setState(() => _isLoadingLatest = true);
    try {
      final videos = await YouTubeApiService.fetchLatestChannelVideos(maxResults: 20);
      if (mounted) {
        setState(() {
          _latestVideos = videos;
          _isLoadingLatest = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingLatest = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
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
            child: Builder(
              builder: (context) {
                final viewModel = context.watch<YouTubeViewModel>();
                if (viewModel.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (viewModel.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.cloud_off, size: 48, color: cs.error),
                        const SizedBox(height: 16),
                        Text(
                          'Failed to load playlists.\n${viewModel.errorMessage}',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(color: cs.error),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => viewModel.fetchPlaylists(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final playlists = viewModel.playlists.isNotEmpty
                    ? viewModel.playlists
                    : MockData.allPlaylists;

                return _buildContent(context, playlists);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<PlaylistItem> playlists) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    final jumaKhutba = playlists.where((p) => p.title.toLowerCase().contains('juma khutba') || p.title.toLowerCase().contains('jummah')).toList();
    final spiritual = playlists.where((p) =>
        p.title.toLowerCase().contains('tazkiya') ||
        p.title.toLowerCase().contains('tasawwuf') ||
        p.title.toLowerCase().contains('rooh') ||
        p.title.toLowerCase().contains('auliyah') ||
        p.title.toLowerCase().contains('kashkol')).toList();
    final knowledge = playlists.where((p) =>
        p.title.toLowerCase().contains('tareekh') ||
        p.title.toLowerCase().contains('haroof') ||
        p.title.toLowerCase().contains('asma') ||
        p.title.toLowerCase().contains('kitabul') ||
        p.title.toLowerCase().contains('hadees') ||
        p.title.toLowerCase().contains('ayat') ||
        p.title.toLowerCase().contains('dua') ||
        p.title.toLowerCase().contains('al-bukhari') ||
        p.title.toLowerCase().contains('البخاری')).toList();
    final courses = playlists.where((p) =>
        p.title.toLowerCase().contains('course') ||
        p.title.toLowerCase().contains('fehm')).toList();
    final etekaf = playlists.where((p) =>
        p.title.toLowerCase().contains('etekaf') ||
        p.title.toLowerCase().contains('taraweeh')).toList();
    final other = playlists.where((p) =>
        !jumaKhutba.contains(p) &&
        !spiritual.contains(p) &&
        !knowledge.contains(p) &&
        !courses.contains(p) &&
        !etekaf.contains(p)).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth > _largeScreenBreakpoint;

        final content = RefreshIndicator(
          onRefresh: () async {
            await context.read<YouTubeViewModel>().fetchPlaylists();
            await _fetchLatestVideos();
          },
          child: ListView(
            padding: EdgeInsets.only(top: AppTokens.space8, bottom: MediaQuery.of(context).padding.bottom + 90),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space4),
                child: Text(
                  'Browse all RahamTV YouTube playlists. Tap any playlist to start watching.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
              ),
              SizedBox(height: AppTokens.space16),

              // New Posts Section
              if (_latestVideos.isNotEmpty) ..._buildNewPostsSection(_latestVideos),
              if (_isLoadingLatest) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: cs.primary,
                          borderRadius: const BorderRadius.all(Radius.circular(2)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Latest Updates',
                        style: GoogleFonts.montserrat(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppTokens.space8),
                SizedBox(
                  height: 200,
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: cs.primary,
                    ),
                  ),
                ),
                SizedBox(height: AppTokens.space24),
              ],

              if (jumaKhutba.isNotEmpty) ..._buildCategorySection('Juma Khutba (Friday Sermons)', jumaKhutba),
              if (spiritual.isNotEmpty) ..._buildCategorySection('Spiritual Development', spiritual),
              if (knowledge.isNotEmpty) ..._buildCategorySection('Islamic Knowledge', knowledge),
              if (courses.isNotEmpty) ..._buildCategorySection('Educational Courses', courses),
              if (etekaf.isNotEmpty) ..._buildCategorySection('Etekaf & Taraweeh', etekaf),
              if (other.isNotEmpty) ..._buildCategorySection('More Programs', other),

              // Bottom donation CTA
              Padding(
                padding: const EdgeInsets.only(left: AppTokens.space16, right: AppTokens.space16, bottom: AppTokens.space16),
                child: Container(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cs.primary, const Color(0xFFA85A08)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
                    boxShadow: [
                      BoxShadow(
                        color: cs.primary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppTokens.space10),
                        decoration: BoxDecoration(
                          color: cs.secondary.withValues(alpha: 0.2),
                          borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
                        ),
                        child: Icon(
                          Icons.volunteer_activism_outlined,
                          color: cs.secondary,
                          size: 28,
                        ),
                      ),
                      SizedBox(width: AppTokens.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Support Our Mission',
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: cs.onPrimary,
                              ),
                            ),
                            SizedBox(height: AppTokens.space4),
                            Text(
                              'Help us keep spiritual programs free for everyone.',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: cs.onPrimary.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: AppTokens.space8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.secondary,
                          foregroundColor: cs.onSecondary,
                          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space10),
                          shape: RoundedRectangleBorder(
                            borderRadius: const BorderRadius.all(Radius.circular(AppTokens.space20)),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () => context.go('/donation'),
                        child: Text(
                          'Donate',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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
    );
  }

  List<Widget> _buildCategorySection(String title, List<PlaylistItem> playlists) {
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        child: Text(
          title,
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      SizedBox(height: AppTokens.space8),
      SizedBox(
        height: 200,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12),
          itemCount: playlists.length,
          itemBuilder: (context, index) {
            final playlist = playlists[index];
            return _PlaylistCard(key: ValueKey(playlist.id), playlist: playlist);
          },
        ),
      ),
      SizedBox(height: AppTokens.space24),
    ];
  }

  List<Widget> _buildNewPostsSection(List<VideoItem> videos) {
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFFE8A020),
                borderRadius: const BorderRadius.all(Radius.circular(2)),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'New Posts',
              style: GoogleFonts.montserrat(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE8A020).withValues(alpha: 0.2),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8A020),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Latest',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFE8A020),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: AppTokens.space12),
      SizedBox(
        height: 200,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12),
          itemCount: videos.length,
          itemBuilder: (context, index) {
            final video = videos[index];
            return _NewPostCard(key: ValueKey(video.youtubeVideoId), video: video);
          },
        ),
      ),
      SizedBox(height: AppTokens.space24),
    ];
  }
}

class _PlaylistCard extends StatelessWidget {
  final PlaylistItem playlist;

  const _PlaylistCard({super.key, required this.playlist});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Container(
      width: 180,
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.space6),
      child: InkWell(
        onTap: () => context.push('/playlist/${playlist.id}'),
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
              child: GlassCard(
                padding: EdgeInsets.zero,
                borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
                child: Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: playlist.thumbnailUrl,
                      height: 120,
                      width: 180,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 120,
                        width: 180,
                        color: cs.primaryContainer,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 120,
                        width: 180,
                        color: cs.primaryContainer,
                        child: Icon(Icons.playlist_play_rounded, color: cs.primary, size: 40),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.2),
                        child: const Center(
                          child: Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: const BorderRadius.all(Radius.circular(4)),
                        ),
                        child: Text(
                          playlist.videoCount,
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppTokens.space8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                playlist.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: theme.textTheme.bodyLarge?.color,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewPostCard extends StatelessWidget {
  final VideoItem video;

  const _NewPostCard({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.space6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            padding: EdgeInsets.zero,
            borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
            child: InkWell(
              onTap: () {
                if (video.youtubeVideoId.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Playing: ${video.title}'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                }
              },
              borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
                    child: CachedNetworkImage(
                      imageUrl: video.thumbnailUrl,
                      height: 110,
                      width: 160,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 110,
                        width: 160,
                        color: const Color(0xFF2A2A2A),
                        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 110,
                        width: 160,
                        color: const Color(0xFF2A2A2A),
                        child: const Icon(Icons.play_circle_outline, color: Color(0xFFE8A020)),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.2),
                      child: const Center(
                        child: Icon(Icons.play_circle_fill, color: Colors.white, size: 36),
                      ),
                    ),
                  ),
                  if (video.duration.isNotEmpty)
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.8),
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
                    ),
                  if (video.uploadedAgo.isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8A020),
                          borderRadius: const BorderRadius.all(Radius.circular(8)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.fiber_new, color: Colors.white, size: 10),
                            const SizedBox(width: 3),
                            Text(
                              video.uploadedAgo,
                              style: GoogleFonts.inter(
                                fontSize: 8,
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
          ),
          SizedBox(height: AppTokens.space6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
            child: Text(
              video.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.montserrat(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.3,
              ),
            ),
          ),
          if (video.views.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.space4, vertical: 2),
              child: Text(
                '${video.views} views',
                style: GoogleFonts.inter(
                  fontSize: 9,
                  color: const Color(0xFF9E9E9E),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
