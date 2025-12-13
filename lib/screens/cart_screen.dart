import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/cart_provider.dart';
import '../services/firebase_service.dart';
import '../models/order.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    // Calcular el total de unidades
    int totalUnidades = cartProvider.items.values.fold(0, (sum, item) => sum + item.quantity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito de Compras'),
        actions: [
          if (totalUnidades > 0)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                _showClearCartDialog(cartProvider);
              },
            ),
        ],
      ),
      body: cartProvider.itemCount == 0
          ? _buildEmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartProvider.items.length,
                    itemBuilder: (context, index) {
                      final item = cartProvider.items.values.toList()[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              // Icono del producto
                              CircleAvatar(
                                backgroundColor:
                                    Theme.of(context).colorScheme.primary,
                                child: const Icon(
                                  Icons.fastfood,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Nombre y precio y cantidad
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item.product.nombre} x${item.quantity}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      currencyFormat.format(item.product.precio),
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Controles de cantidad
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline),
                                    onPressed: () {
                                      if (item.quantity > 1) {
                                        cartProvider.updateQuantity(
                                          item.product.id,
                                          item.quantity - 1,
                                        );
                                      } else {
                                        cartProvider.removeItem(item.product.id);
                                      }
                                    },
                                  ),
                                  Text(
                                    '${item.quantity}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () {
                                      cartProvider.updateQuantity(
                                        item.product.id,
                                        item.quantity + 1,
                                      );
                                    },
                                  ),
                                ],
                              ),

                              // Subtotal
                              SizedBox(
                                width: 80,
                                child: Text(
                                  currencyFormat.format(item.subtotal),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.green,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Total y botón de compra
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Color.fromARGB(
                          (0.3 * 255).toInt(),
                          (Colors.grey.r * 255.0).round().clamp(0, 255),
                          (Colors.grey.g * 255.0).round().clamp(0, 255),
                          (Colors.grey.b * 255.0).round().clamp(0, 255),
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total:',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              currencyFormat.format(cartProvider.totalAmount),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isProcessing
                                ? null
                                : () => _processOrder(cartProvider),
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isProcessing
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'COMPRAR ($totalUnidades productos)',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 100,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 20),
          Text(
            'Tu carrito está vacío',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Agrega productos desde el menú',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.restaurant_menu),
            label: const Text('Ver Menú'),
          ),
        ],
      ),
    );
  }

  // COPILOT-CHANGE: carrito - Mostrar diálogo para datos del cliente antes de crear pedido
  Future<void> _processOrder(CartProvider cartProvider) async {
    // Mostrar diálogo para recopilar datos del cliente
    final clientData = await showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ClientDataDialog(),
    );

    // Si el usuario canceló el diálogo, no continuar
    if (clientData == null) return;

    setState(() => _isProcessing = true);

    try {
      // Crear el pedido con los datos del cliente
      final orderItems = cartProvider.items.values
          .map((cartItem) => OrderItem(
                productoId: cartItem.product.id,
                productoNombre: cartItem.product.nombre,
                cantidad: cartItem.quantity,
                precioUnitario: cartItem.product.precio,
              ))
          .toList();

      final order = Order(
        fecha: DateTime.now(),
        usuario: cartProvider.currentUser,
        items: orderItems,
        total: cartProvider.totalAmount,
        estado: 'pendiente',
        nombreCliente: clientData['nombre'],
        // Teléfono eliminado
        direccion: clientData['direccion'],
        metodoPago: clientData['metodoPago'],
      );

      // Guardar en Firebase (con ID incremental y origen='app')
      final orderId = await _firebaseService.createOrder(order);

      // Limpiar el carrito
      cartProvider.clear();

      if (!mounted) return;

      // COPILOT-CHANGE: carrito - Mostrar confirmación con bola verde para APP
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 60,
          ),
          title: const Text('¡Pedido Procesado!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Pedido #$orderId', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                '🟢 Registrado desde APP',
                style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('Cliente: ${clientData['nombre']}'),
              // Teléfono eliminado
              Text('Dirección: ${clientData['direccion']}'),
              Text('Pago: ${clientData['metodoPago']}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cerrar diálogo
                Navigator.of(context).pop(); // Volver al menú
              },
              child: const Text('ACEPTAR'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al procesar pedido: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showClearCartDialog(CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vaciar Carrito'),
        content: const Text('¿Estás seguro de que quieres eliminar todos los items?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () {
              cartProvider.clear();
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text(
              'VACIAR',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

// COPILOT-CHANGE: carrito - Diálogo para recopilar datos del cliente (nombre, teléfono, dirección, método de pago)
class _ClientDataDialog extends StatefulWidget {
  @override
  State<_ClientDataDialog> createState() => _ClientDataDialogState();
}

class _ClientDataDialogState extends State<_ClientDataDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _direccionController = TextEditingController();
  String _metodoPago = 'Efectivo';

  @override
  void dispose() {
    _nombreController.dispose();
    _direccionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Datos del Cliente'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Nombre del cliente',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'El nombre es requerido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _direccionController,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  hintText: 'Dirección de entrega',
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'La dirección es requerida';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Método de Pago',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              _MetodoPagoSelector(
                metodoPago: _metodoPago,
                onChanged: (value) {
                  setState(() {
                    _metodoPago = value;
                  });
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('CANCELAR'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop({
                'nombre': _nombreController.text.trim(),
                'direccion': _direccionController.text.trim(),
                'metodoPago': _metodoPago,
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
          ),
          child: const Text('CONFIRMAR'),
        ),
      ],
    );
  }
}

// Widget personalizado para seleccionar método de pago sin usar groupValue deprecado
class _MetodoPagoSelector extends StatelessWidget {
  final String metodoPago;
  final ValueChanged<String> onChanged;
  const _MetodoPagoSelector({required this.metodoPago, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget customRadio(String value, String label) {
      final bool selected = metodoPago == value;
      return ListTile(
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          color: selected ? Theme.of(context).colorScheme.primary : Colors.grey,
        ),
        title: Text(label),
        onTap: () => onChanged(value),
      );
    }
    return Column(
      children: [
        customRadio('Efectivo', 'Efectivo'),
        customRadio('Mercado Pago', 'Mercado Pago'),
      ],
    );
  }
}
