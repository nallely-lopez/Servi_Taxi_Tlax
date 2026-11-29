import '../../../core/core.dart';
import '../models/viaje_model.dart';

/// Habla con la API de viajes: GET /viajes, POST /viajes y los PATCH que
/// cambian el estado. Cada respuesta ya trae el viaje como lo guardó la API.
class ViajesService {
  Future<List<Viaje>> obtenerViajes() async {
    final datos = await ApiCliente.get('/viajes') as List<dynamic>;
    return datos.cast<Map<String, dynamic>>().map(Viaje.fromJson).toList();
  }

  /// POST /viajes: la API calcula el total y asigna el folio.
  Future<Viaje> crear({
    required int pasajeroId,
    required int servicioId,
    required int origenId,
    required int destinoId,
  }) async {
    final datos = await ApiCliente.post('/viajes', {
      'pasajeroId': pasajeroId,
      'servicioId': servicioId,
      'origenId': origenId,
      'destinoId': destinoId,
    });
    return Viaje.fromJson(datos as Map<String, dynamic>);
  }

  /// PATCH /viajes/[id]/aceptar: pendiente → aceptado.
  Future<Viaje> aceptar(int viajeId, int conductorId) async {
    final datos = await ApiCliente.patch(
      '/viajes/$viajeId/aceptar',
      {'conductorId': conductorId},
    );
    return Viaje.fromJson(datos as Map<String, dynamic>);
  }

  /// PATCH /viajes/[id]/cancelar: aceptado → pendiente, sin conductor.
  Future<Viaje> cancelar(int viajeId) async {
    final datos = await ApiCliente.patch('/viajes/$viajeId/cancelar');
    return Viaje.fromJson(datos as Map<String, dynamic>);
  }

  /// PATCH /viajes/[id]/finalizar: aceptado → completado.
  Future<Viaje> finalizar(int viajeId) async {
    final datos = await ApiCliente.patch('/viajes/$viajeId/finalizar');
    return Viaje.fromJson(datos as Map<String, dynamic>);
  }
}
