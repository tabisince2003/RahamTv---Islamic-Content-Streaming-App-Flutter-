import 'package:flutter/material.dart';
import '../models/models.dart';

/// Mock data provider for all screens
class MockData {
  MockData._();

  static List<CarouselItem> get carouselItems => [
    CarouselItem(
      id: 1,
      imageUrl: 'https://picsum.photos/seed/carousel1/800/450',
      category: 'Featured Series',
      title: 'The Path to Inner Peace',
      description: 'Discover spiritual wisdom and guidance',
    ),
    CarouselItem(
      id: 2,
      imageUrl: 'https://picsum.photos/seed/carousel2/800/450',
      category: 'New Release',
      title: 'Islamic History Unveiled',
      description: 'Learn from the legacy of our ancestors',
    ),
    CarouselItem(
      id: 3,
      imageUrl: 'https://picsum.photos/seed/carousel3/800/450',
      category: 'Popular',
      title: 'Daily Spiritual Reflections',
      description: 'Moments of mindfulness and faith',
    ),
  ];

  static List<CategoryItem> get categories => [
    CategoryItem(
      title: 'General Donation',
      subtitle: 'Support the mission',
      icon: Icons.favorite_outlined,
      route: '/donation',
    ),
    CategoryItem(
      title: 'Full Programs',
      subtitle: 'Spiritual series',
      icon: Icons.play_circle_outline,
      route: '/programs',
    ),
    CategoryItem(
      title: 'Status Videos',
      subtitle: 'Short clips',
      icon: Icons.video_collection_outlined,
      route: '/status_videos',
    ),
    CategoryItem(
      title: 'Important Videos',
      subtitle: 'Essential content',
      icon: Icons.library_books_outlined,
      route: '/important_videos',
    ),
  ];

  static List<ProgramItem> get programs => [
    ProgramItem(
      id: 1,
      title: 'The Pillars of Faith',
      description: 'A comprehensive series exploring the foundations of Islamic belief system.',
      thumbnailUrl: 'assets/high_quality_cinematic_thumbnail_for_an_islamic_program_on_rahamtv._serene.png',
      schedule: 'Every Sunday at 7:00 PM',
      featured: true,
    ),
    ProgramItem(
      id: 2,
      title: 'Quranic Wisdom',
      description: 'Weekly reflection on verses from the Holy Quran with practical guidance.',
      thumbnailUrl: 'https://picsum.photos/seed/program2/400/300',
      schedule: 'Tuesday & Thursday at 6:00 PM',
      featured: false,
    ),
    ProgramItem(
      id: 3,
      title: 'Islamic History Stories',
      description: 'Inspiring stories from Islamic history and the lives of great scholars.',
      thumbnailUrl: 'https://picsum.photos/seed/program3/400/300',
      schedule: 'Saturday at 5:00 PM',
      featured: false,
    ),
    ProgramItem(
      id: 4,
      title: 'Family Guidance',
      description: 'Practical Islamic guidance for family life and relationships.',
      thumbnailUrl: 'https://picsum.photos/seed/program4/400/300',
      schedule: 'Friday at 4:00 PM',
      featured: false,
    ),
    ProgramItem(
      id: 5,
      title: 'Youth Development',
      description: 'Empowering young Muslims with knowledge and spiritual direction.',
      thumbnailUrl: 'https://picsum.photos/seed/program5/400/300',
      schedule: 'Wednesday at 3:00 PM',
      featured: false,
    ),
    ProgramItem(
      id: 6,
      title: 'Ethical Living',
      description: 'Exploring Islamic ethics and moral principles in modern times.',
      thumbnailUrl: 'https://picsum.photos/seed/program6/400/300',
      schedule: 'Monday at 6:30 PM',
      featured: false,
    ),
  ];

