class Product {
  final int id;
  final String name;
  final String image;
  final String price;
  final String description;

  Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.description,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json["id"],
      name: json["name"],
      image: json["image"],
      price: json["price"],
      description: json["description"],
    );
  }

  double get priceValue {
    final normalized = price
        .replaceAll(',', '.')
        .replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(normalized) ?? 0;
  }

  String get displayPrice => '\$${priceValue.toStringAsFixed(2)}';
}
