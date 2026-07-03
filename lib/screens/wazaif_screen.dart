import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/wazaif_data.dart';
import '../models/wazifa_model.dart';
import '../theme/app_tokens.dart';

class WazaifScreen extends StatefulWidget {
  const WazaifScreen({super.key});

  @override
  State<WazaifScreen> createState() => _WazaifScreenState();
}

class _WazaifScreenState extends State<WazaifScreen> {
  String _selectedCategory = WazaifData.allCategory;

  List<WazifaModel> get _filteredWazaif {
    if (_selectedCategory == WazaifData.allCategory) {
      return WazaifData.wazaif;
    }
    return WazaifData.wazaif.where((w) => w.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0F) : const Color(0xFFF8F8FC),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeScreen = constraints.maxWidth > AppTokens.largeScreenBreakpoint;

          final content = CustomScrollView(
            slivers: [
              _buildSliverAppBar(isDark),
              SliverToBoxAdapter(child: _buildCategoryChips(isDark)),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppTokens.space16,
                  AppTokens.space12,
                  AppTokens.space16,
                  MediaQuery.of(context).padding.bottom + AppTokens.space24,
                ),
                sliver: SliverList.separated(
                  itemCount: _filteredWazaif.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppTokens.space12),
                  itemBuilder: (context, index) {
                    final wazifa = _filteredWazaif[index];
                    return _DuaCard(
                      key: ValueKey(wazifa.id),
                      wazifa: wazifa,
                      index: index,
                      isDark: isDark,
                    );
                  },
                ),
              ),
            ],
          );

          if (isLargeScreen) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppTokens.maxContentWidth),
                child: content,
              ),
            );
          }

          return content;
        },
      ),
    );
  }

  Widget _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      backgroundColor: isDark ? const Color(0xFF0A0A0F) : const Color(0xFFF8F8FC),
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_rounded,
          color: isDark ? Colors.white : const Color(0xFF1A1A1A),
        ),
        onPressed: () => context.pop(),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
        title: Text(
          'Wazaif',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: isDark ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    isDark ? const Color(0xFF16161F) : const Color(0xFFF0F0F6),
                    isDark ? const Color(0xFF0A0A0F) : const Color(0xFFF8F8FC),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 50,
              left: 56,
              right: 16,
              child: Text(
                'Masnoon Duain for everyday life',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: isDark
                      ? const Color(0x99FFFFFF)
                      : const Color(0x8C000000),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8A020).withValues(alpha: 0.15),
                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                ),
                child: Text(
                  '${WazaifData.wazaif.length} Duas',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFE8A020),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChips(bool isDark) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space8),
        itemCount: WazaifData.categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTokens.space8),
        itemBuilder: (context, index) {
          final category = WazaifData.categories[index];
          final isSelected = _selectedCategory == category;

          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: AppTokens.easeOutExpo,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFE8A020)
                    : isDark
                        ? const Color(0xFF16161F)
                        : const Color(0xFFF0F0F6),
                borderRadius: const BorderRadius.all(Radius.circular(20)),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFE8A020)
                      : isDark
                          ? const Color(0x1AFFFFFF)
                          : const Color(0x14000000),
                  width: 1,
                ),
              ),
              child: Text(
                category,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Colors.white
                      : isDark
                          ? const Color(0x99FFFFFF)
                          : const Color(0x8C000000),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  final WazifaModel wazifa;
  final int index;
  final bool isDark;

  const _DuaCard({
    super.key,
    required this.wazifa,
    required this.index,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 60)),
      curve: AppTokens.easeOutExpo,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF111118) : Colors.white,
          borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
          border: Border.all(
            color: isDark ? const Color(0x0FFFFFFF) : const Color(0x0D000000),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.20 : 0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isDark),
              const SizedBox(height: AppTokens.space16),
              _buildArabicText(),
              const SizedBox(height: AppTokens.space16),
              _buildPronunciation(isDark),
              const SizedBox(height: AppTokens.space12),
              _buildTranslation(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFFE8A020).withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '${wazifa.id}',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFE8A020),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                wazifa.title,
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1C1C28) : const Color(0xFFF0F0F6),
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                ),
                child: Text(
                  wazifa.category,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: isDark ? const Color(0x99FFFFFF) : const Color(0x8C000000),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArabicText() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space20, horizontal: AppTokens.space16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8A020).withValues(alpha: 0.08),
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusMd)),
        border: Border.all(
          color: const Color(0xFFE8A020).withValues(alpha: 0.15),
        ),
      ),
      child: Text(
        wazifa.arabicText,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: GoogleFonts.amiri(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: const Color(0xFFE8A020),
          height: 1.8,
        ),
      ),
    );
  }

  Widget _buildPronunciation(bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.volume_up_outlined,
          size: 16,
          color: isDark ? const Color(0x99FFFFFF) : const Color(0x8C000000),
        ),
        const SizedBox(width: AppTokens.space8),
        Expanded(
          child: Text(
            wazifa.pronunciation,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0x99FFFFFF) : const Color(0x8C000000),
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTranslation(bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.translate_outlined,
          size: 16,
          color: isDark ? const Color(0x59FFFFFF) : const Color(0x59000000),
        ),
        const SizedBox(width: AppTokens.space8),
        Expanded(
          child: Text(
            wazifa.translation,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: isDark ? const Color(0x99FFFFFF) : const Color(0x8C000000),
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}
