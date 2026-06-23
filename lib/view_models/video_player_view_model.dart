import 'package:flutter/foundation.dart';
import '../models/models.dart';

class VideoPlayerViewModel extends ChangeNotifier {
  List<VideoItem> _playlist = [];
  int _currentIndex = 0;
  bool _isPlaying = false;
  bool _showQueue = false;
  bool _showComments = false;

  List<VideoItem> get playlist => _playlist;
  int get currentIndex => _currentIndex;
  bool get isPlaying => _isPlaying;
  bool get showQueue => _showQueue;
  bool get showComments => _showComments;
  bool get hasNext => _currentIndex < _playlist.length - 1;
  bool get hasPrevious => _currentIndex > 0;

  VideoItem? get currentVideo =>
      _playlist.isNotEmpty ? _playlist[_currentIndex] : null;

  void loadPlaylist(List<VideoItem> videos, {int startIndex = 0}) {
    _playlist = List.from(videos);
    _currentIndex = startIndex.clamp(0, videos.length - 1);
    notifyListeners();
  }

  void playVideo(int index) {
    if (index >= 0 && index < _playlist.length) {
      _currentIndex = index;
      _isPlaying = true;
      notifyListeners();
    }
  }

  void playNext() {
    if (hasNext) {
      _currentIndex++;
      _isPlaying = true;
      notifyListeners();
    }
  }

  void playPrevious() {
    if (hasPrevious) {
      _currentIndex--;
      _isPlaying = true;
      notifyListeners();
    }
  }

  void togglePlaying() {
    _isPlaying = !_isPlaying;
    notifyListeners();
  }

  void setPlaying(bool playing) {
    _isPlaying = playing;
    notifyListeners();
  }

  void toggleQueue() {
    _showQueue = !_showQueue;
    if (_showQueue) _showComments = false;
    notifyListeners();
  }

  void toggleComments() {
    _showComments = !_showComments;
    if (_showComments) _showQueue = false;
    notifyListeners();
  }

  void closeOverlays() {
    _showQueue = false;
    _showComments = false;
    notifyListeners();
  }
}
