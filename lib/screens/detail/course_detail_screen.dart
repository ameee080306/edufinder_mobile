import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../../models/course_model.dart';
import '../../models/gallery_model.dart';
import '../../services/course_service.dart';
import '../../services/review_service.dart';
import '../../providers/favorite_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/review_card.dart';
import '../../widgets/gallery_viewer.dart';
import '../history/history_tab.dart';
import 'reviews_screen.dart';
import '../../utils/image_helper.dart';

class CourseDetailScreen extends StatefulWidget {
  final int courseId;
  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final _courseService = CourseService();
  final _reviewService = ReviewService();

  CourseModel? _course;
  bool _isLoading = true;
  String? _error;

  // Review form
  double _rating = 5;
  final _commentCtrl = TextEditingController();
  bool _isSubmitting = false;

  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final course = await _courseService.getCourseDetail(widget.courseId);
      if (mounted) {
        setState(() {
          _course = course;
          _isLoading = false;
        });
        // Record view history
        HistoryTab.recordView(course);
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

  Future<void> _openWhatsApp() async {
    final name = _course?.name ?? '';
    final msg = Uri.encodeComponent('Halo, saya tertarik mendaftar di $name. Mohon info lebih lanjut.');
    
    // Default number if phone is not provided
    String number = _course?.phone ?? '6281234567890';
    if (number.startsWith('0')) {
      number = '62${number.substring(1)}';
    } else if (!number.startsWith('62')) {
      number = '62$number';
    }
    
    final url = Uri.parse('https://wa.me/$number?text=$msg');
    try {
      final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched) {
        // Fallback to web link launch
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka WhatsApp. Silakan instal aplikasi WhatsApp.')),
      );
    }
  }
  
