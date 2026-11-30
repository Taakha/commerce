class Product {
  const Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.description,
    required this.category,
    required this.stock,
  });

  final String id;
  final String name;
  final String image;
  final double price;
  final String description;
  final String category;
  final int stock;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['_id'];
    if (rawId == null || rawId.toString().isEmpty) {
      throw const FormatException('Product is missing an id.');
    }

    final rawPrice = json['price'];
    final price = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '');
    if (price == null || !price.isFinite || price < 0) {
      throw const FormatException('Product has an invalid price.');
    }

    final rawStock = json['stock'] ?? json['quantity'] ?? 0;
    final stock = rawStock is int
        ? rawStock
        : int.tryParse(rawStock.toString());
    if (stock == null || stock < 0) {
      throw const FormatException('Product has an invalid stock quantity.');
    }

    return Product(
      id: rawId.toString(),
      name: (json['name'] ?? json['title'] ?? 'Unnamed product').toString(),
      image: (json['image'] ?? json['thumbnail'] ?? '').toString(),
      price: price,
      description: (json['description'] ?? 'No description available')
          .toString(),
      category: (json['category'] ?? 'Other').toString(),
      stock: stock,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'image': image,
    'price': price,
    'description': description,
    'category': category,
    'stock': stock,
  };
}
