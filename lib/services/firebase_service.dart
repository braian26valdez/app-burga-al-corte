import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/product.dart';
import '../models/order.dart' as order_model;

class FirebaseService {
  final bool usePrincipalDB;
  late final FirebaseFirestore _db;

  FirebaseService({this.usePrincipalDB = true}) {
    // Obtener la instancia de Firestore según la base de datos seleccionada
    try {
      final app = usePrincipalDB 
          ? Firebase.app('principal') 
          : Firebase.app('respaldo');
      _db = FirebaseFirestore.instanceFor(app: app);
    } catch (e) {
      // Fallback a instancia por defecto
      _db = FirebaseFirestore.instance;
    }
  }

  // Obtener productos disponibles
  Stream<List<Product>> getProducts() {
    return _db
        .collection('productos')
        .where('disponible', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  // COPILOT-CHANGE: registro - Crear pedido con ID incremental y origen 'app'
  Future<String> createOrder(order_model.Order order) async {
    try {
      // PASO 1: Obtener el último ID usado
      final ultimoPedidoQuery = await _db
          .collection('pedidos')
          .orderBy('id_pedido', descending: true)
          .limit(1)
          .get();

      int nuevoIdNumerico = 1; // ID por defecto si no hay pedidos
      
      if (ultimoPedidoQuery.docs.isNotEmpty) {
        final ultimoPedido = ultimoPedidoQuery.docs.first.data();
        final ultimoId = ultimoPedido['id_pedido'];
        
        // Extraer número del ID (puede ser string "287" o int 287)
        if (ultimoId != null) {
          nuevoIdNumerico = int.tryParse(ultimoId.toString()) ?? 0;
          nuevoIdNumerico += 1; // Incrementar
        }
      }

      final nuevoIdString = nuevoIdNumerico.toString();

      // PASO 2: Crear mapa del pedido con ID y origen 'app'
      final orderMap = order.toMap();
      orderMap['id_pedido'] = nuevoIdString;
      orderMap['origen'] = 'app'; // COPILOT-CHANGE: registro - Marcar como origen APP
      orderMap['fecha_pedido'] = Timestamp.now(); // COPILOT-CHANGE: registro - Timestamp para queries

      // PASO 3: Guardar con el ID como nombre del documento
      await _db.collection('pedidos').doc(nuevoIdString).set(orderMap);
      
      return nuevoIdString;
    } catch (e) {
      throw Exception('Error al crear pedido: $e');
    }
  }

  // Obtener pedidos de hoy
  Stream<List<order_model.Order>> getTodayOrders() {
    DateTime today = DateTime.now();
    DateTime startOfDay = DateTime(today.year, today.month, today.day);
    DateTime endOfDay = startOfDay.add(const Duration(days: 1));

    return _db
        .collection('pedidos')
        .where('fecha',
            isGreaterThanOrEqualTo: startOfDay.toIso8601String(),
            isLessThan: endOfDay.toIso8601String())
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => order_model.Order.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  // Obtener total de ventas de hoy
  Future<double> getTodayRevenue() async {
    DateTime today = DateTime.now();
    DateTime startOfDay = DateTime(today.year, today.month, today.day);
    DateTime endOfDay = startOfDay.add(const Duration(days: 1));

    QuerySnapshot snapshot = await _db
        .collection('pedidos')
        .where('fecha',
            isGreaterThanOrEqualTo: startOfDay.toIso8601String(),
            isLessThan: endOfDay.toIso8601String())
        .get();

    double total = 0.0;
    for (var doc in snapshot.docs) {
      total += (doc.data() as Map<String, dynamic>)['total'] ?? 0.0;
    }
    return total;
  }

  // Actualizar estado de pedido
  Future<void> updateOrderStatus(String orderId, String status) async {
    await _db.collection('pedidos').doc(orderId).update({'estado': status});
  }
}
