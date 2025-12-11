import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AutoCierreService {
  static final AutoCierreService _instance = AutoCierreService._internal();
  factory AutoCierreService() => _instance;
  AutoCierreService._internal();

  Timer? _timer;
  String? _currentUser;

  /// Iniciar el servicio de cierre automático
  void iniciar(String usuario) {
    _currentUser = usuario;
    
    // Cancelar timer anterior si existe
    _timer?.cancel();
    
    // Verificar cada minuto si es medianoche
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _verificarHoraCierre();
    });
    
    debugPrint('✅ Servicio de cierre automático iniciado para usuario: $usuario');
  }

  /// Detener el servicio
  void detener() {
    _timer?.cancel();
    _timer = null;
    debugPrint('🛑 Servicio de cierre automático detenido');
  }

  /// Verificar si es hora de hacer el cierre (00:00)
  Future<void> _verificarHoraCierre() async {
    final now = DateTime.now();
    
    // Verificar si son las 00:00 (medianoche)
    if (now.hour == 0 && now.minute == 0) {
      debugPrint('🕛 Medianoche detectada - Iniciando cierre automático');
      await _realizarCierreAutomatico();
    }
  }

  /// Realizar el cierre automático del día anterior
  Future<void> _realizarCierreAutomatico() async {
    try {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final fechaCierre = DateTime(yesterday.year, yesterday.month, yesterday.day);
      
      // Verificar si ya existe un cierre para esa fecha
      final existingCierre = await FirebaseFirestore.instance
          .collection('cierres_dia')
          .where('fecha', isGreaterThanOrEqualTo: fechaCierre.toIso8601String())
          .where('fecha', isLessThan: fechaCierre.add(const Duration(days: 1)).toIso8601String())
          .get();

      if (existingCierre.docs.isNotEmpty) {
        debugPrint('ℹ️ Ya existe cierre para ${DateFormat('dd/MM/yyyy').format(fechaCierre)}');
        return;
      }

      // Obtener pedidos del día anterior
      final startOfDay = DateTime(yesterday.year, yesterday.month, yesterday.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final pedidos = await FirebaseFirestore.instance
          .collection('pedidos')
          .where('fecha',
              isGreaterThanOrEqualTo: startOfDay.toIso8601String(),
              isLessThan: endOfDay.toIso8601String())
          .where('estado', isNotEqualTo: 'cancelado')
          .get();

      if (pedidos.docs.isEmpty) {
        debugPrint('ℹ️ No hay pedidos para cerrar el día ${DateFormat('dd/MM/yyyy').format(fechaCierre)}');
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
      await FirebaseFirestore.instance.collection('cierres_dia').add({
        'fecha': fechaCierre.toIso8601String(),
        'total': totalGeneral,
        'efectivo': totalEfectivo,
        'mercado_pago': totalMercadoPago,
        'transferencia': totalTransferencia,
        'cantidad_pedidos': pedidos.docs.length,
        'usuario': '🤖 Sistema (Auto)',
        'tipo': 'automatico',
        'created_at': FieldValue.serverTimestamp(),
      });

      debugPrint('✅ Cierre automático realizado exitosamente');
      debugPrint('   Fecha: ${DateFormat('dd/MM/yyyy').format(fechaCierre)}');
      debugPrint('   Total: \$${totalGeneral.toStringAsFixed(2)}');
      debugPrint('   Pedidos: ${pedidos.docs.length}');
      debugPrint('   Efectivo: \$${totalEfectivo.toStringAsFixed(2)}');
      debugPrint('   Mercado Pago: \$${totalMercadoPago.toStringAsFixed(2)}');
      debugPrint('   Transferencia: \$${totalTransferencia.toStringAsFixed(2)}');
    } catch (e) {
      debugPrint('❌ Error en cierre automático: $e');
    }
  }

  /// Forzar un cierre automático ahora (para testing)
  Future<void> forzarCierreAhora() async {
    debugPrint('🔧 Forzando cierre automático ahora...');
    await _realizarCierreAutomatico();
  }
}
