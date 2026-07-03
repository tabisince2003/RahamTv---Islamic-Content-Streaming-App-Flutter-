import 'dart:async';
import 'package:flutter/material.dart';
import '../models/favorite_model.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';
import '../services/local_storage_service.dart';

class FavoritesViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final LocalStorageService _localStorageService = LocalStorageService();

  List<FavoriteItem> _favorites = [];
  bool _isLoading = false;
  StreamSubscription<List<FavoriteItem>>? _subscription;

  List<FavoriteItem> get favorites => _favorites;
  bool get isLoading => _isLoading;

  List<FavoriteItem> get videoFavorites =>
      _favorites.where((f) => f.type == FavoriteType.video).toList();

  List<FavoriteItem> get playlistFavorites =>
      _favorites.where((f) => f.type == FavoriteType.playlist).toList();

  List<FavoriteItem> get programFavorites =>
      _favorites.where((f) => f.type == FavoriteType.program).toList();

  void loadFavorites(String uid) {
    _isLoading = true;
    notifyListeners();

    // Load from local cache first
    _favorites = _localStorageService.getLocalFavorites();
    notifyListeners();

    // Then subscribe to Firestore for real-time updates
    _subscription?.cancel();
    _subscription = _firestoreService.favoritesStream(uid).listen(
      (favorites) {
        _favorites = favorites;
        _isLoading = false;
        _localStorageService.saveFavoritesToLocal(favorites);
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  bool isFavorited(String itemId) {
    return _favorites.any((f) => f.itemId == itemId);
  }

  Future<void> toggleFavorite(String uid, FavoriteItem item) async {
    if (isFavorited(item.itemId)) {
      await removeFavorite(uid, item.itemId);
    } else {
      await addFavorite(uid, item);
    }
  }

  Future<void> addFavorite(String uid, FavoriteItem item) async {
    try {
      await _firestoreService.addFavorite(uid, item);
    } catch (e) {
      debugPrint('Error adding favorite: $e');
    }
  }

  Future<void> removeFavorite(String uid, String itemId) async {
    try {
      await _firestoreService.removeFavorite(uid, itemId);
    } catch (e) {
      debugPrint('Error removing favorite: $e');
    }
  }

  FavoriteItem? createVideoFavorite(VideoItem video) {
    if (video.youtubeVideoId.isEmpty) return null;
    return FavoriteItem(
      id: 'video_${video.id}',
      type: FavoriteType.video,
      itemId: video.youtubeVideoId,
      title: video.title,
      thumbnailUrl: video.thumbnailUrl,
      savedAt: DateTime.now(),
      youtubeVideoId: video.youtubeVideoId,
      channelName: video.channelName,
      views: video.views,
      duration: video.duration,
      description: video.description,
    );
  }

  FavoriteItem createPlaylistFavorite(PlaylistItem playlist) {
    return FavoriteItem(
      id: 'playlist_${playlist.id}',
      type: FavoriteType.playlist,
      itemId: playlist.youtubePlaylistId.isNotEmpty
          ? playlist.youtubePlaylistId
          : 'local_${playlist.id}',
      title: playlist.title,
      thumbnailUrl: playlist.thumbnailUrl,
      savedAt: DateTime.now(),
      youtubePlaylistId: playlist.youtubePlaylistId,
      description: playlist.description,
    );
  }

  FavoriteItem createProgramFavorite(ProgramItem program) {
    return FavoriteItem(
      id: 'program_${program.id}',
      type: FavoriteType.program,
      itemId: 'program_${program.id}',
      title: program.title,
      thumbnailUrl: program.thumbnailUrl,
      savedAt: DateTime.now(),
      description: program.description,
      schedule: program.schedule,
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
