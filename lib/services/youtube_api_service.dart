import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../data/mock_data.dart';

/// Service for fetching YouTube Data API v3
class YouTubeApiService {
  static const String _baseUrl = 'https://www.googleapis.com/youtube/v3';
  static const String _cacheKeyPlaylists = 'cached_playlists';
  static const String _cacheKeyVideos = 'cached_videos_';
  static const String _cacheKeyShorts = 'cached_shorts';
  static const Duration _cacheDuration = Duration(hours: 24);

  /// Fetches all playlists for RahamTV channel
  static Future<List<PlaylistItem>> fetchPlaylists() async {
    if (AppConfig.useYouTubeApi && AppConfig.youtubeApiKey != 'YOUR_YOUTUBE_API_KEY_HERE') {
      try {
        return await _fetchFromApi();
      } catch (e) {
        // Fall back to cache or mock data
        final cached = await _loadCachedPlaylists();
        if (cached != null) return cached;
        rethrow;
      }
    }
    // Use mock data
    return MockData.allPlaylists;
  }

  /// Fetches videos for a specific playlist
  static Future<List<VideoItem>> fetchPlaylistVideos(String playlistId, {int playlistItemId = 0}) async {
    if (AppConfig.useYouTubeApi && AppConfig.youtubeApiKey != 'YOUR_YOUTUBE_API_KEY_HERE') {
      try {
        return await _fetchVideosFromApi(playlistId, playlistItemId);
      } catch (e) {
        final cached = await _loadCachedVideos(playlistId);
        if (cached != null) return cached;
        rethrow;
      }
    }
    // Use mock data
    return MockData.getVideosForPlaylist(playlistItemId);
  }

  /// Fetches YouTube Shorts from the channel
  static Future<List<VideoItem>> fetchChannelShorts() async {
    if (AppConfig.useYouTubeApi && AppConfig.youtubeApiKey != 'YOUR_YOUTUBE_API_KEY_HERE') {
      try {
        return await _fetchShortsFromApi();
      } catch (e) {
        final cached = await _loadCachedShorts();
        if (cached != null && cached.isNotEmpty) return cached;
        rethrow;
      }
    }
    // Use mock data
    return MockData.statusVideos;
  }

