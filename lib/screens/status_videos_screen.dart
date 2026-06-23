import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/mock_data.dart';
import '../widgets/social_footer.dart';
import '../widgets/islamic_pattern_background.dart';

const double _maxContentWidth = 900.0;

class StatusVideosScreen extends StatelessWidget {
  const StatusVideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Status Videos',
          style: GoogleFonts.montserrat(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Upload feature coming soon!')),
          );
        },
        backgroundColor: cs.secondary,
        foregroundColor: cs.onSecondary,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Add Clip'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount = 2;
          if (constraints.maxWidth > 900) {
            crossAxisCount = 4;
          } else if (constraints.maxWidth > 600) {
            crossAxisCount = 3;
          }

          final grid = IslamicPatternBackground(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text(
                    'Short spiritual reminders, Quranic recitations, and daily status clips.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: MockData.statusVideos.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 9 / 16,
                    ),
                    itemBuilder: (context, index) {
                      final video = MockData.statusVideos[index];
                      return StatusVideoCard(
                        imageUrl: video.thumbnailUrl,
                        title: video.title,
                        viewCount: video.views,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Playing Reel: ${video.title}')),
                          );
                        },
                        onSharePressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Shared Reel: ${video.title}')),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );

          if (constraints.maxWidth > _maxContentWidth) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: grid,
              ),
            );
          }

          return grid;
        },
      ),
    );
  }
}
