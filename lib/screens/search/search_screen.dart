import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../../providers/course_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../widgets/course_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/empty_state.dart';
import '../../theme/app_theme.dart';
import '../detail/course_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;
  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedSort = 'newest';

  final _sortOptions = [
    {'value': 'newest', 'label': 'Terbaru'},
    {'value': 'rating', 'label': 'Rating Tertinggi'},
    {'value': 'price_asc', 'label': 'Harga Termurah'},
    {'value': 'price_desc', 'label': 'Harga Tertinggi'},
    {'value': 'name', 'label': 'Alfabet (A-Z)'},
  ];

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _searchCtrl.text = widget.initialQuery!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load categories if not loaded
      final provider = context.read<CourseProvider>();
      if (provider.categories.isEmpty) {
        provider.fetchHomeData().then((_) => _doSearch());
      } else {
        _doSearch();
      }
    });
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {}); // Update the clear button visibility immediately
    
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        if (_searchCtrl.text.trim() == context.read<CourseProvider>().searchQuery) return;
        _doSearch();
      }
    });
  }

  void _doSearch() {
    final provider = context.read<CourseProvider>();
    provider.searchCourses(
      query: _searchCtrl.text.trim(),
      sort: _selectedSort,
      minRating: provider.minRating,
      maxPrice: provider.maxPrice,
    );
  }

  void _showFilterSheet() {
    final provider = context.read<CourseProvider>();
    double? tempMinRating = provider.minRating;
    double? tempMaxPrice = provider.maxPrice;
    String tempSort = _selectedSort;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 40,
          ),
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
              const SizedBox(height: 16),
              const Text(
                'Filter & Urutkan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              
              // Sort Section
              const Text(
                'Urutkan',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _sortOptions.map((opt) {
                  final isSelected = tempSort == opt['value'];
                  return ChoiceChip(
                    label: Text(opt['label']!),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) setSheetState(() => tempSort = opt['value']!);
                    },
                    selectedColor: AppTheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Rating Filter Section
              const Text(
                'Rating Minimum',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _ratingChip(
                      label: 'Semua',
                      value: null,
                      current: tempMinRating,
                      onTap: (v) => setSheetState(() => tempMinRating = v),
                    ),
                    const SizedBox(width: 8),
                    _ratingChip(
                      label: '⭐ 3.0+',
                      value: 3.0,
                      current: tempMinRating,
                      onTap: (v) => setSheetState(() => tempMinRating = v),
                    ),
                    const SizedBox(width: 8),
                    _ratingChip(
                      label: '⭐ 4.0+',
                      value: 4.0,
                      current: tempMinRating,
                      onTap: (v) => setSheetState(() => tempMinRating = v),
                    ),
                    const SizedBox(width: 8),
                    _ratingChip(
                      label: '⭐ 5.0',
                      value: 5.0,
                      current: tempMinRating,
                      onTap: (v) => setSheetState(() => tempMinRating = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Price Filter Section
              const Text(
                'Harga Maksimum',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _priceChip(
                    label: 'Semua',
                    value: null,
                    current: tempMaxPrice,
                    onTap: (v) => setSheetState(() => tempMaxPrice = v),
                  ),
                  _priceChip(
                    label: '< Rp 150rb',
                    value: 150000.0,
                    current: tempMaxPrice,
                    onTap: (v) => setSheetState(() => tempMaxPrice = v),
                  ),
                  _priceChip(
                    label: '< Rp 300rb',
                    value: 300000.0,
                    current: tempMaxPrice,
                    onTap: (v) => setSheetState(() => tempMaxPrice = v),
                  ),
                  _priceChip(
                    label: '< Rp 500rb',
                    value: 500000.0,
                    current: tempMaxPrice,
                    onTap: (v) => setSheetState(() => tempMaxPrice = v),
                  ),
                  _priceChip(
                    label: '< Rp 1jt',
                    value: 1000000.0,
                    current: tempMaxPrice,
                    onTap: (v) => setSheetState(() => tempMaxPrice = v),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Reset / Apply Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setSheetState(() {
                          tempMinRating = null;
                          tempMaxPrice = null;
                          tempSort = 'newest';
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.primary, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Reset', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          _selectedSort = tempSort;
                        });
                        provider.searchCourses(
                          query: _searchCtrl.text.trim(),
                          sort: _selectedSort,
                          minRating: tempMinRating ?? -1,
                          maxPrice: tempMaxPrice ?? -1,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Terapkan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ratingChip({required String label, required double? value, required double? current, required Function(double?) onTap}) {
    final isSelected = current == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => onTap(value),
      selectedColor: AppTheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppTheme.textSecondary,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _priceChip({required String label, required double? value, required double? current, required Function(double?) onTap}) {
    final isSelected = current == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => onTap(value),
      selectedColor: AppTheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppTheme.textSecondary,
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Cari tempat les...',
            hintStyle:
                const TextStyle(color: AppTheme.textHint, fontSize: 15),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            suffixIcon: _searchCtrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: AppTheme.textSecondary, size: 20),
                    onPressed: () {
                      _searchCtrl.clear();
                      _doSearch();
                    },
                  )
                : null,
          ),
          style: const TextStyle(
              fontSize: 16,
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w500),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded,
                color: AppTheme.primary),
            onPressed: _showFilterSheet,
            tooltip: 'Filter & Urutkan',
          ),
        ],
      ),
      body: Consumer2<CourseProvider, FavoriteProvider>(
        builder: (context, courseProvider, favoriteProvider, _) {
          // Category filter bar
          return Column(
            children: [
              // Category chips
              if (courseProvider.categories.isNotEmpty)
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    itemCount: courseProvider.categories.length + 1,
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return _categoryChip(
                            courseProvider, 'Semua', null);
                      }
                      final cat = courseProvider.categories[i - 1];
                      return _categoryChip(
                          courseProvider, cat.name, cat.id);
                    },
                  ),
                ),

              const Divider(height: 1),

              // Sort info bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 14, color: AppTheme.textHint),
                    const SizedBox(width: 6),
                    Text(
                      'Diurutkan: ${_sortOptions.firstWhere((s) => s['value'] == _selectedSort)['label']}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const Spacer(),
                    if (courseProvider.searchResults.isNotEmpty)
                      Text(
                        '${courseProvider.searchResults.length} hasil',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),

              // Results
              Expanded(child: _buildResults(courseProvider, favoriteProvider)),
            ],
          );
        },
      ),
    );
  }

  Widget _categoryChip(CourseProvider provider, String label, int? id) {
    final isSelected = provider.selectedCategoryId == id;
    return GestureDetector(
      onTap: () {
        provider.searchCourses(
          query: _searchCtrl.text.trim(),
          categoryId: id ?? -1,
          sort: _selectedSort,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(50),
          boxShadow: isSelected ? AppTheme.buttonShadow : AppTheme.softShadow,
          border: isSelected
              ? null
              : Border.all(color: AppTheme.divider),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildResults(
      CourseProvider provider, FavoriteProvider favoriteProvider) {
    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: CourseListShimmer(count: 3),
      );
    }

    if (provider.searchResults.isEmpty) {
      return EmptyState(
        title: 'Tidak Ditemukan',
        message: _searchCtrl.text.isNotEmpty
            ? 'Tidak ada hasil untuk "${_searchCtrl.text}".'
            : 'Masukkan kata kunci untuk mencari tempat les.',
        icon: _searchCtrl.text.isNotEmpty
            ? Icons.search_off_rounded
            : Icons.search_rounded,
        buttonText:
            _searchCtrl.text.isNotEmpty ? 'Hapus Pencarian' : null,
        onButtonTap: _searchCtrl.text.isNotEmpty
            ? () {
                _searchCtrl.clear();
                _doSearch();
              }
            : null,
      );
    }

    return AnimationLimiter(
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: provider.searchResults.length,
        itemBuilder: (_, i) {
          final course = provider.searchResults[i];
          return AnimationConfiguration.staggeredList(
            position: i,
            duration: const Duration(milliseconds: 400),
            child: SlideAnimation(
              verticalOffset: 40,
              child: FadeInAnimation(
                child: CourseCard(
                  course: course,
                  isFavorite: favoriteProvider.isFavorite(course.id),
                  onFavoriteTap: () =>
                      favoriteProvider.toggleFavorite(course),
                  onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) =>
                          CourseDetailScreen(courseId: course.id),
                      transitionsBuilder: (_, animation, __, child) =>
                          FadeTransition(
                        opacity: CurvedAnimation(
                            parent: animation, curve: Curves.easeIn),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
