class Product {
  final int? id;
  final String name;
  final double price;
  final int quantity;
  final int categoryId;
  final String? categoryName;
  final String? imagePath;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.categoryId,
    this.categoryName,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      'category_id': categoryId,
      'image_path': imagePath,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: map['price'],
      quantity: map['quantity'],
      categoryId: map['category_id'],
      categoryName: map['category_name'],
      imagePath: map['image_path'],
    );
  }
}