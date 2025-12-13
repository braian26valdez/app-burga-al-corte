import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../services/local_products_service.dart';
import '../services/auto_cierre_service.dart';
import '../services/cart_provider.dart';
import 'cart_screen.dart';
import 'login_screen.dart';
import 'registro_ventas_screen.dart';
import 'cierres_screen.dart';

class MenuScreen extends StatefulWidget {
  final String username;
  final String role;
  final bool usePrincipalDB;

  const MenuScreen({
    super.key,
    required this.username,
    required this.role,
    required this.usePrincipalDB,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final LocalProductsService _localProductsService = LocalProductsService();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _gridKey = GlobalKey();
  double _lastScrollOffset = 0.0;
  late Future<List<Product>> _productsFuture;
  int _selectedIndex = 0;
  late bool _currentDB; // true = Principal, false = Respaldo

  @override
  void initState() {
    super.initState();
    _currentDB = widget.usePrincipalDB;
    // Iniciar servicio de cierre automático
    AutoCierreService().iniciar(widget.username);
    // Guardar el Future de productos para que el FutureBuilder no se reconstruya
    _productsFuture = _localProductsService.loadProducts();
  }

  @override
  void dispose() {
    // Detener servicio de cierre automático
    AutoCierreService().detener();
    _scrollController.dispose();
    super.dispose();
  }

  // Método para cambiar de base de datos
  void _switchDatabase() {
    setState(() {
      // Aquí podrías agregar lógica si necesitas cambiar algo más al cambiar de BD
    });
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    // Lista de pantallas según la pestaña seleccionada
    final List<Widget> screens = [
      _buildProductsView(),           // 0: Menú Burga
      const RegistroVentasScreen(),   // 1: Registro de Ventas
      const CierresScreen(),           // 2: Historial de Cierres
    ];

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 35, 109, 161), // Azul clarito
      appBar: AppBar(
        title: Row(
          children: [
            const Text('🍔 Burga al Corte'),
            const SizedBox(width: 12),
            // Indicador de Base de Datos
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _currentDB ? Colors.green : Colors.orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _currentDB ? Icons.cloud : Icons.cloud_queue,
                    size: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _currentDB ? 'Principal' : 'Respaldo',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Badge del carrito (total de unidades)
          Builder(
            builder: (context) {
              int totalUnidades = cartProvider.items.values.fold(0, (sum, item) => sum + item.quantity);
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const CartScreen()),
                      );
                    },
                  ),
                  if (totalUnidades > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 20,
                          minHeight: 20,
                        ),
                        child: Text(
                          '$totalUnidades',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          // Menú de usuario
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle),
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              } else if (value == 'switch_db') {
                _showDatabaseSwitchDialog();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.username,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      widget.role,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'switch_db',
                child: Row(
                  children: [
                    Icon(Icons.swap_horiz, size: 20),
                    SizedBox(width: 8),
                    Text('Cambiar Base de Datos'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 8),
                    Text('Cerrar Sesión'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 12,
        unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menú',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_note),
            label: 'Registro',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Cierres',
          ),
        ],
      ),
    );
  }

  Widget _buildProductsView() {
    // Cargar productos desde JSON local en lugar de Firebase para ahorrar cuota
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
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
                Text('Error: [200msnapshot.error[0m'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {});
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey),
                SizedBox(height: 16),
                Text('No hay productos disponibles'),
              ],
            ),
          );
        }

        // Filtrar productos para ocultar 'cheddar' y 'bacon'
        final products = snapshot.data!
            .where((p) => p.nombre.toLowerCase() != 'cheddar' && p.nombre.toLowerCase() != 'bacon')
            .toList();

        return GridView.builder(
          key: _gridKey, // clave estable
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.7,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: InkWell(
                onTap: () async {
                  // Guardar la posición actual antes de actualizar el carrito
                  _lastScrollOffset = _scrollController.hasClients ? _scrollController.offset : 0.0;
                  Provider.of<CartProvider>(context, listen: false)
                      .addItem(product);
                  // Restaurar la posición después de un frame
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(_lastScrollOffset);
                    }
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                          content: Text('${product.nombre} agregado al carrito'),
                      duration: const Duration(milliseconds: 800),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.fastfood, size: 32, color: Colors.orange),
                          const SizedBox(width: 8),
                          Icon(Icons.local_drink, size: 28, color: Colors.blueAccent),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.nombre,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: product.nombre.length > 18 ? 13 : 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.precio.toStringAsFixed(2),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _logout() {
    Provider.of<CartProvider>(context, listen: false).clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showDatabaseSwitchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.swap_horiz, color: Colors.blue),
            SizedBox(width: 8),
            Text('Cambiar Base de Datos'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Base de datos actual:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _currentDB ? Colors.green.shade50 : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _currentDB ? Colors.green : Colors.orange,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _currentDB ? Icons.cloud : Icons.cloud_queue,
                    color: _currentDB ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _currentDB ? 'Principal' : 'Respaldo',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('¿Deseas cambiar a la base de datos de respaldo?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _currentDB = !_currentDB;
                _switchDatabase(); // Reinicializar FirebaseService con nueva BD
              });
              Navigator.pop(context);
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Cambiado a base de datos ${_currentDB ? "Principal" : "Respaldo"}',
                  ),
                  backgroundColor: _currentDB ? Colors.green : Colors.orange,
                ),
              );
            },
            child: const Text('CAMBIAR'),
          ),
        ],
      ),
    );
  }
}
