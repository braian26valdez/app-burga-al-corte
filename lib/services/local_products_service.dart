import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../models/product.dart';

class LocalProductsService {
  static final LocalProductsService _instance = LocalProductsService._internal();
  factory LocalProductsService() => _instance;
  LocalProductsService._internal();

  List<Product>? _cachedProducts;

  /// Carga los productos desde el JSON local (para ahorrar cuota de Firebase)
  Future<List<Product>> loadProducts() async {
    // Si ya están en caché, retornarlos directamente
    if (_cachedProducts != null) {
      return _cachedProducts!;
    }

    try {
      // Cargar el JSON desde assets
      final String jsonString = await rootBundle.loadString('assets/productos_local.json');
      final List<dynamic> jsonList = json.decode(jsonString);

      // Convertir a lista de productos
      _cachedProducts = jsonList.map((json) {
        return Product(
          id: json['id_producto'].toString(),
          nombre: json['nombre'] as String,
          precio: (json['precio'] as num).toDouble(),
          categoria: json['categoria'] as String,
          disponible: json['activo'] as bool? ?? true,
        );
      }).where((product) => product.disponible).toList();

      return _cachedProducts!;
    } catch (e) {
      debugPrint('Error cargando productos locales: $e');
      return [];
    }
  }

  /// Obtiene un producto por su ID
  Future<Product?> getProductById(String id) async {
    final products = await loadProducts();
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Filtra productos por categoría
  Future<List<Product>> getProductsByCategory(String categoria) async {
    final products = await loadProducts();
    return products.where((p) => p.categoria == categoria).toList();
  }

  /// Limpia la caché (útil si se necesita recargar)
  void clearCache() {
    _cachedProducts = null;
  }
}
