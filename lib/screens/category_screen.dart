import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart' as app_category;
import '../models/category.dart' as app_category_model;

class CategoryScreen extends StatefulWidget {
  @override
  _CategoryScreenState createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Check authentication and load categories
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (FirebaseAuth.instance.currentUser == null) {
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        Provider.of<app_category.CategoryProvider>(context, listen: false).loadCategories();
      }
    });
  }

  Future<void> _addCategory() async {
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Category name is required')),
      );
      return;
    }

    try {
      final category = app_category_model.Category(
        id: DateTime.now().millisecondsSinceEpoch,
        name: name,
        description: description.isEmpty ? null : description,
      );
      await Provider.of<app_category.CategoryProvider>(context, listen: false)
          .addCategory(category);
      _nameController.clear();
      _descriptionController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Category added successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add category: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<app_category.CategoryProvider>(context);
    final categories = categoryProvider.categories;

    return Scaffold(
      appBar: AppBar(
        title: Text('Categories'),
        actions: [
          IconButton(
            icon: Icon(Icons.sync),
            onPressed: () async {
              try {
                await categoryProvider.syncCategories();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Categories synced successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Sync failed: $e')),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(labelText: 'Category Name'),
                ),
                TextField(
                  controller: _descriptionController,
                  decoration: InputDecoration(labelText: 'Description (Optional)'),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _addCategory,
                  child: Text('Add Category'),
                ),
              ],
            ),
          ),
          Expanded(
            child: categories.isEmpty
                ? Center(child: Text('No categories found'))
                : ListView.builder(
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return ListTile(
                        title: Text(category.name),
                        subtitle: Text(category.description ?? 'No description'),
                        trailing: IconButton(
                          icon: Icon(Icons.delete),
                          onPressed: () async {
                            try {
                              await categoryProvider.deleteCategory(category.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Category deleted')),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Deletion failed: $e')),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}