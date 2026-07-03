import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/models.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_top_bar.dart';
import 'glass_card.dart';

class FeaturedCarousel extends StatefulWidget {
  final List<CarouselItem> items;
  final ValueChanged<int>? onIndexChanged;

  const FeaturedCarousel({
    super.key,
    required this.items,
    this.onIndexChanged,
  });

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.92);
    _pageController.addListener(_updateIndex);
  }

  void _updateIndex() {
    final index = _pageController.page?.round() ?? 0;
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
      widget.onIndexChanged?.call(index);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 240,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.items.length,
            itemBuilder: (context, index) {
              final item = widget.items[index];
              return Padding(
                key: ValueKey(item.title),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8),
                child: _CarouselItemCard(item: item),
              );
            },
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.items.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
              width: _currentIndex == index ? 28 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentIndex == index
                    ? AppColors.secondary
                    : AppColors.outlineVariant,
                borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusSm)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CarouselItemCard extends StatelessWidget {
  final CarouselItem item;

  const _CarouselItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item.imageUrl.startsWith('assets/'))
              Image.asset(item.imageUrl, fit: BoxFit.cover)
            else
              CachedNetworkImage(
                imageUrl: item.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: AppColors.surfaceContainer,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.surfaceContainer,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.8),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.space20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EyebrowLabel(
                    label: item.category,
                    backgroundColor: AppColors.secondary.withValues(alpha: 0.9),
                    textColor: AppColors.onSecondary,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Text(
                        item.description,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
