import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import '../models/category.dart' as app_category;
import '../models/product.dart';
import 'database.dart';
import 'dart:io';

class FirebaseService {
  Future<void> backupCategory(app_category.Category category) async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('User must be authenticated to perform this action');
    }
    if (category.id == null || category.name == null || category.name.isEmpty) {
      throw Exception('Category ID and name are required');
    }
    try {
      await FirebaseFirestore.instance
          .collection('categories')
          .doc(category.id.toString())
          .set(category.toMap());
    } catch (e) {
      print('Error backing up category: $e');
      rethrow;
    }
  }

  Future<void> syncCategories() async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('User must be authenticated to perform this action');
    }
    try {
      final dbService = DatabaseService();
      final categories = await dbService.getCategories();
      for (var category in categories) {
        if (category['id'] == null || category['name'] == null) {
          print('Skipping invalid category: $category');
          continue;
        }
        await FirebaseFirestore.instance
            .collection('categories')
            .doc(category['id'].toString())
            .set(category);
      }
    } catch (e) {
      print('Error syncing categories: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('User must be authenticated to perform this action');
    }
    try {
      final snapshot = await FirebaseFirestore.instance.collection('categories').get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error getting categories: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(int id) async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('User must be authenticated to perform this action');
    }
    try {
      await FirebaseFirestore.instance
          .collection('categories')
          .doc(id.toString())
          .delete();
    } catch (e) {
      print('Error deleting category: $e');
      rethrow;
    }
  }

  Future<void> backupProduct(Product product, File? imageFile) async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('User must be authenticated to perform this action');
    }
    if (product.id == null || product.name == null || product.name.isEmpty) {
      throw Exception('Product ID and name are required');
    }
    try {
      String? imageUrl;
      if (imageFile != null && !kIsWeb) {
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('product_images/${product.id}_${path.basename(imageFile.path)}');
        await storageRef.putFile(imageFile);
        imageUrl = await storageRef.getDownloadURL();
      }
      final productData = product.toMap()..['image_path'] = imageUrl ?? product.imagePath;
      await FirebaseFirestore.instance
          .collection('products')
          .doc(product.id.toString())
          .set(productData);
    } catch (e) {
      print('Error backing up product: $e');
      rethrow;
    }
  }

  Future<void> syncProducts() async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('User must be authenticated to perform this action');
    }
    try {
      final dbService = DatabaseService();
      final products = await dbService.getProducts();
      for (var product in products) {
        if (product['id'] == null || product['name'] == null) {
          print('Skipping invalid product: $product');
          continue;
        }
        await FirebaseFirestore.instance
            .collection('products')
            .doc(product['id'].toString())
            .set(product);
      }
    } catch (e) {
      print('Error syncing products: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getProducts() async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('User must be authenticated to perform this action');
    }
    try {
      final snapshot = await FirebaseFirestore.instance.collection('products').get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error getting products: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(int id) async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('User must be authenticated to perform this action');
    }
    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(id.toString())
          .delete();
      try {
        final storageRef = FirebaseStorage.instance.ref().child('product_images/$id*');
        await storageRef.delete();
      } catch (e) {
        // Ignore if no image exists
        print('No image to delete for product $id: $e');
      }
    } catch (e) {
      print('Error deleting product: $e');
      rethrow;
    }
  }
}