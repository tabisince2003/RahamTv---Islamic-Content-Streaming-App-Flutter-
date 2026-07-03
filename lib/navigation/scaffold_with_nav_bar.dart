import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../widgets/youtube_player_widget.dart';

const double _largeScreenBreakpoint = 600.0;

class ScaffoldWithNavBar extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  static final ValueNotifier<bool> _autoHideEnabled = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> _forceShowNavBar = ValueNotifier<bool>(false);

  static void enableAutoHide() => _autoHideEnabled.value = true;
  static void disableAutoHide() => _autoHideEnabled.value = false;
  static void showNavBar() => _forceShowNavBar.value = true;

  @override
  State<ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends State<ScaffoldWithNavBar> {
  bool _isNavBarVisible = true;
  Timer? _hideTimer;
  int _previousTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _previousTabIndex = widget.navigationShell.currentIndex;
    ScaffoldWithNavBar._autoHideEnabled.addListener(_onAutoHideChanged);
    ScaffoldWithNavBar._forceShowNavBar.addListener(_onForceShow);
    if (ScaffoldWithNavBar._autoHideEnabled.value) {
      _startHideTimer();
    }
  }

  @override
  void dispose() {
    ScaffoldWithNavBar._autoHideEnabled.removeListener(_onAutoHideChanged);
    ScaffoldWithNavBar._forceShowNavBar.removeListener(_onForceShow);
    _hideTimer?.cancel();
    super.dispose();
  }

  void _onForceShow() {
    if (ScaffoldWithNavBar._forceShowNavBar.value) {
      setState(() => _isNavBarVisible = true);
      _startHideTimer();
      ScaffoldWithNavBar._forceShowNavBar.value = false;
    }
  }

  void _onAutoHideChanged() {
    if (ScaffoldWithNavBar._autoHideEnabled.value) {
      _startHideTimer();
    } else {
      _hideTimer?.cancel();
      if (!_isNavBarVisible) {
        setState(() => _isNavBarVisible = true);
      }
    }
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && ScaffoldWithNavBar._autoHideEnabled.value) {
        setState(() => _isNavBarVisible = false);
      }
    });
  }

  void _onBodyTap() {
    if (ScaffoldWithNavBar._autoHideEnabled.value) {
      setState(() => _isNavBarVisible = true);
      _startHideTimer();
    }
  }

  void _onTap(BuildContext context, int index) {
    if (index == widget.navigationShell.currentIndex) return;
    setState(() => _previousTabIndex = widget.navigationShell.currentIndex);
    YouTubePlayerWidget.pauseCurrentPlayer();
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
    if (ScaffoldWithNavBar._autoHideEnabled.value) {
      setState(() => _isNavBarVisible = true);
      _startHideTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth > _largeScreenBreakpoint &&
            constraints.maxHeight > _largeScreenBreakpoint;

        if (isLargeScreen) {
          return _buildWideLayout(context);
        } else {
          return _buildNarrowLayout(context);
        }
      },
    );
  }

  Widget _buildNarrowLayout(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final currentIndex = widget.navigationShell.currentIndex;
    final goingRight = currentIndex > _previousTabIndex;

    return Scaffold(
      extendBody: true,
      body: GestureDetector(
        onTap: _onBodyTap,
        behavior: HitTestBehavior.translucent,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (Widget child, Animation<double> animation) {
            final slideBegin = goingRight
                ? const Offset(0.12, 0.0)
                : const Offset(-0.12, 0.0);

            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: slideBegin,
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                )),
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey(currentIndex),
            child: widget.navigationShell,
          ),
        ),
      ),
      bottomNavigationBar: _isNavBarVisible
          ? Container(
              margin: const EdgeInsets.only(left: 12, right: 12, bottom: 8),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: NavigationBar(
                    selectedIndex: currentIndex,
                    onDestinationSelected: (int index) => _onTap(context, index),
                    backgroundColor: cs.surface.withValues(alpha: 0.75),
                    indicatorColor: cs.primary.withValues(alpha: 0.15),
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    height: 68,
                    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                    destinations: const <Widget>[
                      NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home),
                        label: 'Home',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.play_circle_outline),
                        selectedIcon: Icon(Icons.play_circle_filled),
                        label: 'Programs',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.video_collection_outlined),
                        selectedIcon: Icon(Icons.video_collection),
                        label: 'Videos',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.favorite_outline),
                        selectedIcon: Icon(Icons.favorite),
                        label: 'Donation',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.person_outline),
                        selectedIcon: Icon(Icons.person),
                        label: 'Profile',
                      ),
                    ],
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 80,
            margin: const EdgeInsets.only(left: 8, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: (isDark ? AppColors.glassBg : AppColors.lightGlassBg).withValues(alpha: 0.8),
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              border: Border.all(
                color: isDark ? AppColors.glassBorder : AppColors.lightGlassBorder,
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: NavigationRail(
                  selectedIndex: widget.navigationShell.currentIndex,
                  onDestinationSelected: (int index) => _onTap(context, index),
                  backgroundColor: Colors.transparent,
                  indicatorColor: cs.primary.withValues(alpha: 0.15),
                  labelType: NavigationRailLabelType.all,
                  leading: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: cs.primary,
                          borderRadius: const BorderRadius.all(Radius.circular(12)),
                        ),
                        child: Icon(
                          Icons.mosque_rounded,
                          color: cs.onPrimary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Raham',
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                  selectedIconTheme: IconThemeData(color: cs.primary),
                  unselectedIconTheme: IconThemeData(color: cs.onSurfaceVariant),
                  selectedLabelTextStyle: TextStyle(
                    color: cs.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                  unselectedLabelTextStyle: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: 10,
                  ),
                  destinations: const <NavigationRailDestination>[
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.play_circle_outline),
                      selectedIcon: Icon(Icons.play_circle_filled),
                      label: Text('Programs'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.video_collection_outlined),
                      selectedIcon: Icon(Icons.video_collection),
                      label: Text('Videos'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite_outline),
                      selectedIcon: Icon(Icons.favorite),
                      label: Text('Donation'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Profile'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(child: widget.navigationShell),
        ],
      ),
    );
  }
}
