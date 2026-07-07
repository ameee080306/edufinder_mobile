import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../theme/app_theme.dart';
import 'auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  bool isLastPage = false;

  final List<Map<String, String>> onboardingData = [
    {
      "title": "Temukan Tempat Les Terbaik",
      "subtitle": "Cari tempat les terpercaya di Bengkalis dengan mudah dan cepat. Semua informasi lengkap ada di genggamanmu.",
      "image": "assets/images/onboarding1.png" // We'll use local assets or fallback to icons if missing
    },
    {
      "title": "Informasi Lengkap & Akurat",
      "subtitle": "Lihat harga, fasilitas, jam operasional, dan lokasi tempat les secara langsung untuk menentukan pilihanmu.",
      "image": "assets/images/onboarding2.png"
    },
    {
      "title": "Baca Ulasan Terpercaya",
      "subtitle": "Baca pengalaman dan ulasan dari orang lain sebelum mendaftar di tempat les impianmu.",
      "image": "assets/images/onboarding3.png"
    }
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.only(bottom: 80),
        child: PageView.builder(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              isLastPage = index == onboardingData.length - 1;
            });
          },
          itemCount: onboardingData.length,
          itemBuilder: (context, index) {
            return _buildPage(
              title: onboardingData[index]["title"]!,
              subtitle: onboardingData[index]["subtitle"]!,
              image: onboardingData[index]["image"]!,
              index: index,
            );
          },
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        height: 80,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            )
          ]
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => _pageController.jumpToPage(2),
              child: Text(
                'Lewati',
                style: GoogleFonts.poppins(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SmoothPageIndicator(
              controller: _pageController,
              count: 3,
              effect: ExpandingDotsEffect(
                activeDotColor: AppTheme.primary,
                dotColor: AppTheme.primary.withValues(alpha: 0.2),
                dotHeight: 8,
                dotWidth: 8,
                spacing: 8,
              ),
            ),
            isLastPage
                ? TextButton(
                    onPressed: _finishOnboarding,
                    child: Text(
                      'Mulai',
                      style: GoogleFonts.poppins(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : TextButton(
                    onPressed: () => _pageController.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    ),
                    child: Text(
                      'Lanjut',
                      style: GoogleFonts.poppins(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage({
    required String title,
    required String subtitle,
    required String image,
    required int index,
  }) {
    // Icons array to fallback if images not found
    final List<IconData> icons = [
      Icons.travel_explore_rounded,
      Icons.fact_check_rounded,
      Icons.reviews_rounded
    ];

    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Fallback UI for images since we might not have the assets yet
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icons[index],
              size: 120,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 64),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: AppTheme.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: AppTheme.textSecondary,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
