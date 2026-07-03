import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../theme/app_tokens.dart';
import '../view_models/youtube_view_model.dart';
import '../widgets/glass_card.dart';

const double _largeScreenBreakpoint = 600.0;
const double _maxContentWidth = 800.0;

class PlaylistDetailScreen extends StatefulWidget {
  final int playlistId;

  const PlaylistDetailScreen({super.key, required this.playlistId});

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  PlaylistItem? _playlist;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPlaylist();
  }

  Future<void> _loadPlaylist() async {
    setState(() => _isLoading = true);
    try {
      final viewModel = context.read<YouTubeViewModel>();
      final apiPlaylist = await viewModel.getPlaylistById(widget.playlistId);
      if (apiPlaylist != null) {
        setState(() {
          _playlist = apiPlaylist;
          _isLoading = false;
        });
        return;
      }
    } catch (_) {}

    try {
      final playlist = MockData.allPlaylists.firstWhere((p) => p.id == widget.playlistId);
      final videos = MockData.getVideosForPlaylist(widget.playlistId);
      setState(() {
        _playlist = PlaylistItem(
          id: playlist.id,
          title: playlist.title,
          description: playlist.description,
          thumbnailUrl: playlist.thumbnailUrl,
          videoCount: playlist.videoCount,
          totalDuration: playlist.totalDuration,
          youtubePlaylistId: playlist.youtubePlaylistId,
          videos: videos,
        );
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(backgroundColor: cs.primary),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final playlist = _playlist;
    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: cs.primary),
        body: const Center(child: Text('Playlist not found')),
      );
    }

    final videos = playlist.videos;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth > _largeScreenBreakpoint;

          final content = CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: cs.primary,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    playlist.title,
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: playlist.thumbnailUrl,
                        fit: BoxFit.cover,
                        errorWidget: (context, error, stackTrace) => Container(
                          color: cs.primary,
                          child: const Icon(Icons.playlist_play_rounded, color: Colors.white24, size: 64),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              cs.primary.withValues(alpha: 0.95),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 48,
                        left: 16,
                        right: 16,
                        child: Row(
                          children: [
                            Icon(Icons.playlist_play_rounded, color: cs.secondary, size: 20),
                            const SizedBox(width: 6),
                            Text(
                              '${videos.length} videos  •  ${playlist.videoCount}',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.share_outlined, color: Colors.white),
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        playlist.description,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: AppTokens.space16),
                      if (videos.isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              context.push('/playlist/${playlist.id}/video/0');
                            },
                            icon: const Icon(Icons.play_arrow_rounded, size: 24),
                            label: Text(
                              'Play All (${videos.length} videos)',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: cs.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: AppTokens.space20),
                      Text(
                        'Videos',
                        style: GoogleFonts.montserrat(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              if (videos.isEmpty)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text('No videos available'),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final video = videos[index];
                      return _PlaylistVideoTile(
                        key: ValueKey(video.youtubeVideoId),
                        video: video,
                        index: index,
                        onTap: () {
                          context.push('/playlist/${playlist.id}/video/$index');
                        },
                      );
                    },
                    childCount: videos.length,
                  ),
                ),

              SliverToBoxAdapter(child: SizedBox(height: MediaQuery.of(context).padding.bottom + 90)),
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
}

class _PlaylistVideoTile extends StatelessWidget {
  final VideoItem video;
  final int index;
  final VoidCallback onTap;

  const _PlaylistVideoTile({
    super.key,
    required this.video,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space8),
      child: GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusSm)),
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusSm)),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '${index + 1}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              SizedBox(width: AppTokens.space8),
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: video.thumbnailUrl,
                    width: 120,
                    height: 68,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 120,
                      height: 68,
                      color: cs.surfaceContainer,
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 120,
                      height: 68,
                      color: cs.surfaceContainer,
                      child: Icon(Icons.play_circle_outline, color: cs.primary),
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(3),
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
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${video.views} views',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, size: 18),
              color: cs.onSurfaceVariant,
              onPressed: () {},
            ),
          ],
        ),
      ),
      ),
    );
  }
}

