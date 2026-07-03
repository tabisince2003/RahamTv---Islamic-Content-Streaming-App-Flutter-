import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../models/models.dart';
import '../navigation/scaffold_with_nav_bar.dart';
import '../theme/app_tokens.dart';

class LivePlayerScreen extends StatefulWidget {
  final VideoItem liveStream;

  const LivePlayerScreen({super.key, required this.liveStream});

  @override
  State<LivePlayerScreen> createState() => _LivePlayerScreenState();
}

class _LivePlayerScreenState extends State<LivePlayerScreen> with WidgetsBindingObserver {
  YoutubePlayerController? _controller;
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();
    ScaffoldWithNavBar.enableAutoHide();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _controller = YoutubePlayerController(
      initialVideoId: widget.liveStream.youtubeVideoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        isLive: true,
      ),
    );
  }

  @override
  void dispose() {
    ScaffoldWithNavBar.disableAutoHide();
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final orientation = MediaQuery.of(context).orientation;
    if (orientation == Orientation.landscape && !_isFullscreen) {
      _enterFullscreen();
    } else if (orientation != Orientation.landscape && _isFullscreen) {
      _exitFullscreen();
    }
  }

  void _enterFullscreen() {
    if (!_isFullscreen) {
      setState(() => _isFullscreen = true);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  void _exitFullscreen() {
    if (_isFullscreen) {
      setState(() => _isFullscreen = false);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      ScaffoldWithNavBar.showNavBar();
    }
  }

  void _toggleFullscreen() {
    if (_isFullscreen) {
      _exitFullscreen();
    } else {
      _enterFullscreen();
    }
  }

  void _showSpeedSelector() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.space16),
              child: Text('Playback Speed',
                  style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            const Divider(height: 1),
            ...[0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
              final isSelected = false;
              return ListTile(
                title: Text('${speed}x'),
                trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
                onTap: () => Navigator.pop(context),
              );
            }),
            SizedBox(height: AppTokens.space8),
          ],
        ),
      ),
    );
  }

  void _shareLive() {
    SharePlus.instance.share(
      ShareParams(
        text: 'Watch live: https://www.youtube.com/watch?v=${widget.liveStream.youtubeVideoId}',
        subject: widget.liveStream.title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final screenH = MediaQuery.of(context).size.height;
    final playerH = _isFullscreen ? screenH : screenH * 0.3;

    return Scaffold(
      backgroundColor: _isFullscreen ? Colors.black : Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          SizedBox(
            height: playerH,
            width: double.infinity,
            child: _controller != null
                ? YoutubePlayerBuilder(
                    player: YoutubePlayer(
                      controller: _controller!,
                      showVideoProgressIndicator: true,
                      progressIndicatorColor: cs.primary,
                      bottomActions: [
                        const CurrentPosition(),
                        const SizedBox(width: 10),
                        const ProgressBar(isExpanded: true),
                        const SizedBox(width: 10),
                        const RemainingDuration(),
                      ],
                    ),
                    builder: (context, player) => player,
                  )
                : Container(color: Colors.black),
          ),

          if (!_isFullscreen)
            Expanded(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12, vertical: AppTokens.space8),
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ControlButton(icon: Icons.speed, label: 'Speed', onTap: _showSpeedSelector),
                        _ControlButton(icon: Icons.screen_rotation, label: 'Fullscreen', onTap: _toggleFullscreen),
                        _ControlButton(icon: Icons.share_outlined, label: 'Share', onTap: _shareLive),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppTokens.space16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.liveStream.title,
                              style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w700, height: 1.3)),
                          SizedBox(height: AppTokens.space8),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: cs.primary,
                                child: Text('RT',
                                    style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                              ),
                              SizedBox(width: AppTokens.space10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(widget.liveStream.channelName,
                                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                                    Text('Live Stream',
                                        style: GoogleFonts.inter(fontSize: 12, color: cs.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: AppTokens.space16),
                          if (widget.liveStream.description.isNotEmpty) ...[
                            Text('Description',
                                style: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text(widget.liveStream.description,
                                style: GoogleFonts.inter(fontSize: 13, color: cs.onSurfaceVariant, height: 1.5)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ControlButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12, vertical: AppTokens.space8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: cs.onSurface),
            SizedBox(height: AppTokens.space4),
            Text(
              label,
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
