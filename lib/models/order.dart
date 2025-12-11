class OrderItem {
  final String productoId;
  final String productoNombre;
  final int cantidad;
  final double precioUnitario;

  OrderItem({
    required this.productoId,
    required this.productoNombre,
    required this.cantidad,
    required this.precioUnitario,
  });

  double get subtotal => cantidad * precioUnitario;

  Map<String, dynamic> toMap() {
    return {
      'producto_id': productoId,
      'producto_nombre': productoNombre,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'subtotal': subtotal,
    };
  }

  factory OrderItem.fromFirestore(Map<String, dynamic> data) {
    return OrderItem(
      productoId: data['producto_id'] ?? '',
      productoNombre: data['producto_nombre'] ?? '',
      cantidad: data['cantidad'] ?? 0,
      precioUnitario: (data['precio_unitario'] ?? 0).toDouble(),
    );
  }
}

class Order {
  final String? id;
  final DateTime fecha;
  final String usuario;
  final List<OrderItem> detalles;
  final double total;
  final String estado;
  final String? nombreCliente;
  final String? telefono;
  final String? direccion;
  final String? metodoPago;

  Order({
    this.id,
    required this.fecha,
    required this.usuario,
    required this.detalles,
    required this.total,
    this.estado = 'pendiente',
    this.nombreCliente,
    this.telefono,
    this.direccion,
    this.metodoPago,
  });

  factory Order.fromFirestore(Map<String, dynamic> data, String id) {
    return Order(
      id: id,
      fecha: DateTime.parse(data['fecha']),
      usuario: data['usuario'] ?? '',
      detalles: (data['detalles'] as List?)
              ?.map((item) => OrderItem.fromFirestore(item))
              .toList() ??
          [],
      total: (data['total'] ?? 0).toDouble(),
      estado: data['estado'] ?? 'pendiente',
      nombreCliente: data['nombre_cliente'],
      telefono: data['telefono'],
      direccion: data['direccion'],
      metodoPago: data['metodo_pago'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fecha': fecha.toIso8601String(),
      'usuario': usuario,
      'detalles': detalles.map((item) => item.toMap()).toList(),
      'total': total,
      'estado': estado,
      'nombre_cliente': nombreCliente,
      'telefono': telefono,
      'direccion': direccion,
      'metodo_pago': metodoPago,
    };
  }
}
