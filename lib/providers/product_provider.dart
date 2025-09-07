import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/database.dart';
import '../services/firebase_service.dart';
import 'dart:io';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> get products => _products;
  final DatabaseService _dbService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();

  Future<void> loadProducts() async {
    try {
      if (kIsWeb) {
        final data = await _firebaseService.getProducts();
        _products = data.map((e) => Product.fromMap(e)).toList();
      } else {
        final data = await _dbService.getProducts();
        _products = data.map((e) => Product.fromMap(e)).toList();
      }
      notifyListeners();
    } catch (e) {
      print('Error loading products: $e');
      _products = [];
      notifyListeners();
    }
  }

  Future<void> addProduct(Product product, File? imageFile) async {
    await _firebaseService.backupProduct(product, imageFile);
    if (!kIsWeb) {
      await _dbService.insertProduct(product.toMap());
    }
    await loadProducts();
  }

  Future<void> updateProduct(int id, Product product, File? imageFile) async {
    await _firebaseService.backupProduct(product, imageFile);
    if (!kIsWeb) {
      await _dbService.updateProduct(id, product.toMap());
    }
    await loadProducts();
  }

  Future<void> deleteProduct(int id) async {
    await _firebaseService.deleteProduct(id);
    if (!kIsWeb) {
      await _dbService.deleteProduct(id);
    }
    await loadProducts();
  }

  Future<void> syncProducts() async {
    await _firebaseService.syncProducts();
  }
}