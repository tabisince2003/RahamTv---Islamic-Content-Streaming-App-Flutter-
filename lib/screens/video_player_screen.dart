import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../view_models/video_player_view_model.dart';
import '../view_models/youtube_view_model.dart';

const double _largeScreenBreakpoint = 600.0;
const double _maxContentWidth = 900.0;
const double _playerHeightMobile = 220.0;
const double _playerHeightDesktop = 400.0;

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

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  YoutubePlayerController? _youtubeController;
  String _currentVideoId = '';
  List<VideoComment> _comments = [];

  @override
  void initState() {
    super.initState();
    _comments = MockData.videoComments;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePlayer();
    });
  }

  void _initializePlayer() async {
    final viewModel = context.read<VideoPlayerViewModel>();
    // Try YouTubeViewModel first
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
      // Fallback to MockData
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
      _youtubeController = YoutubePlayerController(
        initialVideoId: _currentVideoId,
        flags: const YoutubePlayerFlags(
          autoPlay: true,
          mute: false,
          enableCaption: true,
          isLive: false,
          forceHD: false,
        ),
      );
      setState(() {});
    }
  }

  void _playVideoById(String videoId) {
    _currentVideoId = videoId;
    _youtubeController?.load(videoId);
    setState(() {});
  }

  void _openOnYouTube() {
    final viewModel = context.read<VideoPlayerViewModel>();
    final video = viewModel.currentVideo;
    final playlist = MockData.allPlaylists.firstWhere(
      (p) => p.id == widget.playlistId,
      orElse: () => MockData.playlists.first,
    );

    if (video != null && video.youtubeVideoId.isNotEmpty && !video.youtubeVideoId.startsWith('vid_')) {
      launchUrl(Uri.parse('https://www.youtube.com/watch?v=${video.youtubeVideoId}'));
    } else if (playlist.youtubePlaylistId.isNotEmpty) {
      launchUrl(Uri.parse('https://www.youtube.com/playlist?list=${playlist.youtubePlaylistId}'));
    }
  }

  @override
  void dispose() {
    _youtubeController?.dispose();
    super.dispose();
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

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isLargeScreen = constraints.maxWidth > _largeScreenBreakpoint;
              final playerHeight = isLargeScreen ? _playerHeightDesktop : _playerHeightMobile;

              return Column(
                children: [
                  SizedBox(height: MediaQuery.of(context).padding.top),
                  SizedBox(
                    height: playerHeight,
                    width: double.infinity,
                    child: _currentVideoId.isNotEmpty
                        ? YoutubePlayerBuilder(
                            player: YoutubePlayer(
                              controller: _youtubeController!,
                              showVideoProgressIndicator: true,
                              progressIndicatorColor: Theme.of(context).colorScheme.primary,
                              onReady: () {},
                            ),
                            builder: (context, player) => player,
                          )
                        : Container(
                            color: Colors.black,
                            child: const Center(
                              child: CircularProgressIndicator(color: Colors.white),
                            ),
                          ),
                  ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isLargeScreen ? _maxContentWidth : double.infinity,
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
                              if (viewModel.showComments) _buildCommentsSection(cs),
                              if (!viewModel.showQueue && !viewModel.showComments)
                                _buildPlaylistQueuePreview(viewModel, cs),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildVideoInfo(VideoPlayerViewModel viewModel, VideoItem video, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            video.title,
            style: GoogleFonts.montserrat(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: cs.primary,
                child: Text(
                  'RT',
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.channelName,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      '${video.views} views  •  ${video.uploadedAgo}',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Subscribe',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openOnYouTube(),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(
                'Open in YouTube',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(VideoPlayerViewModel viewModel, VideoItem video) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ActionButton(
            icon: Icons.thumb_up_outlined,
            label: '12K',
            onTap: () {},
          ),
          _ActionButton(
            icon: Icons.thumb_down_outlined,
            label: 'Dislike',
            onTap: () {},
          ),
          _ActionButton(
            icon: Icons.share_outlined,
            label: 'Share',
            onTap: () {},
          ),
          _ActionButton(
            icon: Icons.playlist_add,
            label: 'Save',
            onTap: () {},
          ),
          _ActionButton(
            icon: viewModel.showQueue ? Icons.queue : Icons.queue_outlined,
            label: 'Queue',
            isActive: viewModel.showQueue,
            onTap: viewModel.toggleQueue,
          ),
        ],
      ),
    );
  }

  Widget _buildVideoDescription(VideoItem video, ColorScheme cs) {
    if (video.description.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: GoogleFonts.montserrat(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            video.description,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: cs.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaylistQueuePreview(VideoPlayerViewModel viewModel, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Up Next',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              TextButton(
                onPressed: viewModel.toggleQueue,
                child: Text(
                  'Show Queue',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...viewModel.playlist.asMap().entries.map((entry) {
          final index = entry.key;
          final vid = entry.value;
          final isCurrent = index == viewModel.currentIndex;

          return _QueueVideoTile(
            video: vid,
            index: index,
            isCurrent: isCurrent,
            onTap: () {
              viewModel.playVideo(index);
              if (vid.youtubeVideoId.isNotEmpty) {
                _playVideoById(vid.youtubeVideoId);
              }
            },
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildQueueSection(VideoPlayerViewModel viewModel, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Playlist Queue (${viewModel.playlist.length} videos)',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                color: cs.onSurfaceVariant,
                onPressed: viewModel.toggleQueue,
              ),
            ],
          ),
        ),
        ...viewModel.playlist.asMap().entries.map((entry) {
          final index = entry.key;
          final vid = entry.value;
          final isCurrent = index == viewModel.currentIndex;

          return _QueueVideoTile(
            video: vid,
            index: index,
            isCurrent: isCurrent,
            onTap: () {
              viewModel.playVideo(index);
              if (vid.youtubeVideoId.isNotEmpty) {
                _playVideoById(vid.youtubeVideoId);
              }
            },
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCommentsSection(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
          child: Text(
            'Comments (${_comments.length})',
            style: GoogleFonts.montserrat(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
        ),
        ..._comments.map((comment) => _CommentTile(comment: comment)),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? cs.primary : cs.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: isActive ? cs.primary : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QueueVideoTile extends StatelessWidget {
  final VideoItem video;
  final int index;
  final bool isCurrent;
  final VoidCallback onTap;

  const _QueueVideoTile({
    required this.video,
    required this.index,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        color: isCurrent ? cs.primary.withValues(alpha: 0.08) : null,
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: isCurrent
                  ? Icon(Icons.equalizer, color: cs.primary, size: 16)
                  : Text(
                      '${index + 1}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
            ),
            const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                children: [
                  Image.network(
                    video.thumbnailUrl,
                    width: 100,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 100,
                      height: 56,
                      color: cs.surfaceContainer,
                      child: Icon(Icons.play_circle_outline, size: 20, color: cs.primary),
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        video.duration,
                        style: GoogleFonts.inter(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w500,
                      color: isCurrent ? cs.primary : cs.onSurface,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    video.channelName,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, size: 16),
              color: cs.onSurfaceVariant,
              onPressed: () {},
              constraints: const BoxConstraints(),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final VideoComment comment;

  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: cs.primaryContainer,
            child: Text(
              comment.username[0].toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: cs.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.username,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment.timestamp,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.text,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: cs.onSurface,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.thumb_up_outlined, size: 14, color: cs.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      '${comment.likes}',
                      style: GoogleFonts.inter(fontSize: 10, color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.thumb_down_outlined, size: 14, color: cs.onSurfaceVariant),
                    const SizedBox(width: 12),
                    Text(
                      'Reply',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
