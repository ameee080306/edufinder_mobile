import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/image_helper.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../profile/edit_profile_screen.dart';
import '../auth/login_screen.dart';

class AdminProfileScreen extends StatefulWidget {
  final UserModel user;
  const AdminProfileScreen({super.key, required this.user});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  final _authService = AuthService();
  bool _isLoading = false;
  late UserModel _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
  }

  Future<void> _refreshProfile() async {
    setState(() => _isLoading = true);
    final authProvider = context.read<AuthProvider>();
    try {
      await authProvider.checkAuth();
      final updated = authProvider.user;
      if (updated != null && mounted) {
        setState(() {
          _currentUser = updated;
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  void _showChangePasswordDialog() {
    final passwordCtrl = TextEditingController();
    final confirmPasswordCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
          title: const Text('Ganti Password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password Baru',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Password tidak boleh kosong';
                    }
                    if (value.trim().length < 8) {
                      return 'Password minimal 8 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: confirmPasswordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Konfirmasi Password',
                    prefixIcon: Icon(Icons.lock_rounded),
                  ),
                  validator: (value) {
                    if (value != passwordCtrl.text) {
                      return 'Konfirmasi password tidak cocok';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                if (formKey.currentState?.validate() != true) return;
                
                final newPass = passwordCtrl.text.trim();
                final scaffoldMessenger = ScaffoldMessenger.of(context);
                Navigator.pop(context);
                
                setState(() => _isLoading = true);
                try {
                  await _authService.changePassword(newPass);
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Password berhasil diperbarui.'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                } catch (e) {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                      backgroundColor: AppTheme.error,
                    ),
                  );
                } finally {
                  if (mounted) setState(() => _isLoading = false);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  void _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun administrator?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isLoading = true);
    try {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildAvatar() {
    final avatar = _currentUser.avatar;
    final initials = _currentUser.initials;

    if (avatar != null && avatar.isNotEmpty) {
      final url = ImageHelper.getFullImageUrl(avatar);
      if (url.isNotEmpty) {
        return CircleAvatar(
          radius: 50,
          backgroundColor: Colors.white24,
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: url,
              width: 94,
              height: 94,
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
      radius: 50,
      backgroundColor: Colors.white24,
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 32,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        title: const Text('Profil Admin'),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
                    ),
                    child: Column(
                      children: [
                        _buildAvatar(),
                        const SizedBox(height: 16),
                        Text(
                          _currentUser.name,
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _currentUser.email,
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: const Text(
                            'Administrator',
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Profile Details
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informasi Akun',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                            border: Border.all(color: AppTheme.divider),
                            boxShadow: AppTheme.softShadow,
                          ),
                          child: Column(
                            children: [
                              _infoRow(Icons.person_outline_rounded, 'Nama Lengkap', _currentUser.name),
                              const Divider(color: AppTheme.divider, height: 24),
                              _infoRow(Icons.email_outlined, 'Alamat Email', _currentUser.email),
                              const Divider(color: AppTheme.divider, height: 24),
                              _infoRow(Icons.phone_outlined, 'Nomor HP', _currentUser.phone?.isNotEmpty == true ? _currentUser.phone! : 'Belum diatur'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),
                        const Text(
                          'Pengaturan Keamanan',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                            border: Border.all(color: AppTheme.divider),
                            boxShadow: AppTheme.softShadow,
                          ),
                          child: Column(
                            children: [
                              _menuTile(
                                icon: Icons.edit_outlined,
                                label: 'Edit Profil',
                                color: AppTheme.primary,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => EditProfileScreen(user: _currentUser)),
                                ).then((_) => _refreshProfile()),
                              ),
                              const Divider(color: AppTheme.divider, height: 1),
                              _menuTile(
                                icon: Icons.vpn_key_outlined,
                                label: 'Ganti Password',
                                color: Colors.orange,
                                onTap: _showChangePasswordDialog,
                              ),
                              const Divider(color: AppTheme.divider, height: 1),
                              _menuTile(
                                icon: Icons.logout_rounded,
                                label: 'Logout',
                                color: AppTheme.error,
                                onTap: _logout,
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
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 22),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.textSecondary),
      onTap: onTap,
    );
  }
}
