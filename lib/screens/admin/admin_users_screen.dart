import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../providers/auth_provider.dart';
import '../../utils/image_helper.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _authService = AuthService();
  List<UserModel> _users = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await _authService.getAllUsers();
      if (mounted) {
        setState(() {
          _users = list;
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

  Future<void> _deleteUser(UserModel user) async {
    final currentUser = context.read<AuthProvider>().user;
    if (currentUser != null && currentUser.id == user.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda tidak dapat menghapus akun Anda sendiri.'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        title: const Text('Konfirmasi Hapus'),
        content: Text('Apakah Anda yakin ingin menghapus pengguna "${user.name}"? Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isLoading = true);
    try {
      await _authService.deleteUser(user.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengguna berhasil dihapus.'),
            backgroundColor: AppTheme.success,
          ),
        );
        _loadData();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  void _showDetail(UserModel user) {
    final initials = user.initials;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.divider,
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Detail Pengguna',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.primary, width: 2),
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: ClipOval(
                      child: user.avatar != null && user.avatar!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: ImageHelper.getFullImageUrl(user.avatar),
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              errorWidget: (_, __, ___) => _initialsWidget(initials),
                            )
                          : _initialsWidget(initials),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _detailRow(Icons.person_outline_rounded, 'Nama Lengkap', user.name),
                _divider(),
                _detailRow(Icons.email_outlined, 'Alamat Email', user.email),
                _divider(),
                _detailRow(Icons.phone_outlined, 'Nomor HP / WhatsApp', user.phone?.isNotEmpty == true ? user.phone! : 'Belum diatur'),
                _divider(),
                _detailRow(Icons.shield_outlined, 'Role Pengguna', user.role?.toUpperCase() ?? 'USER'),
                _divider(),
                _detailRow(Icons.calendar_today_outlined, 'Tanggal Bergabung', _formatDate(user.createdAtDate)),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _initialsWidget(String initials) {
    return Container(
      color: AppTheme.primary.withValues(alpha: 0.1),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 22),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _divider() => const Divider(color: AppTheme.divider, height: 16);

  String _formatDate(DateTime? date) {
    if (date == null) return '—';
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Kelola User'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.primary,
        child: _isLoading && _users.isEmpty
            ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
            : _error != null
                ? EmptyState(
                    title: 'Gagal Memuat Data',
                    message: _error!,
                    icon: Icons.wifi_off_rounded,
                    buttonText: 'Coba Lagi',
                    onButtonTap: _loadData,
                  )
                : _users.isEmpty
                    ? const EmptyState(
                        title: 'Tidak Ada User',
                        message: 'Belum ada pengguna yang mendaftar di sistem ini.',
                        icon: Icons.people_outline_rounded,
                      )
                    : AnimationLimiter(
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                          padding: const EdgeInsets.all(20),
                          itemCount: _users.length,
                          itemBuilder: (context, index) {
                            final user = _users[index];
                            final initials = user.initials;
                            
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 375),
                              child: SlideAnimation(
                                verticalOffset: 50.0,
                                child: FadeInAnimation(
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                                      boxShadow: AppTheme.softShadow,
                                      border: Border.all(color: AppTheme.divider, width: 1),
                                    ),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      leading: CircleAvatar(
                                        radius: 24,
                                        backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                                        child: user.avatar != null && user.avatar!.isNotEmpty
                                            ? ClipOval(
                                                child: CachedNetworkImage(
                                                  imageUrl: ImageHelper.getFullImageUrl(user.avatar),
                                                  width: 48,
                                                  height: 48,
                                                  fit: BoxFit.cover,
                                                  placeholder: (_, __) => const CircularProgressIndicator(strokeWidth: 2),
                                                  errorWidget: (_, __, ___) => Text(
                                                    initials,
                                                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                                                  ),
                                                ),
                                              )
                                            : Text(
                                                initials,
                                                style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                                              ),
                                      ),
                                      title: Text(
                                        user.name,
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                      ),
                                      subtitle: Text(
                                        user.email,
                                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.info_outline_rounded, color: AppTheme.primary),
                                            onPressed: () => _showDetail(user),
                                            tooltip: 'Detail',
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.error),
                                            onPressed: () => _deleteUser(user),
                                            tooltip: 'Hapus',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
      ),
    );
  }
}
