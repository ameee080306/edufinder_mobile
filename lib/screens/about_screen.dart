import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppTheme.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppTheme.heroGradient),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(Icons.school_rounded,
                              size: 48, color: AppTheme.primary),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'EduFinder',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Versi 1.0.0',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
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
                  _section(
                    title: 'Tentang Aplikasi',
                    content:
                        'EduFinder adalah aplikasi sistem informasi rekomendasi tempat les di Pulau Bengkalis yang memudahkan siswa dan orang tua dalam menemukan tempat belajar yang sesuai dengan kebutuhan mereka.',
                  ),
                  const SizedBox(height: 16),
                  _section(
                    title: 'Fitur Utama',
                    content: '• Cari tempat les berdasarkan kategori & lokasi\n'
                        '• Lihat informasi lengkap: harga, fasilitas, jam buka\n'
                        '• Galeri foto tempat les\n'
                        '• Ulasan dan rating dari pengguna\n'
                        '• Simpan favorit & riwayat dilihat\n'
                        '• Hubungi langsung via WhatsApp\n'
                        '• Arahkan lokasi via Google Maps',
                  ),
                  const SizedBox(height: 16),
                  _section(
                    title: 'Dikembangkan Oleh',
                    content:
                        'Aplikasi ini dikembangkan sebagai Tugas Akhir / Skripsi oleh mahasiswa program studi Teknik Informatika, Universitas Islam Riau — Kampus Bengkalis.',
                  ),
                  const SizedBox(height: 16),
                  _section(
                    title: 'Teknologi',
                    content:
                        '• Frontend: Flutter (Dart)\n• Backend: Laravel (PHP)\n• Database: MySQL\n• API: RESTful API',
                  ),
                  const SizedBox(height: 16),
                  _section(
                    title: 'Kontak',
                    content:
                        'Jika Anda memiliki pertanyaan atau saran, silakan hubungi admin melalui halaman Profil → Hubungi Admin.',
                  ),
                  const SizedBox(height: 40),
                  Center(
                    child: Text(
                      '© 2024 EduFinder — Pulau Bengkalis',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textHint),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({required String title, required String content}) {
    return Container(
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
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
    );
  }
}
