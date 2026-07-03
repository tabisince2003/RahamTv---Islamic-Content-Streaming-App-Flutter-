import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/favorite_model.dart';

class LocalStorageService {
  static const String _favoritesBox = 'favorites';
  static const String _settingsBox = 'settings';
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await Hive.openBox(_favoritesBox);
    await Hive.openBox(_settingsBox);
    _initialized = true;
  }

  // ─── Favorites (Offline Cache) ───

  Future<void> saveFavoritesToLocal(List<FavoriteItem> favorites) async {
    final box = Hive.box(_favoritesBox);
    final jsonList = favorites.map((f) => jsonEncode({
      'id': f.id,
      'type': f.type.name,
      'itemId': f.itemId,
      'title': f.title,
      'thumbnailUrl': f.thumbnailUrl,
      'savedAt': f.savedAt.toIso8601String(),
      'youtubeVideoId': f.youtubeVideoId,
      'youtubePlaylistId': f.youtubePlaylistId,
      'description': f.description,
      'channelName': f.channelName,
      'views': f.views,
      'duration': f.duration,
      'schedule': f.schedule,
    })).toList();
    await box.put('all_favorites', jsonList);
  }

  List<FavoriteItem> getLocalFavorites() {
    final box = Hive.box(_favoritesBox);
    final jsonList = box.get('all_favorites', defaultValue: <String>[]) as List;
    return jsonList.map((json) {
      final data = jsonDecode(json as String);
      return FavoriteItem(
        id: data['id'],
        type: FavoriteType.values.firstWhere(
          (e) => e.name == data['type'],
          orElse: () => FavoriteType.video,
        ),
        itemId: data['itemId'],
        title: data['title'],
        thumbnailUrl: data['thumbnailUrl'],
        savedAt: DateTime.parse(data['savedAt']),
        youtubeVideoId: data['youtubeVideoId'],
        youtubePlaylistId: data['youtubePlaylistId'],
        description: data['description'],
        channelName: data['channelName'],
        views: data['views'],
        duration: data['duration'],
        schedule: data['schedule'],
      );
    }).toList();
  }

  // ─── Generic Settings ───

  Future<void> saveSetting(String key, dynamic value) async {
    final box = Hive.box(_settingsBox);
    await box.put(key, value);
  }

  dynamic getSetting(String key, {dynamic defaultValue}) {
    final box = Hive.box(_settingsBox);
    return box.get(key, defaultValue: defaultValue);
  }
}