  static List<VideoItem> get statusVideos => [
    VideoItem(id: 1, title: 'Morning Dhikr & Prayers', thumbnailUrl: 'assets/beautiful_vertical_status_video_thumbnail._islamic_calligraphy_on_a_textured.png', views: '3.2k', duration: '0:30'),
    VideoItem(id: 2, title: 'Reflections on Gratitude', thumbnailUrl: 'assets/beautiful_vertical_status_video_thumbnail._islamic_calligraphy_on_a_textured.png', views: '1.8k', duration: '0:45'),
    VideoItem(id: 3, title: 'The Beauty of Patience', thumbnailUrl: 'assets/beautiful_vertical_status_video_thumbnail._islamic_calligraphy_on_a_textured.png', views: '5.1k', duration: '1:00'),
    VideoItem(id: 4, title: 'Evening Supplications', thumbnailUrl: 'assets/beautiful_vertical_status_video_thumbnail._islamic_calligraphy_on_a_textured.png', views: '4.3k', duration: '0:25'),
    VideoItem(id: 5, title: 'Spiritual Growth Path', thumbnailUrl: 'assets/beautiful_vertical_status_video_thumbnail._islamic_calligraphy_on_a_textured.png', views: '6.2k', duration: '2:15'),
    VideoItem(id: 6, title: 'Islamic Whispers', thumbnailUrl: 'assets/beautiful_vertical_status_video_thumbnail._islamic_calligraphy_on_a_textured.png', views: '7.2k', duration: '5:30'),
    VideoItem(id: 7, title: 'Wisdom from the Elders', thumbnailUrl: 'assets/beautiful_vertical_status_video_thumbnail._islamic_calligraphy_on_a_textured.png', views: '2.1k', duration: '1:15'),
    VideoItem(id: 8, title: 'Heartfelt Prayers', thumbnailUrl: 'assets/beautiful_vertical_status_video_thumbnail._islamic_calligraphy_on_a_textured.png', views: '8.4k', duration: '1:45'),
  ];

  static List<VideoCategory> get importantVideoCategories => [
    VideoCategory(title: 'Surah Benefit & Virtues', subtitle: '124 Videos', icon: Icons.description_outlined, videoCount: 124, playlistId: 13),
    VideoCategory(title: 'Wazaif', subtitle: '86 Videos', icon: Icons.bookmark, videoCount: 86, playlistId: 24),
    VideoCategory(title: 'Tazkiya Workshop', subtitle: 'Digital Course', icon: Icons.school_outlined, highlighted: true, playlistId: 2),
    VideoCategory(title: 'Asma-e-azam given to Anbiya', subtitle: 'Divine Names', icon: Icons.star_border, videoCount: 52, playlistId: 9),
    VideoCategory(title: 'App Beete', subtitle: '42 Stories', icon: Icons.history, videoCount: 42, playlistId: 21),
    VideoCategory(title: 'Shubay Azaala', subtitle: 'Q&A Clarified', icon: Icons.help_outline, videoCount: 38, playlistId: 20),
    VideoCategory(title: 'Haroof Tahaji', subtitle: 'Basics of Faith', icon: Icons.foundation_outlined, videoCount: 61, playlistId: 8),
    VideoCategory(title: 'Kitabul Sunnah', subtitle: 'Way of Prophet', icon: Icons.menu_book_outlined, videoCount: 45, playlistId: 10),
    VideoCategory(title: 'Tareekh Ul Oliyah', subtitle: 'Legacy & Heritage', icon: Icons.timeline_outlined, videoCount: 33, spansFull: true, playlistId: 3),
  ];

  static List<VideoItem> get recommendedVideos => [
    VideoItem(id: 101, title: 'The Power of Gratitude', thumbnailUrl: 'https://picsum.photos/seed/recommended1/400/300', views: '12.4k', duration: '18:45'),
    VideoItem(id: 102, title: 'Understanding Tawakkul', thumbnailUrl: 'https://picsum.photos/seed/recommended2/400/300', views: '8.9k', duration: '22:15'),
    VideoItem(id: 103, title: 'Spiritual Development Path', thumbnailUrl: 'https://picsum.photos/seed/recommended3/400/300', views: '15.6k', duration: '25:30'),
    VideoItem(id: 104, title: 'Islamic Ethics in Business', thumbnailUrl: 'https://picsum.photos/seed/recommended4/400/300', views: '7.2k', duration: '20:10'),
  ];

  /// Featured playlists for Home screen
  static List<PlaylistItem> get playlists => allPlaylists.take(3).toList();

