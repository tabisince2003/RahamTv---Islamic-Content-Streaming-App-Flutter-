import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../navigation/scaffold_with_nav_bar.dart';
import '../theme/app_tokens.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/favorites_view_model.dart';
import '../widgets/youtube_player_widget.dart';

class ReelPlayerScreen extends StatefulWidget {
  final List<VideoItem> videos;
  final int initialIndex;

  const ReelPlayerScreen({
    super.key,
    required this.videos,
    this.initialIndex = 0,
  });

  @override
  State<ReelPlayerScreen> createState() => _ReelPlayerScreenState();
}

class _ReelPlayerScreenState extends State<ReelPlayerScreen> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    ScaffoldWithNavBar.enableAutoHide();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    ScaffoldWithNavBar.disableAutoHide();
    _pageController.dispose();
    super.dispose();
  }

  void _shareVideo(VideoItem video) {
    if (video.youtubeVideoId.isNotEmpty && !video.youtubeVideoId.startsWith('vid_')) {
      SharePlus.instance.share(
        ShareParams(
          text: 'Check out this video: https://www.youtube.com/watch?v=${video.youtubeVideoId}',
          subject: video.title,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: widget.videos.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              final video = widget.videos[index];
              return _ReelPage(
                key: ValueKey(video.youtubeVideoId),
                video: video,
                isActive: index == _currentIndex,
                onShare: () => _shareVideo(video),
              );
            },
          ),
          // Top bar
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  Text(
                    '${_currentIndex + 1} / ${widget.videos.length}',
                    style: GoogleFonts.inter(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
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

class _ReelPage extends StatefulWidget {
  final VideoItem video;
  final bool isActive;
  final VoidCallback onShare;

  const _ReelPage({
    super.key,
    required this.video,
    required this.isActive,
    required this.onShare,
  });

  @override
  State<_ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends State<_ReelPage> {
  bool _showControls = true;

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final hasValidId = video.youtubeVideoId.isNotEmpty && !video.youtubeVideoId.startsWith('vid_');
    final authViewModel = context.watch<AuthViewModel>();
    final favoritesViewModel = context.watch<FavoritesViewModel>();
    final isFavorited = favoritesViewModel.isFavorited(video.youtubeVideoId);

    return GestureDetector(
      onTap: () => setState(() => _showControls = !_showControls),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video player
          if (hasValidId && widget.isActive)
            YouTubePlayerWidget(
              videoId: video.youtubeVideoId,
              autoPlay: true,
            )
          else
            Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.play_circle_outline, color: Colors.white54, size: 64),
                    SizedBox(height: AppTokens.space16),
                    Text(
                      'Connect YouTube API',
                      style: GoogleFonts.inter(color: Colors.white54, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

          // Info overlay (bottom)
          if (_showControls)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 80,
              left: 16,
              right: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: AppTokens.space4),
                  Text(
                    video.channelName,
                    style: GoogleFonts.inter(color: Colors.white70, fontSize: 13),
                  ),
                  if (video.views.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${video.views} views',
                      style: GoogleFonts.inter(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),

          // Action buttons (right side)
          if (_showControls)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 80,
              right: 12,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionIcon(
                    icon: isFavorited ? Icons.favorite : Icons.favorite_outline,
                    label: '',
                    isActive: isFavorited,
                    onTap: () {
                      if (authViewModel.isLoggedIn) {
                        final favItem = favoritesViewModel.createVideoFavorite(video);
                        if (favItem != null) {
                          favoritesViewModel.toggleFavorite(
                            authViewModel.currentUser!.uid,
                            favItem,
                          );
                        }
                      } else {
                        context.push('/auth');
                      }
                    },
                  ),
                  SizedBox(height: AppTokens.space20),
                  _ActionIcon(
                    icon: Icons.comment_outlined,
                    label: '',
                    onTap: () {},
                  ),
                  SizedBox(height: AppTokens.space20),
                  _ActionIcon(
                    icon: Icons.share_outlined,
                    label: '',
                    onTap: widget.onShare,
                  ),
                ],
              ),
            ),

          // Progress indicator
          if (!widget.isActive)
            Container(
              color: Colors.black.withValues(alpha: 0.7),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white54),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _ActionIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive
              ? Colors.red.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.red : Colors.white,
          size: 22,
        ),
      ),
    );
  }
}
