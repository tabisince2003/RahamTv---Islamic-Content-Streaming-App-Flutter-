import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../navigation/scaffold_with_nav_bar.dart';
import '../theme/app_tokens.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/favorites_view_model.dart';
import '../view_models/video_player_view_model.dart';
import '../view_models/youtube_view_model.dart';

const double _largeScreenBreakpoint = 600.0;
const double _maxContentWidth = 900.0;

class VideoPlayerScreen extends StatefulWidget {
  final int playlistId;
  final int videoIndex;

  const VideoPlayerScreen({
    super.key,
    required this.playlistId,
    this.videoIndex = 0,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with WidgetsBindingObserver {
  YoutubePlayerController? _controller;
  String _currentVideoId = '';
  double _playbackSpeed = 1.0;
  bool _isFullscreen = false;
  bool _forceHD = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    ScaffoldWithNavBar.enableAutoHide();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePlayer();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    ScaffoldWithNavBar.disableAutoHide();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final orientation = MediaQuery.of(context).orientation;
    if (orientation == Orientation.landscape && !_isFullscreen) {
      _enterFullscreen();
    } else if (orientation != Orientation.landscape && _isFullscreen) {
      _exitFullscreen();
    }
  }

  void _enterFullscreen() {
    if (!_isFullscreen) {
      setState(() => _isFullscreen = true);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  void _exitFullscreen() {
    if (_isFullscreen) {
      setState(() => _isFullscreen = false);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      ScaffoldWithNavBar.showNavBar();
    }
  }

  void _toggleFullscreen() {
    if (_isFullscreen) {
      _exitFullscreen();
    } else {
      _enterFullscreen();
    }
  }

  void _toggleQuality() {
    setState(() => _forceHD = !_forceHD);
  }

  void _showSpeedSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.space16),
              child: Text('Playback Speed',
                  style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            const Divider(height: 1),
            ...[0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
              final isSelected = _playbackSpeed == speed;
              return ListTile(
                title: Text('${speed}x'),
                trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                onTap: () {
                  setState(() => _playbackSpeed = speed);
                  Navigator.pop(context);
                },
              );
            }),
            SizedBox(height: AppTokens.space8),
          ],
        ),
      ),
    );
  }

  void _initializePlayer() async {
    final viewModel = context.read<VideoPlayerViewModel>();
    PlaylistItem playlist;

    try {
      final ytViewModel = context.read<YouTubeViewModel>();
      final ytPlaylist = await ytViewModel.getPlaylistById(widget.playlistId);
      if (ytPlaylist != null && ytPlaylist.videos.isNotEmpty) {
        playlist = ytPlaylist;
      } else {
        throw Exception('No videos');
      }
    } catch (_) {
      try {
        final mockPlaylist = MockData.allPlaylists.firstWhere((p) => p.id == widget.playlistId);
        final videos = MockData.getVideosForPlaylist(widget.playlistId);
        playlist = PlaylistItem(
          id: mockPlaylist.id,
          title: mockPlaylist.title,
          description: mockPlaylist.description,
          thumbnailUrl: mockPlaylist.thumbnailUrl,
          videoCount: mockPlaylist.videoCount,
          totalDuration: mockPlaylist.totalDuration,
          youtubePlaylistId: mockPlaylist.youtubePlaylistId,
          videos: videos,
        );
      } catch (_) {
        playlist = MockData.playlists.first;
      }
    }

    viewModel.loadPlaylist(playlist.videos, startIndex: widget.videoIndex);
    final video = viewModel.currentVideo;
    if (video != null && video.youtubeVideoId.isNotEmpty) {
      _currentVideoId = video.youtubeVideoId;
      _controller = YoutubePlayerController(
        initialVideoId: _currentVideoId,
        flags: YoutubePlayerFlags(
          autoPlay: true,
          mute: false,
          enableCaption: true,
          isLive: false,
          forceHD: _forceHD,
        ),
      );
    }
    setState(() {});
  }

  void _playVideoById(String videoId) {
    _currentVideoId = videoId;
    _controller?.load(videoId);
    setState(() {});
  }

  void _openOnYouTube() {
    final viewModel = context.read<VideoPlayerViewModel>();
    final video = viewModel.currentVideo;
    if (video != null && video.youtubeVideoId.isNotEmpty && !video.youtubeVideoId.startsWith('vid_')) {
      launchUrl(Uri.parse('https://www.youtube.com/watch?v=${video.youtubeVideoId}'));
    } else {
      final playlist = MockData.allPlaylists.firstWhere(
        (p) => p.id == widget.playlistId,
        orElse: () => MockData.playlists.first,
      );
      if (playlist.youtubePlaylistId.isNotEmpty) {
        launchUrl(Uri.parse('https://www.youtube.com/playlist?list=${playlist.youtubePlaylistId}'));
      }
    }
  }

  void _shareVideo() {
    final viewModel = context.read<VideoPlayerViewModel>();
    final video = viewModel.currentVideo;
    if (video != null && video.youtubeVideoId.isNotEmpty && !video.youtubeVideoId.startsWith('vid_')) {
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
    return Consumer<VideoPlayerViewModel>(
      builder: (context, viewModel, _) {
        final cs = Theme.of(context).colorScheme;
        final video = viewModel.currentVideo;
        if (video == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final screenH = MediaQuery.of(context).size.height;
        final playerH = _isFullscreen ? screenH : 220.0;

        return Scaffold(
          backgroundColor: _isFullscreen ? Colors.black : Theme.of(context).scaffoldBackgroundColor,
          body: Column(
            children: [
              SizedBox(
                height: playerH,
                width: double.infinity,
                child: _controller != null && _currentVideoId.isNotEmpty
                    ? YoutubePlayerBuilder(
                        player: YoutubePlayer(
                          controller: _controller!,
                          showVideoProgressIndicator: true,
                          progressIndicatorColor: cs.primary,
                          bottomActions: [
                            const CurrentPosition(),
                            const SizedBox(width: 10),
                            const ProgressBar(isExpanded: true),
                            const SizedBox(width: 10),
                            const RemainingDuration(),
                            const PlaybackSpeedButton(),
                          ],
                        ),
                        builder: (context, player) => player,
                      )
                    : Container(
                        color: Colors.black,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.play_circle_outline, color: Colors.white.withValues(alpha: 0.7), size: 48),
                              SizedBox(height: AppTokens.space12),
                              Text('Connecting...',
                                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
              ),

              if (!_isFullscreen)
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width > _largeScreenBreakpoint
                            ? _maxContentWidth
                            : double.infinity,
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildVideoInfo(viewModel, video, cs),
                            _buildActionButtons(viewModel, video),
                            _buildVideoDescription(video, cs),
                            const Divider(height: 1, thickness: 0.5),
                            if (viewModel.showQueue) _buildQueueSection(viewModel, cs),
                            if (!viewModel.showQueue) _buildPlaylistQueuePreview(viewModel, cs),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVideoInfo(VideoPlayerViewModel viewModel, VideoItem video, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.all(AppTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(video.title,
              style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface, height: 1.3)),
          SizedBox(height: AppTokens.space8),
          Row(
            children: [
              CircleAvatar(radius: 14, backgroundColor: cs.primary,
                  child: Text('RT', style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white))),
              SizedBox(width: AppTokens.space8),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(video.channelName, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface)),
                Text('${video.views} views  •  ${video.uploadedAgo}', style: GoogleFonts.inter(fontSize: 11, color: cs.onSurfaceVariant)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(20)),
                child: Text('Subscribe', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ],
          ),
          SizedBox(height: AppTokens.space12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _openOnYouTube,
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text('Open in YouTube', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red, width: 1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(VideoPlayerViewModel viewModel, VideoItem video) {
    final authViewModel = context.watch<AuthViewModel>();
    final favoritesViewModel = context.watch<FavoritesViewModel>();
    final isFavorited = favoritesViewModel.isFavorited(video.youtubeVideoId);

    return SizedBox(
      height: 68,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          _ActionButton(
            icon: isFavorited ? Icons.thumb_up : Icons.thumb_up_outlined,
            label: '12K', isActive: isFavorited,
            onTap: () {
              if (authViewModel.isLoggedIn) {
                final favItem = favoritesViewModel.createVideoFavorite(video);
                if (favItem != null) {
                  favoritesViewModel.toggleFavorite(authViewModel.currentUser!.uid, favItem);
                }
              } else {
                context.push('/auth');
              }
            },
          ),
          _ActionButton(icon: Icons.thumb_down_outlined, label: 'Dislike', onTap: () {}),
          _ActionButton(icon: Icons.share_outlined, label: 'Share', onTap: _shareVideo),
          _ActionButton(
            icon: isFavorited ? Icons.bookmark : Icons.bookmark_outline,
            label: 'Save', isActive: isFavorited,
            onTap: () {
              if (authViewModel.isLoggedIn) {
                final favItem = favoritesViewModel.createVideoFavorite(video);
                if (favItem != null) {
                  favoritesViewModel.toggleFavorite(authViewModel.currentUser!.uid, favItem);
                }
              } else {
                context.push('/auth');
              }
            },
          ),
          _ActionButton(
            icon: viewModel.showQueue ? Icons.queue : Icons.queue_outlined,
            label: 'Queue', isActive: viewModel.showQueue,
            onTap: viewModel.toggleQueue,
          ),
          _ActionButton(
            icon: _isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
            label: _isFullscreen ? 'Exit' : 'Fullscreen', isActive: _isFullscreen,
            onTap: _toggleFullscreen,
          ),
          _ActionButton(
            icon: _forceHD ? Icons.hd : Icons.sd,
            label: _forceHD ? 'HD' : 'Auto', isActive: _forceHD,
            onTap: _toggleQuality,
          ),
          _ActionButton(
            icon: Icons.speed, label: '${_playbackSpeed}x',
            isActive: _playbackSpeed != 1.0,
            onTap: _showSpeedSelector,
          ),
        ],
      ),
    );
  }

  Widget _buildVideoDescription(VideoItem video, ColorScheme cs) {
    if (video.description.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(AppTokens.space12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Description', style: GoogleFonts.montserrat(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface)),
        SizedBox(height: AppTokens.space6),
        Text(video.description, style: GoogleFonts.inter(fontSize: 12, color: cs.onSurfaceVariant, height: 1.5)),
      ]),
    );
  }

  Widget _buildPlaylistQueuePreview(VideoPlayerViewModel viewModel, ColorScheme cs) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Up Next', style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
          TextButton(onPressed: viewModel.toggleQueue, child: Text('Show Queue',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: cs.primary))),
        ]),
      ),
      ...viewModel.playlist.asMap().entries.map((entry) {
        final index = entry.key;
        final vid = entry.value;
        final isCurrent = index == viewModel.currentIndex;
        return _QueueVideoTile(
          key: ValueKey(vid.youtubeVideoId),
          video: vid, index: index, isCurrent: isCurrent,
          onTap: () {
            viewModel.playVideo(index);
            if (vid.youtubeVideoId.isNotEmpty) {
              _playVideoById(vid.youtubeVideoId);
            }
          },
        );
      }),
      SizedBox(height: AppTokens.space16),
    ]);
  }

  Widget _buildQueueSection(VideoPlayerViewModel viewModel, ColorScheme cs) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Playlist Queue (${viewModel.playlist.length} videos)',
              style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
          IconButton(icon: const Icon(Icons.close, size: 18), color: cs.onSurfaceVariant, onPressed: viewModel.toggleQueue),
        ]),
      ),
      ...viewModel.playlist.asMap().entries.map((entry) {
        final index = entry.key;
        final vid = entry.value;
        final isCurrent = index == viewModel.currentIndex;
        return _QueueVideoTile(
          key: ValueKey(vid.youtubeVideoId),
          video: vid, index: index, isCurrent: isCurrent,
          onTap: () {
            viewModel.playVideo(index);
            if (vid.youtubeVideoId.isNotEmpty) {
              _playVideoById(vid.youtubeVideoId);
            }
          },
        );
      }),
      SizedBox(height: AppTokens.space16),
    ]);
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _ActionButton({required this.icon, required this.label, required this.onTap, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 20, color: isActive ? cs.primary : cs.onSurfaceVariant),
          SizedBox(height: AppTokens.space4),
          Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500,
              color: isActive ? cs.primary : cs.onSurfaceVariant)),
        ]),
      ),
    );
  }
}

