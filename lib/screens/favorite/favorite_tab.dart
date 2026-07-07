import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../providers/favorite_provider.dart';
import '../../widgets/course_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/empty_state.dart';
import '../../theme/app_theme.dart';
import '../detail/course_detail_screen.dart';

class FavoriteTab extends StatefulWidget {
  const FavoriteTab({super.key});

  @override
  State<FavoriteTab> createState() => _FavoriteTabState();
}

class _FavoriteTabState extends State<FavoriteTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoriteProvider>().fetchFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.textPrimary, size: 20),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          'Favorit Saya',
          style: TextStyle(
              color: AppTheme.textPrimary, fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppTheme.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        actions: [
          Consumer<FavoriteProvider>(
            builder: (context, fav, _) {
              if (fav.favorites.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      '${fav.favorites.length} tempat',
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<FavoriteProvider>(
        builder: (context, favoriteProvider, _) {
          return RefreshIndicator(
            onRefresh: favoriteProvider.fetchFavorites,
            color: AppTheme.primary,
            child: _buildBody(context, favoriteProvider),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, FavoriteProvider favoriteProvider) {
    if (favoriteProvider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: CourseListShimmer(count: 3),
      );
    }

    if (favoriteProvider.favorites.isEmpty) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: EmptyState(
              title: 'Belum Ada Favorit',
              message:
                  'Simpan tempat les yang Anda sukai\ndengan menekan ikon ❤️.',
              icon: Icons.favorite_border_rounded,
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
        itemCount: favoriteProvider.favorites.length,
        itemBuilder: (_, i) {
          final course = favoriteProvider.favorites[i];
          return AnimationConfiguration.staggeredList(
            position: i,
            duration: const Duration(milliseconds: 400),
            child: SlideAnimation(
              verticalOffset: 40,
              child: FadeInAnimation(
                child: CourseCard(
                  course: course,
                  isFavorite: true,
                  onFavoriteTap: () async {
                    await favoriteProvider.toggleFavorite(course);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Dihapus dari favorit'),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppTheme.textPrimary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          action: SnackBarAction(
                            label: 'Urungkan',
                            textColor: AppTheme.accent,
                            onPressed: () =>
                                favoriteProvider.toggleFavorite(course),
                          ),
                        ),
                      );
                    }
                  },
                  onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) =>
                          CourseDetailScreen(courseId: course.id),
                      transitionsBuilder: (_, animation, __, child) =>
                          FadeTransition(
                        opacity: CurvedAnimation(
                            parent: animation, curve: Curves.easeIn),
                        child: child,
                      ),
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  ).then((_) => favoriteProvider.fetchFavorites()),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
