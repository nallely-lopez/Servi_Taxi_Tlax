import 'package:flutter/foundation.dart';

import '../../../core/core.dart';
import '../../login/login.dart';
import '../models/cotizacion_model.dart';
import '../models/viaje_model.dart';
import '../services/viajes_service.dart';

/// Lo que usan las pantallas para crear viajes y cambiar su estado.
/// Guarda los viajes en memoria dentro de un ValueNotifier: cuando un viaje
/// cambia, todas las pantallas que lo escuchan se redibujan solas.
/// Las acciones ahora van a la API (Future): si la API rechaza el cambio,
/// lanzan una ApiException con el mensaje para mostrarlo en pantalla.
class ViajesRepository {
  ViajesRepository._();
  static final ViajesRepository instancia = ViajesRepository._();

  final ViajesService _service = ViajesService();
  final ValueNotifier<List<Viaje>> viajes = ValueNotifier([]);

  /// Carga los viajes solo la primera vez.
  Future<void> cargar() async {
    if (viajes.value.isNotEmpty) return;
    await recargar();
  }

  /// Vuelve a pedir los viajes a la API (por ejemplo, para ver los que
  /// crearon otros usuarios).
  Future<void> recargar() async {
    final lista = await _service.obtenerViajes();
    lista.sort((a, b) => b.fecha.compareTo(a.fecha)); // Más recientes primero
    viajes.value = lista;
  }

  // ---------- Consultas ----------

  List<Viaje> dePasajero(int pasajeroId) =>
      viajes.value.where((v) => v.pasajeroId == pasajeroId).toList();

  List<Viaje> pendientes() =>
      viajes.value.where((v) => v.estado == EstadoViaje.pendiente).toList();

  List<Viaje> aceptadosDe(int conductorId) => viajes.value
      .where(
        (v) => v.conductorId == conductorId && v.estado == EstadoViaje.aceptado,
      )
      .toList();

  List<Viaje> completadosDe(int conductorId) => viajes.value
      .where(
        (v) =>
            v.conductorId == conductorId && v.estado == EstadoViaje.completado,
      )
      .toList();

  Viaje? buscarPorId(int id) {
    for (final v in viajes.value) {
      if (v.id == id) return v;
    }
    return null;
  }

  // ---------- Acciones (van a la API) ----------

  /// Convierte la cotización en un viaje pendiente. La API calcula el total.
  Future<Viaje> crear(Cotizacion cotizacion, Usuario pasajero) async {
    final nuevo = await _service.crear(
      pasajeroId: pasajero.id,
      servicioId: cotizacion.servicio.id,
      origenId: cotizacion.origen.id,
      destinoId: cotizacion.destino.id,
    );
    viajes.value = [nuevo, ...viajes.value];
    return nuevo;
  }

  /// Solo un viaje pendiente se puede aceptar (la API responde 409 si no).
  Future<void> aceptar(int viajeId, Usuario conductor) async {
    final actualizado = await _service.aceptar(viajeId, conductor.id);
    _reemplazar(actualizado);
  }

  /// Cancelar regresa el viaje a pendiente y le quita el conductor,
  /// para que otro conductor pueda tomarlo.
  Future<void> cancelar(int viajeId) async {
    final actualizado = await _service.cancelar(viajeId);
    _reemplazar(actualizado);
  }

  /// Solo un viaje aceptado se puede finalizar.
  Future<void> finalizar(int viajeId) async {
    final actualizado = await _service.finalizar(viajeId);
    _reemplazar(actualizado);
  }

  /// Cambia el viaje de la lista por el que devolvió la API.
  void _reemplazar(Viaje actualizado) {
    final lista = [...viajes.value];
    final i = lista.indexWhere((v) => v.id == actualizado.id);
    if (i == -1) {
      lista.insert(0, actualizado);
    } else {
      lista[i] = actualizado;
    }
    viajes.value = lista; // Asignar una lista nueva avisa a los que escuchan.
  }
}
