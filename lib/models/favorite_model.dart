import 'package:cloud_firestore/cloud_firestore.dart';

enum FavoriteType { video, playlist, program }

class FavoriteItem {
  final String id;
  final FavoriteType type;
  final String itemId;
  final String title;
  final String thumbnailUrl;
  final DateTime savedAt;
  final String? youtubeVideoId;
  final String? youtubePlaylistId;
  final String? description;
  final String? channelName;
  final String? views;
  final String? duration;
  final String? schedule;

  const FavoriteItem({
    required this.id,
    required this.type,
    required this.itemId,
    required this.title,
    required this.thumbnailUrl,
    required this.savedAt,
    this.youtubeVideoId,
    this.youtubePlaylistId,
    this.description,
    this.channelName,
    this.views,
    this.duration,
    this.schedule,
  });

  factory FavoriteItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FavoriteItem(
      id: doc.id,
      type: FavoriteType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => FavoriteType.video,
      ),
      itemId: data['itemId'] ?? '',
      title: data['title'] ?? '',
      thumbnailUrl: data['thumbnailUrl'] ?? '',
      savedAt: (data['savedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      youtubeVideoId: data['youtubeVideoId'],
      youtubePlaylistId: data['youtubePlaylistId'],
      description: data['description'],
      channelName: data['channelName'],
      views: data['views'],
      duration: data['duration'],
      schedule: data['schedule'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type.name,
      'itemId': itemId,
      'title': title,
      'thumbnailUrl': thumbnailUrl,
      'savedAt': Timestamp.fromDate(savedAt),
      'youtubeVideoId': youtubeVideoId,
      'youtubePlaylistId': youtubePlaylistId,
      'description': description,
      'channelName': channelName,
      'views': views,
      'duration': duration,
      'schedule': schedule,
    };
  }

  FavoriteItem copyWith({
    String? title,
    String? thumbnailUrl,
  }) {
    return FavoriteItem(
      id: id,
      type: type,
      itemId: itemId,
      title: title ?? this.title,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      savedAt: savedAt,
      youtubeVideoId: youtubeVideoId,
      youtubePlaylistId: youtubePlaylistId,
      description: description,
      channelName: channelName,
      views: views,
      duration: duration,
      schedule: schedule,
    );
  }
}
