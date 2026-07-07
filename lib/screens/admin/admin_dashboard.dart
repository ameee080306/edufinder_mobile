import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../services/auth_service.dart';
import '../../services/course_service.dart';
import '../../services/category_service.dart';
import '../../services/review_service.dart';
import '../../services/security_service.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';
import 'admin_courses_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_gallery_screen.dart';
import 'admin_reviews_screen.dart';
import 'admin_users_screen.dart';
import 'admin_profile_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../utils/image_helper.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _authService = AuthService();
  final _courseService = CourseService();
  final _categoryService = CategoryService();
  final _reviewService = ReviewService();

  UserModel? _user;
  bool _isLoading = true;
  bool _isApiConnected = true;
  
  int _totalCourses = 0;
  int _totalCategories = 0;
  int _totalReviews = 0;
  int _totalUsers = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    // Fast load from cache
    final cached = await _authService.getCachedUser();
    if (mounted && cached != null) setState(() => _user = cached);

    try {
      final results = await Future.wait([
        _authService.getMe(),
        _courseService.getCourses(),
        _categoryService.getCategories(),
        _reviewService.getAllReviews(),
        _authService.getAllUsers(),
      ]);
      
      final freshUser = results[0] as UserModel?;
      final courses = results[1] as List;
      final categories = results[2] as List;
      final reviews = results[3] as List;
      final users = results[4] as List<UserModel>;
      
      if (mounted) {
        setState(() {
          if (freshUser != null) _user = freshUser;
          _totalCourses = courses.length;
          _totalCategories = categories.length;
          _totalReviews = reviews.length;
          _totalUsers = users.length;
          _isApiConnected = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isApiConnected = false;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari halaman Admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    
    if (ok != true || !mounted) return;
    
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _goEdit() {
    if (_user == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdminProfileScreen(user: _user!)),
    ).then((_) => _loadData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.primary,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── Gradient Header ────────────────────────────────

            SliverAppBar(
              expandedHeight: 280,
              pinned: true,
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              title: const Text(
                'Dashboard Admin',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 0.5),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: _logout,
                  tooltip: 'Logout',
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: Container(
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
                      Positioned(
                        top: -60,
                        right: -30,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.05),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -40,
                        left: -40,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.03),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 24, left: 20, right: 20),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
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
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _goEdit,
                                child: Stack(
                                  children: [
                                    Container(
                                      width: 68,
                                      height: 68,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2.5),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.1),
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                      child: ClipOval(child: _avatarWidget(_user, 34)),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF2B6CB0), size: 10),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Selamat Datang,',
                                      style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _user?.name ?? 'Administrator',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: const Text(
                                        'SYSTEM ADMIN',
                                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                      ),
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
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Statistics Grid ─────────────────────────────
                    _sectionTitle('Statistik Sistem'),
                    const SizedBox(height: 12),
                    _isLoading && _totalCourses == 0
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: CircularProgressIndicator(color: AppTheme.primary),
                            ),
                          )
                        : AnimationLimiter(
                            child: GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              childAspectRatio: 1.3,
                              children: [
                                _buildStatCard(0, 'Tempat Les', _totalCourses.toString(), Icons.school_rounded, const Color(0xFF2563EB)),
                                _buildStatCard(1, 'Kategori', _totalCategories.toString(), Icons.category_rounded, const Color(0xFFF59E0B)),
                                _buildStatCard(2, 'Pengguna', _totalUsers.toString(), Icons.people_rounded, const Color(0xFF8B5CF6)),
                                _buildStatCard(3, 'Ulasan', _totalReviews.toString(), Icons.star_rounded, const Color(0xFF10B981)),
                              ],
                            ),
                          ),
                    
                    const SizedBox(height: 28),

                    // ── Manajemen Konten Section ─────────────────────
                    _sectionTitle('Manajemen Konten'),
                    const SizedBox(height: 12),
                    AnimationLimiter(
                      child: Column(
                        children: [
                          _buildMenuCard(
                            index: 0,
                            title: 'Kelola Tempat Les',
                            subtitle: 'Atur info les, detail, fasilitas, & foto.',
                            icon: Icons.school_rounded,
                            color: const Color(0xFF2563EB),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminCoursesScreen())).then((_) => _loadData()),
                          ),
                          _buildMenuCard(
                            index: 1,
                            title: 'Kelola Kategori',
                            subtitle: 'Atur kategori pengelompokan tempat les.',
                            icon: Icons.category_rounded,
                            color: const Color(0xFFF59E0B),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminCategoriesScreen())).then((_) => _loadData()),
                          ),
                          _buildMenuCard(
                            index: 2,
                            title: 'Kelola Galeri Foto',
                            subtitle: 'Upload koleksi foto fasilitas dan kegiatan.',
                            icon: Icons.photo_library_rounded,
                            color: const Color(0xFFEC4899),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminGalleryScreen())).then((_) => _loadData()),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Pengguna & Moderasi Section ──────────────────
                    _sectionTitle('Pengguna & Moderasi'),
                    const SizedBox(height: 12),
                    AnimationLimiter(
                      child: Column(
                        children: [
                          _buildMenuCard(
                            index: 3,
                            title: 'Kelola User',
                            subtitle: 'Moderasi akun pengguna & daftar member.',
                            icon: Icons.people_rounded,
                            color: const Color(0xFF8B5CF6),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminUsersScreen())).then((_) => _loadData()),
                          ),
                          _buildMenuCard(
                            index: 4,
                            title: 'Kelola Ulasan',
                            subtitle: 'Moderasi review & bintang dari pengguna.',
                            icon: Icons.reviews_rounded,
                            color: const Color(0xFF10B981),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminReviewsScreen())).then((_) => _loadData()),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Sistem & Akun Section ───────────────────────
                    _sectionTitle('Sistem & Pengaturan'),
                    const SizedBox(height: 12),
                    AnimationLimiter(
                      child: Column(
                        children: [
                          _buildMenuCard(
                            index: 5,
                            title: 'Profil Admin',
                            subtitle: 'Ubah data profil, ganti password, & avatar.',
                            icon: Icons.admin_panel_settings_rounded,
                            color: const Color(0xFF6366F1),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminProfileScreen(user: _user!))).then((_) => _loadData()),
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
      ),
    );
  }


  Widget _avatarWidget(UserModel? user, double radius) {
    if (user == null) return _initCircle('A', radius);
    
    final path = user.avatar;
    if (path != null && path.isNotEmpty) {
      final url = ImageHelper.getFullImageUrl(path);
      if (url.isNotEmpty) {
        return CachedNetworkImage(
          imageUrl: url,
          width: radius * 2, height: radius * 2,
          fit: BoxFit.cover,
          placeholder: (_, __) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          errorWidget: (_, __, ___) => _initCircle(user.initials, radius),
        );
      }
    }
    return _initCircle(user.initials, radius);
  }

  Widget _initCircle(String initials, double radius) {
    return Container(
      width: radius * 2, height: radius * 2,
      color: Colors.white.withValues(alpha: 0.2),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: AppTheme.textPrimary,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildStatCard(int index, String title, String value, IconData icon, Color color) {
    return AnimationConfiguration.staggeredGrid(
      position: index,
      duration: const Duration(milliseconds: 375),
      columnCount: 2,
      child: ScaleAnimation(
        child: FadeInAnimation(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              boxShadow: AppTheme.softShadow,
              border: Border.all(color: AppTheme.divider, width: 1),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -12, right: -12,
                  child: Icon(
                    icon,
                    size: 72,
                    color: color.withValues(alpha: 0.05),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: color, size: 18),
                      ),
                      const Spacer(),
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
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
    );
  }

  Widget _buildMenuCard({
    required int index,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AnimationConfiguration.staggeredList(
      position: index,
      duration: const Duration(milliseconds: 400),
      child: SlideAnimation(
        verticalOffset: 30.0,
        child: FadeInAnimation(
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              boxShadow: AppTheme.softShadow,
              border: Border.all(color: AppTheme.divider, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 5,
                          color: color,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(icon, color: color, size: 22),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitle,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: AppTheme.textHint,
                                  size: 14,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
