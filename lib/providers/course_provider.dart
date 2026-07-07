import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../models/category_model.dart';
import '../services/course_service.dart';
import '../services/category_service.dart';

class CourseProvider extends ChangeNotifier {
  final CourseService _courseService = CourseService();
  final CategoryService _categoryService = CategoryService();

  List<CourseModel> _allCourses = [];
  List<CourseModel> _topRatedCourses = [];
  List<CourseModel> _newestCourses = [];
  List<CategoryModel> _categories = [];
  
  // Search and Filter State
  List<CourseModel> _searchResults = [];
  String _searchQuery = '';
  int? _selectedCategoryId;
  String _sortBy = 'newest'; // newest, rating, price_asc, price_desc, name
  double? _minRating;
  double? _maxPrice;

  bool _isLoading = false;
  String? _error;

  List<CourseModel> get allCourses => _allCourses;
  List<CourseModel> get topRatedCourses => _topRatedCourses;
  List<CourseModel> get newestCourses => _newestCourses;
  List<CategoryModel> get categories => _categories;
  
  List<CourseModel> get searchResults => _searchResults;
  String get searchQuery => _searchQuery;
  int? get selectedCategoryId => _selectedCategoryId;
  String get sortBy => _sortBy;
  double? get minRating => _minRating;
  double? get maxPrice => _maxPrice;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize data for Home screen
  Future<void> fetchHomeData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Fetch in parallel
      final results = await Future.wait([
        _courseService.getCourses(),
        _courseService.getTopRated(),
        _courseService.getNewest(),
        _categoryService.getCategories(),
      ]);

      _allCourses = results[0] as List<CourseModel>;
      _topRatedCourses = results[1] as List<CourseModel>;
      _newestCourses = results[2] as List<CourseModel>;
      _categories = results[3] as List<CategoryModel>;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch for search/filter
  Future<void> searchCourses({
    String? query,
    int? categoryId,
    String? sort,
    double? minRating,
    double? maxPrice,
    bool clearFilters = false,
  }) async {
    _isLoading = true;
    _error = null;
    
    if (query != null) _searchQuery = query;
    if (categoryId != null) _selectedCategoryId = categoryId == -1 ? null : categoryId;
    if (sort != null) _sortBy = sort;
    
    if (clearFilters) {
      _minRating = null;
      _maxPrice = null;
    } else {
      if (minRating != null) _minRating = minRating == -1 ? null : minRating;
      if (maxPrice != null) _maxPrice = maxPrice == -1 ? null : maxPrice;
    }
    
    notifyListeners();

    try {
      List<CourseModel> results = await _courseService.getCourses(
        search: _searchQuery,
        categoryId: _selectedCategoryId,
        sortBy: _sortBy,
      );

      // Client-side fallback filtering
      if (_minRating != null) {
        results = results.where((c) => c.averageRating >= _minRating!).toList();
      }

      if (_maxPrice != null) {
        results = results.where((c) {
          final priceVal = c.price ?? 0.0;
          return priceVal <= _maxPrice!;
        }).toList();
      }

      _searchResults = results;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchQuery = '';
    _selectedCategoryId = null;
    _sortBy = 'newest';
    _minRating = null;
    _maxPrice = null;
    _searchResults = [];
    notifyListeners();
  }
}
