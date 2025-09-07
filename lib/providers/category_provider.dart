import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/category.dart' as app_category;
import '../services/database.dart';
import '../services/firebase_service.dart';

class CategoryProvider with ChangeNotifier {
  List<app_category.Category> _categories = [];
  List<app_category.Category> get categories => _categories;
  final DatabaseService _dbService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();

  Future<void> loadCategories() async {
    try {
      if (kIsWeb) {
        final data = await _firebaseService.getCategories();
        _categories = data.map((e) => app_category.Category.fromMap(e)).toList();
      } else {
        final data = await _dbService.getCategories();
        _categories = data.map((e) => app_category.Category.fromMap(e)).toList();
      }
      notifyListeners();
    } catch (e) {
      print('Error loading categories: $e');
      _categories = [];
      notifyListeners();
      rethrow; // Rethrow to allow callers to handle the error
    }
  }

  Future<void> addCategory(app_category.Category category) async {
    try {
      if (category.name == null || category.name.isEmpty) {
        throw Exception('Category name cannot be null or empty');
      }
      await _firebaseService.backupCategory(category);
      if (!kIsWeb) {
        await _dbService.insertCategory(category.toMap());
      }
      await loadCategories();
    } catch (e) {
      print('Error adding category: $e');
      rethrow; // Rethrow to display error in UI
    }
  }

  Future<void> updateCategory(int id, app_category.Category category) async {
    try {
      if (category.name == null || category.name.isEmpty) {
        throw Exception('Category name cannot be null or empty');
      }
      await _firebaseService.backupCategory(category);
      if (!kIsWeb) {
        await _dbService.updateCategory(id, category.toMap());
      }
      await loadCategories();
    } catch (e) {
      print('Error updating category: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _firebaseService.deleteCategory(id);
      if (!kIsWeb) {
        await _dbService.deleteCategory(id);
      }
      await loadCategories();
    } catch (e) {
      print('Error deleting category: $e');
      rethrow;
    }
  }

  Future<void> syncCategories() async {
    try {
      await _firebaseService.syncCategories();
      await loadCategories();
    } catch (e) {
      print('Error syncing categories: $e');
      rethrow;
    }
  }
}