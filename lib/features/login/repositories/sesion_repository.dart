import 'package:flutter/foundation.dart';

import '../../../core/core.dart';
import '../models/usuario_model.dart';
import '../services/usuarios_service.dart';

/// Lo que usan las pantallas para iniciar sesión, registrarse y saber quién entró.
/// Es un "singleton": existe una sola instancia para toda la app
/// (SesionRepository.instancia), así todas las pantallas ven el mismo usuario.
///
/// Desde el Paso 48b los datos vienen de la API. Los métodos son asíncronos
/// (devuelven Future): las pantallas usan `await` y muestran "cargando".
class SesionRepository {
  SesionRepository._();
  static final SesionRepository instancia = SesionRepository._();

  final UsuariosService _service = UsuariosService();

  /// Usuarios que ya se pidieron a la API, por id (para no pedirlos dos veces).
  final Map<int, Usuario> _conocidos = {};

  /// Usuario que inició sesión (null si nadie).
  final ValueNotifier<Usuario?> usuarioActual = ValueNotifier(null);

  /// Inicia sesión con la API.
  /// Si el usuario o la contraseña no coinciden, lanza ApiException (401).
  Future<Usuario> iniciarSesion(String usuario, String clave) async {
    final encontrado = await _service.iniciarSesion(usuario, clave);
    return _entrar(encontrado);
  }

  /// Crea la cuenta en la base de datos (por la API) e inicia sesión con ella.
  /// Si el usuario o el correo ya existen, lanza ApiException (409).
  Future<Usuario> registrar({
    required String nombreCompleto,
    required String usuario,
    required String correo,
    required String clave,
    required bool esConductor,
  }) async {
    final nuevo = await _service.registrar(
      nombreCompleto: nombreCompleto,
      usuario: usuario,
      correo: correo,
      clave: clave,
      esConductor: esConductor,
    );
    return _entrar(nuevo);
  }

  /// Datos de un usuario por su id (por ejemplo, el pasajero de una solicitud).
  /// Primero lo busca en memoria; si no está, lo pide a la API.
  /// Devuelve null si no existe o si no hay conexión.
  Future<Usuario?> obtenerPorId(int id) async {
    final guardado = _conocidos[id];
    if (guardado != null) return guardado;
    try {
      final usuario = await _service.obtenerPorId(id);
      _conocidos[id] = usuario;
      return usuario;
    } on ApiException {
      return null;
    }
  }

  Usuario _entrar(Usuario usuario) {
    _conocidos[usuario.id] = usuario;
    usuarioActual.value = usuario;
    return usuario;
  }

  void cerrarSesion() => usuarioActual.value = null;
}
