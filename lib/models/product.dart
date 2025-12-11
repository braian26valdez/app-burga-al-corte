class Product {
  final String id;
  final String nombre;
  final double precio;
  final String categoria;
  final bool disponible;

  Product({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.categoria,
    this.disponible = true,
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    return Product(
      id: id,
      nombre: data['nombre'] ?? '',
      precio: (data['precio'] ?? 0).toDouble(),
      categoria: data['categoria'] ?? '',
      disponible: data['disponible'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'precio': precio,
      'categoria': categoria,
      'disponible': disponible,
    };
  }
}
