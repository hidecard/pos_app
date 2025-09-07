import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../providers/product_provider.dart';
import '../models/product.dart';
import '../models/category.dart' as app_category;
import '../widgets/image_picker_widget.dart';
import 'dart:io';

class InventoryScreen extends StatefulWidget {
  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  int? _selectedCategoryId;
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    if (FirebaseAuth.instance.currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
    } else {
      Provider.of<ProductProvider>(context, listen: false).loadProducts();
      Provider.of<CategoryProvider>(context, listen: false).loadCategories();
    }
  }

  Future<void> _addProduct() async {
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _quantityController.text.isEmpty ||
        _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('All fields are required')),
      );
      return;
    }
    final product = Product(
      name: _nameController.text,
      price: double.parse(_priceController.text),
      quantity: int.parse(_quantityController.text),
      categoryId: _selectedCategoryId!,
      imagePath: _imageFile?.path,
    );
    await Provider.of<ProductProvider>(context, listen: false)
        .addProduct(product, _imageFile);
    _nameController.clear();
    _priceController.clear();
    _quantityController.clear();
    _selectedCategoryId = null;
    setState(() {
      _imageFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Manage Inventory')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: 'Product Name'),
                  ),
                  TextField(
                    controller: _priceController,
                    decoration: InputDecoration(labelText: 'Price'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: _quantityController,
                    decoration: InputDecoration(labelText: 'Quantity'),
                    keyboardType: TextInputType.number,
                  ),
                  DropdownButton<int>(
                    hint: Text('Select Category'),
                    value: _selectedCategoryId,
                    items: categoryProvider.categories
                        .map((app_category.Category category) => DropdownMenuItem<int>(
                              value: category.id!,
                              child: Text(category.name),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoryId = value;
                      });
                    },
                  ),
                  if (!kIsWeb)
                    ImagePickerWidget(
                      onImagePicked: (image) {
                        setState(() {
                          _imageFile = image;
                        });
                      },
                    ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _addProduct,
                    child: Text('Add Product'),
                  ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () async {
                      await productProvider.syncProducts();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Products backed up to Firebase')),
                      );
                    },
                    child: Text('Backup to Firebase'),
                  ),
                ],
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: productProvider.products.length,
              itemBuilder: (context, index) {
                final product = productProvider.products[index];
                return ListTile(
                  leading: product.imagePath != null
                      ? Image.network(
                          product.imagePath!.startsWith('http')
                              ? product.imagePath!
                              : 'file://${product.imagePath}',
                          height: 50,
                          width: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset('assets/images/placeholder.png', height: 50, width: 50),
                        )
                      : Image.asset('assets/images/placeholder.png', height: 50, width: 50),
                  title: Text(product.name),
                  subtitle: Text(
                      'Price: ${product.price} | Qty: ${product.quantity} | Category: ${product.categoryName ?? 'Unknown'}'),
                  trailing: IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () async {
                      await productProvider.deleteProduct(product.id!);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}