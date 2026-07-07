import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/course_model.dart';
import '../theme/app_theme.dart';
import 'shimmer_loading.dart';
import '../utils/image_helper.dart';

class CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final bool showWhatsApp;
  final VoidCallback? onWhatsAppTap;

  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.showWhatsApp = false,
    this.onWhatsAppTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Thumbnail ────────────────────────────────────
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppTheme.radiusXl)),
                  child: Hero(
                    tag: 'course-thumb-${course.id}',
                    child: _buildThumbnail(),
                  ),
                ),
                // Gradient overlay at bottom of image
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radiusXl)),
                    child: Container(
                      height: 80,
                      decoration: const BoxDecoration(
                        gradient: AppTheme.cardOverlay,
                      ),
                    ),
                  ),
                ),
                // Category badge
                if (course.category != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        course.category!.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                // Favorite button
                if (onFavoriteTap != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: onFavoriteTap,
                        customBorder: const CircleBorder(),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFavorite
                                ? Colors.redAccent
                                : AppTheme.textSecondary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                // Rating badge (bottom right of image)
                if (course.reviews.isNotEmpty)
                  Positioned(
                    bottom: 10,
                    right: 12,
                    child: Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppTheme.starColor, size: 16),
                        const SizedBox(width: 3),
                        Text(
                          course.averageRating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            // ── Content ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  if (course.address != null && course.address!.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            size: 14, color: AppTheme.primary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            course.address!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (course.reviews.isNotEmpty) ...[
                        RatingBarIndicator(
                          rating: course.averageRating,
                          itemBuilder: (_, _) => const Icon(
                              Icons.star_rounded,
                              color: AppTheme.starColor),
                          itemCount: 5,
                          itemSize: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${course.reviews.length} review)',
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary),
                        ),
                      ] else
                        const Text(
                          'Belum ada review',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textHint),
                        ),
                      const Spacer(),
                      _buildDetailButton(),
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

  Widget _buildThumbnail() {
    if (course.thumbnail != null && course.thumbnail!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: ImageHelper.getFullImageUrl(course.thumbnail),
        height: 190,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, _) =>
            const ShimmerBox(width: double.infinity, height: 190),
        errorWidget: (_, _, _) => _placeholderWidget(),
      );
    }
    return _placeholderWidget();
  }

  Widget _placeholderWidget() {
    return Container(
      height: 190,
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school_rounded,
              color: Colors.white.withValues(alpha: 0.6), size: 56),
          const SizedBox(height: 8),
          Text(
            course.name,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        boxShadow: AppTheme.buttonShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Lihat Detail',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
