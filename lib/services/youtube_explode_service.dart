import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../models/models.dart';

/// Service for fetching YouTube data using youtube_explode_dart (no API key needed)
class YouTubeExplodeService {
  static final YoutubeExplode _yt = YoutubeExplode();

  /// Fetches videos for a playlist using its YouTube playlist ID
  static Future<List<VideoItem>> getPlaylistVideos(String youtubePlaylistId) async {
    if (youtubePlaylistId.isEmpty) return [];

    try {
      final videos = <VideoItem>[];
      int index = 1;

      await for (final playlistVideo in _yt.playlists.getVideos(youtubePlaylistId)) {
        try {
          final videoDetails = await _yt.videos.get(playlistVideo.id);
          final thumb = videoDetails.thumbnails;

          // ThumbnailSet has: lowResUrl, medResUrl, highResUrl, standardResUrl, maxResUrl
          String thumbnailUrl = 'https://i.ytimg.com/vi/${playlistVideo.id.value}/hqdefault.jpg';
          if (thumb.highResUrl.isNotEmpty) {
            thumbnailUrl = thumb.highResUrl.toString();
          } else if (thumb.mediumResUrl.isNotEmpty) {
            thumbnailUrl = thumb.mediumResUrl.toString();
          } else if (thumb.standardResUrl.isNotEmpty) {
            thumbnailUrl = thumb.standardResUrl.toString();
          }

          videos.add(VideoItem(
            id: index++,
            title: videoDetails.title,
            thumbnailUrl: thumbnailUrl,
            youtubeVideoId: videoDetails.id.value,
            views: _formatViewCount(videoDetails.engagement.viewCount ?? 0),
            duration: videoDetails.duration != null
                ? _formatDuration(videoDetails.duration!)
                : '',
            channelName: videoDetails.author,
            description: videoDetails.description,
            uploadedAgo: videoDetails.publishDate != null
                ? videoDetails.publishDate!.toLocal().toString().split(' ')[0]
                : '',
          ));
        } catch (_) {
          videos.add(VideoItem(
            id: index++,
            title: playlistVideo.title,
            thumbnailUrl: 'https://i.ytimg.com/vi/${playlistVideo.id.value}/hqdefault.jpg',
            youtubeVideoId: playlistVideo.id.value,
            views: '',
            duration: '',
            channelName: '',
            description: '',
            uploadedAgo: '',
          ));
        }
      }

      return videos;
    } catch (e) {
      return [];
    }
  }

  static String _formatViewCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M views';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K views';
    return '$count views';
  }

  static String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
