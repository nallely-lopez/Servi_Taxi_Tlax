import '../../../core/core.dart';
import '../models/servicio_transporte_model.dart';

/// Va por los servicios de transporte a la API: GET /servicios.
class ServiciosService {
  Future<List<ServicioTransporte>> obtenerServicios() async {
    final datos = await ApiCliente.get('/servicios') as List<dynamic>;
    return datos
        .cast<Map<String, dynamic>>()
        .map(ServicioTransporte.fromJson)
        .toList();
  }
}
