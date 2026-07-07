import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../theme/app_theme.dart';
import '../../services/security_service.dart';
import '../../services/review_service.dart';
import '../../utils/image_helper.dart';
import '../auth/login_screen.dart';
import '../history/history_tab.dart';
import '../favorite/favorite_tab.dart';
import '../about_screen.dart';
import '../privacy_policy_screen.dart';
import '../help_screen.dart';
import 'edit_profile_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  int _userReviewsCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refresh();
    });
  }

  Future<void> _refresh() async {
    final auth = context.read<AuthProvider>();
    final favorite = context.read<FavoriteProvider>();
    await auth.checkAuth();
    await favorite.fetchFavorites();
    await _loadUserReviewsCount();
  }

  Future<void> _loadUserReviewsCount() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    try {
      final reviews = await ReviewService().getAllReviews();
      final myReviews = reviews.where((r) => r.user?.id == user.id).toList();
      if (mounted) {
        setState(() {
          _userReviewsCount = myReviews.length;
        });
      }
    } catch (_) {
      // Gracefully handle errors loading stats
    }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Consumer2<AuthProvider, FavoriteProvider>(
        builder: (context, authProvider, favoriteProvider, _) {
          if (authProvider.isLoading && authProvider.user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = authProvider.user;
          if (user == null) {
            return const Center(child: Text('Sesi berakhir. Silakan login kembali.'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            color: AppTheme.primary,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                // ── Gradient Header ────────────────────────────────
                SliverAppBar(
                  expandedHeight: 320,
                  pinned: true,
                  backgroundColor: const Color(0xFF2563EB),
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
                            right: -60,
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
                            bottom: -50,
                            left: -20,
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.05),
                              ),
                            ),
                          ),
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 80, left: 24, right: 24),
                              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              EditProfileScreen(user: user)),
                                    ).then((_) => _refresh()),
                                    child: Stack(
                                      children: [
                                        Container(
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.white, width: 2.5),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.15),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: ClipOval(
                                            child: _buildAvatar(user.avatar, user.initials),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.1),
                                                  blurRadius: 4,
                                                ),
                                              ],
                                            ),
                                            child: const Icon(Icons.edit_rounded,
                                                color: AppTheme.primary, size: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    user.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    user.email,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 12,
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
                  title: const Text('Profil Saya'),
                ),

                // ── Stats row ───────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Row(
                      children: [
                        _statCard(Icons.favorite_rounded, Colors.redAccent, favoriteProvider.favorites.length.toString(), 'Favorit'),
                        const SizedBox(width: 12),
                        _statCard(Icons.star_rounded, AppTheme.starColor, _userReviewsCount.toString(), 'Ulasan'),
                        const SizedBox(width: 12),
                        _statCard(Icons.calendar_today_rounded, Colors.blueAccent, _formatDate(user.createdAtDate), 'Bergabung'),
                      ],
                    ),
                  ),
                ),

                // ── Info section ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel('Informasi Akun'),
                        const SizedBox(height: 12),
                        _buildInfoCard(user.name, user.email, user.phone),
                        const SizedBox(height: 20),
                        _sectionLabel('Pengaturan'),
                        const SizedBox(height: 12),
                        _menuCard([
                          _menuTile(
                            icon: Icons.edit_outlined,
                            label: 'Edit Profil',
                            subtitle: 'Ubah nama, nomor HP, foto profil',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      EditProfileScreen(user: user)),
                            ).then((_) => _refresh()),
                          ),
                          _divider(),
                          _menuTile(
                            icon: Icons.favorite_border_rounded,
                            label: 'Favorit Saya',
                            subtitle: 'Daftar tempat les favorit Anda',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const FavoriteTab()),
                            ).then((_) => _refresh()),
                          ),
                          _divider(),
                          _menuTile(
                            icon: Icons.history_rounded,
                            label: 'Riwayat Dilihat',
                            subtitle: 'Tempat les yang pernah Anda lihat',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const HistoryTab(
                                        isFullScreen: true,
                                      )),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 16),
                        _sectionLabel('Informasi'),
                        const SizedBox(height: 12),
                        _menuCard([
                          _menuTile(
                            icon: Icons.help_outline_rounded,
                            label: 'Bantuan',
                            subtitle: 'FAQ dan panduan penggunaan',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const HelpScreen()),
                            ),
                          ),
                          _divider(),
                          _menuTile(
                            icon: Icons.info_outline_rounded,
                            label: 'Tentang EduFinder',
                            subtitle: 'Versi 1.0.0 — Sistem Rekomendasi Les',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const AboutScreen()),
                            ),
                          ),
                          _divider(),
                          _menuTile(
                            icon: Icons.privacy_tip_outlined,
                            label: 'Kebijakan Privasi',
                            subtitle: 'Data Anda aman bersama kami',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const PrivacyPolicyScreen()),
                            ),
                          ),
                          _divider(),
                          _menuTile(
                            icon: Icons.chat_rounded,
                            label: 'Hubungi Admin',
                            subtitle: 'Kirim pesan via WhatsApp',
                            iconColor: const Color(0xFF25D366),
                            onTap: _contactAdmin,
                          ),
                        ]),
                        const SizedBox(height: 16),

                        // Logout button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _logout,
                            icon: const Icon(Icons.logout_rounded, size: 20),
                            label: const Text('Keluar dari Akun'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.error,
                              side: const BorderSide(
                                  color: AppTheme.error, width: 1.5),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: AppTheme.buttonRadius),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Center(
                          child: Text(
                            'EduFinder v1.0.0 — Pulau Bengkalis',
                            style: TextStyle(
                                fontSize: 11, color: AppTheme.textHint),
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar(String? avatar, String initials) {
    if (avatar != null && avatar.isNotEmpty) {
      final url = ImageHelper.getFullImageUrl(avatar);
      if (url.isNotEmpty) {
        return CachedNetworkImage(
          imageUrl: url,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          placeholder: (_, __) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          errorWidget: (_, __, ___) => _initialsWidget(initials),
        );
      }
    }
    return _initialsWidget(initials);
  }

  Widget _initialsWidget(String initials) {
    return Container(
      width: 100,
      height: 100,
      color: AppTheme.primary.withValues(alpha: 0.15),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '—';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  Widget _statCard(IconData icon, Color iconColor, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          boxShadow: AppTheme.softShadow,
          border: Border.all(color: AppTheme.divider, width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: iconColor),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppTheme.textSecondary,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildInfoCard(String name, String email, String? phone) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: AppTheme.softShadow,
        border: Border.all(color: AppTheme.divider, width: 1),
      ),
      child: Column(
        children: [
          _infoRow(Icons.person_outline_rounded, 'Nama', name),
          _divider(),
          _infoRow(Icons.email_outlined, 'Email', email),
          _divider(),
          _infoRow(
            Icons.phone_outlined,
            'Nomor HP',
            (phone?.isNotEmpty == true) ? phone! : 'Belum diatur',
            valueColor:
                (phone?.isNotEmpty == true) ? null : AppTheme.textHint,
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppTheme.textHint)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: valueColor ?? AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuCard(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: AppTheme.softShadow,
        border: Border.all(color: AppTheme.divider, width: 1),
      ),
      child: Column(children: items),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
    Color? iconColor,
  }) {
    final c = color ?? AppTheme.primary;
    final ic = iconColor ?? c;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: ic.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Icon(icon, color: ic, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppTheme.textHint),
          ],
        ),
      ),
    );
  }

  Widget _divider() =>
      const Divider(indent: 70, endIndent: 16, height: 1);
}
