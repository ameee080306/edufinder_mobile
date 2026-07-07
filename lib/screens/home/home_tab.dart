import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../models/course_model.dart';
import '../../models/user_model.dart';
import '../../widgets/course_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/empty_state.dart';
import '../../theme/app_theme.dart';
import '../detail/course_detail_screen.dart';
import '../auth/login_screen.dart';
import '../profile/edit_profile_screen.dart';
import '../search/search_screen.dart';
import '../favorite/favorite_tab.dart';
import '../about_screen.dart';
import '../help_screen.dart';
import '../privacy_policy_screen.dart';
import '../../utils/image_helper.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _searchCtrl = TextEditingController();
  int _carouselIndex = 0;
  String _selectedLocation = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAll();
    });
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final provider = context.read<CourseProvider>();
    final q = _searchCtrl.text.trim();
    if (q == provider.searchQuery) return;
    
    // Debounce: trigger after short pause
    Future.delayed(const Duration(milliseconds: 400), () {
      if (q == _searchCtrl.text.trim() && mounted) {
        provider.searchCourses(query: q);
      }
    });
  }

  Future<void> _loadAll() async {
    final courseProvider = context.read<CourseProvider>();
    final favoriteProvider = context.read<FavoriteProvider>();
    
    await Future.wait([
      courseProvider.fetchHomeData(),
      favoriteProvider.fetchFavorites(),
    ]);
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat Pagi';
    if (h < 15) return 'Selamat Siang';
    if (h < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  Future<void> _contactAdmin() async {
    final authProvider = context.read<AuthProvider>();
    final phone = AppConstants.formatWhatsApp(authProvider.adminPhone);
    const msg = 'Halo Admin EduFinder, saya membutuhkan bantuan.';
    final url = Uri.parse(
        'https://wa.me/$phone?text=${Uri.encodeComponent(msg)}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _showPopupMenu(BuildContext context) async {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay = Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    final offset = button.localToGlobal(Offset.zero, ancestor: overlay);
    
    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(offset.dx, offset.dy + button.size.height, offset.dx, 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
      elevation: 8,
      items: [
        _popupItem('edit_profile', Icons.edit_outlined, 'Edit Profil'),
        _popupItem('favorites', Icons.favorite_border_rounded, 'Favorit Saya'),
        _popupItem('about', Icons.info_outline_rounded, 'Tentang EduFinder'),
        _popupItem('help', Icons.help_outline_rounded, 'Bantuan'),
        _popupItem('contact_admin', Icons.chat_rounded, 'Hubungi Admin', color: const Color(0xFF25D366)),
        _popupItem('privacy', Icons.privacy_tip_outlined, 'Kebijakan Privasi'),
        const PopupMenuDivider(),
        _popupItem('logout', Icons.logout_rounded, 'Logout', color: AppTheme.error),
      ],
    );
    
    if (!context.mounted) return;
    
    switch (selected) {
      case 'edit_profile':
        final user = context.read<AuthProvider>().user;
        if (user != null && context.mounted) {
          final provider = context.read<CourseProvider>();
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => EditProfileScreen(user: user))).then((_) {
                provider.fetchHomeData();
              });
        }
        break;
      case 'favorites':
        if (context.mounted) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const FavoriteTab()));
        }
        break;
      case 'about':
        if (context.mounted) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AboutScreen()));
        }
        break;
      case 'help':
        if (context.mounted) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const HelpScreen()));
        }
        break;
      case 'contact_admin':
        _contactAdmin();
        break;
      case 'privacy':
        if (context.mounted) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()));
        }
        break;
      case 'logout':
        _doLogout();
        break;
    }
  }

  PopupMenuItem<String> _popupItem(String value, IconData icon, String label, {Color? color}) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? AppTheme.textPrimary),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color ?? AppTheme.textPrimary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Future<void> _doLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
              style: TextButton.styleFrom(foregroundColor: AppTheme.error),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Logout')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    
    await context.read<AuthProvider>().logout();
    
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 500),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: Consumer2<CourseProvider, FavoriteProvider>(
          builder: (context, courseProvider, favoriteProvider, child) {
            final filteredNewestCourses = courseProvider.newestCourses.where((course) {
              if (_selectedLocation == 'Semua') return true;
              if (_selectedLocation == 'Kec. Bengkalis') {
                return course.address?.toLowerCase().contains('bengkalis') == true &&
                    course.address?.toLowerCase().contains('bantan') != true;
              }
              if (_selectedLocation == 'Kec. Bantan') {
                return course.address?.toLowerCase().contains('bantan') == true;
              }
              return true;
            }).toList();

            final filteredSearchResults = courseProvider.searchResults.where((course) {
              if (_selectedLocation == 'Semua') return true;
              if (_selectedLocation == 'Kec. Bengkalis') {
                return course.address?.toLowerCase().contains('bengkalis') == true &&
                    course.address?.toLowerCase().contains('bantan') != true;
              }
              if (_selectedLocation == 'Kec. Bantan') {
                return course.address?.toLowerCase().contains('bantan') == true;
              }
              return true;
            }).toList();

            return RefreshIndicator(
              onRefresh: _loadAll,
              color: AppTheme.primary,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                slivers: [
                  // ── Premium SliverAppBar ──────────────────────
                  SliverAppBar(
                    expandedHeight: 340,
                    floating: false,
                    pinned: true,
                    elevation: 0,
                    backgroundColor: AppTheme.primary,
                    systemOverlayStyle: SystemUiOverlayStyle.light,
                    actions: [
                      Builder(
                        builder: (ctx) => IconButton(
                          icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
                          onPressed: () => _showPopupMenu(ctx),
                        ),
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      collapseMode: CollapseMode.parallax,
                      background: _buildHeader(),
                    ),
                    bottom: PreferredSize(
                      preferredSize: const Size.fromHeight(0),
                      child: Container(
                        height: 0,
                        decoration: const BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                        ),
                      ),
                    ),
                  ),

                  // If search is empty, show full home. Otherwise just show search results.
                  if (courseProvider.searchQuery.isEmpty && courseProvider.selectedCategoryId == null) ...[
                    // ── Carousel ───────────────────────────────
                    if (courseProvider.topRatedCourses.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20),
                                child: Text(
                                  'Top Rating',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              CarouselSlider.builder(
                                itemCount: courseProvider.topRatedCourses.length,
                                options: CarouselOptions(
                                  height: 200,
                                  viewportFraction: 0.85,
                                  enlargeCenterPage: true,
                                  autoPlay: true,
                                  onPageChanged: (index, reason) {
                                    setState(() => _carouselIndex = index);
                                  },
                                ),
                                itemBuilder: (context, index, realIndex) {
                                  final course = courseProvider.topRatedCourses[index];
                                  return _buildCarouselCard(course, favoriteProvider);
                                },
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: courseProvider.topRatedCourses.asMap().entries.map((entry) {
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: _carouselIndex == entry.key ? 18.0 : 6.0,
                                    height: 6.0,
                                    margin: const EdgeInsets.symmetric(horizontal: 3.0),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3),
                                      color: _carouselIndex == entry.key
                                          ? AppTheme.primary
                                          : AppTheme.primary.withAlpha((0.2 * 255).round()),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    
                    // ── Section header ───────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Rekomendasi Terbaru',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            if (filteredNewestCourses.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Text(
                                  '${filteredNewestCourses.length} tempat',
                                  style: const TextStyle(
                                    color: AppTheme.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // ── Course list (Newest) ──────────────────────────────
                    if (courseProvider.isLoading)
                      const SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverToBoxAdapter(child: CourseListShimmer(count: 3)),
                      )
                    else if (courseProvider.error != null)
                      SliverFillRemaining(
                        child: EmptyState(
                          title: 'Gagal Memuat Data',
                          message: courseProvider.error!,
                          icon: Icons.wifi_off_rounded,
                          buttonText: 'Coba Lagi',
                          onButtonTap: _loadAll,
                        ),
                      )
                    else if (courseProvider.newestCourses.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                          child: EmptyState(
                            title: 'Belum Ada Tempat Les',
                            message: 'Belum ada data tempat les karena Admin belum menambahkan tempat les ke database.',
                            icon: Icons.school_outlined,
                          ),
                        ),
                      )
                    else if (filteredNewestCourses.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                          child: EmptyState(
                            title: 'Tidak Ada Tempat Les',
                            message: 'Belum ada data tempat les untuk wilayah yang Anda pilih.',
                            icon: Icons.map_outlined,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final course = filteredNewestCourses[index];
                              return AnimationConfiguration.staggeredList(
                                position: index,
                                duration: const Duration(milliseconds: 450),
                                child: SlideAnimation(
                                  verticalOffset: 50,
                                  child: FadeInAnimation(
                                    child: CourseCard(
                                      course: course,
                                      isFavorite: favoriteProvider.isFavorite(course.id),
                                      onFavoriteTap: () => favoriteProvider.toggleFavorite(course),
                                      onTap: () => _openDetail(course),
                                    ),
                                  ),
                                ),
                              );
                            },
                            childCount: filteredNewestCourses.length,
                          ),
                        ),
                      ),
                  ] else ...[
                    // SEARCH RESULTS MODE
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Hasil Pencarian',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            if (filteredSearchResults.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Text(
                                  '${filteredSearchResults.length} hasil',
                                  style: const TextStyle(
                                    color: AppTheme.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    
                    if (courseProvider.isLoading)
                      const SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverToBoxAdapter(child: CourseListShimmer(count: 3)),
                      )
                    else if (courseProvider.searchResults.isEmpty)
                      SliverFillRemaining(
                        child: EmptyState(
                          title: 'Tidak Ditemukan',
                          message: 'Tidak ada hasil untuk pencarian ini.',
                          icon: Icons.search_off_rounded,
                          buttonText: 'Hapus Pencarian',
                          onButtonTap: () {
                            _searchCtrl.clear();
                            courseProvider.clearSearch();
                          },
                        ),
                      )
                    else if (filteredSearchResults.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                          child: EmptyState(
                            title: 'Tidak Ada Hasil',
                            message: 'Tidak ada hasil pencarian di wilayah yang Anda pilih.',
                            icon: Icons.map_outlined,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final course = filteredSearchResults[index];
                              return AnimationConfiguration.staggeredList(
                                position: index,
                                duration: const Duration(milliseconds: 450),
                                child: SlideAnimation(
                                  verticalOffset: 50,
                                  child: FadeInAnimation(
                                    child: CourseCard(
                                      course: course,
                                      isFavorite: favoriteProvider.isFavorite(course.id),
                                      onFavoriteTap: () => favoriteProvider.toggleFavorite(course),
                                      onTap: () => _openDetail(course),
                                    ),
                                  ),
                                ),
                              );
                            },
                            childCount: filteredSearchResults.length,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            );
          }
        ),
      ),
    );
  }

  Widget _buildCarouselCard(CourseModel course, FavoriteProvider favoriteProvider) {
    return GestureDetector(
      onTap: () => _openDetail(course),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          color: Colors.white,
          boxShadow: AppTheme.softShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: ImageHelper.getFullImageUrl(course.thumbnail),
                fit: BoxFit.cover,
                placeholder: (_, __) => const ShimmerBox(width: double.infinity, height: 200),
                errorWidget: (context, url, error) => Container(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.broken_image_rounded, color: AppTheme.textHint),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                    stops: [0.5, 1.0],
                  ),
                ),
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: AppTheme.starColor, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          course.averageRating.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      course.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 15,
                right: 15,
                child: GestureDetector(
                  onTap: () => favoriteProvider.toggleFavorite(course),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: Icon(
                      favoriteProvider.isFavorite(course.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: favoriteProvider.isFavorite(course.id) ? AppTheme.error : AppTheme.textSecondary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openDetail(CourseModel course) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => CourseDetailScreen(courseId: course.id),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    ).then((_) => _loadAll());
  }

  Widget _buildHeader() {
    return Consumer2<AuthProvider, CourseProvider>(
      builder: (context, auth, courseProvider, _) {
        final user = auth.user;
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF2563EB),
                Color(0xFF3B82F6),
                Color(0xFF60A5FA),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Decorative circular shapes (Modern UI blob art)
              Positioned(
                right: -60,
                top: -60,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                left: -40,
                bottom: 20,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
              // Content Area
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // User greeting and notifications/actions row
                      Row(
                        children: [
                          _buildUserAvatar(user),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _greeting,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user?.name ?? 'Pengguna',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          
                          // Location Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.location_on_rounded, color: Colors.white, size: 12),
                                SizedBox(width: 4),
                                Text(
                                  'Bengkalis, Riau',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Professional Hero Text
                      const Text(
                        'Temukan Bimbingan Belajar Terbaik',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                          letterSpacing: -0.3,
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Floating Glassmorphic Search & Filter Card
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildSearchBar(courseProvider),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  flex: 11,
                                  child: _buildCategoryDropdown(courseProvider),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 9,
                                  child: _buildLocationDropdown(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildUserAvatar(UserModel? user) {
    final avatar = user?.avatar;
    final initials = user?.initials ?? '?';

    if (avatar != null && avatar.isNotEmpty) {
      final url = ImageHelper.getFullImageUrl(avatar);
      if (url.isNotEmpty) {
        return CircleAvatar(
          radius: 24,
          backgroundColor: Colors.white24,
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: url,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              placeholder: (_, __) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              errorWidget: (_, _, _) => _initialsCircle(initials),
            ),
          ),
        );
      }
    }
    return _initialsCircle(initials);
  }

  Widget _initialsCircle(String initials) {
    return CircleAvatar(
      radius: 24,
      backgroundColor: Colors.white24,
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildSearchBar(CourseProvider provider) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: 'Cari tempat bimbingan belajar...',
          hintStyle: const TextStyle(color: AppTheme.textHint, fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary, size: 20),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppTheme.textSecondary, size: 16),
                  onPressed: () {
                    _searchCtrl.clear();
                    provider.clearSearch();
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
          filled: false,
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(CourseProvider provider) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: provider.selectedCategoryId,
          hint: const Row(
            children: [
              Icon(Icons.category_outlined, size: 16, color: AppTheme.primary),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Semua Kategori',
                  style: TextStyle(fontSize: 12, color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          icon: const Icon(Icons.arrow_drop_down_rounded, color: AppTheme.textSecondary),
          isExpanded: true,
          items: [
            const DropdownMenuItem<int>(
              value: null,
              child: Row(
                children: [
                  Icon(Icons.category_outlined, size: 16, color: AppTheme.primary),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Semua Kategori',
                      style: TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            ...provider.categories.map((cat) {
              return DropdownMenuItem<int>(
                value: cat.id,
                child: Row(
                  children: [
                    const Icon(Icons.school_outlined, size: 16, color: AppTheme.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        cat.name,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          onChanged: (val) {
            provider.searchCourses(categoryId: val ?? -1);
          },
        ),
      ),
    );
  }

  Widget _buildLocationDropdown() {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedLocation,
          icon: const Icon(Icons.arrow_drop_down_rounded, color: AppTheme.textSecondary),
          isExpanded: true,
          items: const [
            DropdownMenuItem<String>(
              value: 'Semua',
              child: Row(
                children: [
                  Icon(Icons.map_outlined, size: 16, color: AppTheme.accent),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Semua',
                      style: TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            DropdownMenuItem<String>(
              value: 'Kec. Bengkalis',
              child: Row(
                children: [
                  Icon(Icons.location_city_rounded, size: 16, color: AppTheme.accent),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Bengkalis',
                      style: TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            DropdownMenuItem<String>(
              value: 'Kec. Bantan',
              child: Row(
                children: [
                  Icon(Icons.explore_rounded, size: 16, color: AppTheme.accent),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Bantan',
                      style: TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _selectedLocation = val;
              });
            }
          },
        ),
      ),
    );
  }
}