  /// Checks if there's an active live stream on the channel
  /// Returns VideoItem if live, null otherwise
  static Future<VideoItem?> fetchLiveStream() async {
    if (AppConfig.useYouTubeApi && AppConfig.youtubeApiKey != 'YOUR_YOUTUBE_API_KEY_HERE') {
      try {
        return await _fetchLiveStreamFromApi();
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  /// Fetches latest videos from the channel (both long and shorts)
  static Future<List<VideoItem>> fetchLatestChannelVideos({int maxResults = 20}) async {
    if (AppConfig.useYouTubeApi && AppConfig.youtubeApiKey != 'YOUR_YOUTUBE_API_KEY_HERE') {
      try {
        return await _fetchLatestVideosFromApi(maxResults: maxResults);
      } catch (e) {
        final cached = await _loadCachedLatestVideos();
        if (cached != null && cached.isNotEmpty) return cached;
        return MockData.statusVideos;
      }
    }
    return MockData.statusVideos;
  }

  static Future<List<VideoItem>> _fetchLatestVideosFromApi({int maxResults = 20}) async {
    final videos = <VideoItem>[];

    final uri = Uri.parse('$_baseUrl/search').replace(
      queryParameters: {
        'part': 'snippet',
        'channelId': AppConfig.channelId,
        'order': 'date',
        'maxResults': '$maxResults',
        'type': 'video',
        'key': AppConfig.youtubeApiKey,
      },
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('YouTube API error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>;

    final videoIds = <String>[];
    for (final item in items) {
      final snippet = item['snippet'] as Map<String, dynamic>;
      final videoId = item['id']?['videoId'] as String? ?? '';
      if (videoId.isNotEmpty) {
        videoIds.add(videoId);
        videos.add(VideoItem(
          id: videos.length + 1,
          title: snippet['title'] ?? '',
          thumbnailUrl: _getThumbnailUrl(snippet['thumbnails']),
          youtubeVideoId: videoId,
          views: '',
          duration: '',
          channelName: snippet['channelTitle'] ?? 'Raham TV',
          description: snippet['description'] ?? '',
          uploadedAgo: _formatPublishedAt(snippet['publishedAt'] as String? ?? ''),
        ));
      }
    }

    // Fetch duration details for all videos
    if (videoIds.isNotEmpty) {
      final videoIdsStr = videoIds.join(',');
      final videoDetails = await _getVideoDetails(videoIdsStr);

      final detailedVideos = <VideoItem>[];
      for (final video in videos) {
        final details = videoDetails[video.youtubeVideoId];
        if (details != null) {
          final duration = details['duration'] as String? ?? '';
          final viewCount = details['viewCount'] as String? ?? '';
          detailedVideos.add(VideoItem(
            id: video.id,
            title: video.title,
            thumbnailUrl: video.thumbnailUrl,
            youtubeVideoId: video.youtubeVideoId,
            views: _formatViewCountString(viewCount),
            duration: _formatDurationString(duration),
            channelName: video.channelName,
            description: video.description,
            uploadedAgo: video.uploadedAgo,
          ));
        } else {
          detailedVideos.add(video);
        }
      }

      await _cacheLatestVideos(detailedVideos);
      return detailedVideos;
    }

    await _cacheLatestVideos(videos);
    return videos;
  }

  /// Format publishedAt timestamp to relative time
  static String _formatPublishedAt(String publishedAt) {
    if (publishedAt.isEmpty) return '';
    try {
      final date = DateTime.parse(publishedAt).toLocal();
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays > 365) {
        return '${(difference.inDays / 365).floor()} year${difference.inDays > 365 ? 's' : ''} ago';
      } else if (difference.inDays > 30) {
        return '${(difference.inDays / 30).floor()} month${difference.inDays > 30 ? 's' : ''} ago';
      } else if (difference.inDays > 0) {
        return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes} min${difference.inMinutes > 1 ? 's' : ''} ago';
      } else {
        return 'Just now';
      }
    } catch (_) {
      return '';
    }
  }

  static Future<VideoItem?> _fetchLiveStreamFromApi() async {
    final uri = Uri.parse('$_baseUrl/search').replace(
      queryParameters: {
        'part': 'snippet',
        'channelId': AppConfig.channelId,
        'eventType': 'live',
        'type': 'video',
        'maxResults': '1',
        'key': AppConfig.youtubeApiKey,
      },
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>? ?? [];

    if (items.isEmpty) return null;

    final item = items[0] as Map<String, dynamic>;
    final snippet = item['snippet'] as Map<String, dynamic>;
    final videoId = item['id']?['videoId'] as String? ?? '';

    if (videoId.isEmpty) return null;

    return VideoItem(
      id: 0,
      title: snippet['title'] ?? '',
      thumbnailUrl: _getThumbnailUrl(snippet['thumbnails']),
      youtubeVideoId: videoId,
      views: '',
      duration: '',
      channelName: snippet['channelTitle'] ?? 'Raham TV',
      description: snippet['description'] ?? '',
      uploadedAgo: '',
    );
  }

  static Future<List<PlaylistItem>> _fetchFromApi() async {
    final allPlaylists = <PlaylistItem>[];
    String? nextPageToken;

    do {
      final uri = Uri.parse('$_baseUrl/playlists').replace(
        queryParameters: {
          'part': 'snippet,contentDetails',
          'channelId': AppConfig.channelId,
          'maxResults': '50',
          if (nextPageToken != null) 'pageToken': nextPageToken,
          'key': AppConfig.youtubeApiKey,
        },
      );

      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw Exception('YouTube API error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>;

      for (int i = 0; i < items.length; i++) {
        final item = items[i] as Map<String, dynamic>;
        final snippet = item['snippet'] as Map<String, dynamic>;
        final contentDetails = item['contentDetails'] as Map<String, dynamic>;

        allPlaylists.add(PlaylistItem(
          id: i + 1,
          title: snippet['title'] ?? '',
          description: snippet['description'] ?? '',
          thumbnailUrl: _getThumbnailUrl(snippet['thumbnails']),
          videoCount: '${contentDetails['itemCount'] ?? 0} videos',
          totalDuration: '',
          youtubePlaylistId: item['id'] ?? '',
          videos: [], // filled when opened
        ));
      }

      nextPageToken = data['nextPageToken'] as String?;
    } while (nextPageToken != null);

    await _cachePlaylists(allPlaylists);
    return allPlaylists;
  }

  static Future<List<VideoItem>> _fetchVideosFromApi(String playlistId, int playlistItemId) async {
    final videos = <VideoItem>[];
    String? nextPageToken;

    do {
      final uri = Uri.parse('$_baseUrl/playlistItems').replace(
        queryParameters: {
          'part': 'snippet,contentDetails',
          'playlistId': playlistId,
          'maxResults': '50',
          if (nextPageToken != null) 'pageToken': nextPageToken,
          'key': AppConfig.youtubeApiKey,
        },
      );

      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw Exception('YouTube API error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>;

      for (int i = 0; i < items.length; i++) {
        final item = items[i] as Map<String, dynamic>;
        final snippet = item['snippet'] as Map<String, dynamic>;
        final contentDetails = item['contentDetails'] as Map<String, dynamic>;

        videos.add(VideoItem(
          id: playlistItemId * 1000 + i + 1,
          title: snippet['title'] ?? '',
          thumbnailUrl: _getThumbnailUrl(snippet['thumbnails']),
          youtubeVideoId: contentDetails['videoId'] ?? '',
          views: '',
          duration: '',
          channelName: snippet['channelTitle'] ?? 'Raham TV',
          description: snippet['description'] ?? '',
          uploadedAgo: '',
        ));
      }

      nextPageToken = data['nextPageToken'] as String?;
    } while (nextPageToken != null);

    await _cacheVideos(playlistId, videos);
    return videos;
  }

  /// Fetches shorts from channel uploads playlist, filtering by short duration
  static Future<List<VideoItem>> _fetchShortsFromApi() async {
    // Overall timeout to prevent infinite loading
    return _fetchShortsWithTimeout().timeout(const Duration(seconds: 60));
  }

  static Future<List<VideoItem>> _fetchShortsWithTimeout() async {
    final allVideos = <VideoItem>[];
    String? nextPageToken;

    // First, get the channel's uploads playlist ID
    final uploadsPlaylistId = await _getChannelUploadsPlaylistId();
    if (uploadsPlaylistId == null) {
      throw Exception('Could not find channel uploads playlist');
    }

    // Fetch videos from uploads playlist (max 500 to avoid timeout/quota issues)
    do {
      final uri = Uri.parse('$_baseUrl/playlistItems').replace(
        queryParameters: {
          'part': 'snippet,contentDetails',
          'playlistId': uploadsPlaylistId,
          'maxResults': '50',
          if (nextPageToken != null) 'pageToken': nextPageToken,
          'key': AppConfig.youtubeApiKey,
        },
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw Exception('YouTube API error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>;

      for (int i = 0; i < items.length; i++) {
        final item = items[i] as Map<String, dynamic>;
        final snippet = item['snippet'] as Map<String, dynamic>;
        final contentDetails = item['contentDetails'] as Map<String, dynamic>;
        final videoId = contentDetails['videoId'] as String? ?? '';

        if (videoId.isNotEmpty) {
          allVideos.add(VideoItem(
            id: allVideos.length + 1,
            title: snippet['title'] ?? '',
            thumbnailUrl: _getThumbnailUrl(snippet['thumbnails']),
            youtubeVideoId: videoId,
            views: '',
            duration: '',
            channelName: snippet['channelTitle'] ?? 'Raham TV',
            description: snippet['description'] ?? '',
            uploadedAgo: '',
          ));
        }
      }

      nextPageToken = data['nextPageToken'] as String?;
    } while (nextPageToken != null && allVideos.length < 500);

    // Get duration details for ALL collected videos in batches of 50
    if (allVideos.isNotEmpty) {
      final shorts = <VideoItem>[];
      int shortId = 1;

      for (int start = 0; start < allVideos.length; start += 50) {
        final end = (start + 50 > allVideos.length) ? allVideos.length : start + 50;
        final batch = allVideos.sublist(start, end);
        final videoIds = batch.map((v) => v.youtubeVideoId).join(',');
        final videoDetails = await _getVideoDetails(videoIds);

        for (final video in batch) {
          final details = videoDetails[video.youtubeVideoId];
          if (details != null) {
            final duration = details['duration'] as String? ?? '';
            final viewCount = details['viewCount'] as String? ?? '';
            final durationSeconds = _parseDurationToSeconds(duration);

            if (durationSeconds > 0 && durationSeconds <= 60) {
              shorts.add(VideoItem(
                id: shortId++,
                title: video.title,
                thumbnailUrl: video.thumbnailUrl,
                youtubeVideoId: video.youtubeVideoId,
                views: _formatViewCountString(viewCount),
                duration: _formatDurationString(duration),
                channelName: video.channelName,
                description: video.description,
                uploadedAgo: '',
              ));
            }
          } else {
            shorts.add(VideoItem(
              id: shortId++,
              title: video.title,
              thumbnailUrl: video.thumbnailUrl,
              youtubeVideoId: video.youtubeVideoId,
              views: '',
              duration: '',
              channelName: video.channelName,
              description: video.description,
              uploadedAgo: '',
            ));
          }
        }
      }

      await _cacheShorts(shorts);
      return shorts;
    }

    await _cacheShorts(allVideos);
    return allVideos;
  }

  /// Get the channel's uploads playlist ID
  static Future<String?> _getChannelUploadsPlaylistId() async {
    final uri = Uri.parse('$_baseUrl/channels').replace(
      queryParameters: {
        'part': 'contentDetails',
        'id': AppConfig.channelId,
        'key': AppConfig.youtubeApiKey,
      },
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>?;
    if (items == null || items.isEmpty) return null;

    final contentDetails = items[0]['contentDetails'] as Map<String, dynamic>;
    final relatedPlaylists = contentDetails['relatedPlaylists'] as Map<String, dynamic>;
    return relatedPlaylists['uploads'] as String?;
  }

  /// Get video details (duration, viewCount) for a comma-separated list of video IDs
  static Future<Map<String, Map<String, dynamic>>> _getVideoDetails(String videoIds) async {
    final uri = Uri.parse('$_baseUrl/videos').replace(
      queryParameters: {
        'part': 'contentDetails,statistics',
        'id': videoIds,
        'key': AppConfig.youtubeApiKey,
      },
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) return {};

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>? ?? [];

    final result = <String, Map<String, dynamic>>{};
    for (final item in items) {
      final id = item['id'] as String;
      final contentDetails = item['contentDetails'] as Map<String, dynamic>? ?? {};
      final statistics = item['statistics'] as Map<String, dynamic>? ?? {};
      result[id] = {
        'duration': contentDetails['duration'] as String? ?? '',
        'viewCount': statistics['viewCount'] as String? ?? '0',
      };
    }
    return result;
  }

  /// Parse ISO 8601 duration (PT1M30S) to seconds
  static int _parseDurationToSeconds(String isoDuration) {
    if (isoDuration.isEmpty) return 0;
    final regex = RegExp(r'PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?');
    final match = regex.firstMatch(isoDuration);
    if (match == null) return 0;

    final hours = int.tryParse(match.group(1) ?? '0') ?? 0;
    final minutes = int.tryParse(match.group(2) ?? '0') ?? 0;
    final seconds = int.tryParse(match.group(3) ?? '0') ?? 0;

    return (hours * 3600) + (minutes * 60) + seconds;
  }

  /// Format view count string
  static String _formatViewCountString(String viewCount) {
    final count = int.tryParse(viewCount) ?? 0;
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '$count';
  }

  /// Format ISO duration to readable string (PT1M30S -> 1:30)
  static String _formatDurationString(String isoDuration) {
    if (isoDuration.isEmpty) return '';
    final seconds = _parseDurationToSeconds(isoDuration);
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (m > 0) return '$m:${s.toString().padLeft(2, '0')}';
    return '0:${s.toString().padLeft(2, '0')}';
  }

  static String _getThumbnailUrl(dynamic thumbnails) {
    if (thumbnails == null) return '';
    final map = thumbnails as Map<String, dynamic>;
    // Prefer maxres, fallback to high, then medium, then default
    return map['maxres']?['url']
        ?? map['high']?['url']
        ?? map['medium']?['url']
        ?? map['default']?['url']
        ?? '';
  }

  // Cache methods
  static Future<void> _cachePlaylists(List<PlaylistItem> playlists) async {
    final prefs = await SharedPreferences.getInstance();
    final json = playlists.map((p) => {
      'id': p.id,
      'title': p.title,
      'description': p.description,
      'thumbnailUrl': p.thumbnailUrl,
      'videoCount': p.videoCount,
      'totalDuration': p.totalDuration,
      'youtubePlaylistId': p.youtubePlaylistId,
    }).toList();
    await prefs.setString(_cacheKeyPlaylists, jsonEncode(json));
    await prefs.setString('${_cacheKeyPlaylists}_time', DateTime.now().toIso8601String());
  }

  static Future<List<PlaylistItem>?> _loadCachedPlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKeyPlaylists);
    if (cached == null) return null;

    final cacheTime = prefs.getString('${_cacheKeyPlaylists}_time');
    if (cacheTime != null) {
      final cachedAt = DateTime.parse(cacheTime);
      if (DateTime.now().difference(cachedAt) > _cacheDuration) return null;
    }

    final list = jsonDecode(cached) as List<dynamic>;
    return list.map((item) {
      final map = item as Map<String, dynamic>;
      return PlaylistItem(
        id: map['id'] as int,
        title: map['title'] as String,
        description: map['description'] as String,
        thumbnailUrl: map['thumbnailUrl'] as String,
        videoCount: map['videoCount'] as String,
        totalDuration: map['totalDuration'] as String,
        youtubePlaylistId: map['youtubePlaylistId'] as String,
        videos: [],
      );
    }).toList();
  }

  static Future<void> _cacheVideos(String playlistId, List<VideoItem> videos) async {
    final prefs = await SharedPreferences.getInstance();
    final json = videos.map((v) => {
      'id': v.id,
      'title': v.title,
      'thumbnailUrl': v.thumbnailUrl,
      'youtubeVideoId': v.youtubeVideoId,
      'views': v.views,
      'duration': v.duration,
      'channelName': v.channelName,
      'description': v.description,
      'uploadedAgo': v.uploadedAgo,
    }).toList();
    await prefs.setString('$_cacheKeyVideos$playlistId', jsonEncode(json));
  }

  static Future<List<VideoItem>?> _loadCachedVideos(String playlistId) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('$_cacheKeyVideos$playlistId');
    if (cached == null) return null;

    final list = jsonDecode(cached) as List<dynamic>;
    return list.map((item) {
      final map = item as Map<String, dynamic>;
      return VideoItem(
        id: map['id'] as int,
        title: map['title'] as String,
        thumbnailUrl: map['thumbnailUrl'] as String,
        youtubeVideoId: map['youtubeVideoId'] as String,
        views: map['views'] as String,
        duration: map['duration'] as String,
        channelName: map['channelName'] as String,
        description: map['description'] as String,
        uploadedAgo: map['uploadedAgo'] as String,
      );
    }).toList();
  }

  static Future<void> _cacheShorts(List<VideoItem> shorts) async {
    final prefs = await SharedPreferences.getInstance();
    final json = shorts.map((v) => {
      'id': v.id,
      'title': v.title,
      'thumbnailUrl': v.thumbnailUrl,
      'youtubeVideoId': v.youtubeVideoId,
      'views': v.views,
      'duration': v.duration,
      'channelName': v.channelName,
      'description': v.description,
      'uploadedAgo': v.uploadedAgo,
    }).toList();
    await prefs.setString(_cacheKeyShorts, jsonEncode(json));
    await prefs.setString('${_cacheKeyShorts}_time', DateTime.now().toIso8601String());
  }

  static Future<List<VideoItem>?> _loadCachedShorts() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKeyShorts);
    if (cached == null) return null;

    final cacheTime = prefs.getString('${_cacheKeyShorts}_time');
    if (cacheTime != null) {
      final cachedAt = DateTime.parse(cacheTime);
      if (DateTime.now().difference(cachedAt) > _cacheDuration) return null;
    }

    final list = jsonDecode(cached) as List<dynamic>;
    return list.map((item) {
      final map = item as Map<String, dynamic>;
      return VideoItem(
        id: map['id'] as int,
        title: map['title'] as String,
        thumbnailUrl: map['thumbnailUrl'] as String,
        youtubeVideoId: map['youtubeVideoId'] as String,
        views: map['views'] as String,
        duration: map['duration'] as String,
        channelName: map['channelName'] as String,
        description: map['description'] as String,
        uploadedAgo: map['uploadedAgo'] as String,
      );
    }).toList();
  }

  static const String _cacheKeyLatestVideos = 'cached_latest_videos';

  static Future<void> _cacheLatestVideos(List<VideoItem> videos) async {
    final prefs = await SharedPreferences.getInstance();
    final json = videos.map((v) => {
      'id': v.id,
      'title': v.title,
      'thumbnailUrl': v.thumbnailUrl,
      'youtubeVideoId': v.youtubeVideoId,
      'views': v.views,
      'duration': v.duration,
      'channelName': v.channelName,
      'description': v.description,
      'uploadedAgo': v.uploadedAgo,
    }).toList();
    await prefs.setString(_cacheKeyLatestVideos, jsonEncode(json));
    await prefs.setString('${_cacheKeyLatestVideos}_time', DateTime.now().toIso8601String());
  }

  static Future<List<VideoItem>?> _loadCachedLatestVideos() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKeyLatestVideos);
    if (cached == null) return null;

    final cacheTime = prefs.getString('${_cacheKeyLatestVideos}_time');
    if (cacheTime != null) {
      final cachedAt = DateTime.parse(cacheTime);
      if (DateTime.now().difference(cachedAt) > _cacheDuration) return null;
    }

    final list = jsonDecode(cached) as List<dynamic>;
    return list.map((item) {
      final map = item as Map<String, dynamic>;
      return VideoItem(
        id: map['id'] as int,
        title: map['title'] as String,
        thumbnailUrl: map['thumbnailUrl'] as String,
        youtubeVideoId: map['youtubeVideoId'] as String,
        views: map['views'] as String,
        duration: map['duration'] as String,
        channelName: map['channelName'] as String,
        description: map['description'] as String,
        uploadedAgo: map['uploadedAgo'] as String,
      );
    }).toList();
  }
}
