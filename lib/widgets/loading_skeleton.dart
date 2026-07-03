import 'package:flutter/material.dart';

class ShimmerSkeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const ShimmerSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = 8,
  });

  @override
  State<ShimmerSkeleton> createState() => _ShimmerSkeletonState();
}

class _ShimmerSkeletonState extends State<ShimmerSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF1A1A24) : const Color(0xFFE8E8F0);
    final highlight = isDark ? const Color(0xFF242430) : const Color(0xFFF0F0F6);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width ?? double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              colors: [base, highlight, base],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientRotation(_controller.value * 6.28),
            ),
          ),
        );
      },
    );
  }
}

class LoadingCard extends StatelessWidget {
  final double height;
  final double? width;

  const LoadingCard({super.key, this.height = 160, this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color?.withValues(alpha: 0.5) ?? const Color(0xFF16161F).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ShimmerSkeleton(width: 100, height: 12),
          SizedBox(height: 8),
          ShimmerSkeleton(height: 14),
          SizedBox(height: 6),
          ShimmerSkeleton(width: 160, height: 10),
        ],
      ),
    );
  }
}
