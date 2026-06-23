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
}
