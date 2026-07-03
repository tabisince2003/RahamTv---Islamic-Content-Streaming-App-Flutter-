import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/youtube_api_service.dart';
import '../services/youtube_explode_service.dart';
import '../data/mock_data.dart';

/// ViewModel for managing YouTube playlists and videos
class YouTubeViewModel extends ChangeNotifier {
  List<PlaylistItem> _playlists = [];
  bool _isLoading = false;
  bool _hasError = false;
  String _errorMessage = '';
  final Map<int, List<VideoItem>> _playlistVideosCache = {};

  List<PlaylistItem> get playlists => _playlists;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;

  /// Fetch all playlists
  Future<void> fetchPlaylists() async {
    _isLoading = true;
    _hasError = false;
    _errorMessage = '';
    notifyListeners();

    try {
      _playlists = await YouTubeApiService.fetchPlaylists();
    } catch (e) {
      _hasError = true;
      _errorMessage = 'Failed to load playlists. Please check your connection.';
      _playlists = MockData.allPlaylists;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get videos for a specific playlist - fetches REAL YouTube videos
  Future<PlaylistItem?> getPlaylistById(int playlistId) async {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index == -1) return null;

    final playlist = _playlists[index];

    // Return cached videos if available
    if (_playlistVideosCache.containsKey(playlistId)) {
      return PlaylistItem(
        id: playlist.id,
        title: playlist.title,
        description: playlist.description,
        thumbnailUrl: playlist.thumbnailUrl,
        videoCount: playlist.videoCount,
        totalDuration: playlist.totalDuration,
        youtubePlaylistId: playlist.youtubePlaylistId,
        videos: _playlistVideosCache[playlistId]!,
      );
    }

    // Fetch real videos from YouTube API
    try {
      final videos = await YouTubeApiService.fetchPlaylistVideos(
        playlist.youtubePlaylistId,
      );

      if (videos.isNotEmpty) {
        _playlistVideosCache[playlistId] = videos;
        _playlists[index] = PlaylistItem(
          id: playlist.id,
          title: playlist.title,
          description: playlist.description,
          thumbnailUrl: playlist.thumbnailUrl,
          videoCount: '${videos.length} videos',
          totalDuration: playlist.totalDuration,
          youtubePlaylistId: playlist.youtubePlaylistId,
          videos: videos,
        );
        notifyListeners();
        return _playlists[index];
      }
    } catch (_) {}

    // Fallback to youtube_explode
    try {
      final videos = await YouTubeExplodeService.getPlaylistVideos(
        playlist.youtubePlaylistId,
      );

      if (videos.isNotEmpty) {
        _playlistVideosCache[playlistId] = videos;
        _playlists[index] = PlaylistItem(
          id: playlist.id,
          title: playlist.title,
          description: playlist.description,
          thumbnailUrl: playlist.thumbnailUrl,
          videoCount: '${videos.length} videos',
          totalDuration: playlist.totalDuration,
          youtubePlaylistId: playlist.youtubePlaylistId,
          videos: videos,
        );
        notifyListeners();
        return _playlists[index];
      }
    } catch (_) {}

    // Fallback to mock videos
    final mockVideos = MockData.getVideosForPlaylist(playlistId);
    _playlistVideosCache[playlistId] = mockVideos;
    return PlaylistItem(
      id: playlist.id,
      title: playlist.title,
      description: playlist.description,
      thumbnailUrl: playlist.thumbnailUrl,
      videoCount: playlist.videoCount,
      totalDuration: playlist.totalDuration,
      youtubePlaylistId: playlist.youtubePlaylistId,
      videos: mockVideos,
    );
  }

  /// Refresh playlists
  Future<void> refreshPlaylists() async {
    await fetchPlaylists();
  }
}
