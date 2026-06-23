import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../view_models/youtube_view_model.dart';

const double _largeScreenBreakpoint = 600.0;
const double _maxContentWidth = 900.0;

class ProgramsScreen extends StatefulWidget {
  const ProgramsScreen({super.key});

  @override
  State<ProgramsScreen> createState() => _ProgramsScreenState();
}

class _ProgramsScreenState extends State<ProgramsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<YouTubeViewModel>().fetchPlaylists();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Programs',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Consumer<YouTubeViewModel>(
        builder: (context, viewModel, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off, size: 48, color: Theme.of(context).colorScheme.error),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load playlists.\n${viewModel.errorMessage}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(color: Theme.of(context).colorScheme.error),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => viewModel.fetchPlaylists(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final playlists = viewModel.playlists.isNotEmpty
              ? viewModel.playlists
              : MockData.allPlaylists;

          return _buildContent(context, playlists);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<PlaylistItem> playlists) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    final jumaKhutba = playlists.where((p) => p.title.toLowerCase().contains('juma khutba') || p.title.toLowerCase().contains('jummah')).toList();
    final spiritual = playlists.where((p) =>
        p.title.toLowerCase().contains('tazkiya') ||
        p.title.toLowerCase().contains('tasawwuf') ||
        p.title.toLowerCase().contains('rooh') ||
        p.title.toLowerCase().contains('auliyah') ||
        p.title.toLowerCase().contains('kashkol')).toList();
    final knowledge = playlists.where((p) =>
        p.title.toLowerCase().contains('tareekh') ||
        p.title.toLowerCase().contains('haroof') ||
        p.title.toLowerCase().contains('asma') ||
        p.title.toLowerCase().contains('kitabul') ||
        p.title.toLowerCase().contains('hadees') ||
        p.title.toLowerCase().contains('ayat') ||
        p.title.toLowerCase().contains('dua') ||
        p.title.toLowerCase().contains('al-bukhari') ||
        p.title.toLowerCase().contains('البخاری')).toList();
    final courses = playlists.where((p) =>
        p.title.toLowerCase().contains('course') ||
        p.title.toLowerCase().contains('fehm')).toList();
    final etekaf = playlists.where((p) =>
        p.title.toLowerCase().contains('etekaf') ||
        p.title.toLowerCase().contains('taraweeh')).toList();
    final other = playlists.where((p) =>
        !jumaKhutba.contains(p) &&
        !spiritual.contains(p) &&
        !knowledge.contains(p) &&
        !courses.contains(p) &&
        !etekaf.contains(p)).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLargeScreen = constraints.maxWidth > _largeScreenBreakpoint;

        final content = RefreshIndicator(
          onRefresh: () => context.read<YouTubeViewModel>().fetchPlaylists(),
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(
                  'Browse all RahamTV YouTube playlists. Tap any playlist to start watching.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: theme.textTheme.bodySmall?.color,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (jumaKhutba.isNotEmpty) ..._buildCategorySection('Juma Khutba (Friday Sermons)', jumaKhutba),
              if (spiritual.isNotEmpty) ..._buildCategorySection('Spiritual Development', spiritual),
              if (knowledge.isNotEmpty) ..._buildCategorySection('Islamic Knowledge', knowledge),
              if (courses.isNotEmpty) ..._buildCategorySection('Educational Courses', courses),
              if (etekaf.isNotEmpty) ..._buildCategorySection('Etekaf & Taraweeh', etekaf),
              if (other.isNotEmpty) ..._buildCategorySection('More Programs', other),

              // Bottom donation CTA
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cs.primary, const Color(0xFF145A44)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: cs.primary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: cs.secondary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.volunteer_activism_outlined,
                          color: cs.secondary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Support Our Mission',
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: cs.onPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Help us keep spiritual programs free for everyone.',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: cs.onPrimary.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: cs.secondary,
                          foregroundColor: cs.onSecondary,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () => context.go('/donation'),
                        child: Text(
                          'Donate',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );

        if (isLargeScreen) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: content,
            ),
          );
        }

        return content;
      },
    );
  }

  List<Widget> _buildCategorySection(String title, List<PlaylistItem> playlists) {
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          title,
          style: GoogleFonts.montserrat(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 200,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: playlists.length,
          itemBuilder: (context, index) {
            final playlist = playlists[index];
            return _PlaylistCard(playlist: playlist);
          },
        ),
      ),
      const SizedBox(height: 24),
    ];
  }
}

class _PlaylistCard extends StatelessWidget {
  final PlaylistItem playlist;

  const _PlaylistCard({required this.playlist});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Container(
      width: 180,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      child: InkWell(
        onTap: () => context.push('/playlist/${playlist.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                children: [
                  Image.network(
                    playlist.thumbnailUrl,
                    height: 120,
                    width: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 120,
                      width: 180,
                      color: cs.primaryContainer,
                      child: Icon(Icons.playlist_play_rounded, color: cs.primary, size: 40),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.2),
                      child: const Center(
                        child: Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        playlist.videoCount,
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                playlist.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.montserrat(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: theme.textTheme.bodyLarge?.color,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
