import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../services/gallery_service.dart';
import '../../services/course_service.dart';
import '../../models/course_model.dart';
import '../../theme/app_theme.dart';
import '../../utils/image_helper.dart';

class AdminGalleryScreen extends StatefulWidget {
  const AdminGalleryScreen({super.key});

  @override
  State<AdminGalleryScreen> createState() => _AdminGalleryScreenState();
}

class _AdminGalleryScreenState extends State<AdminGalleryScreen> {
  final _courseService = CourseService();
  final _galleryService = GalleryService();

  List<CourseModel> _courses = [];
  bool _isLoading = true;
  CourseModel? _selectedCourse;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    try {
      final courses = await _courseService.getCourses();
      if (mounted) {
        setState(() {
          _courses = courses;
          if (_courses.isNotEmpty && _selectedCourse == null) {
            _selectedCourse = _courses.first;
          } else if (_selectedCourse != null) {
            // Refresh selected course to get new gallery list
            _selectedCourse = _courses.firstWhere((c) => c.id == _selectedCourse!.id, orElse: () => _courses.first);
          }
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _uploadImage() async {
    if (_selectedCourse == null) return;
    
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    
    setState(() => _isLoading = true);
    try {
      await _galleryService.uploadGallery(_selectedCourse!.id, File(picked.path));
      await _loadCourses();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gambar berhasil diunggah'), backgroundColor: AppTheme.success),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteImage(int galleryId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        title: const Text('Hapus Gambar'),
        content: const Text('Apakah Anda yakin ingin menghapus gambar ini dari galeri?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    
    setState(() => _isLoading = true);
    try {
      await _galleryService.deleteGallery(galleryId);
      await _loadCourses();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Kelola Galeri', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: _selectedCourse != null
          ? FloatingActionButton.extended(
              onPressed: _uploadImage,
              backgroundColor: const Color(0xFF0F172A),
              icon: const Icon(Icons.add_photo_alternate_rounded, color: Colors.white),
              label: const Text('Upload', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            )
          : null,
      body: _isLoading && _courses.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Pilih Tempat Les:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppTheme.textPrimary)),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            boxShadow: AppTheme.softShadow,
                          ),
                          child: DropdownButtonFormField<CourseModel>(
                            value: _selectedCourse,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.school_outlined, color: AppTheme.primary),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd), borderSide: BorderSide.none),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                            items: _courses.map((c) => DropdownMenuItem(
                              value: c, child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                            )).toList(),
                            onChanged: (val) {
                              setState(() => _selectedCourse = val);
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        if (_selectedCourse != null) ...[
                          Row(
                            children: [
                              const Text('Daftar Galeri', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Text('${_selectedCourse!.galleries.length} foto', style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_selectedCourse != null)
                  _selectedCourse!.galleries.isEmpty
                      ? const SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image_not_supported_outlined, size: 64, color: AppTheme.textHint),
                                SizedBox(height: 16),
                                Text('Belum ada foto galeri.', style: TextStyle(color: AppTheme.textHint)),
                              ],
                            ),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          sliver: SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1.0,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final gallery = _selectedCourse!.galleries[index];
                                return AnimationConfiguration.staggeredGrid(
                                  position: index,
                                  duration: const Duration(milliseconds: 375),
                                  columnCount: 2,
                                  child: ScaleAnimation(
                                    child: FadeInAnimation(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                              color: AppTheme.divider,
                                              boxShadow: AppTheme.softShadow,
                                              image: (gallery.image != null && gallery.image!.isNotEmpty)
                                                  ? DecorationImage(
                                                      image: CachedNetworkImageProvider(ImageHelper.getFullImageUrl(gallery.image)),
                                                      fit: BoxFit.cover,
                                                    )
                                                  : null,
                                            ),
                                            child: (gallery.image == null || gallery.image!.isEmpty)
                                                ? const Icon(Icons.broken_image, color: Colors.white54)
                                                : null,
                                          ),
                                          // Overlay Delete Button
                                          Positioned(
                                            top: 8, right: 8,
                                            child: GestureDetector(
                                              onTap: () => _deleteImage(gallery.id),
                                              child: Container(
                                                padding: const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: Colors.white.withValues(alpha: 0.9),
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black.withValues(alpha: 0.1),
                                                      blurRadius: 6,
                                                      offset: const Offset(0, 2),
                                                    )
                                                  ],
                                                ),
                                                child: const Icon(Icons.delete_rounded, color: Colors.redAccent, size: 18),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                              childCount: _selectedCourse!.galleries.length,
                            ),
                          ),
                        ),
              ],
            ),
    );
  }
}