class _QueueVideoTile extends StatelessWidget {
  final VideoItem video;
  final int index;
  final bool isCurrent;
  final VoidCallback onTap;

  const _QueueVideoTile({super.key, required this.video, required this.index, required this.isCurrent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: isCurrent ? cs.primary.withValues(alpha: 0.08) : null,
        child: Row(children: [
          SizedBox(width: 24, child: isCurrent
              ? Icon(Icons.equalizer, color: cs.primary, size: 16)
              : Text('${index + 1}', textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: cs.onSurfaceVariant))),
          SizedBox(width: AppTokens.space8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            child: Stack(children: [
              Image.network(video.thumbnailUrl, width: 100, height: 56, fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(width: 100, height: 56,
                    color: cs.surfaceContainer, child: Icon(Icons.play_circle_outline, size: 20, color: cs.primary))),
              Positioned(bottom: 2, right: 2, child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(2)),
                  child: Text(video.duration,
                      style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white)))),
            ]),
          ),
          SizedBox(width: AppTokens.space10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(video.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontSize: 12, fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                    color: isCurrent ? cs.primary : cs.onSurface, height: 1.3)),
            SizedBox(height: AppTokens.space2),
            Text(video.channelName, style: GoogleFonts.inter(fontSize: 10, color: cs.onSurfaceVariant)),
          ])),
          IconButton(icon: const Icon(Icons.more_vert, size: 16), color: cs.onSurfaceVariant,
              onPressed: () {}, constraints: const BoxConstraints(), padding: EdgeInsets.zero),
        ]),
      ),
    );
  }
}
