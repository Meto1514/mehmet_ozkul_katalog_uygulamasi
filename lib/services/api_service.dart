import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {

  static Future<List<Product>> fetchProducts() async {

    final response = await http.get(
      Uri.parse("https://wantapi.com/products.php"),
    );

    if (response.statusCode == 200) {

      final Map<String, dynamic> decoded = json.decode(response.body);

      List productsJson = decoded["data"];   

      return productsJson
          .map((item) => Product.fromJson(item))
          .toList();

    } else {
      throw Exception("API yüklenemedi");
    }
  }
}