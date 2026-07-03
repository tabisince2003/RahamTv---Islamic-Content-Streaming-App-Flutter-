import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final DateTime createdAt;
  final int videosWatched;
  final int playlistsSaved;
  final int daysOfDikr;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.createdAt,
    this.videosWatched = 0,
    this.playlistsSaved = 0,
    this.daysOfDikr = 0,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      videosWatched: data['videosWatched'] ?? 0,
      playlistsSaved: data['playlistsSaved'] ?? 0,
      daysOfDikr: data['daysOfDikr'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'videosWatched': videosWatched,
      'playlistsSaved': playlistsSaved,
      'daysOfDikr': daysOfDikr,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? photoUrl,
    int? videosWatched,
    int? playlistsSaved,
    int? daysOfDikr,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      videosWatched: videosWatched ?? this.videosWatched,
      playlistsSaved: playlistsSaved ?? this.playlistsSaved,
      daysOfDikr: daysOfDikr ?? this.daysOfDikr,
    );
  }
}
