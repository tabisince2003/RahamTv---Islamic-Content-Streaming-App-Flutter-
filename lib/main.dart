import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'navigation/app_router.dart';
import 'theme/app_theme.dart';
import 'theme/theme_service.dart';
import 'view_models/donation_view_model.dart';
import 'view_models/video_player_view_model.dart';
import 'view_models/youtube_view_model.dart';
import 'view_models/islamic_calendar_view_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
