import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../services/firebase_service.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFormat = DateFormat('HH:mm');

    return Column(
      children: [
        // Header con total del día
        FutureBuilder<double>(
          future: _firebaseService.getTodayRevenue(),
          builder: (context, snapshot) {
            final revenue = snapshot.data ?? 0.0;
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary,
                    Color.fromARGB(
                      (0.7 * 255).toInt(),
                      (Theme.of(context).colorScheme.primary.r * 255.0).round().clamp(0, 255),
                      (Theme.of(context).colorScheme.primary.g * 255.0).round().clamp(0, 255),
                      (Theme.of(context).colorScheme.primary.b * 255.0).round().clamp(0, 255),
                    ),
                  ],
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'Recaudación de Hoy',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currencyFormat.format(revenue),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        // Lista de pedidos
        Expanded(
          child: StreamBuilder<List<Order>>(
            stream: _firebaseService.getTodayOrders(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 60, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: ${snapshot.error}'),
                    ],
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No hay ventas hoy'),
                    ],
                  ),
                );
              }

              final orders = snapshot.data!;

              return ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: _getStatusColor(order.estado),
                        child: const Icon(Icons.receipt, color: Colors.white),
                      ),
                      title: Text(
                        'Pedido #${order.id?.substring(0, 8) ?? ""}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${dateFormat.format(order.fecha)} - ${order.usuario}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            currencyFormat.format(order.total),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.green,
                            ),
                          ),
                          Text(
                            order.estado.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              color: _getStatusColor(order.estado),
                            ),
                          ),
                        ],
                      ),
                      children: [
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Detalles del Pedido:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...order.detalles.map((item) => Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${item.cantidad}x ${item.productoNombre}',
                                          ),
                                        ),
                                        Text(
                                          currencyFormat.format(item.subtotal),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Total:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    currencyFormat.format(order.total),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Botones de acciones
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  if (order.estado == 'pendiente')
                                    TextButton.icon(
                                      onPressed: () =>
                                          _updateOrderStatus(order.id!, 'completado'),
                                      icon: const Icon(Icons.check, size: 18),
                                      label: const Text('Completar'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.green,
                                      ),
                                    ),
                                  if (order.estado == 'pendiente')
                                    TextButton.icon(
                                      onPressed: () =>
                                          _updateOrderStatus(order.id!, 'cancelado'),
                                      icon: const Icon(Icons.close, size: 18),
                                      label: const Text('Cancelar'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completado':
        return Colors.green;
      case 'cancelado':
        return Colors.red;
      case 'pendiente':
      default:
        return Colors.orange;
    }
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    try {
      await _firebaseService.updateOrderStatus(orderId, status);
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pedido marcado como $status'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al actualizar pedido: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