  /// Returns unique videos for a given playlist ID
  static List<VideoItem> getVideosForPlaylist(int playlistId) {
    // Use playlist ID to determine content type and generate unique videos
    final baseIndex = playlistId * 100;

    if (_jumaKhutbaIds.contains(playlistId)) {
      return List.generate(5, (i) => VideoItem(
        id: baseIndex + i,
        title: '${_getPlaylistTitle(playlistId)} - Part ${i + 1}',
        thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
        youtubeVideoId: 'vid_juma_${playlistId}_$i',
        views: '${(10 + i * 5)}K',
        duration: '${25 + i * 5}:00',
        channelName: 'Raham TV',
        description: 'Friday sermon on contemporary Islamic issues.',
        uploadedAgo: '${i + 1} week${i > 0 ? 's' : ''} ago',
      ));
    }

    if (_spiritualIds.contains(playlistId)) {
      return List.generate(4, (i) => VideoItem(
        id: baseIndex + i,
        title: '${_getPlaylistTitle(playlistId)} - Session ${i + 1}',
        thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
        youtubeVideoId: 'vid_spiritual_${playlistId}_$i',
        views: '${(20 + i * 8)}K',
        duration: '${40 + i * 10}:00',
        channelName: 'Raham TV',
        description: 'Spiritual purification and guidance.',
        uploadedAgo: '${i + 1} month${i > 0 ? 's' : ''} ago',
      ));
    }

    if (_knowledgeIds.contains(playlistId)) {
      return List.generate(4, (i) => VideoItem(
        id: baseIndex + i,
        title: '${_getPlaylistTitle(playlistId)} - Part ${i + 1}',
        thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/maxresdefault.jpg',
        youtubeVideoId: 'vid_knowledge_${playlistId}_$i',
        views: '${(15 + i * 6)}K',
        duration: '${30 + i * 8}:00',
        channelName: 'Raham TV',
        description: 'Islamic knowledge and education.',
        uploadedAgo: '${i + 2} weeks ago',
      ));
    }

    if (_coursesIds.contains(playlistId)) {
      return List.generate(6, (i) => VideoItem(
        id: baseIndex + i,
        title: '${_getPlaylistTitle(playlistId)} - Lesson ${i + 1}',
        thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
        youtubeVideoId: 'vid_course_${playlistId}_$i',
        views: '${(5 + i * 3)}K',
        duration: '${20 + i * 5}:00',
        channelName: 'Raham TV',
        description: 'Educational course content.',
        uploadedAgo: '${i + 1} day${i > 0 ? 's' : ''} ago',
      ));
    }

    if (_etekafIds.contains(playlistId)) {
      return List.generate(3, (i) => VideoItem(
        id: baseIndex + i,
        title: '${_getPlaylistTitle(playlistId)} - Night ${i + 1}',
        thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
        youtubeVideoId: 'vid_etekaf_${playlistId}_$i',
        views: '${(25 + i * 10)}K',
        duration: '${45 + i * 15}:00',
        channelName: 'Raham TV',
        description: 'Special program recording.',
        uploadedAgo: '${2025 + i}',
      ));
    }

    // Default for "other" category
    return List.generate(3, (i) => VideoItem(
      id: baseIndex + i,
      title: '${_getPlaylistTitle(playlistId)} - Episode ${i + 1}',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      youtubeVideoId: 'vid_other_${playlistId}_$i',
      views: '${(8 + i * 4)}K',
      duration: '${15 + i * 10}:00',
      channelName: 'Raham TV',
      description: 'Islamic guidance and discussion.',
      uploadedAgo: '${i + 1} month${i > 0 ? 's' : ''} ago',
    ));
  }

  static String _getPlaylistTitle(int id) {
    final match = allPlaylists.where((p) => p.id == id);
    return match.isNotEmpty ? match.first.title : 'Playlist $id';
  }

  static final _jumaKhutbaIds = {1, 4, 5};
  static final _spiritualIds = {2, 6, 7, 19};
  static final _knowledgeIds = {3, 8, 9, 10, 11, 12, 13};
  static final _coursesIds = {16, 17};
  static final _etekafIds = {14, 15, 22, 23};

