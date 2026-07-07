import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/favorite_service.dart';

class FavoriteProvider extends ChangeNotifier {
  final FavoriteService _favoriteService = FavoriteService();
  
  List<CourseModel> _favorites = [];
  bool _isLoading = false;
  String? _error;

  List<CourseModel> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Returns true if the course ID is in the favorites list
  bool isFavorite(int courseId) {
    return _favorites.any((course) => course.id == courseId);
  }

  Future<void> fetchFavorites() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _favorites = await _favoriteService.getFavorites();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(CourseModel course) async {
    final bool currentlyFavorite = isFavorite(course.id);
    
    // Optimistic UI update
    if (currentlyFavorite) {
      _favorites.removeWhere((c) => c.id == course.id);
    } else {
      _favorites.add(course);
    }
    notifyListeners();

    try {
      if (currentlyFavorite) {
        await _favoriteService.removeFavorite(course.id);
      } else {
        await _favoriteService.addFavorite(course.id);
      }
    } catch (e) {
      // Revert on error
      if (currentlyFavorite) {
        _favorites.add(course);
      } else {
        _favorites.removeWhere((c) => c.id == course.id);
      }
      _error = e.toString();
      notifyListeners();
      throw e;
    }
  }
}
