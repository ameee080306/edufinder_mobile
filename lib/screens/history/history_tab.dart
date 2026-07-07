import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../models/course_model.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/empty_state.dart';
import '../../theme/app_theme.dart';
import '../detail/course_detail_screen.dart';
import 'dart:convert';

class HistoryTab extends StatefulWidget {
  final bool isFullScreen;
  const HistoryTab({super.key, this.isFullScreen = false});

  static const String prefKey = 'view_history';

  /// Static method to record a view — called from CourseDetailScreen
  static Future<void> recordView(CourseModel course) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(prefKey) ?? [];

      // Remove duplicate
      final existing = raw.where((s) {
        try {
          final m = json.decode(s) as Map<String, dynamic>;
          return m['id'] != course.id;
        } catch (_) {
          return true;
        }
      }).toList();

      final entry = json.encode({
        'id': course.id,
        'name': course.name,
        'thumbnail': course.thumbnail ?? '',
        'address': course.address ?? '',
        'rating': course.averageRating,
        'viewed_at': DateTime.now().toIso8601String(),
      });

      existing.add(entry);

      // Keep max 50 items
      if (existing.length > 50) {
        existing.removeAt(0);
      }

      await prefs.setStringList(prefKey, existing);
    } catch (_) {}
  }

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(HistoryTab.prefKey) ?? [];
      // Parse stored JSON objects
      _history = raw
          .map((s) => json.decode(s) as Map<String, dynamic>)
          .toList()
          .reversed
          .toList(); // newest first
    } catch (_) {
      _history = [];
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _clearHistory() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        title: const Text('Hapus Riwayat'),
        content: const Text(
            'Apakah Anda yakin ingin menghapus semua riwayat dilihat?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              style:
                  TextButton.styleFrom(foregroundColor: AppTheme.error),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(HistoryTab.prefKey);
    setState(() => _history = []);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Riwayat Dilihat',
          style: TextStyle(
              color: AppTheme.textPrimary, fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        leading: widget.isFullScreen
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppTheme.textPrimary),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        actions: [
          if (_history.isNotEmpty)
            TextButton(
              onPressed: _clearHistory,
              child: const Text(
                'Hapus Semua',
                style: TextStyle(color: AppTheme.error),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadHistory,
        color: AppTheme.primary,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: CourseListShimmer(count: 4),
      );
    }

    if (_history.isEmpty) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: EmptyState(
              title: 'Belum Ada Riwayat',
              message: 'Tempat les yang Anda lihat akan muncul di sini.',
              icon: Icons.history_rounded,
            ),
          ),
        ],
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        itemCount: _history.length,
        itemBuilder: (_, i) {
          final item = _history[i];
          return AnimationConfiguration.staggeredList(
            position: i,
            duration: const Duration(milliseconds: 400),
            child: SlideAnimation(
              verticalOffset: 40,
              child: FadeInAnimation(
                child: _HistoryCard(
                  item: item,
                  onTap: () {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) =>
                            CourseDetailScreen(courseId: item['id']),
                        transitionsBuilder: (_, animation, __, child) =>
                            FadeTransition(
                          opacity: CurvedAnimation(
                              parent: animation, curve: Curves.easeIn),
                          child: child,
                        ),
                      ),
                    ).then((_) => _loadHistory());
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;

  const _HistoryCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final name = item['name'] as String? ?? '';
    final thumbnail = item['thumbnail'] as String? ?? '';
    final address = item['address'] as String? ?? '';
    final rating = (item['rating'] as num?)?.toDouble() ?? 0.0;
    final viewedAt = item['viewed_at'] as String?;

    String timeText = '';
    if (viewedAt != null) {
      final dt = DateTime.tryParse(viewedAt);
      if (dt != null) {
        final diff = DateTime.now().difference(dt);
        if (diff.inMinutes < 60) {
          timeText = '${diff.inMinutes} menit lalu';
        } else if (diff.inHours < 24) {
          timeText = '${diff.inHours} jam lalu';
        } else {
          timeText = '${diff.inDays} hari lalu';
        }
      }
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          boxShadow: AppTheme.softShadow,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppTheme.radiusXl),
                bottomLeft: Radius.circular(AppTheme.radiusXl),
              ),
              child: thumbnail.isNotEmpty
                  ? Image.network(
                      thumbnail,
                      width: 100,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (address.isNotEmpty)
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              size: 12, color: AppTheme.primary),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              address,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppTheme.starColor, size: 13),
                        const SizedBox(width: 2),
                        Text(
                          rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          timeText,
                          style: const TextStyle(
                              fontSize: 10, color: AppTheme.textHint),
                        ),
                        const SizedBox(width: 12),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 100,
      height: 90,
      color: AppTheme.primary.withValues(alpha: 0.1),
      child: const Icon(Icons.school_rounded,
          color: AppTheme.primary, size: 36),
    );
  }
}