  /// All playlists for Programs screen
  static List<PlaylistItem> get allPlaylists => [
    // Juma Khutba
    PlaylistItem(
      id: 1, title: '2024 Juma Khutba',
      description: 'Weekly Friday sermons by Mufti Muneer Ahmed Akhoon.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: 'Weekly', totalDuration: 'Ongoing',
      youtubePlaylistId: 'PLAko-gSS9VlwftDGTQyt0eG6crOfEi8Lz',
      videos: [],
    ),
    PlaylistItem(
      id: 4, title: '2023 Juma Khutba',
      description: 'Friday sermons collection from 2023.',
      thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
      videoCount: 'Full Year', totalDuration: '2023',
      youtubePlaylistId: 'PLAko-gSS9VlxAei_UaVEvfQn3uxR_JEB7',
      videos: [],
    ),
    PlaylistItem(
      id: 5, title: '2020 Juma Khutba',
      description: 'Friday sermons collection from 2020.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/maxresdefault.jpg',
      videoCount: 'Full Year', totalDuration: '2020',
      youtubePlaylistId: 'PLAko-gSS9Vlxr7PhTYjDuOeWTjDgyMyTS',
      videos: [],
    ),

    // Spiritual Development
    PlaylistItem(
      id: 2, title: 'Tazkiya Workshop',
      description: 'Spiritual purification workshop by Hazrat Maulana Mufti Muneer Ahmed Akhoon.',
      thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
      videoCount: 'Special', totalDuration: 'Workshop',
      youtubePlaylistId: 'PLAko-gSS9VlwBwJsk5eqDYFzGfFmkyVhx',
      videos: [],
    ),
    PlaylistItem(
      id: 6, title: 'Tazkiya-e-Nafs Etekaf',
      description: 'Spiritual retreat program for self-purification.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: 'Retreat', totalDuration: 'Etekaf',
      youtubePlaylistId: 'PLAko-gSS9VlywAbxXhTZ0QCANDidh2ZMk',
      videos: [],
    ),
    PlaylistItem(
      id: 7, title: 'Tasawwuf Ki Daleel',
      description: 'Evidence and foundations of Islamic spirituality (Tasawwuf).',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/maxresdefault.jpg',
      videoCount: 'Series', totalDuration: 'Spiritual',
      youtubePlaylistId: 'PLAko-gSS9Vlx-bnd1qY6mNw_QK2dp4go_',
      videos: [],
    ),
    PlaylistItem(
      id: 19, title: 'Rooh Ki Baatein',
      description: 'Spiritual discourses for the purification of the heart.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/maxresdefault.jpg',
      videoCount: 'Season 3', totalDuration: 'Spiritual',
      youtubePlaylistId: 'PLAko-gSS9VlwYasJd8xB9_SUXCSRLEhgC',
      videos: [],
    ),

    // Islamic Knowledge
    PlaylistItem(
      id: 3, title: 'Tareekh-ul Awliya',
      description: 'Stories of great saints and scholars of Islam.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: 'Series', totalDuration: 'Historical',
      youtubePlaylistId: 'PLAko-gSS9VlyNJcIuBYxNA3Zd63DbBbyR',
      videos: [],
    ),
    PlaylistItem(
      id: 8, title: 'Haroof Tahaji',
      description: 'Foundations of faith through the Arabic alphabet.',
      thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
      videoCount: 'Series', totalDuration: 'Educational',
      youtubePlaylistId: 'PLAko-gSS9Vlx18-Ahis9gsIideOYKd2R_',
      videos: [],
    ),
    PlaylistItem(
      id: 9, title: 'Asma-e-Azam given to Anbiya',
      description: 'Divine names given to the Prophets of Allah.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/maxresdefault.jpg',
      videoCount: 'Series', totalDuration: 'Divine Names',
      youtubePlaylistId: 'PLAko-gSS9Vlx-nDRdv42GiZkXVhDIYHHf',
      videos: [],
    ),
    PlaylistItem(
      id: 10, title: 'Kitabul Sunnah',
      description: 'Study of the authentic Sunnah of Prophet Muhammad (PBUH).',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: 'Series', totalDuration: 'Hadith',
      youtubePlaylistId: 'PLAko-gSS9VlyqqtqWG9X0UDbHPrlzu46c',
      videos: [],
    ),
    PlaylistItem(
      id: 11, title: 'Auliyah Allah ky Akhlaq o Ausaf',
      description: 'Characteristics and qualities of the friends of Allah.',
      thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
      videoCount: 'Series', totalDuration: 'Spiritual',
      youtubePlaylistId: 'PLAko-gSS9Vlw00LZP1SG-is9yFcTRh5IH',
      videos: [],
    ),
    PlaylistItem(
      id: 12, title: 'Aj Ki Hadees Nabvi ﷺ',
      description: 'Daily Hadith of the Prophet Muhammad (PBUH).',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: 'Daily', totalDuration: 'Hadith',
      youtubePlaylistId: 'PLAko-gSS9VlxqyeFHZCtS9mKjyxZNO6Ml',
      videos: [],
    ),
    PlaylistItem(
      id: 13, title: 'Ayat Qurani',
      description: 'Reflections on selected verses from the Holy Quran.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/maxresdefault.jpg',
      videoCount: 'Series', totalDuration: 'Quranic',
      youtubePlaylistId: 'PLAko-gSS9Vlyw98xWJRiezaSFm00zZR3G',
      videos: [],
    ),

    // Educational Courses
    PlaylistItem(
      id: 16, title: 'Fehm-e-Deen Course',
      description: 'Free Islamic education course - Understanding Deen.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/maxresdefault.jpg',
      videoCount: 'Season 2', totalDuration: 'Free Course',
      youtubePlaylistId: 'PLAko-gSS9VlyQ2d4TRexAD1MvaY6iJFTW',
      videos: [],
    ),
    PlaylistItem(
      id: 17, title: 'Brief Alim Course',
      description: 'English Alim course by Maulana Syed Fahad Hussain.',
      thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
      videoCount: 'Course', totalDuration: 'English',
      youtubePlaylistId: 'PLAko-gSS9VlyLGRiyIrYC6xdnYFxkTqi0',
      videos: [],
    ),

    // Special Programs
    PlaylistItem(
      id: 14, title: 'Etekaf 2026',
      description: 'Latest spiritual retreat program from Ramadan 2026.',
      thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
      videoCount: 'Live', totalDuration: 'Ramadan',
      youtubePlaylistId: 'PLAko-gSS9VlwI4V0Hl7Gk1FX7z-WDyDmA',
      videos: [],
    ),
    PlaylistItem(
      id: 15, title: '10 Days Taraweeh',
      description: 'Special Taraweeh prayer recordings.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: '10 Days', totalDuration: 'Nightly',
      youtubePlaylistId: 'PLAko-gSS9Vlyu67PS-xMOu0lPiTwnLq9l',
      videos: [],
    ),
    PlaylistItem(
      id: 22, title: 'Terbiyati Etekaf 2021',
      description: 'Educational spiritual retreat from 2021.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/maxresdefault.jpg',
      videoCount: 'Retreat', totalDuration: '2021',
      youtubePlaylistId: 'PLAko-gSS9VlybyU9Z4hMmyPdX3Q9_-hPp',
      videos: [],
    ),
    PlaylistItem(
      id: 23, title: 'Terbiyati Etekaf 2020',
      description: 'Educational spiritual retreat from 2020.',
      thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
      videoCount: 'Retreat', totalDuration: '2020',
      youtubePlaylistId: 'PLAko-gSS9Vlw-0cajVFA4lTf86rz9exXo',
      videos: [],
    ),

    // Kashkol-e-Ma'arifat & Other Shows
    PlaylistItem(
      id: 18, title: "Kashkol-e-Ma'arifat",
      description: 'Live call-in talk show with Islamic guidance.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: 'Season 3', totalDuration: 'Talk Show',
      youtubePlaylistId: 'PLAko-gSS9VlwlVSpx9RMhi6XwdcH-mtU_',
      videos: [],
    ),
    PlaylistItem(
      id: 20, title: 'Aalmi Issues Per Islami Nukta-e-Nazar',
      description: 'Islamic perspective on global issues.',
      thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
      videoCount: 'Season 4', totalDuration: '2020',
      youtubePlaylistId: 'PLAko-gSS9Vlz_ie7euyG6jAaMZtS3U0Rv',
      videos: [],
    ),
    PlaylistItem(
      id: 21, title: 'Aap Ke Masail aur Un Ka Hal',
      description: 'Your problems and their solutions - Islamic guidance.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: 'Season 1', totalDuration: 'Q&A',
      youtubePlaylistId: 'PLAko-gSS9VlyRJS9ztUfUjCMo_jr-zEq-',
      videos: [],
    ),

    // Dua
    PlaylistItem(
      id: 24, title: 'Dua Hizbul Bahar',
      description: 'Supplication Hizbul Bahar with translation and benefits.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: 'Dua', totalDuration: 'Spiritual',
      youtubePlaylistId: 'PLAko-gSS9Vlwzhs6fByhk0RFbZZd1a-7H',
      videos: [],
    ),

    // Bukhari
    PlaylistItem(
      id: 25, title: 'الجامع الصحیح للبخاری',
      description: 'Study of Sahih al-Bukhari, the most authentic Hadith collection.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/maxresdefault.jpg',
      videoCount: 'Hadith', totalDuration: 'Bukhari',
      youtubePlaylistId: 'PLAko-gSS9VlxruVdY5VZPQkCayHIc40Yl',
      videos: [],
    ),

    // Additional
    PlaylistItem(
      id: 26, title: 'Amreezi Siyasat kay Shub-o-Roz',
      description: 'Islamic perspective on political issues and current affairs.',
      thumbnailUrl: 'https://i.ytimg.com/vi/QR4yYznf6fI/hqdefault.jpg',
      videoCount: '67 Videos', totalDuration: 'Political',
      youtubePlaylistId: 'PLAko-gSS9VlwwSiN6EVRGhO3Yt5WmHJ0kR',
      videos: [],
    ),
    PlaylistItem(
      id: 27, title: '2020 Juma Khutba - Maulana Faqri',
      description: 'Friday sermons by Maulana Faqri Mohammed Khokhar from 2020.',
      thumbnailUrl: 'https://i.ytimg.com/vi/8eIJWPFp3TA/hqdefault.jpg',
      videoCount: 'Special', totalDuration: '2020',
      youtubePlaylistId: 'PLAko-gSS9Vly-placeholder-faqri',
      videos: [],
    ),
  ];

