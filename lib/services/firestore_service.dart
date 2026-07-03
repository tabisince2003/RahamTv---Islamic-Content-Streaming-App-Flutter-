import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/favorite_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── User Profile ───

  Future<void> createUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toFirestore());
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Stream<UserModel?> userProfileStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map(
      (doc) => doc.exists ? UserModel.fromFirestore(doc) : null,
    );
  }

  Future<void> updateUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).update(user.toFirestore());
  }

  Future<void> incrementVideosWatched(String uid) async {
    await _db.collection('users').doc(uid).update({
      'videosWatched': FieldValue.increment(1),
    });
  }

  // ─── Favorites ───

  Future<void> addFavorite(String uid, FavoriteItem item) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(item.id)
        .set(item.toFirestore());
  }

  Future<void> removeFavorite(String uid, String itemId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(itemId)
        .delete();
  }

  Stream<List<FavoriteItem>> favoritesStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FavoriteItem.fromFirestore(doc))
              .toList(),
        );
  }

  Future<List<FavoriteItem>> getFavorites(String uid) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .orderBy('savedAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => FavoriteItem.fromFirestore(doc))
        .toList();
  }

  Future<bool> isFavorited(String uid, String itemId) async {
    final doc = await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(itemId)
        .get();
    return doc.exists;
  }
}
