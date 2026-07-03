import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/onboarding_screen.dart';
import '../screens/home_screen.dart';
import '../screens/programs_screen.dart';
import '../screens/status_videos_screen.dart';
import '../screens/important_videos_screen.dart';
import '../screens/donation_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/playlist_detail_screen.dart';
import '../screens/video_player_screen.dart';
import '../screens/islamic_calendar_screen.dart';
import '../screens/qibla_compass_screen.dart';
import '../screens/contact_us_screen.dart';
import '../screens/wazaif_screen.dart';
import 'scaffold_with_nav_bar.dart';

/// Router configuration using GoRouter v14+
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/onboarding',
    debugLogDiagnostics: true,
    routes: <RouteBase>[
      // Onboarding Screen (Outside the Shell)
      GoRoute(
        path: '/onboarding',
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingScreen(),
      ),

      // Navigation Shell (Inside the bottom-nav tabs)
      StatefulShellRoute.indexedStack(
        builder: (BuildContext context, GoRouterState state,
            StatefulNavigationShell navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          // Tab 0: Home
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home',
                builder: (BuildContext context, GoRouterState state) =>
                    const HomeScreen(),
              ),
            ],
          ),

          // Tab 1: Programs
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/programs',
                builder: (BuildContext context, GoRouterState state) =>
                    const ProgramsScreen(),
              ),
            ],
          ),

          // Tab 2: Videos (Status Videos)
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/status_videos',
                builder: (BuildContext context, GoRouterState state) =>
                    const StatusVideosScreen(),
              ),
            ],
          ),

          // Tab 3: Donation
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/donation',
                builder: (BuildContext context, GoRouterState state) =>
                    const DonationScreen(),
              ),
            ],
          ),

          // Tab 4: Profile (replaces More)
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/profile',
                builder: (BuildContext context, GoRouterState state) =>
                    const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Islamic Calendar Screen
      GoRoute(
        path: '/islamic_calendar',
        builder: (BuildContext context, GoRouterState state) =>
            const IslamicCalendarScreen(),
      ),

      // Qibla Compass Screen
      GoRoute(
        path: '/qibla_compass',
        builder: (BuildContext context, GoRouterState state) =>
            const QiblaCompassScreen(),
      ),

      // Auth Screen (Login/Register)
      GoRoute(
        path: '/auth',
        builder: (BuildContext context, GoRouterState state) =>
            const AuthScreen(),
      ),

      // Favorites Screen
      GoRoute(
        path: '/favorites',
        builder: (BuildContext context, GoRouterState state) =>
            const FavoritesScreen(),
      ),

      // Important Videos Screen (Pushed as a full screen from categories or home)
      GoRoute(
        path: '/important_videos',
        builder: (BuildContext context, GoRouterState state) =>
            const ImportantVideosScreen(),
      ),

      // Wazaif Screen
      GoRoute(
        path: '/wazaif',
        builder: (BuildContext context, GoRouterState state) =>
            const WazaifScreen(),
      ),

      // Playlist Detail Screen
      GoRoute(
        path: '/playlist/:id',
        builder: (BuildContext context, GoRouterState state) {
          final id = int.parse(state.pathParameters['id'] ?? '1');
          return PlaylistDetailScreen(playlistId: id);
        },
      ),

      // Video Player Screen
      GoRoute(
        path: '/playlist/:playlistId/video/:videoIndex',
        builder: (BuildContext context, GoRouterState state) {
          final playlistId = int.parse(state.pathParameters['playlistId'] ?? '1');
          final videoIndex = int.parse(state.pathParameters['videoIndex'] ?? '0');
          return VideoPlayerScreen(playlistId: playlistId, videoIndex: videoIndex);
        },
      ),

      // Contact Us Screen
      GoRoute(
        path: '/contact_us',
        builder: (BuildContext context, GoRouterState state) =>
            const ContactUsScreen(),
      ),
    ],
  );
}
