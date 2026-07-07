import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../services/course_service.dart';
import '../../services/category_service.dart';
import '../../models/course_model.dart';
import '../../models/category_model.dart';
import '../../theme/app_theme.dart';
import '../../utils/image_helper.dart';

class AdminCoursesScreen extends StatefulWidget {
  const AdminCoursesScreen({super.key});

  @override
  State<AdminCoursesScreen> createState() => _AdminCoursesScreenState();
}

class _AdminCoursesScreenState extends State<AdminCoursesScreen> {
  final _courseService = CourseService();
  final _categoryService = CategoryService();
  
  List<CourseModel> _courses = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final courses = await _courseService.getCourses();
      final cats = await _categoryService.getCategories();
      if (mounted) {
        setState(() {
          _courses = courses;
          _categories = cats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat data: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  void _showForm([CourseModel? course]) {
    final nameCtrl = TextEditingController(text: course?.name ?? '');
    final descCtrl = TextEditingController(text: course?.description ?? '');
    final addrCtrl = TextEditingController(text: course?.address ?? '');
    final phoneCtrl = TextEditingController(text: course?.phone ?? '');
    final priceCtrl = TextEditingController(
        text: course?.price != null ? course!.price!.toInt().toString() : '');
    final facilitiesCtrl = TextEditingController(text: course?.facilities ?? '');
    final hoursCtrl = TextEditingController(text: course?.operatingHours ?? '');
    
    int? selectedCategory = course?.category?.id;
    if (_categories.isNotEmpty && selectedCategory == null) {
      selectedCategory = _categories.first.id;
    }
    
    String selectedDistrict = 'Kec. Bengkalis';
    if (course?.address?.toLowerCase().contains('bantan') == true) {
      selectedDistrict = 'Kec. Bantan';
    } else if (course?.address?.toLowerCase().contains('bengkalis') == true) {
      selectedDistrict = 'Kec. Bengkalis';
    }

    File? imageFile;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          margin: const EdgeInsets.only(top: kToolbarHeight),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24, right: 24, top: 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXl)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color: AppTheme.divider,
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                ),
                Text(course == null ? 'Tambah Tempat Les' : 'Edit Tempat Les',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(height: 24),
                
                // Form Fields
                DropdownButtonFormField<int>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Kategori'),
                        Text(' *', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: _categories.map((c) => DropdownMenuItem(
                    value: c.id, child: Text(c.name),
                  )).toList(),
                  onChanged: (val) => setSheetState(() => selectedCategory = val),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedDistrict,
                  decoration: const InputDecoration(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Wilayah / Kecamatan'),
                        Text(' *', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    prefixIcon: Icon(Icons.map_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Kec. Bengkalis', child: Text('Kec. Bengkalis')),
                    DropdownMenuItem(value: 'Kec. Bantan', child: Text('Kec. Bantan')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setSheetState(() => selectedDistrict = val);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Nama Tempat Les'),
                        Text(' *', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: addrCtrl,
                  decoration: const InputDecoration(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Alamat Lengkap'),
                        Text(' *', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('No. Telepon / WhatsApp'),
                        Text(' *', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Harga Mulai (Rp)'),
                        Text(' *', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    prefixIcon: Icon(Icons.monetization_on_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: hoursCtrl,
                  decoration: const InputDecoration(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Jam Operasional'),
                        Text(' *', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    hintText: 'e.g. 08:00 - 17:00',
                    prefixIcon: Icon(Icons.access_time_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: facilitiesCtrl,
                  decoration: const InputDecoration(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Fasilitas (pisahkan dengan koma)'),
                        Text(' *', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    prefixIcon: Icon(Icons.featured_play_list_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Deskripsi'),
                        Text(' *', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 40),
                      child: Icon(Icons.description_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Image Picker Preview
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Thumbnail Tempat Les', style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                    Text(' *', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                    if (picked != null) {
                      setSheetState(() => imageFile = File(picked.path));
                    }
                  },
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: AppTheme.divider.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(color: AppTheme.divider),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: imageFile != null
                        ? Image.file(imageFile!, fit: BoxFit.cover, width: double.infinity)
                        : (course?.thumbnail != null && course!.thumbnail!.isNotEmpty)
                            ? CachedNetworkImage(
                                imageUrl: course.thumbnail!,
                                fit: BoxFit.cover, width: double.infinity,
                                errorWidget: (context, error, stackTrace) => const Icon(Icons.image_outlined, size: 40, color: AppTheme.textHint),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate_outlined, size: 40, color: AppTheme.textHint),
                                  SizedBox(height: 8),
                                  Text('Tap untuk memilih foto', style: TextStyle(color: AppTheme.textHint)),
                                ],
                              ),
                  ),
                ),
                const SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: () async {
                    String? errorMsg;
                    if (selectedCategory == null) {
                      errorMsg = 'Kategori wajib dipilih';
                    } else if (nameCtrl.text.trim().isEmpty) {
                      errorMsg = 'Nama tempat les wajib diisi';
                    } else if (addrCtrl.text.trim().isEmpty) {
                      errorMsg = 'Alamat lengkap wajib diisi';
                    } else if (phoneCtrl.text.trim().isEmpty) {
                      errorMsg = 'Nomor telepon/WhatsApp wajib diisi';
                    } else if (priceCtrl.text.trim().isEmpty) {
                      errorMsg = 'Harga mulai wajib diisi';
                    } else if (hoursCtrl.text.trim().isEmpty) {
                      errorMsg = 'Jam operasional wajib diisi';
                    } else if (facilitiesCtrl.text.trim().isEmpty) {
                      errorMsg = 'Fasilitas wajib diisi';
                    } else if (descCtrl.text.trim().isEmpty) {
                      errorMsg = 'Deskripsi wajib diisi';
                    } else if (course == null && imageFile == null) {
                      errorMsg = 'Foto thumbnail wajib dipilih';
                    }

                    if (errorMsg != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMsg),
                          backgroundColor: AppTheme.error,
                        ),
                      );
                      return;
                    }

                    Navigator.pop(context); // Close sheet
                    setState(() => _isLoading = true);
                    
                    try {
                      String finalAddress = addrCtrl.text.trim();
                      if (selectedDistrict == 'Kec. Bengkalis') {
                        if (!finalAddress.toLowerCase().contains('bengkalis')) {
                          finalAddress = '$finalAddress, Bengkalis';
                        }
                      } else if (selectedDistrict == 'Kec. Bantan') {
                        if (!finalAddress.toLowerCase().contains('bantan')) {
                          finalAddress = '$finalAddress, Bantan';
                        }
                      }

                      if (course == null) {
                        await _courseService.createCourse(
                          categoryId: selectedCategory!,
                          name: nameCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          address: finalAddress,
                          phone: phoneCtrl.text.trim(),
                          price: priceCtrl.text.trim(),
                          facilities: facilitiesCtrl.text.trim(),
                          operatingHours: hoursCtrl.text.trim(),
                          thumbnail: imageFile,
                        );
                      } else {
                        await _courseService.updateCourse(
                          id: course.id,
                          categoryId: selectedCategory!,
                          name: nameCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          address: finalAddress,
                          phone: phoneCtrl.text.trim(),
                          price: priceCtrl.text.trim(),
                          facilities: facilitiesCtrl.text.trim(),
                          operatingHours: hoursCtrl.text.trim(),
                          thumbnail: imageFile,
                        );
                      }
                      _loadData();
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
                      );
                      setState(() => _isLoading = false);
                    }
                  },
                  child: const Text('Simpan Tempat Les'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _delete(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusXl)),
        title: const Text('Hapus Tempat Les'),
        content: const Text('Apakah Anda yakin ingin menghapus tempat les ini? Semua galeri dan ulasan akan ikut terhapus.'),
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
      await _courseService.deleteCourse(id);
      _loadData();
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
        title: const Text('Kelola Tempat Les', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(),
        backgroundColor: const Color(0xFF0F172A),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : _courses.isEmpty
              ? const Center(child: Text('Belum ada tempat les.', style: TextStyle(color: AppTheme.textHint)))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  color: AppTheme.primary,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    itemCount: _courses.length,
                    itemBuilder: (context, index) {
                      final course = _courses[index];
                      return AnimationConfiguration.staggeredList(
                        position: index,
                        duration: const Duration(milliseconds: 400),
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                                boxShadow: AppTheme.softShadow,
                              ),
                              child: Row(
                                children: [
                                  // Thumbnail
                                  Container(
                                    width: 100, height: 110,
                                    decoration: BoxDecoration(
                                      color: AppTheme.divider,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(AppTheme.radiusXl),
                                        bottomLeft: Radius.circular(AppTheme.radiusXl),
                                      ),
                                      image: (course.thumbnail != null && course.thumbnail!.isNotEmpty)
                                          ? DecorationImage(
                                              image: CachedNetworkImageProvider(ImageHelper.getFullImageUrl(course.thumbnail)),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: (course.thumbnail == null || course.thumbnail!.isEmpty)
                                        ? const Icon(Icons.school_rounded, color: Colors.white54, size: 40)
                                        : null,
                                  ),
                                  const SizedBox(width: 16),
                                  // Content
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 12, bottom: 12, right: 8),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (course.category != null)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                              margin: const EdgeInsets.only(bottom: 6),
                                              decoration: BoxDecoration(
                                                color: AppTheme.accent.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(course.category!.name, style: const TextStyle(color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.bold)),
                                            ),
                                          Text(course.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                                          const SizedBox(height: 4),
                                          Text(course.address ?? '-', style: const TextStyle(color: AppTheme.textHint, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Actions
                                  Column(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_rounded, color: AppTheme.accent, size: 20),
                                        onPressed: () => _showForm(course),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_rounded, color: AppTheme.error, size: 20),
                                        onPressed: () => _delete(course.id),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
