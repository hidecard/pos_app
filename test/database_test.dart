import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/services/database.dart';

void main() {
  group('DatabaseService Tests', () {
    late DatabaseService dbService;

    setUp(() async {
      if (kIsWeb) return; // Skip tests on web
      dbService = DatabaseService();
      final db = await dbService.database;
      await db!.execute('DELETE FROM users');
      await db.execute('DELETE FROM categories');
      await db.execute('DELETE FROM products');
    });

    test('Insert and retrieve category', () async {
      if (kIsWeb) return;
      await dbService.insertCategory({'name': 'Electronics', 'description': 'Gadgets'});
      final categories = await dbService.getCategories();
      expect(categories.length, 1);
      expect(categories[0]['name'], 'Electronics');
    });

    test('Insert product with category_id', () async {
      if (kIsWeb) return;
      await dbService.insertCategory({'name': 'Electronics', 'description': 'Gadgets'});
      final categories = await dbService.getCategories();
      final categoryId = categories[0]['id'];
      await dbService.insertProduct({
        'name': 'Phone',
        'price': 599.99,
        'quantity': 10,
        'category_id': categoryId,
        'image_path': '/path/to/image.jpg',
      });
      final products = await dbService.getProducts();
      expect(products.length, 1);
      expect(products[0]['name'], 'Phone');
      expect(products[0]['category_name'], 'Electronics');
    });
  });
}