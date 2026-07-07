import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Kebijakan Privasi'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Row(
                children: [
                  const Icon(Icons.privacy_tip_rounded,
                      color: AppTheme.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kebijakan Privasi EduFinder',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Terakhir diperbarui: 1 Juli 2024',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildSection(
              '1. Informasi yang Kami Kumpulkan',
              'Kami mengumpulkan informasi yang Anda berikan secara langsung kepada kami, '
                  'seperti saat membuat akun (nama, alamat email, nomor telepon), '
                  'dan foto profil yang Anda unggah.',
            ),
            _buildSection(
              '2. Bagaimana Kami Menggunakan Informasi Anda',
              '• Menyediakan, memelihara, dan meningkatkan layanan kami\n'
                  '• Memproses transaksi dan mengirimkan notifikasi terkait\n'
                  '• Merespons komentar, pertanyaan, dan permintaan Anda\n'
                  '• Menganalisis penggunaan aplikasi untuk perbaikan layanan',
            ),
            _buildSection(
              '3. Berbagi Informasi',
              'Kami tidak menjual, memperdagangkan, atau mentransfer informasi pribadi Anda '
                  'kepada pihak ketiga tanpa persetujuan Anda, kecuali diwajibkan oleh hukum.',
            ),
            _buildSection(
              '4. Keamanan Data',
              'Kami menggunakan langkah-langkah keamanan yang sesuai untuk melindungi '
                  'informasi Anda dari akses tidak sah, perubahan, pengungkapan, atau perusakan. '
                  'Token autentikasi disimpan secara aman menggunakan Flutter Secure Storage.',
            ),
            _buildSection(
              '5. Foto Profil',
              'Foto profil yang Anda unggah disimpan di server kami dan digunakan hanya '
                  'untuk identifikasi akun Anda di dalam aplikasi. Anda dapat mengubah atau '
                  'menghapusnya kapan saja melalui halaman Edit Profil.',
            ),
            _buildSection(
              '6. Data Favorit dan Riwayat',
              'Data favorit tempat les disimpan di server kami dan terhubung dengan akun Anda. '
                  'Riwayat dilihat disimpan secara lokal di perangkat Anda dan tidak dikirim ke server.',
            ),
            _buildSection(
              '7. Perubahan Kebijakan',
              'Kami dapat memperbarui kebijakan privasi ini dari waktu ke waktu. '
                  'Kami akan memberi tahu Anda tentang perubahan apa pun dengan memposting '
                  'kebijakan privasi baru di halaman ini.',
            ),
            _buildSection(
              '8. Hubungi Kami',
              'Jika Anda memiliki pertanyaan tentang kebijakan privasi ini, '
                  'silakan hubungi kami melalui WhatsApp Admin yang tersedia di halaman Profil.',
            ),
            const SizedBox(height: 40),
            const Center(
              child: Text(
                '© 2024 EduFinder — Pulau Bengkalis',
                style: TextStyle(fontSize: 12, color: AppTheme.textHint),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              content,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
