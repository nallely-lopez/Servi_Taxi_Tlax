import '../../../core/core.dart';
import '../models/usuario_model.dart';

/// Va por los usuarios a la API:
/// POST /auth/login, POST /auth/registro y GET /usuarios/[id].
/// Si la API responde un error (401, 409…), ApiCliente lanza una
/// ApiException con el mensaje que mandó la API.
class UsuariosService {
  Future<Usuario> iniciarSesion(String usuario, String clave) async {
    final datos = await ApiCliente.post('/auth/login', {
      'usuario': usuario,
      'contrasena': clave,
    });
    return Usuario.fromJson(datos as Map<String, dynamic>);
  }

  Future<Usuario> registrar({
    required String nombreCompleto,
    required String usuario,
    required String correo,
    required String clave,
    required bool esConductor,
  }) async {
    final datos = await ApiCliente.post('/auth/registro', {
      'nombreCompleto': nombreCompleto,
      'usuario': usuario,
      'correo': correo,
      'contrasena': clave,
      'esConductor': esConductor,
    });
    return Usuario.fromJson(datos as Map<String, dynamic>);
  }

  Future<Usuario> obtenerPorId(int id) async {
    final datos = await ApiCliente.get('/usuarios/$id');
    return Usuario.fromJson(datos as Map<String, dynamic>);
  }
}
