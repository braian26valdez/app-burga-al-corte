import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CierresScreen extends StatefulWidget {
  const CierresScreen({super.key});

  @override
  State<CierresScreen> createState() => _CierresScreenState();
}

class _CierresScreenState extends State<CierresScreen> {
  final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  bool _isCreatingCierre = false;
  late final FirebaseFirestore _firestore;
  bool _localeInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeLocale();
    _initializeFirestore();
  }

  Future<void> _initializeLocale() async {
    await initializeDateFormatting('es', null);
    if (mounted) {
      setState(() {
        _localeInitialized = true;
      });
    }
  }

  void _initializeFirestore() {
    try {
      final app = Firebase.app('principal');
      _firestore = FirebaseFirestore.instanceFor(app: app);
    } catch (e) {
      debugPrint('Error obteniendo Firebase app: $e');
      _firestore = FirebaseFirestore.instance;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_localeInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('📊 Historial de Cierres'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle),
            onPressed: _crearCierre,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('cierres_dia')
            .orderBy('fecha', descending: true)
            .limit(30)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay cierres registrados',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _crearCierre,
                    icon: const Icon(Icons.add),
                    label: const Text('Crear Cierre del Día'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              
              final fecha = data['fecha'] is Timestamp
                  ? (data['fecha'] as Timestamp).toDate()
                  : DateTime.parse(data['fecha']);
              final total = (data['total'] ?? 0).toDouble();
              final cantidadPedidos = data['cantidad_pedidos'] ?? 0;
              final usuario = data['usuario'] ?? 'Sistema';
              
              // Obtener detalles por método de pago
              final efectivo = (data['efectivo'] ?? 0).toDouble();
              final mercadoPago = (data['mercado_pago'] ?? 0).toDouble();
              final transferencia = (data['transferencia'] ?? 0).toDouble();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: const Icon(Icons.calendar_today, color: Colors.white),
                  ),
                  title: Text(
                    DateFormat('EEEE, d MMMM yyyy', 'es').format(fecha),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '$cantidadPedidos pedidos - Por: $usuario',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        currencyFormat.format(total),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        DateFormat('HH:mm').format(fecha),
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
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
                            'Desglose por Método de Pago:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          _buildMetodoRow('Efectivo', efectivo, Icons.money, Colors.green),
                          _buildMetodoRow('Mercado Pago', mercadoPago, Icons.qr_code, Colors.blue),
                          _buildMetodoRow('Transferencia', transferencia, Icons.account_balance, Colors.orange),
                          
                          const Divider(),
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'TOTAL:',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                currencyFormat.format(total),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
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
      floatingActionButton: _isCreatingCierre
          ? null
          : FloatingActionButton.extended(
              onPressed: _crearCierre,
              icon: const Icon(Icons.add_circle),
              label: const Text('Nuevo Cierre'),
            ),
    );
  }

  Widget _buildMetodoRow(String metodo, double total, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(metodo),
          ),
          Text(
            currencyFormat.format(total),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _crearCierre() async {
    if (_isCreatingCierre) return;

    setState(() => _isCreatingCierre = true);

    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      
      // Verificar si ya existe un cierre para hoy
      final existingCierre = await _firestore
          .collection('cierres_dia')
          .where('fecha', isGreaterThanOrEqualTo: today.toIso8601String())
          .where('fecha', isLessThan: today.add(const Duration(days: 1)).toIso8601String())
          .get();

      if (existingCierre.docs.isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('⚠️ Ya existe un cierre para hoy'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() => _isCreatingCierre = false);
        return;
      }

      // Obtener pedidos de hoy
      final pedidos = await _firestore
          .collection('pedidos')
          .where('fecha',
              isGreaterThanOrEqualTo: today.toIso8601String(),
              isLessThan: today.add(const Duration(days: 1)).toIso8601String())
          .where('estado', isNotEqualTo: 'cancelado')
          .get();

      if (pedidos.docs.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ℹ️ No hay pedidos para cerrar hoy'),
              backgroundColor: Colors.blue,
            ),
          );
        }
        setState(() => _isCreatingCierre = false);
        return;
      }

      // Calcular totales por método de pago
      double totalEfectivo = 0;
      double totalMercadoPago = 0;
      double totalTransferencia = 0;

      for (var doc in pedidos.docs) {
        final data = doc.data();
        final total = (data['total'] ?? 0).toDouble();
        final metodoPago = data['metodo_pago'] ?? 'Efectivo';

        switch (metodoPago) {
          case 'Efectivo':
            totalEfectivo += total;
            break;
          case 'Mercado Pago':
            totalMercadoPago += total;
            break;
          case 'Transferencia':
            totalTransferencia += total;
            break;
        }
      }

      final totalGeneral = totalEfectivo + totalMercadoPago + totalTransferencia;

      // Crear el cierre
      await _firestore.collection('cierres_dia').add({
        'fecha': now.toIso8601String(),
        'total': totalGeneral,
        'efectivo': totalEfectivo,
        'mercado_pago': totalMercadoPago,
        'transferencia': totalTransferencia,
        'cantidad_pedidos': pedidos.docs.length,
        'usuario': FirebaseAuth.instance.currentUser?.displayName ?? FirebaseAuth.instance.currentUser?.email ?? 'Desconocido',
        'tipo': 'manual',
        'created_at': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Cierre creado: ${currencyFormat.format(totalGeneral)}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error al crear cierre: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCreatingCierre = false);
      }
    }
  }
}