  static List<VideoComment> get videoComments => [
    VideoComment(id: 1, username: 'Ahmad Hassan', text: 'MashaAllah, this tafseer is so clear and easy to understand. JazakAllahu Khairan!', timestamp: '2 days ago', likes: 45),
    VideoComment(id: 2, username: 'Fatima Khan', text: 'The way you explain the Quranic verses is beautiful. May Allah reward you.', timestamp: '3 days ago', likes: 32),
    VideoComment(id: 3, username: 'Omar Ali', text: 'I have been looking for a quality tafseer series. This is exactly what I needed. Subscribed!', timestamp: '5 days ago', likes: 28),
    VideoComment(id: 4, username: 'Aisha Siddiqui', text: 'Please continue this series! My family watches every week. JazakAllah.', timestamp: '1 week ago', likes: 56),
    VideoComment(id: 5, username: 'Muhammad Yusuf', text: 'Very insightful. The connection to daily life is what makes this special.', timestamp: '1 week ago', likes: 19),
    VideoComment(id: 6, username: 'Zainab Malik', text: 'Alhamdulillah for Raham TV. This channel has changed my understanding of Islam.', timestamp: '2 weeks ago', likes: 67),
  ];

  static DonationCampaign get activeCampaign => DonationCampaign(
    title: 'Digital Dawah Outreach',
    imageUrl: 'assets/high_quality_cinematic_thumbnail_for_an_islamic_program_on_rahamtv._serene.png',
    raisedAmount: 42500,
    goalAmount: 100000,
    donorCount: 1245,
  );

  static const String quranicVerse = '"So verily, with every difficulty, there is relief."';
  static const String verseAttribution = 'Quran: Al-Inshirah (94:5)';
  static const String missionHeading = 'Guided by Divine Wisdom';
  static const String missionDescription = 'RahamTv is dedicated to providing high-quality spiritual education and traditional Islamic guidance to the global Ummah. Our content is curated to foster inner peace, intellectual growth, and a deeper connection with the Creator.';
  static const String missionCredit = 'Under supervision of Sheikh-ul-Hadith Hazrat Maulana Mufti...';
  static const String channelDescription = 'Welcome to RahamTv – Your trusted source for Islamic knowledge, spiritual guidance, and premium educational content. We are committed to providing authentic, inspiring, and transformative content rooted in Islamic principles.';
  static const String channelSupervisor = 'Supervised by contemporary Islamic scholars dedicated to authentic knowledge';
}