  Future<void> _openMaps() async {
    if (_course?.address == null) return;
    
    final query = Uri.encodeComponent(_course!.address!);
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    
    try {
      final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!launched) {
        // Fallback to web link launch
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka Google Maps.')),
      );
    }
  }
  
  void _shareCourse() {
    final name = _course?.name ?? 'Tempat Les';
    final desc = _course?.description ?? '';
    SharePlus.instance.share(ShareParams(
      text: 'Lihat $name di EduFinder! \n\n$desc \n\nDownload EduFinder sekarang!',
    ));
  }

  void _showReviewSheet() {
    _rating = 5;
    _commentCtrl.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXl)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 8,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppTheme.divider,
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              const Text('Beri Ulasan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              RatingBar.builder(
                initialRating: 5,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemSize: 36,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                itemBuilder: (_, _) => const Icon(Icons.star_rounded, color: AppTheme.starColor),
                onRatingUpdate: (v) => setSheet(() => _rating = v),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _commentCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Tulis pengalaman belajar Anda di sini...',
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
                          await _submitReview();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
                  ),
                  child: _isSubmitting 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Kirim Ulasan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitReview() async {
    setState(() => _isSubmitting = true);
    try {
      await _reviewService.submitReview(
        courseId: widget.courseId,
        rating: _rating,
        comment: _commentCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⭐ Ulasan berhasil dikirim!'),
            backgroundColor: AppTheme.success,
          ),
        );
        await _load(); // Refresh reviews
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

  void _navigateToReviewsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewsScreen(
          courseId: widget.courseId,
          courseName: _course?.name ?? 'Tempat Les',
        ),
      ),
    ).then((updated) {
      if (updated == true) {
        _load(); // Reload detail from backend
      }
    });
  }

  void _openGallery(List<GalleryModel> galleries, int idx) {
    final urls = galleries
        .where((g) => g.image != null)
        .map((g) => ImageHelper.getFullImageUrl(g.image))
        .toList();
    if (urls.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GalleryViewer(imageUrls: urls, initialIndex: idx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.primary,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Padding(
          padding: EdgeInsets.all(20),
          child: CourseCardShimmer(),
        ),
      );
    }

    if (_error != null || _course == null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.primary,
          title: const Text('Detail Tempat Les', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 64, color: AppTheme.textHint),
              const SizedBox(height: 16),
              Text(_error ?? 'Terjadi kesalahan', style: const TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _load, child: const Text('Coba Lagi')),
            ],
          ),
        ),
      );
    }

    final course = _course!;
    final galleries = course.galleries;
    final reviews = course.reviews;

    return Consumer<FavoriteProvider>(
      builder: (context, favoriteProvider, _) {
        final isFavorite = favoriteProvider.isFavorite(course.id);
        
        return Scaffold(
          backgroundColor: AppTheme.background,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── SliverAppBar + Hero Image ─────────────────────
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: AppTheme.primary,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Colors.black38,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: CircleAvatar(
                      backgroundColor: Colors.black38,
                      child: IconButton(
                        icon: const Icon(Icons.share_rounded, color: Colors.white, size: 20),
                        onPressed: _shareCourse,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: CircleAvatar(
                      backgroundColor: Colors.black38,
                      child: IconButton(
                        icon: Icon(
                          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: isFavorite ? Colors.redAccent : Colors.white,
                          size: 20,
                        ),
                        onPressed: () => favoriteProvider.toggleFavorite(course),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: 'course-thumb-${course.id}',
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        galleries.isNotEmpty && galleries.first.image != null
                            ? CachedNetworkImage(
                                imageUrl: ImageHelper.getFullImageUrl(galleries.first.image),
                                fit: BoxFit.cover,
                                placeholder: (_, _) => Container(color: AppTheme.primary.withValues(alpha: 0.3)),
                                errorWidget: (_, _, _) => _thumbnailFallback(course.thumbnail),
                              )
                            : _thumbnailFallback(course.thumbnail),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 24, left: 20, right: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (course.category != null)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Text(
                                    course.category!.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              Text(
                                course.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                  shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: _navigateToReviewsScreen,
                                behavior: HitTestBehavior.opaque,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star_rounded, color: AppTheme.starColor, size: 20),
                                    const SizedBox(width: 4),
                                    Text(
                                      course.averageRating.toStringAsFixed(1),
                                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '(${reviews.length} ulasan)',
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14, decoration: TextDecoration.underline),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Content ───────────────────────────────────────
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Price & Address Info Bar
                    Container(
                      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        boxShadow: AppTheme.softShadow,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.monetization_on_rounded, color: AppTheme.primary),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Harga Mulai', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                    Text(
                                      course.price != null && course.price! > 0 
                                          ? currencyFormatter.format(course.price) 
                                          : 'Hubungi Kami',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          GestureDetector(
                            onTap: _openMaps,
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accent.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.location_on_rounded, color: AppTheme.accent),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Lokasi', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                      Text(
                                        course.address ?? 'Alamat tidak tersedia',
                                        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: AppTheme.textPrimary),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.textHint),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Description
                    if (course.description != null) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionTitle('Tentang Tempat Les'),
                            const SizedBox(height: 12),
                            Text(
                              course.description!,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Info Cards (Facilities, Hours)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildInfoCard(
                              icon: Icons.featured_play_list_rounded,
                              title: 'Fasilitas',
                              content: course.facilities ?? 'Lengkap & Memadai',
                              color: Colors.purple,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildInfoCard(
                              icon: Icons.access_time_filled_rounded,
                              title: 'Jam Operasional',
                              content: course.operatingHours ?? 'Setiap Hari',
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Gallery Slider
                    if (galleries.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            _sectionTitle('Galeri Foto'),
                            const Spacer(),
                            Text(
                              '${galleries.length} foto',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 140,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: galleries.length,
                          itemBuilder: (_, i) {
                            final g = galleries[i];
                            return GestureDetector(
                              onTap: () => _openGallery(galleries, i),
                              child: Hero(
                                tag: 'gallery-${g.id}',
                                child: Container(
                                  width: 140,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                    color: AppTheme.divider,
                                    boxShadow: AppTheme.softShadow,
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: g.image != null
                                      ? CachedNetworkImage(
                                          imageUrl: ImageHelper.getFullImageUrl(g.image),
                                          fit: BoxFit.cover,
                                          placeholder: (_, _) => const ShimmerBox(width: 140, height: 140),
                                          errorWidget: (_, _, _) => const Icon(Icons.broken_image_rounded, color: AppTheme.textHint),
                                        )
                                      : const Icon(Icons.image_outlined, color: AppTheme.textHint),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Reviews section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          _sectionTitle('Ulasan'),
                          const Spacer(),
                          if (reviews.isNotEmpty) ...[
                            TextButton(
                              onPressed: _navigateToReviewsScreen,
                              style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
                              child: const Text('Lihat Semua'),
                            ),
                            const SizedBox(width: 8),
                          ],
                          TextButton.icon(
                            onPressed: _showReviewSheet,
                            icon: const Icon(Icons.rate_review_outlined, size: 16),
                            label: const Text('Beri Ulasan'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (reviews.isEmpty)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: const Center(
                          child: Column(
                            children: [
                              Icon(Icons.rate_review_rounded, color: AppTheme.textHint, size: 48),
                              SizedBox(height: 12),
                              Text(
                                'Belum ada ulasan. Jadilah yang pertama!',
                                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        itemCount: reviews.length,
                        itemBuilder: (_, i) => ReviewCard(review: reviews[i]),
                      ),

                    const SizedBox(height: 100), // Space for bottom bar
                  ],
                ),
              ),
            ],
          ),

          // ── Sticky Bottom Bar ──────────────────────────────────
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: ElevatedButton.icon(
                onPressed: _openWhatsApp,
                icon: const Icon(Icons.chat_rounded, size: 22),
                label: const Text(
                  'Konsultasi via WhatsApp',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366), // WhatsApp Green
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                  elevation: 4,
                ),
              ),
            ),
          ),
        );
      }
    );
  }

  Widget _buildInfoCard({required IconData icon, required String title, required String content, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }

  Widget _thumbnailFallback(String? thumbnail) {
    if (thumbnail != null && thumbnail.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: ImageHelper.getFullImageUrl(thumbnail),
        fit: BoxFit.cover,
        errorWidget: (_, _, _) => _gradientBox(),
      );
    }
    return _gradientBox();
  }

  Widget _gradientBox() {
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
      child: const Center(
        child: Icon(Icons.school_rounded, color: Colors.white54, size: 80),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18, fontWeight: FontWeight.bold,
        color: AppTheme.textPrimary,
      ),
    );
  }
}
