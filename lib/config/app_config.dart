/// App configuration constants
class AppConfig {
  AppConfig._();

  /// YouTube Data API v3 key
  /// 1. Go to https://console.cloud.google.com/
  /// 2. Create a project or select existing
  /// 3. Enable "YouTube Data API v3"
  /// 4. Create credentials (API Key)
  /// 5. Paste the key below
  static const String youtubeApiKey = 'YOUR_YOUTUBE_API_KEY_HERE';

  /// Raham TV YouTube Channel ID
  static const String channelId = 'UCoE5iXkOiM0-08a0Cdg0ACg';

  /// Whether to use YouTube API (true) or mock data (false)
  /// Set to false if you haven't configured the API key yet
  static const bool useYouTubeApi = false;
}
