import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_theme.dart';

// ─── Generic shimmer box ───────────────────────────────────────────
class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8EDF5),
      highlightColor: const Color(0xFFF8FAFF),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              borderRadius ?? BorderRadius.circular(AppTheme.radiusSm),
        ),
      ),
    );
  }
}

// ─── Course card shimmer ───────────────────────────────────────────
class CourseCardShimmer extends StatelessWidget {
  const CourseCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(
            width: double.infinity,
            height: 180,
            borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppTheme.radiusXl)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: double.infinity, height: 20),
                const SizedBox(height: 10),
                ShimmerBox(width: 160, height: 14),
                const SizedBox(height: 8),
                ShimmerBox(width: 220, height: 14),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ShimmerBox(
                        width: 90,
                        height: 32,
                        borderRadius: BorderRadius.circular(50)),
                    const SizedBox(width: 8),
                    ShimmerBox(
                        width: 90,
                        height: 32,
                        borderRadius: BorderRadius.circular(50)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Category chip shimmer ─────────────────────────────────────────
class CategoryChipShimmer extends StatelessWidget {
  const CategoryChipShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8EDF5),
      highlightColor: const Color(0xFFF8FAFF),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          children: List.generate(
            5,
            (i) => Container(
              margin: const EdgeInsets.only(right: 10),
              width: 90,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── List of shimmer cards ────────────────────────────────────────
class CourseListShimmer extends StatelessWidget {
  final int count;
  const CourseListShimmer({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(count, (_) => const CourseCardShimmer()),
    );
  }
}
