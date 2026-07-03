import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../services/youtube_api_service.dart';
import '../data/mock_data.dart';
import '../theme/app_tokens.dart';
import '../widgets/brand_title.dart';
import '../widgets/glass_card.dart';
import 'reel_player_screen.dart';

const double _maxContentWidth = 900.0;

class StatusVideosScreen extends StatefulWidget {
  const StatusVideosScreen({super.key});

  @override
  State<StatusVideosScreen> createState() => _StatusVideosScreenState();
}

class _StatusVideosScreenState extends State<StatusVideosScreen> {
  List<VideoItem> _shorts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchShorts();
  }

  Future<void> _fetchShorts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final shorts = await YouTubeApiService.fetchChannelShorts();
      setState(() {
        _shorts = shorts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _shorts = MockData.statusVideos;
        _isLoading = false;
        _error = 'Failed to load from YouTube. Showing sample videos.';
      });
    }
  }

  void _playVideo(int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReelPlayerScreen(
          videos: _shorts,
          initialIndex: index,
        ),
      ),
    );
  }

  void _shareVideo(VideoItem video) {
    if (video.youtubeVideoId.isNotEmpty && !video.youtubeVideoId.startsWith('vid_')) {
      SharePlus.instance.share(
        ShareParams(
          text: 'Check out this video: https://www.youtube.com/watch?v=${video.youtubeVideoId}',
          subject: video.title,
        ),
      );
    } else {
      SharePlus.instance.share(
        ShareParams(
          text: 'Check out RahamTV - Islamic Content Streaming App',
          subject: 'RahamTV',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const BrandTitle(),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchShorts,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: const Text('Upload feature coming soon!')),
          );
        },
        backgroundColor: cs.secondary,
        foregroundColor: cs.onSecondary,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Add Clip'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount = 2;
          if (constraints.maxWidth > 900) {
            crossAxisCount = 4;
          } else if (constraints.maxWidth > 600) {
            crossAxisCount = 3;
          }

          final grid = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space4),
                  child: Text(
                    _error ?? 'Short spiritual reminders, Quranic recitations, and daily status clips.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: _error != null ? theme.colorScheme.error : theme.textTheme.bodySmall?.color,
                    ),
                  ),
                ),
                SizedBox(height: AppTokens.space12),
                Expanded(
                  child: _isLoading
                      ? const Center(child: const CircularProgressIndicator())
                      : RefreshIndicator(
                          onRefresh: _fetchShorts,
                          child: _shorts.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.video_collection_outlined, size: 64, color: cs.onSurfaceVariant),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No status videos found',
                                        style: GoogleFonts.inter(fontSize: 16, color: cs.onSurfaceVariant),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Pull down to refresh',
                                        style: GoogleFonts.inter(fontSize: 12, color: cs.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                )
                              : GridView.builder(
                                  padding: EdgeInsets.fromLTRB(AppTokens.space12, AppTokens.space12, AppTokens.space12, MediaQuery.of(context).padding.bottom + 90),
                                  itemCount: _shorts.length,
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                    childAspectRatio: 9 / 16,
                                  ),
                                  itemBuilder: (context, index) {
                                    final video = _shorts[index];
                                    return StatusVideoCard(
                                      key: ValueKey(video.youtubeVideoId),
                                      video: video,
                                      onTap: () => _playVideo(index),
                                      onSharePressed: () => _shareVideo(video),
                                    );
                                  },
                                ),
                        ),
                ),
              ],
            );

          if (constraints.maxWidth > _maxContentWidth) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: grid,
              ),
            );
          }

          return grid;
        },
      ),
    );
  }
}

class StatusVideoCard extends StatelessWidget {
  final VideoItem video;
  final VoidCallback? onTap;
  final VoidCallback? onSharePressed;

  const StatusVideoCard({
    super.key,
    required this.video,
    this.onTap,
    this.onSharePressed,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final imageUrl = video.thumbnailUrl;

    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          child: SizedBox(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (imageUrl.startsWith('assets/'))
                  Image.asset(imageUrl, fit: BoxFit.cover)
                else
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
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
                          video.title,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: AppTokens.space2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${video.views} views',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                color: Colors.white70,
                              ),
                            ),
                            InkWell(
                              onTap: onSharePressed,
                              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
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
        ),
      ),
    );
  }
}
