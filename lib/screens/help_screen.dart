import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../core/constants/app_constants.dart';
import '../providers/auth_provider.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = [
    {
      'q': 'Bagaimana cara mencari tempat les?',
      'a':
          'Gunakan kolom pencarian di halaman Home untuk mencari berdasarkan nama, alamat, atau kategori. Anda juga bisa memfilter berdasarkan kategori dengan menekan chip kategori yang tersedia.'
    },
    {
      'q': 'Bagaimana cara menyimpan tempat les favorit?',
      'a':
          'Tekan ikon hati (❤️) pada kartu tempat les atau di halaman detail untuk menyimpannya ke daftar Favorit. Data favorit tersinkronisasi ke server sehingga bisa diakses dari mana saja.'
    },
    {
      'q': 'Bagaimana cara menghubungi tempat les?',
      'a':
          'Buka halaman detail tempat les, kemudian tekan tombol "Konsultasi via WhatsApp" di bagian bawah layar untuk menghubungi langsung melalui WhatsApp.'
    },
    {
      'q': 'Bagaimana cara menampilkan lokasi di Google Maps?',
      'a':
          'Di halaman detail tempat les, tekan informasi lokasi / alamat dan aplikasi akan membuka Google Maps dengan pencarian berdasarkan alamat tersebut.'
    },
    {
      'q': 'Bagaimana cara mengubah foto profil?',
      'a':
          'Buka halaman Profil, kemudian tekan tombol Edit Profil atau tap langsung pada foto profil Anda. Pilih sumber foto (Kamera atau Galeri), lalu sesuaikan ukurannya.'
    },
    {
      'q': 'Bagaimana cara memberikan ulasan?',
      'a':
          'Buka halaman detail tempat les, scroll ke bawah ke bagian Ulasan, kemudian tekan tombol "Beri Ulasan". Pilih bintang dan tulis komentar Anda.'
    },
    {
      'q': 'Data saya aman?',
      'a':
          'Ya. Data pribadi Anda disimpan secara aman di server kami. Token autentikasi disimpan menggunakan Flutter Secure Storage yang terenkripsi. Baca Kebijakan Privasi untuk informasi lebih detail.'
    },
    {
      'q': 'Bagaimana jika ada tempat les yang tidak tersedia?',
      'a':
          'Data tempat les dikelola oleh administrator EduFinder. Jika ada tempat les yang belum terdaftar atau informasinya tidak akurat, silakan hubungi Admin melalui WhatsApp.'
    },
  ];

  Future<void> _contactAdmin(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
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
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        title: const Text('Bantuan'),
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
            // Header Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.help_rounded,
                        color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pusat Bantuan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Temukan jawaban atas pertanyaan Anda',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Pertanyaan Umum',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // FAQ List
            ...List.generate(_faqs.length, (i) {
              return _FaqCard(
                question: _faqs[i]['q']!,
                answer: _faqs[i]['a']!,
              );
            }),

            const SizedBox(height: 24),

            // Contact Admin card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF25D366).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                border: Border.all(
                    color: const Color(0xFF25D366).withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Icon(Icons.chat_rounded,
                          color: Color(0xFF25D366), size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Masih Butuh Bantuan?',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'Hubungi admin langsung via WhatsApp',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _contactAdmin(context),
                      icon: const Icon(Icons.chat_rounded, size: 22),
                      label: const Text('Chat dengan Admin'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _FaqCard extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqCard({required this.question, required this.answer});

  @override
  State<_FaqCard> createState() => _FaqCardState();
}

class _FaqCardState extends State<_FaqCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.softShadow,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          onExpansionChanged: (v) => setState(() => _expanded = v),
          trailing: AnimatedRotation(
            turns: _expanded ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Icon(Icons.keyboard_arrow_down_rounded,
                color: AppTheme.primary),
          ),
          title: Text(
            widget.question,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          children: [
            const Divider(height: 1),
            const SizedBox(height: 12),
            Text(
              widget.answer,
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
