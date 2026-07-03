import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;
  VoidCallback? _onSignIn;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _authService.isLoggedIn;
  bool get isGuest => !isLoggedIn;
  String? get error => _error;
  User? get firebaseUser => _authService.currentUser;

  AuthViewModel() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  void setOnSignInCallback(VoidCallback callback) {
    _onSignIn = callback;
  }

  Future<void> _onAuthStateChanged(User? user) async {
    if (user != null) {
      await _loadUserProfile(user.uid);
      _onSignIn?.call();
    } else {
      _currentUser = null;
    }
    notifyListeners();
  }

  Future<void> _loadUserProfile(String uid) async {
    try {
      _currentUser = await _firestoreService.getUserProfile(uid);
      if (_currentUser == null) {
        final user = _authService.currentUser;
        if (user != null) {
          _currentUser = UserModel(
            uid: uid,
            name: user.displayName ?? 'User',
            email: user.email ?? '',
            photoUrl: user.photoURL,
            createdAt: DateTime.now(),
          );
          await _firestoreService.createUserProfile(_currentUser!);
        }
      }
    } catch (e) {
      _error = e.toString();
    }
    notifyListeners();
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.signInWithGoogle();
      if (result == null) {
        _isLoading = false;
        notifyListeners();
        return false;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.signInWithEmail(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerWithEmail(
    String name,
    String email,
    String password,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.registerWithEmail(email, password, name);
      final user = result.user;
      if (user != null) {
        final userModel = UserModel(
          uid: user.uid,
          name: name,
          email: email,
          photoUrl: user.photoURL,
          createdAt: DateTime.now(),
        );
        await _firestoreService.createUserProfile(userModel);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? photoUrl}) async {
    if (_currentUser == null) return;
    try {
      final updated = _currentUser!.copyWith(
        name: name,
        photoUrl: photoUrl,
      );
      await _firestoreService.updateUserProfile(updated);
      _currentUser = updated;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
