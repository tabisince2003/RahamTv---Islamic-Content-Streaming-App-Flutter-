import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/favorite_model.dart';
import '../theme/app_tokens.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/favorites_view_model.dart';
import '../widgets/glass_card.dart';

const double _maxContentWidth = 900.0;

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final favoritesViewModel = context.watch<FavoritesViewModel>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: cs.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'My Favorites',
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: cs.primary,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: cs.primary,
          labelColor: cs.primary,
          unselectedLabelColor: cs.onSurfaceVariant,
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
          unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13),
          tabs: [
            Tab(text: 'Videos (${favoritesViewModel.videoFavorites.length})'),
            Tab(text: 'Playlists (${favoritesViewModel.playlistFavorites.length})'),
            Tab(text: 'Programs (${favoritesViewModel.programFavorites.length})'),
          ],
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final content = TabBarView(
            controller: _tabController,
            children: [
              _buildFavoritesList(
                favoritesViewModel.videoFavorites,
                FavoriteType.video,
              ),
              _buildFavoritesList(
                favoritesViewModel.playlistFavorites,
                FavoriteType.playlist,
              ),
              _buildFavoritesList(
                favoritesViewModel.programFavorites,
                FavoriteType.program,
              ),
            ],
          );

          if (constraints.maxWidth > _maxContentWidth) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: content,
              ),
            );
          }
          return content;
        },
      ),
    );
  }

  Widget _buildFavoritesList(List<FavoriteItem> items, FavoriteType type) {
    if (items.isEmpty) {
      return _buildEmptyState(type);
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(top: AppTokens.space8, bottom: MediaQuery.of(context).padding.bottom + 90),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _FavoriteTile(
          key: ValueKey(item.id),
          item: item,
          onRemove: () {
            final authViewModel = context.read<AuthViewModel>();
            final favoritesViewModel = context.read<FavoritesViewModel>();
            if (authViewModel.currentUser != null) {
              favoritesViewModel.removeFavorite(
                authViewModel.currentUser!.uid,
                item.id,
              );
            }
          },
        );
      },
    );
  }

  Widget _buildEmptyState(FavoriteType type) {
    final cs = Theme.of(context).colorScheme;
    String message;
    IconData icon;

    switch (type) {
      case FavoriteType.video:
        message = 'No saved videos yet.\nTap the save icon on any video to add it here.';
        icon = Icons.videocam_outlined;
        break;
      case FavoriteType.playlist:
        message = 'No saved playlists yet.\nTap the save icon on any playlist to add it here.';
        icon = Icons.playlist_play;
        break;
      case FavoriteType.program:
        message = 'No saved programs yet.\nTap the save icon on any program to add it here.';
        icon = Icons.tv;
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: cs.primary.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final FavoriteItem item;
  final VoidCallback onRemove;

  const _FavoriteTile({
    super.key,
    required this.item,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppTokens.space20),
        margin: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space4),
        decoration: BoxDecoration(
          color: cs.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space4),
        child: GlassCard(
          padding: EdgeInsets.zero,
          borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
          child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: CachedNetworkImage(
                imageUrl: item.thumbnailUrl,
                width: 120,
                height: 72,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  width: 120,
                  height: 72,
                  color: cs.surfaceContainerHighest,
                ),
                errorWidget: (_, __, ___) => Container(
                  width: 120,
                  height: 72,
                  color: cs.surfaceContainerHighest,
                  child: Icon(_getIconForType(item.type), color: cs.primary),
                ),
              ),
            ),
            if (item.type == FavoriteType.video && item.duration != null)
              Positioned(
                bottom: 8,
                left: 108,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    item.duration!,
                    style: GoogleFonts.inter(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (item.channelName != null)
                    Text(
                      item.channelName!,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                      ),
                    )
                  else if (item.schedule != null)
                    Text(
                      item.schedule!,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  if (item.views != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${item.views} views',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.more_vert, color: cs.onSurfaceVariant, size: 18),
              onPressed: () {
                _showMoreOptions(context, item);
              },
            ),
          ],
        ),
      ),
      ),
    );
  }

  IconData _getIconForType(FavoriteType type) {
    switch (type) {
      case FavoriteType.video:
        return Icons.play_circle_outline;
      case FavoriteType.playlist:
        return Icons.playlist_play;
      case FavoriteType.program:
        return Icons.tv;
    }
  }

  void _showMoreOptions(BuildContext context, FavoriteItem item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.montserrat(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: Text(
                'Remove from Favorites',
                style: GoogleFonts.inter(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(context);
                onRemove();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
