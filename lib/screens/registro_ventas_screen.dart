// COPILOT-CHANGE: registro - Visor histórico de ventas (sin formulario de creación)
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class RegistroVentasScreen extends StatefulWidget {
  const RegistroVentasScreen({super.key});

  @override
  State<RegistroVentasScreen> createState() => _RegistroVentasScreenState();
}

class _RegistroVentasScreenState extends State<RegistroVentasScreen> {
  DateTime _selectedDate = DateTime.now();
  late final FirebaseFirestore _firestore;

  @override
  void initState() {
    super.initState();
    // COPILOT-CHANGE: registro - Inicializar Firestore con la app Firebase 'principal'
    try {
      final app = Firebase.app('principal');
      _firestore = FirebaseFirestore.instanceFor(app: app);
    } catch (e) {
      debugPrint('Error obteniendo Firebase app: $e');
      // Fallback a instancia por defecto (aunque no debería usarse)
      _firestore = FirebaseFirestore.instance;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📄 Registro de Ventas'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _selectDate,
            tooltip: 'Seleccionar fecha',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDateHeader(),
          const Divider(height: 1),
          Expanded(child: _buildPedidosTable()),
        ],
      ),
    );
  }

  Widget _buildDateHeader() {
    final diasSemana = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    final nombreDia = diasSemana[_selectedDate.weekday - 1];
    final fechaFormateada = DateFormat('dd/MM/yyyy').format(_selectedDate);

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.orange.shade50,
      child: Row(
        children: [
          Icon(Icons.event, color: Colors.orange.shade700),
          const SizedBox(width: 12),
          Text(
            '$nombreDia $fechaFormateada',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.orange.shade900,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Widget _buildPedidosTable() {
    final startOfDay = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('pedidos')
          .where('fecha_pedido',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
              isLessThan: Timestamp.fromDate(endOfDay))
          .orderBy('fecha_pedido', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  'No hay pedidos en esta fecha',
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        final pedidos = snapshot.data!.docs;

        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.orange.shade100),
              dataRowHeight: 60,
              columns: const [
                DataColumn(label: Text('ID', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Cliente', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Dirección', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Productos', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Pago', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Hora', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Origen', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Estado', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: pedidos.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return _buildPedidoRow(doc.id, data);
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  // COPILOT-CHANGE: registro - Construir fila con lógica de origen (app=verde, web=azul, local=negro)
  DataRow _buildPedidoRow(String docId, Map<String, dynamic> data) {
    final idPedido = data['id_pedido'] ?? docId;
    final cliente = data['nombre_cliente'] ?? data['cliente'] ?? 'Cliente anónimo';
    final direccion = data['direccion'] ?? '';
    final metodoPago = data['metodo_pago'] ?? 'Efectivo';
    final total = (data['total'] ?? 0.0).toDouble();
    final estado = data['estado'] ?? 'pendiente';

    // COPILOT-CHANGE: registro - Detectar origen (app, web, local)
    String origen = 'local';
    Color colorTexto = Colors.black;
    String iconoOrigen = '🏪 LOCAL';
    
    final origenData = (data['origen'] ?? '').toString().toLowerCase().trim();
    
    if (origenData == 'app') {
      // COPILOT-CHANGE: registro - Origen APP con bola verde
      origen = 'app';
      colorTexto = Colors.green.shade700;
      iconoOrigen = '🟢 APP';
    } else if (origenData.contains('web') || origenData.contains('online')) {
      // COPILOT-CHANGE: registro - Origen WEB con bola azul
      origen = 'web';
      colorTexto = Colors.blue.shade700;
      iconoOrigen = '🔵 WEB';
    } else if (data['cliente_email'] != null && data['cliente_email'].toString().isNotEmpty) {
      origen = 'web';
      colorTexto = Colors.blue.shade700;
      iconoOrigen = '🔵 WEB';
    }

    // Productos (items list)
    String productos = 'Sin productos';
    if (data['items'] != null && data['items'] is List) {
      final items = data['items'] as List;
      final productosList = items.map((item) {
        if (item is Map) {
          final nombre = item['nombre'] ?? 'Producto';
          final cantidad = item['cantidad'] ?? 1;
          return '$nombre x$cantidad';
        }
        return '';
      }).where((p) => p.isNotEmpty).toList();
      if (productosList.isNotEmpty) {
        productos = productosList.join(', ');
      }
    }

    // Fecha/hora
    String hora = '00:00:00';
    if (data['fecha_pedido'] != null) {
      try {
        final timestamp = data['fecha_pedido'] as Timestamp;
        final dateTime = timestamp.toDate();
        hora = DateFormat('HH:mm:ss').format(dateTime);
      } catch (e) {
        // Fallback
      }
    }

    return DataRow(
      cells: [
        DataCell(Text(idPedido, style: TextStyle(color: colorTexto, fontSize: 12, fontWeight: FontWeight.bold))),
        DataCell(Text(cliente, style: TextStyle(color: colorTexto, fontSize: 12))),
        DataCell(Container(
          constraints: const BoxConstraints(maxWidth: 200),
          child: Text(direccion, style: TextStyle(color: colorTexto, fontSize: 11), maxLines: 2, overflow: TextOverflow.ellipsis),
        )),
        DataCell(Container(
          constraints: const BoxConstraints(maxWidth: 250),
          child: Text(productos, style: TextStyle(color: colorTexto, fontSize: 11), maxLines: 3, overflow: TextOverflow.ellipsis),
        )),
        DataCell(Text(metodoPago, style: TextStyle(color: colorTexto, fontSize: 12))),
        DataCell(Text('\$${total.toStringAsFixed(2)}', style: TextStyle(color: colorTexto, fontWeight: FontWeight.bold, fontSize: 13))),
        DataCell(Text(hora, style: TextStyle(color: colorTexto, fontSize: 12))),
        DataCell(Text(iconoOrigen, style: TextStyle(color: colorTexto, fontSize: 12, fontWeight: FontWeight.bold))),
        DataCell(_buildEstadoChip(estado)),
      ],
    );
  }

  Widget _buildEstadoChip(String estado) {
    final esFinalizado = estado == 'finalizado';
    return Chip(
      label: Text(
        esFinalizado ? '✅ Finalizado' : '⏳ Pendiente',
        style: const TextStyle(fontSize: 10, color: Colors.white),
      ),
      backgroundColor: esFinalizado ? Colors.green : Colors.orange,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
