import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Web ke liye
import 'package:youtube_player_iframe/youtube_player_iframe.dart' as iframe;

// Mobile/Desktop ke liye
import 'package:youtube_player_flutter/youtube_player_flutter.dart' as native;

/// Platform-aware YouTube player widget
/// - Web: uses youtube_player_iframe
/// - Mobile/Desktop: uses youtube_player_flutter
class YouTubePlayerWidget extends StatefulWidget {
  final String videoId;
  final bool autoPlay;
  final bool forceHD;
  final double? height;
  final double? width;
  final Function(String videoId)? onVideoChanged;

  const YouTubePlayerWidget({
    super.key,
    required this.videoId,
    this.autoPlay = true,
    this.forceHD = false,
    this.height,
    this.width,
    this.onVideoChanged,
  });

  static native.YoutubePlayerController? _currentNativeController;
  static iframe.YoutubePlayerController? _currentIframeController;

  static void pauseCurrentPlayer() {
    try {
      _currentNativeController?.pause();
    } catch (_) {}
    try {
      _currentIframeController?.pauseVideo();
    } catch (_) {}
  }

  @override
  State<YouTubePlayerWidget> createState() => _YouTubePlayerWidgetState();
}

class _YouTubePlayerWidgetState extends State<YouTubePlayerWidget> {
  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return _WebPlayer(
        videoId: widget.videoId,
        autoPlay: widget.autoPlay,
        forceHD: widget.forceHD,
        height: widget.height,
        width: widget.width,
      );
    } else {
      return _NativePlayer(
        videoId: widget.videoId,
        autoPlay: widget.autoPlay,
        forceHD: widget.forceHD,
        height: widget.height,
        width: widget.width,
      );
    }
  }
}

/// Web player using youtube_player_iframe
class _WebPlayer extends StatefulWidget {
  final String videoId;
  final bool autoPlay;
  final bool forceHD;
  final double? height;
  final double? width;

  const _WebPlayer({
    required this.videoId,
    this.autoPlay = true,
    this.forceHD = false,
    this.height,
    this.width,
  });

  @override
  State<_WebPlayer> createState() => _WebPlayerState();
}

class _WebPlayerState extends State<_WebPlayer> {
  late iframe.YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = iframe.YoutubePlayerController(
      params: const iframe.YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        showVideoAnnotations: false,
        enableKeyboard: true,
        mute: false,
      ),
    );
    _controller.cueVideoById(videoId: widget.videoId);
    YouTubePlayerWidget._currentIframeController = _controller;
  }

  @override
  void didUpdateWidget(_WebPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      _controller.loadVideoById(videoId: widget.videoId);
    }
  }

  @override
  void dispose() {
    if (YouTubePlayerWidget._currentIframeController == _controller) {
      YouTubePlayerWidget._currentIframeController = null;
    }
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return iframe.YoutubePlayer(
      controller: _controller,
      aspectRatio: 16 / 9,
    );
  }
}

/// Native player using youtube_player_flutter
class _NativePlayer extends StatefulWidget {
  final String videoId;
  final bool autoPlay;
  final bool forceHD;
  final double? height;
  final double? width;

  const _NativePlayer({
    required this.videoId,
    this.autoPlay = true,
    this.forceHD = false,
    this.height,
    this.width,
  });

  @override
  State<_NativePlayer> createState() => _NativePlayerState();
}

class _NativePlayerState extends State<_NativePlayer> {
  late native.YoutubePlayerController _controller;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _controller = native.YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: native.YoutubePlayerFlags(
        autoPlay: widget.autoPlay,
        mute: false,
        enableCaption: true,
        isLive: false,
        forceHD: widget.forceHD,
      ),
    )..addListener(_onControllerUpdate);
    YouTubePlayerWidget._currentNativeController = _controller;
  }

  void _onControllerUpdate() {
    if (_controller.value.isReady && !_isReady) {
      _isReady = true;
      if (widget.autoPlay) {
        _controller.play();
      }
    }
  }

  @override
  void didUpdateWidget(_NativePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      _isReady = false;
      _controller.load(widget.videoId);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    if (YouTubePlayerWidget._currentNativeController == _controller) {
      YouTubePlayerWidget._currentNativeController = null;
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return native.YoutubePlayerBuilder(
      player: native.YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: Theme.of(context).colorScheme.primary,
        topActions: <Widget>[
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              _controller.metadata.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14.0,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
        bottomActions: [
          const native.CurrentPosition(),
          const SizedBox(width: 10.0),
          const native.ProgressBar(
            isExpanded: true,
            colors: native.ProgressBarColors(
              playedColor: Colors.green,
              handleColor: Colors.greenAccent,
            ),
          ),
          const SizedBox(width: 10.0),
          const native.RemainingDuration(),
          const native.PlaybackSpeedButton(),
        ],
      ),
      builder: (context, player) => player,
    );
  }
}
