import '../../../core/core.dart';
import '../models/lugar_model.dart';
import '../models/ruta_model.dart';

/// Va por los lugares y las rutas a la API: GET /lugares y GET /rutas.
class LugaresService {
  Future<List<Lugar>> obtenerLugares() async {
    final datos = await ApiCliente.get('/lugares') as List<dynamic>;
    return datos.cast<Map<String, dynamic>>().map(Lugar.fromJson).toList();
  }

  Future<List<Ruta>> obtenerRutas() async {
    final datos = await ApiCliente.get('/rutas') as List<dynamic>;
    return datos.cast<Map<String, dynamic>>().map(Ruta.fromJson).toList();
  }
}
