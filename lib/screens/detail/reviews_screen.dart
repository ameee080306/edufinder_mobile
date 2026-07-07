import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../models/course_model.dart';
import '../../models/review_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/course_service.dart';
import '../../services/review_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/image_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ReviewsScreen extends StatefulWidget {
  final int courseId;
  final String courseName;

  const ReviewsScreen({
    super.key,
    required this.courseId,
    required this.courseName,
  });

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final _courseService = CourseService();
  final _reviewService = ReviewService();
  
  CourseModel? _course;
  bool _isLoading = true;
  String? _error;
  bool _isSubmitting = false;

  // Controllers for review dialog/sheet
  final _commentCtrl = TextEditingController();
  double _userRating = 5.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final course = await _courseService.getCourseDetail(widget.courseId);
      if (mounted) {
        setState(() {
          _course = course;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  void _showAddOrEditReviewSheet({ReviewModel? existingReview}) {
    if (existingReview != null) {
      _userRating = existingReview.rating;
      _commentCtrl.text = existingReview.comment;
    } else {
      _userRating = 5.0;
      _commentCtrl.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXl)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 8,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppTheme.divider,
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              Text(
                existingReview != null ? 'Edit Ulasan Anda' : 'Tulis Ulasan Baru',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 16),
              RatingBar.builder(
                initialRating: _userRating,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemSize: 40,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                itemBuilder: (_, _) => const Icon(Icons.star_rounded, color: AppTheme.starColor),
                onRatingUpdate: (v) {
                  setSheetState(() {
                    _userRating = v;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _commentCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Tuliskan pengalaman belajar Anda...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          Navigator.pop(ctx);
                          if (existingReview != null) {
                            await _updateReview(existingReview.id);
                          } else {
                            await _submitNewReview();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          existingReview != null ? 'Simpan Perubahan' : 'Kirim Ulasan',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitNewReview() async {
    setState(() => _isSubmitting = true);
    try {
      await _reviewService.submitReview(
        courseId: widget.courseId,
        rating: _userRating,
        comment: _commentCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⭐ Ulasan berhasil dikirim!'),
            backgroundColor: AppTheme.success,
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _updateReview(int reviewId) async {
    setState(() => _isSubmitting = true);
    try {
      await _reviewService.updateReview(
        reviewId: reviewId,
        rating: _userRating,
        comment: _commentCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Ulasan berhasil diperbarui!'),
            backgroundColor: AppTheme.success,
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _deleteReview(int reviewId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        title: const Text('Hapus Ulasan'),
        content: const Text('Apakah Anda yakin ingin menghapus ulasan Anda?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isLoading = true);
    try {
      await _reviewService.deleteReview(reviewId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ulasan berhasil dihapus.'),
            backgroundColor: AppTheme.success,
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.error,
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthProvider>().user;
    final reviews = _course?.reviews ?? [];
    
    // Check if user already reviewed
    final userReviewIndex = reviews.indexWhere((r) => r.user?.id == currentUser?.id);
    final hasReviewed = userReviewIndex != -1;
    final userReview = hasReviewed ? reviews[userReviewIndex] : null;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ulasan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text(
              widget.courseName,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context, true), // Return true to trigger reload on back
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 64, color: AppTheme.textHint),
                        const SizedBox(height: 16),
                        Text(_error!, style: const TextStyle(color: AppTheme.textSecondary), textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _loadData, child: const Text('Coba Lagi')),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    // Rating Stats Overview Banner
                    _buildStatsOverview(),
                    
                    const Divider(height: 1),

                    // Reviews List
                    Expanded(
                      child: reviews.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.rate_review_rounded, size: 72, color: AppTheme.textHint),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'Belum ada ulasan untuk tempat les ini.',
                                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 24),
                                    if (currentUser != null)
                                      ElevatedButton.icon(
                                        onPressed: () => _showAddOrEditReviewSheet(),
                                        icon: const Icon(Icons.add_rounded),
                                        label: const Text('Jadilah yang Pertama'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.primary,
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(20),
                              itemCount: reviews.length,
                              itemBuilder: (ctx, idx) {
                                final review = reviews[idx];
                                final isMyReview = review.user?.id == currentUser?.id;
                                return _buildReviewCard(review, isMyReview);
                              },
                            ),
                    ),
                  ],
                ),
      floatingActionButton: !_isLoading && _error == null && currentUser != null
          ? FloatingActionButton.extended(
              onPressed: () => _showAddOrEditReviewSheet(existingReview: userReview),
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              icon: Icon(hasReviewed ? Icons.edit_rounded : Icons.add_rounded),
              label: Text(hasReviewed ? 'Edit Ulasan Anda' : 'Tulis Ulasan'),
            )
          : null,
    );
  }

  Widget _buildStatsOverview() {
    final rating = _course?.averageRating ?? 0.0;
    final total = _course?.reviews.length ?? 0;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppTheme.primary),
              ),
              const SizedBox(height: 4),
              RatingBarIndicator(
                rating: rating,
                itemBuilder: (_, __) => const Icon(Icons.star_rounded, color: AppTheme.starColor),
                itemCount: 5,
                itemSize: 22,
              ),
              const SizedBox(height: 6),
              Text(
                'Berdasarkan $total Ulasan',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(ReviewModel review, bool isMyReview) {
    final avatarUrl = ImageHelper.getFullImageUrl(review.user?.avatar);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softShadow,
        border: isMyReview ? Border.all(color: AppTheme.primary.withValues(alpha: 0.3), width: 1.5) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: avatarUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: avatarUrl,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _avatarInitials(review.user?.initials ?? '?'),
                      )
                    : _avatarInitials(review.user?.initials ?? '?'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          review.user?.name ?? 'Pengguna',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
                        ),
                        if (isMyReview) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Saya',
                              style: TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    RatingBarIndicator(
                      rating: review.rating,
                      itemBuilder: (_, __) => const Icon(Icons.star_rounded, color: AppTheme.starColor),
                      itemCount: 5,
                      itemSize: 14,
                    ),
                  ],
                ),
              ),
              if (isMyReview) ...[
                IconButton(
                  icon: const Icon(Icons.edit_rounded, color: AppTheme.textSecondary, size: 18),
                  onPressed: () => _showAddOrEditReviewSheet(existingReview: review),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error, size: 18),
                  onPressed: () => _deleteReview(review.id),
                ),
              ],
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              review.comment,
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _avatarInitials(String initials) {
    return Container(
      width: 40,
      height: 40,
      color: AppTheme.primary.withValues(alpha: 0.15),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }
}
