import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'navigation/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_service.dart';
import 'view_models/donation_view_model.dart';
import 'view_models/video_player_view_model.dart';
import 'view_models/youtube_view_model.dart';
import 'view_models/islamic_calendar_view_model.dart';
import 'view_models/auth_view_model.dart';
import 'view_models/favorites_view_model.dart';
import 'services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeService>(
          create: (_) => ThemeService(),
        ),
        ChangeNotifierProvider<YouTubeViewModel>(
          create: (_) => YouTubeViewModel(),
        ),
        ChangeNotifierProvider<DonationViewModel>(
          create: (_) => DonationViewModel(),
        ),
        ChangeNotifierProvider<VideoPlayerViewModel>(
          create: (_) => VideoPlayerViewModel(),
        ),
        ChangeNotifierProvider<IslamicCalendarViewModel>(
          create: (_) => IslamicCalendarViewModel(),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => AuthViewModel(),
        ),
        ChangeNotifierProvider<FavoritesViewModel>(
          create: (_) => FavoritesViewModel(),
        ),
      ],
      child: const _AppBootstrap(),
    ),
  );
}

class _AppBootstrap extends StatefulWidget {
  const _AppBootstrap();

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initServices());
  }

  Future<void> _initServices() async {
    await LocalStorageService().init();
  }

  @override
  Widget build(BuildContext context) {
    return const MyApp();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = context.read<AuthViewModel>();
      final favoritesViewModel = context.read<FavoritesViewModel>();
      authViewModel.setOnSignInCallback(() {
        final user = authViewModel.currentUser;
        if (user != null) {
          favoritesViewModel.loadFavorites(user.uid);
        }
      });
      if (authViewModel.isLoggedIn && authViewModel.currentUser != null) {
        favoritesViewModel.loadFavorites(authViewModel.currentUser!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeService>(
      builder: (context, themeService, _) {
        return MaterialApp.router(
          title: 'RahamTv',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeService.themeMode,
          routerConfig: AppRouter.router,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
